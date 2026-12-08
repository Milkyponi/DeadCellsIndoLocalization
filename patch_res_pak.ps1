# Pure-PowerShell Streaming Patcher for Dead Cells res.pak (PAK v1)
# Zero external dependencies (works natively on Windows 10/11).
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("install", "uninstall", "verify")]
    [string]$Action,

    [Parameter(Mandatory=$true)]
    [string]$GameDir,

    [string]$PatchDir = ""
)

$ErrorActionPreference = "Stop"
$Targets = @("lang/main.en.mo", "lang/main.en-US.mo")

function Get-Adler32([byte[]]$Data) {
    $MOD = [uint32]65521
    [uint32]$s1 = 1
    [uint32]$s2 = 0
    $len = $Data.Length
    $i = 0
    while ($i -lt $len) {
        $chunkEnd = [Math]::Min($i + 5552, $len)
        for (; $i -lt $chunkEnd; $i++) {
            $s1 += $Data[$i]
            $s2 += $s1
        }
        $s1 = $s1 % $MOD
        $s2 = $s2 % $MOD
    }
    return [uint32](($s2 -shl 16) -bor $s1)
}

function Read-PakHeader([string]$PakPath) {
    $fs = [System.IO.File]::OpenRead($PakPath)
    try {
        $br = New-Object System.IO.BinaryReader($fs)
        $magic = $br.ReadBytes(4)
        if ($magic[0] -ne 0x50 -or $magic[1] -ne 0x41 -or $magic[2] -ne 0x4B -or $magic[3] -ne 0x01) {
            throw "Bukan file res.pak Dead Cells yang valid!"
        }
        $headerSize = $br.ReadUInt32()
        $dataSize = $br.ReadUInt32()
        $rawHdr = $br.ReadBytes([int]($headerSize - 12))
    } finally {
        $fs.Close()
    }

    $len = $rawHdr.Length
    if ($len -lt 68 -or $rawHdr[$len-4] -ne 0x44 -or $rawHdr[$len-3] -ne 0x41 -or $rawHdr[$len-2] -ne 0x54 -or $rawHdr[$len-1] -ne 0x41) {
        throw "Header res.pak tidak memiliki penanda DATA yang valid!"
    }

    $entries = @{}
    $script:pos = 64

    function Walk-Tree([byte[]]$buf, [string]$prefix) {
        $nlen = [int]$buf[$script:pos]
        $script:pos += 1
        $name = [System.Text.Encoding]::UTF8.GetString($buf, $script:pos, $nlen)
        $script:pos += $nlen
        $flags = $buf[$script:pos]
        $script:pos += 1
        if ($prefix -and $name) { $full = "$prefix/$name" }
        elseif ($name) { $full = $name }
        else { $full = $prefix }

        if (($flags -band 1) -ne 0) {
            $cnt = [System.BitConverter]::ToUInt32($buf, $script:pos)
            $script:pos += 4
            for ($i = 0; $i -lt $cnt; $i++) {
                Walk-Tree $buf $full
            }
        } else {
            $metaOff = [int64](12 + $script:pos)
            if (($flags -band 2) -ne 0) {
                $fpos = [System.BitConverter]::ToUInt64($buf, $script:pos)
                $script:pos += 8
            } else {
                $fpos = [uint64][System.BitConverter]::ToUInt32($buf, $script:pos)
                $script:pos += 4
            }
            $fsize = [System.BitConverter]::ToUInt32($buf, $script:pos)
            $fchk = [System.BitConverter]::ToUInt32($buf, $script:pos + 4)
            $script:pos += 8
            $entries[$full] = @{
                MetaOff = $metaOff
                Pos     = $fpos
                Size    = $fsize
                Chk     = $fchk
                Flags   = $flags
            }
        }
    }

    Walk-Tree $rawHdr ""
    return @{
        HeaderSize = [int64]$headerSize
        DataSize   = [int64]$dataSize
        Entries    = $entries
    }
}

$PakPath = Join-Path $GameDir "res.pak"
$BakPath = Join-Path $GameDir "res.pak.orig.bak"

if ($Action -eq "uninstall") {
    if (-not (Test-Path $BakPath)) {
        Write-Error "File backup res.pak.orig.bak tidak ditemukan di $GameDir"
        exit 1
    }
    Copy-Item -Path $BakPath -Destination $PakPath -Force
    Remove-Item -Path $BakPath -Force
    Write-Host "OK: res.pak dikembalikan ke versi original dan backup dihapus."
    exit 0
}

