# Formulir Persetujuan Data Pewarta & Pengajar FKPM FKPP

## 🔗 Link formulir

| Formulir | Link | Jawaban (Supabase) | Buka/tutup (`pengaturan`) |
|---|---|---|---|
| **Persetujuan-1** (baru: nama dipilih dari daftar; tanpa foto, WhatsApp, tanggal lahir) | https://infobpk.github.io/Persetujuan-FKPMFKPP/formulir-1/ | `persetujuan_pewarta2_terbaru` | `persetujuan2_buka` |
| **Persetujuan-2** (lama) | https://infobpk.github.io/Persetujuan-FKPMFKPP/formulir-2/ | `persetujuan_pewarta_terbaru` | `persetujuan_buka` |

Link lama tanpa nomor (https://infobpk.github.io/Persetujuan-FKPMFKPP/) otomatis dialihkan ke Persetujuan-2.

## Buka / tutup formulir Persetujuan-2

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
| `index.html` | Pengalih ke `formulir-2/`. |
| `formulir-2/index.html` | Halaman formulir Persetujuan-2. Daftar PDPKK / Komkat / Perduki diambil dari tab "6. Data PD" (17 Des 2026). |
| `formulir-1/` | Formulir Persetujuan-1 (halaman, `config.js`, `setup-supabase.sql`). |
| `config.js` | Alamat & kunci publik Supabase (InfoBPKPKKKAJ). |
| `setup-supabase.sql` | Pembuat tabel jawaban. Sudah dijalankan, tidak perlu diulang. |
| `logo-fkpm.png`, `logo-fkpp.png`, `favicon*.png`, `apple-touch-icon.png` | Logo FKPM & FKPP, ikon. |

Formulir ini terpisah dari situs Info-BPK (https://infobpk.github.io/Info-BPK/).
