# Formulir Persetujuan Data Pewarta & Pengajar FKPM FKPP

## 🔗 Link formulir

**https://infobpk.github.io/Persetujuan-FKPMFKPP/**

Bagikan link ini kepada pewarta & pengajar.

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
