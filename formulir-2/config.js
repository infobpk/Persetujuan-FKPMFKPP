// Pengaturan Supabase untuk Formulir Persetujuan (versi 2, folder formulir-2).
// Jawaban disimpan di proyek Supabase InfoBPKPKKKAJ, tabel persetujuan_pewarta2
// (terpisah dari formulir utama, tabel persetujuan_pewarta).
// Kunci "publishable" ini memang boleh terlihat publik: aturan Row Level Security
// hanya mengizinkan pengunjung MENGIRIM jawaban, tidak bisa membaca.
// JANGAN PERNAH menaruh "service_role" / "secret" key di sini.
window.FORM_SUPABASE = {
  SUPABASE_URL: 'https://tzkwrtjqnqgaowxfomvb.supabase.co',
  SUPABASE_KEY: 'sb_publishable_YQb-C1Ezb-kvWicfa_Nj-w_JJix6NOX',
  TABEL: 'persetujuan_pewarta2',
  FUNGSI_BUKA: 'persetujuan2_buka'
};
