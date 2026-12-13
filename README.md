![Dead Cells Indonesian Localization Banner](banner.png)

# Dead Cells — Indonesian Localization (Bahasa Indonesia)

[![Version](https://img.shields.io/badge/version-v1.0.1-red?style=for-the-badge)](https://github.com/Milkyponi/DeadCellsIndoLocalization/releases)
[![Steam Workshop](https://img.shields.io/badge/Steam_Workshop-Subscribe-1b2838?style=for-the-badge&logo=steam&logoColor=white)](https://steamcommunity.com/sharedfiles/filedetails/?id=3852783785)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20Steam%20Deck-2b3a55?style=for-the-badge)](#cara-pemasangan)
[![Trakteer](https://img.shields.io/badge/Donate-Trakteer-be1e2d?style=for-the-badge&logo=ko-fi&logoColor=white)](https://trakteer.id/milkyponi)

Mod lokalisasi **Bahasa Indonesia** untuk **Dead Cells** — mencakup **Base Game + seluruh DLC resmi** (*Rise of the Giant*, *The Bad Seed*, *Fatal Falls*, *The Queen and the Sea*, dan *Return to Castlevania*).

---

## Kebijakan Bahasa (English UI / Indonesian Dialogue & Descriptions)

| Kategori | Cakupan | Status Bahasa |
|---|---|---|
| **Dialog NPC, Bos, Pet & Cutscene** | The Collector, Tutorial Knight, Blacksmith, Tailor, Banker, Dracula, Alucard, Maria, Queen, Giant, Serenade, dll. | **Bahasa Indonesia** |
| **Deskripsi Item, Senjata, Skill, Mutasi & Affix** | Seluruh deskripsi mekanik, flavor text, stat bar (`Menyerap X% damage`, cooldown, dll.), dan aturan Malaise | **Bahasa Indonesia** |
| **Lore Room & Lore Biome** | Seluruh teks cerita lingkungan, examinables, dan teks loading biome | **Bahasa Indonesia** |
| **Tooltip & Penjelasan Sistem** | Keterangan *Options*, *Custom Mode*, *Assist Mode*, dan info DLC | **Bahasa Indonesia** |
| **Menu Utama, HUD, Nama Item/Senjata/Skill/Mutasi, Nama Monster/Bos, & Nama Biome** | 1.653–1.716 entri penamaan kunci | **English Original** *(menjaga keselarasan build & panduan wiki internasional)* |

- **Cakupan terverifikasi**: 3.850 entri translatable (`3.789` string aktif di Steam Workshop `main.mo` / `3.815` string berubah di `res.pak/lang/main.en.mo`), 0 error tag/variabel (`::var::`, `{teks@TAG}`, `{iconCoin@img}`), 0 kebocoran nama senjata/item/mutasi/tag CDB.
- **Steam Achievements**: Tetap aktif.

---

## Cara Pemasangan

### Opsi 1 — Pengguna Steam (Paling Praktis via Steam Workshop)
Tidak perlu menyentuh file game dan otomatis aman saat game mendapat update:
1. Buka halaman resmi Steam Workshop: **[Dead Cells — Bahasa Indonesia (ID: 3852783785)](https://steamcommunity.com/sharedfiles/filedetails/?id=3852783785)**
2. Klik **Subscribe**.
3. Jalankan **Dead Cells** → buka **Options → Language** → pilih **Bahasa Indonesia**.

---

### Opsi 2 — Non-Steam / GOG / Epic Games / Zero-Config (Streaming Patcher `< 400 KB`)
Mod langsung aktif di slot bahasa **English** tanpa perlu mengganti pengaturan bahasa di menu.

1. Unduh **`DeadCells-Indo-Patcher-v1.0.1.zip`** di halaman **[Releases](https://github.com/Milkyponi/DeadCellsIndoLocalization/releases/latest)**.
2. Ekstrak seluruh isi arsip `.zip` ke folder mana saja (atau langsung ke folder instalasi Dead Cells).
3. Jalankan installer sesuai OS Anda:
   - **Windows (Tanpa Python — Pure PowerShell bawaan Windows 10/11):**
     Klik dua kali **`INSTALL.bat`** → pilih **`[1] Pasang / Update Mod Bahasa Indonesia`**.
   - **Linux / Steam Deck / macOS:**
     Buka terminal di folder ekstrak lalu jalankan:
     ```bash
     chmod +x INSTALL.sh && ./INSTALL.sh
     ```
     Pilih **`[1] Pasang / Update Mod Bahasa Indonesia`**.
4. Jalankan **Dead Cells** seperti biasa (pastikan bahasa game pada **English**).

> Installer otomatis membuat salinan cadangan `res.pak.orig.bak` sebelum melakukan patching dan melakukan verifikasi checksum Adler-32 secara otomatis.

---

## Cara Uninstall / Rollback
- **Steam Workshop**: klik **Unsubscribe** di halaman Workshop, lalu ganti bahasa ke **English** di *Options → Language*.
- **Patcher Non-Steam (Windows / Linux / Steam Deck)**: jalankan kembali `INSTALL.bat` atau `./INSTALL.sh`, lalu pilih **`[2] Uninstall / Kembalikan ke Bahasa Inggris Original`**.
- **Rollback Manual**: hapus `res.pak` lalu ubah nama `res.pak.orig.bak` menjadi `res.pak`.

---

## Catatan Versi
- **v1.0.1** — Audit ulang & perbaikan kolisi penamaan item/senjata/mutasi/kategori: mengembalikan 8 entri ke English original (`Cross`, `Melee`, `Pet`, `Ranged`, `Explorer's Instinct`, `The Bank`, `Cancel`, `pan`) dan menambahkan guard otomatis terhadap `data.cdb` + `main.en.mo` + `main.en-US.mo` agar 100% nama senjata/item/mutasi/mob/biome tetap original.
- **v1.0.0** — Rilis perdana: cakupan 100% Base Game + seluruh DLC (Build Dead Cells `23762174`), tersedia untuk Steam Workshop dan Streaming Patcher lintas platform (Windows/Linux/Steam Deck).

---

## ☕ Dukung Proyek Ini (Donate)

Jika proyek lokalisasi ini membantu pengalaman bermain Anda, dukungan sukarela untuk pengembangan mod Bahasa Indonesia berikutnya dapat disalurkan melalui Trakteer:

[![Trakteer](https://img.shields.io/badge/Trakteer-milkyponi-be1e2d?style=for-the-badge&logo=ko-fi&logoColor=white)](https://trakteer.id/milkyponi)

👉 **https://trakteer.id/milkyponi**