if ($Action -eq "verify") {
    $info = Read-PakHeader $PakPath
    $finfo = Get-Item $PakPath
    if (($info.HeaderSize + $info.DataSize) -ne $finfo.Length) {
        throw "Ukuran res.pak tidak konsisten!"
    }
    $fs = [System.IO.File]::OpenRead($PakPath)
    try {
        foreach ($rel in $Targets) {
            $e = $info.Entries[$rel]
            $buf = New-Object byte[] $e.Size
            [void]$fs.Seek($info.HeaderSize + [int64]$e.Pos, [System.IO.SeekOrigin]::Begin)
            [void]$fs.Read($buf, 0, [int]$e.Size)
            $chk = Get-Adler32 $buf
            if ($chk -ne $e.Chk) {
                throw "Adler32 tidak cocok untuk $rel!"
            }
            Write-Host ("  VERIFY {0,-20}: OK (size={1:N0}B, adler32=0x{2:x8})" -f $rel, $e.Size, $chk)
        }
    } finally {
        $fs.Close()
    }
    exit 0
}

# Action == install
if (-not (Test-Path $PakPath)) {
    Write-Error "res.pak tidak ditemukan di: $GameDir"
    exit 1
}

$payloads = @{}
foreach ($rel in $Targets) {
    $leaf = [System.IO.Path]::GetFileName($rel)
    $pfile = Join-Path $PatchDir $leaf
    if (-not (Test-Path $pfile)) {
        Write-Error "File patch tidak ditemukan: $pfile"
        exit 1
    }
    $payloads[$rel] = [System.IO.File]::ReadAllBytes($pfile)
}

if (-not (Test-Path $BakPath)) {
    Write-Host "[1/4] Membuat backup original -> res.pak.orig.bak (mohon tunggu sebentar)..."
    Copy-Item -Path $PakPath -Destination $BakPath -Force
} else {
    Write-Host "[1/4] Backup original ditemukan; merestore basis bersih sebelum patch..."
    Copy-Item -Path $BakPath -Destination $PakPath -Force
}

Write-Host "[2/4] Membaca indeks header res.pak..."
$info = Read-PakHeader $PakPath
$finfo = Get-Item $PakPath
if (($info.HeaderSize + $info.DataSize) -ne $finfo.Length) {
    throw "Ukuran res.pak tidak konsisten ($($info.HeaderSize)+$($info.DataSize) != $($finfo.Length))"
}

Write-Host "[3/4] Menyuntikkan lang/main.en.mo & lang/main.en-US.mo..."
$fs = [System.IO.File]::Open($PakPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
try {
    $bw = New-Object System.IO.BinaryWriter($fs)
    [int64]$curEof = $fs.Seek(0, [System.IO.SeekOrigin]::End)

    foreach ($rel in $Targets) {
        if (-not $info.Entries.ContainsKey($rel)) {
            throw "Entri $rel tidak ditemukan di res.pak!"
        }
        $e = $info.Entries[$rel]
        $blob = $payloads[$rel]
        [int64]$newPos = $curEof - $info.HeaderSize
        [uint32]$newSz = [uint32]$blob.Length
        [uint32]$newChk = Get-Adler32 $blob

        if ((($e.Flags -band 2) -eq 0) -and (($newPos + $newSz) -ge 0x7FFFFFFF)) {
            throw "Offset melebihi batas 32-bit; patch dibatalkan demi keamanan."
        }

        [void]$fs.Seek($curEof, [System.IO.SeekOrigin]::Begin)
        $bw.Write($blob)
        $curEof += $newSz

        [void]$fs.Seek($e.MetaOff, [System.IO.SeekOrigin]::Begin)
        if (($e.Flags -band 2) -ne 0) {
            $bw.Write([uint64]$newPos)
        } else {
            $bw.Write([uint32]$newPos)
        }
        $bw.Write($newSz)
        $bw.Write($newChk)
        Write-Host ("  Patched {0,-20}: pos={1} size={2:N0}B adler32=0x{3:x8}" -f $rel, $newPos, $newSz, $newChk)
    }

    [uint32]$newDataSize = [uint32]($curEof - $info.HeaderSize)
    [void]$fs.Seek(8, [System.IO.SeekOrigin]::Begin)
    $bw.Write($newDataSize)
    $bw.Flush()
} finally {
    $fs.Close()
}

Write-Host "[4/4] Verifikasi integritas res.pak..."
& $PSCommandPath -Action verify -GameDir $GameDir
Write-Host ""
Write-Host "SELESAI! Dead Cells Bahasa Indonesia berhasil dipasang."
