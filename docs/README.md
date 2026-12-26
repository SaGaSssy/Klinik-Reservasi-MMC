# Use Case & ERD — Klinik MMC

Dibuat dari kode aplikasi (lib/models, lib/services/db_service.dart, firestore.rules).
File .puml adalah sumber PlantUML; bisa diedit di https://www.plantuml.com/plantuml atau ekstensi PlantUML di VS Code.

## Use case
- usecase_pasien.png — Guest & Pasien. Pasien mewarisi semua use case Guest (generalisasi).
- usecase_dokter.png — Dokter.
- usecase_admin.png — Admin.

Relasi penting:
- Registrasi akun «include» Verifikasi OTP email.
- Buat reservasi / Ubah jadwal «include» Pilih poli, dokter, jadwal & tanggal.
- Lakukan pemeriksaan «include» Input anamnesis, diagnosis, tindakan & resep; Buat surat sakit / rujukan «extend» pemeriksaan.
- Unduh PDF «extend» Lihat hasil pemeriksaan; Ekspor PDF/Excel «extend» Lihat laporan.

## ERD (erd.png)
Database = Cloud Firestore (NoSQL), jadi "tabel" = koleksi dan FK = field id dokumen lain.
Beberapa nama (dokterNama, poliNama, pasienNama) disalin ke ANTREAN/PEMERIKSAAN/ULASAN agar daftar cepat dibaca; tidak digambar sebagai atribut terpisah.

| Relasi | Kardinalitas |
|---|---|
| POLI – DOKTER | 1 : N |
| POLI – JADWAL | 1 : N |
| DOKTER – JADWAL | 1 : N |
| JADWAL – SESI | 1 : N (satu sesi per tanggal) |
| JADWAL – ANTREAN | 1 : N |
| DOKTER – ANTREAN | 1 : N |
| USERS (pasien) – ANTREAN | 1 : N |
| ANGGOTA_KELUARGA – ANTREAN | 0..1 : N (reservasi untuk keluarga) |
| USERS – ANGGOTA_KELUARGA | 1 : N |
| USERS (dokter) – DOKTER | 0..1 : 0..1 (akun login dokter) |
| ANTREAN – PEMERIKSAAN | 1 : 0..1 |
| PEMERIKSAAN – ITEM_RESEP | 1 : N (disimpan sebagai list di dokumen) |
| DOKTER – PEMERIKSAAN | 1 : N |
| ANTREAN – ULASAN | 1 : 0..1 |
| DOKTER – ULASAN | 1 : N |
| USERS – KELUHAN | 1 : N |
| USERS – NOTIFIKASI | 1 : N |
| USERS – USERNAMES / OTP | 1 : 0..1 |
| LIBUR, COUNTER | berdiri sendiri (referensi tanggal libur, penomoran No. RM & kode booking) |
