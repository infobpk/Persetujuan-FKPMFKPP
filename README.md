# Formulir Persetujuan Data Pewarta & Pengajar FKPM FKPP

## 🔗 Link formulir

**https://infobpk.github.io/Persetujuan-FKPMFKPP/**

Bagikan link ini kepada pewarta & pengajar.

**Versi 2:** https://infobpk.github.io/Persetujuan-FKPMFKPP/formulir-2/ (nama dipilih dari daftar sesuai perutusan; tanpa foto, WhatsApp, tanggal lahir). Jawabannya di tabel `persetujuan_pewarta2` / `persetujuan_pewarta2_terbaru`; buka/tutup lewat `pengaturan` baris `persetujuan2_buka`.

## Buka / tutup formulir

**Cara mudah (tombol):** buka https://infobpk.github.io/Info-BPK/member/admin/, masuk dengan akun admin,
lalu di kartu **Formulir Persetujuan Data** klik **Tutup formulir** / **Buka formulir**.

**Cara lain (Supabase):** di Supabase proyek **InfoBPKPKKKAJ**: **Table Editor → `pengaturan`**, baris **`persetujuan_buka`**, kolom `nilai`:

- `ya` : formulir menerima jawaban
- `tidak` : formulir ditutup (pengunjung melihat "Formulir sudah ditutup", dan database menolak kiriman)

Berlaku langsung, tanpa mengubah GitHub.

## Melihat jawaban

Jawaban tersimpan di Supabase, proyek **InfoBPKPKKKAJ**:

- **Table Editor → `persetujuan_pewarta_terbaru`**: satu baris per nama (jawaban terakhir), lengkap dengan usia.
- **Table Editor → `persetujuan_pewarta`**: semua jawaban, termasuk kalau satu orang mengisi lebih dari sekali.

Jawaban tidak bisa dibaca dari situs. Pengunjung hanya bisa mengirim.

## Isi repo

| File | Gunanya |
|---|---|
| `index.html` | Halaman formulir. Daftar PDPKK / Komkat / Perduki diambil dari tab "6. Data PD" (17 Des 2026). |
| `config.js` | Alamat & kunci publik Supabase (InfoBPKPKKKAJ). |
| `setup-supabase.sql` | Pembuat tabel jawaban. Sudah dijalankan, tidak perlu diulang. |
| `logo-fkpm.png`, `logo-fkpp.png`, `favicon*.png`, `apple-touch-icon.png` | Logo FKPM & FKPP, ikon. |

Formulir ini terpisah dari situs Info-BPK (https://infobpk.github.io/Info-BPK/).
