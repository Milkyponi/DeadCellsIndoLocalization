#!/usr/bin/env python3
"""
Streaming append-only patcher for Dead Cells res.pak (PAK v1).
Safely backs up res.pak -> res.pak.orig.bak, appends patched lang/main.en.mo
and lang/main.en-US.mo, updates header offsets/sizes/Adler32 checksums and
data_size, and performs a round-trip binary verification.

Usage:
  python3 patch_res_pak.py install   --game-dir "<Dead Cells Dir>" --patch-dir "<patch_data Dir>"
  python3 patch_res_pak.py uninstall --game-dir "<Dead Cells Dir>"
  python3 patch_res_pak.py verify    --game-dir "<Dead Cells Dir>"
"""
import argparse
import os
import shutil
import struct
import sys
import zlib

TARGETS = ("lang/main.en.mo", "lang/main.en-US.mo")


def scan_pak_header(pak_path: str):
    """Return (header_size, data_size, file_meta_map) where file_meta_map maps
    path -> (entry_meta_file_offset, fpos, fsize, fchk, flags)."""
    with open(pak_path, "rb") as f:
        magic = f.read(4)
        if magic != b"PAK\x01":
            raise ValueError(f"Bukan file res.pak Dead Cells yang valid (magic={magic!r})")
        header_size, data_size = struct.unpack("<II", f.read(8))
        raw_hdr = f.read(header_size - 12)

    if len(raw_hdr) < 68 or raw_hdr[-4:] != b"DATA":
        raise ValueError("Header res.pak tidak memiliki penanda DATA yang valid")

    entries = {}

    def walk(buf, p, prefix=""):
        nlen = buf[p]
        p += 1
        name = buf[p:p + nlen].decode("utf-8")
        p += nlen
        flags = buf[p]
        p += 1
        full = f"{prefix}/{name}" if prefix and name else (name or prefix)
        if flags & 1:
            cnt = struct.unpack_from("<I", buf, p)[0]
            p += 4
            for _ in range(cnt):
                p = walk(buf, p, full)
            return p
        else:
            meta_file_off = 12 + p  # absolute offset in res.pak
            if flags & 2:
                fpos = struct.unpack_from("<Q", buf, p)[0]
                p += 8
            else:
                fpos = struct.unpack_from("<I", buf, p)[0]
                p += 4
            fsize, fchk = struct.unpack_from("<II", buf, p)
            p += 8
            entries[full] = (meta_file_off, fpos, fsize, fchk, flags)
            return p

    walk(raw_hdr, 64)
    return header_size, data_size, entries


def decode_mo(data: bytes) -> dict:
    magic = struct.unpack_from("<I", data, 0)[0]
    endian = "<" if magic == 0x950412DE else ">"
    ver, count, orig_off, trans_off = struct.unpack_from(endian + "IIII", data, 4)
    out = {}
    for i in range(count):
        olen, ooff = struct.unpack_from(endian + "II", data, orig_off + i * 8)
        tlen, toff = struct.unpack_from(endian + "II", data, trans_off + i * 8)
        k = data[ooff:ooff + olen].decode("utf-8")
        v = data[toff:toff + tlen].decode("utf-8")
        out[k] = v
    return out


