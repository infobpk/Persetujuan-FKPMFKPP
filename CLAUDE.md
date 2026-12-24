# CLAUDE.md – Formulir Persetujuan Data Pewarta & Pengajar FKPM FKPP

Baca file ini sebelum mengubah apa pun. Balas pengguna dalam **Bahasa Indonesia**, langkah jelas dan bertahap
(pengguna memakai Mac, GitHub Desktop, Finder, dan dashboard Supabase).

Kondisi per **17 Des 2026**.

## Ringkasan

- **Link (sejak 19 Des 2026):** Persetujuan-1 (formulir baru) = `formulir-1/`, Persetujuan-2 (formulir lama) = `formulir-2/`.
  Link root tanpa nomor **sudah dihapus** atas permintaan pengguna (tidak ada `index.html` di root; root = 404). GitHub Pages, branch `main`.
- Repo publik `infobpk/Persetujuan-FKPMFKPP`. Formulir ini **terpisah** dari situs Info-BPK (jangan ditaruh di Halaman Utama Info-BPK; pengguna sudah meminta begitu).
- Jawaban disimpan di Supabase proyek **InfoBPKPKKKAJ** (ref `tzkwrtjqnqgaowxfomvb`), **bukan** proyek terpisah
  (paket gratis Supabase membatasi jumlah proyek).
- File: `formulir-2/index.html` (formulir lama: halaman + daftar PD; memakai `../config.js` & logo di root), `config.js` (URL & publishable key InfoBPKPKKKAJ), `setup-supabase.sql`
  (riwayat SQL, sudah dijalankan semua), `logo-fkpm.png`, `logo-fkpp.png`, favicon.

## Aturan

1. Repo publik: **jangan** taruh data pribadi (jawaban, nomor HP, tanggal lahir) di repo.
2. **Jangan** pakai/minta `service_role`/secret key. `config.js` hanya berisi publishable key.
3. Jangan minta atau menuliskan kata sandi di chat.
4. Setelah mengubah halaman formulir, uji dengan Playwright (lebar 390 & 1366 px, mock `window.supabase`), lalu push ke `main`.
   Perubahan tampilan perlu konfirmasi pengguna dulu sebelum push.
5. Kalau mengganti gambar logo, naikkan `?v=` di tag `<img>` supaya browser memuat versi baru.

6. Gambar pratinjau link (WhatsApp): `pratinjau.jpg` di root (1200×630, logo FKPM & FKPP berdampingan, 24 Des 2026), dipanggil lewat
   tag `og:image` di kedua formulir. Kalau gambarnya diganti, naikkan `?v=` di tag itu.

## Isi formulir (keputusan pengguna)

Banner: bilah gelap "BPK PKK KAJ · Persetujuan Data", lalu kartu dengan logo FKPM & FKPP berdampingan (ukuran kecil,
tinggi ±84–120 px), label "FORMULIR PERSETUJUAN-2" (formulir lama; formulir-1 memakai "-1", keputusan pengguna 19 Des), judul "Data Pewarta & Pengajar". Tidak ada teks "aplikasi infoBPK" di banner.

1. Nama (wajib)
2. Perutusan dari PDPKK/Komkat/Perduki (dropdown, wajib). Diambil dari tab "6. Data PD" Sheet
   "Tim FKPP_Data 2026_061" (id `19GEszf5R7Sh7UygCusHJHq6zex44Cf_UrpMkVmHd_F0`). **OMPKK dan PD Kampus tidak dimasukkan.** Per 19 Des 2026 sama dengan formulir-1 (ada Mayo & Soundbless, tanpa Maria Yoseph).
   Data ada di blok `<script id="data-pd">` (format `[[kelompok, [nama PD (Paroki)…]], …]`).
3. Izin publikasi media sosial, email & foto (Ya/Tidak, wajib)
4. Izin usia & no HP hanya untuk koordinator/seksi pewartaan PD (Ya/Tidak, wajib)
5. Media sosial (boleh lebih dari satu) – **muncul & wajib bila no. 3 = Ya**
6. Email – **muncul & wajib bila no. 3 = Ya**
7. Foto – **muncul & wajib bila no. 3 = Ya**. Diperkecil di perangkat (sisi terpanjang 800 px, JPG), diunggah ke
   Storage bucket privat `foto-persetujuan` dengan nama `<uuid>.jpg`; nama file disimpan di kolom `foto`.
