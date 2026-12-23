// Pengaturan Supabase untuk Formulir Persetujuan-1 (folder formulir-1).
// Jawaban disimpan di proyek Supabase InfoBPKPKKKAJ, tabel persetujuan_pewarta1
// (formulir Persetujuan-2 memakai tabel persetujuan_pewarta2).
// Kunci "publishable" ini memang boleh terlihat publik: aturan Row Level Security
// hanya mengizinkan pengunjung MENGIRIM jawaban, tidak bisa membaca.
// JANGAN PERNAH menaruh "service_role" / "secret" key di sini.
window.FORM_SUPABASE = {
  SUPABASE_URL: 'https://tzkwrtjqnqgaowxfomvb.supabase.co',
  SUPABASE_KEY: 'sb_publishable_YQb-C1Ezb-kvWicfa_Nj-w_JJix6NOX',
  TABEL: 'persetujuan_pewarta1',
  FUNGSI_BUKA: 'persetujuan1_buka',
  TABEL_FOTO: 'foto_susulan1',
  BUCKET_FOTO: 'foto-persetujuan'
};