def cmd_install(game_dir: str, patch_dir: str):
    pak_path = os.path.join(game_dir, "res.pak")
    bak_path = os.path.join(game_dir, "res.pak.orig.bak")

    if not os.path.isfile(pak_path):
        print(f"ERROR: res.pak tidak ditemukan di: {game_dir}", file=sys.stderr)
        sys.exit(1)

    # Load patch payloads first
    payloads = {}
    for rel in TARGETS:
        pfile = os.path.join(patch_dir, os.path.basename(rel))
        if not os.path.isfile(pfile):
            print(f"ERROR: File patch tidak ditemukan: {pfile}", file=sys.stderr)
            sys.exit(1)
        with open(pfile, "rb") as f:
            payloads[rel] = f.read()

    # Backup or restore from clean backup so repeated installs never bloat res.pak
    if not os.path.isfile(bak_path):
        print(f"[1/4] Membuat backup original -> {bak_path} ...")
        shutil.copy2(pak_path, bak_path)
    else:
        print(f"[1/4] Backup original ditemukan; merestore basis bersih sebelum patch...")
        shutil.copy2(bak_path, pak_path)

    print("[2/4] Membaca indeks header res.pak ...")
    header_size, orig_data_size, entries = scan_pak_header(pak_path)
    file_size = os.path.getsize(pak_path)
    if header_size + orig_data_size != file_size:
        print(f"ERROR: Ukuran res.pak tidak konsisten ({header_size}+{orig_data_size} != {file_size})", file=sys.stderr)
        sys.exit(1)

    for rel in TARGETS:
        if rel not in entries:
            print(f"ERROR: Entri {rel} tidak ditemukan di dalam res.pak!", file=sys.stderr)
            sys.exit(1)

    print("[3/4] Menyuntikkan lang/main.en.mo & lang/main.en-US.mo (append-only streaming) ...")
    with open(pak_path, "r+b") as f:
        f.seek(0, os.SEEK_END)
        cur_eof = f.tell()

        for rel in TARGETS:
            meta_off, old_pos, old_sz, old_chk, flags = entries[rel]
            blob = payloads[rel]
            new_pos = cur_eof - header_size
            new_sz = len(blob)
            new_chk = zlib.adler32(blob) & 0xFFFFFFFF

            if not (flags & 2) and new_pos + new_sz >= 0x7FFFFFFF:
                raise RuntimeError("Offset melebihi batas int32 signed; batalkan patch demi keamanan.")

            # Append payload
            f.seek(cur_eof)
            f.write(blob)
            cur_eof += new_sz

            # Patch header entry metadata in place
            f.seek(meta_off)
            if flags & 2:
                f.write(struct.pack("<QII", new_pos, new_sz, new_chk))
            else:
                f.write(struct.pack("<III", new_pos, new_sz, new_chk))

            print(f"  Patched {rel:20s}: pos={new_pos} size={new_sz:,}B adler32={new_chk:#010x}")

        # Update total data_size at offset 8
        new_data_size = cur_eof - header_size
        f.seek(8)
        f.write(struct.pack("<I", new_data_size))
        f.flush()
        os.fsync(f.fileno())

    print("[4/4] Verifikasi biner round-trip terhadap res.pak aktif ...")
    cmd_verify(game_dir)


def cmd_uninstall(game_dir: str):
    pak_path = os.path.join(game_dir, "res.pak")
    bak_path = os.path.join(game_dir, "res.pak.orig.bak")
    if not os.path.isfile(bak_path):
        print(f"ERROR: File backup {bak_path} tidak ditemukan!", file=sys.stderr)
        sys.exit(1)
    shutil.copy2(bak_path, pak_path)
    os.remove(bak_path)
    print(f"OK: res.pak dikembalikan ke versi original dan backup dihapus ({os.path.getsize(pak_path):,} bytes).")


def cmd_verify(game_dir: str):
    pak_path = os.path.join(game_dir, "res.pak")
    bak_path = os.path.join(game_dir, "res.pak.orig.bak")
    h_act, d_act, e_act = scan_pak_header(pak_path)
    fsize = os.path.getsize(pak_path)
    assert h_act + d_act == fsize, f"Size mismatch {h_act}+{d_act} != {fsize}"

    for rel in TARGETS:
        _, fpos, fsize_e, fchk, _ = e_act[rel]
        with open(pak_path, "rb") as f:
            f.seek(h_act + fpos)
            blob = f.read(fsize_e)
        actual_chk = zlib.adler32(blob) & 0xFFFFFFFF
        assert actual_chk == fchk, f"Adler32 mismatch for {rel}"
        mo_act = decode_mo(blob)

        if os.path.isfile(bak_path):
            h_bak, _, e_bak = scan_pak_header(bak_path)
            _, bpos, bsz, _, _ = e_bak[rel]
            with open(bak_path, "rb") as f:
                f.seek(h_bak + bpos)
                mo_bak = decode_mo(f.read(bsz))
            changed = sum(1 for k, v in mo_act.items() if k != "" and mo_bak.get(k) != v)
            print(f"  VERIFY {rel:20s}: OK (adler32 match, {len(mo_act)-1} entries, {changed} strings changed vs .orig.bak)")
        else:
            print(f"  VERIFY {rel:20s}: OK (adler32 match, {len(mo_act)-1} entries, no .orig.bak present)")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("action", choices=["install", "uninstall", "verify"])
    ap.add_argument("--game-dir", required=True)
    ap.add_argument("--patch-dir", default="")
    args = ap.parse_args()

    if args.action == "install":
        cmd_install(args.game_dir, args.patch_dir)
    elif args.action == "uninstall":
        cmd_uninstall(args.game_dir)
    else:
        cmd_verify(args.game_dir)


if __name__ == "__main__":
    main()