8. No WhatsApp – muncul & wajib bila no. 4 = Ya (disimpan format `62…`)
9. Tanggal lahir – muncul & wajib bila no. 4 = Ya
10. Ada data yang ingin ditambah/diubah? (Ya/Tidak, wajib, selalu tampil)
11. Kolom isian perubahan – muncul & wajib bila no. 10 = Ya

## Supabase (proyek InfoBPKPKKKAJ)

- Formulir Persetujuan-2 (formulir lama). Sejak 19 Des 2026 nama Supabase memakai nomor (Versi 6 di `setup-supabase.sql`).
- Tabel `public.persetujuan_pewarta2` (dulu `persetujuan_pewarta`): kolom `nama, pd, izin_publik, izin_koordinator, sosmed text[], email, whatsapp,
  tanggal_lahir, ada_perubahan, perubahan, foto, dikirim`. Check constraint menegakkan aturan wajib/tampil di atas.
  RLS: pengunjung (anon) **hanya boleh insert** (kolom tertentu), tidak bisa membaca.
- Storage bucket `foto-persetujuan` (privat, maks 2 MB, image/jpeg): anon hanya boleh **insert** (nama `<uuid>.jpg`,
  hanya saat formulir buka). Admin melihat foto di Supabase → Storage → foto-persetujuan.
- View `public.persetujuan_pewarta2_terbaru`: satu baris per nama (jawaban terakhir) + kolom `usia`.
- Buka/tutup: `public.pengaturan` kunci `persetujuan2_buka` (`ya`/`tidak`). Fungsi `persetujuan_buka()` (nama lama dipertahankan) (anon boleh),
  policy insert memakai `with check (persetujuan_buka())`. Halaman memanggil `rpc('persetujuan_buka')` saat dimuat
  dan menampilkan "Formulir sudah ditutup".
- Tombol buka/tutup untuk admin ada di repo Info-BPK, `member/admin/` (kartu "Formulir Persetujuan Data"),
  memanggil `atur_persetujuan(p_buka)` dan `jumlah_persetujuan()` (keduanya hanya untuk `member.admin = true`).
- Untuk pertanyaan baru: tambah kolom + `grant insert (kolom)` ke `anon, authenticated` + perbarui view & constraint,
  lalu tambahkan SQL-nya ke `setup-supabase.sql` dan ke `member/persetujuan.sql` di repo Info-BPK.

## Melihat jawaban

Supabase → InfoBPKPKKKAJ → Table Editor → `persetujuan_pewarta2_terbaru` (Persetujuan-2) / `persetujuan_pewarta1_terbaru`
(Persetujuan-1) (Export → CSV). Jawaban uji coba "er" (17 Des 16.56) **jangan dihapus**
sampai pengguna meminta.

## Formulir Persetujuan-1 (`formulir-1/`, dibuat 19 Des 2026 sebagai `formulir-2/`, dipindah ke `formulir-1/` hari yang sama)

- Link: **https://infobpk.github.io/Persetujuan-FKPMFKPP/formulir-1/**. Salinan formulir utama; formulir utama tetap dipakai.
- Urutan: 1 Perutusan (dropdown sama) → 2 Nama (dropdown sesuai perutusan + "Nama saya tidak ada di daftar" → isian) →
  3 Izin publik → 4 Media sosial & 5 Email (muncul & wajib bila 3 = Ya), 6 Foto (muncul bila 3 = Ya, **boleh dikosongkan**) → 7 Izin koordinator (nomornya jadi 4 bila 3 = Tidak) →
  8 Nomor HP (WhatsApp) & 9 Tanggal lahir (muncul & wajib bila izin koordinator = Ya; nomor ikut bergeser; 21 Des 2026;
  kolom `whatsapp` format `62…`, `tanggal_lahir`; view `persetujuan_pewarta1_terbaru` punya `usia`) → Kirim.
  Tidak ada pertanyaan perubahan data.
- **Foto** (23 Des 2026, keputusan pengguna: TIDAK wajib): diperkecil di perangkat (800 px, JPG), diunggah ke bucket privat `foto-persetujuan`
  folder `p1/` (`p1/<uuid>.jpg`, disimpan di kolom `foto`; policy "unggah foto persetujuan 1", hanya saat formulir buka).
  Foto tidak otomatis tampil di situs Info-BPK; periksa dulu (formulir tanpa login).
- **Kirim foto saja** (23 Des 2026): tombol di atas formulir untuk yang sudah mengisi (perutusan, nama, foto wajib) → tabel `foto_susulan1`,
  jawaban lama tidak berubah. **Satu link saja**, jangan buat link khusus foto (keputusan pengguna). View `persetujuan_pewarta1_terbaru.foto`
  = foto terbaru per nama dari kedua tabel (kosong bila jawaban terakhir menolak publikasi sesudah foto dikirim). Foto dengan nama yang tidak ada
  di jawaban muncul di `hasil_persetujuan1()` dengan `catatan`.
- **Lihat foto** di Info-BPK `member/admin/` (Lihat hasil, Persetujuan-1 & -2): unduh dari bucket lewat policy "admin lihat foto persetujuan".
- **Usia minimal 20 tahun** (21 Des 2026, permintaan pengguna) di formulir-1 & formulir-2: `#lahir` max = hari ini − 20 tahun,
  keterangan + pesan galat menyebut tahun lahir; di database constraint `usia_minimal_20` (not valid: jawaban lama tidak diperiksa).
- Perutusan no. 1 punya pilihan terakhir **"Lainnya (tulis sendiri)"** (21 Des 2026): muncul isian `#pdLain`, teksnya disimpan di kolom `pd`;
  no. 2 langsung jadi isian nama (tanpa daftar). Tidak perlu perubahan SQL (`pd` teks bebas 1–200 huruf).
- Perutusan no. 1 = daftar formulir utama + **Mayo (Komunitas)** dan **Soundbless (Komunitas)**, tanpa Maria Yoseph (sama dengan tab "6. Data PD" per 19 Des 2026).
- Daftar nama (`<script id="data-nama">`): dari data `pewarta` di `Info-BPK/pewarta/index.html`, PD-nya dipetakan ke label
  dropdown no. 1. Nama dari PD Satoq SMI, OMPKK BISA, OMK, PDKKMMC, Efesus MKK, KKY, "PDPKK" tidak terpetakan → mengisi lewat "Nama saya tidak ada di daftar".
  "PDPKK St. Theresia" → St. Theresia - Malam (Menteng); "PDPKK St. Stefanus" → St. Stefanus (Pagi) (Cilandak) (keputusan pengguna 19 Des).
- Supabase (InfoBPKPKKKAJ): tabel `persetujuan_pewarta1`, view `persetujuan_pewarta1_terbaru`, buka/tutup
  `pengaturan.persetujuan1_buka` + fungsi `persetujuan1_buka()`. SQL: `formulir-1/setup-supabase.sql`.
- Tombol buka/tutup Persetujuan-1 untuk admin ada di Info-BPK `member/admin/` (kartu "Formulir Persetujuan-1"),
  memanggil `atur_persetujuan1(p_buka)` dan `jumlah_persetujuan1()` (khusus `member.admin = true`, dibuat 21 Des 2026).
- Tombol **Lihat hasil** di kartu Persetujuan-1 dan -2 (Info-BPK `member/admin/`, 21 Des 2026): tabel jawaban terakhir per nama + Unduh Excel (.xlsx; CSV dihentikan 21 Des 2026),
  lewat `hasil_persetujuan1()` / `hasil_persetujuan2()` (khusus admin; SQL di `formulir-1/setup-supabase.sql`).

## Sementara

- View `public.persetujuan_pewarta` (insert ke `persetujuan_pewarta2`) dibuat 19 Des 2026 agar halaman lama yang masih
  tersimpan di browser tetap bisa mengirim. Boleh dihapus (`drop view public.persetujuan_pewarta;`) setelah beberapa hari.
