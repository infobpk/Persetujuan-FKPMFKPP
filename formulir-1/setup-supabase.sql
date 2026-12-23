-- Formulir Persetujuan Data Pewarta & Pengajar – Persetujuan-1 (folder formulir-1; dulu formulir-2)
-- Link: https://infobpk.github.io/Persetujuan-FKPMFKPP/formulir-1/
-- Jalankan sekali di Supabase proyek InfoBPKPKKKAJ: SQL Editor > New query > tempel > Run.
-- Aman dijalankan ulang. Tidak mengubah Persetujuan-2 (tabel persetujuan_pewarta2).
-- Catatan: dibuat 19 Des 2026 dengan nama *2, lalu hari yang sama diganti ke *1 (lihat ../setup-supabase.sql Versi 6).

create table if not exists public.persetujuan_pewarta1 (
  id               uuid primary key default gen_random_uuid(),
  dikirim          timestamptz not null default now(),
  pd               text not null check (char_length(pd) between 1 and 200),          -- no. 1
  nama             text not null check (char_length(btrim(nama)) between 2 and 120), -- no. 2
  nama_di_daftar   boolean not null default true,  -- false = ditulis sendiri ("Nama saya tidak ada di daftar")
  izin_publik      boolean not null,               -- no. 3
  sosmed           text[] check (sosmed is null or (cardinality(sosmed) <= 10 and char_length(array_to_string(sosmed, '')) <= 2000)), -- no. 4
  email            text check (email is null or (char_length(email) <= 200 and email ~ '^[^\s@]+@[^\s@]+\.[^\s@]+$')),                -- no. 5
  izin_koordinator boolean not null,               -- no. 6
  -- No. 4–5 wajib bila no. 3 = Ya, dan kosong bila no. 3 = Tidak.
  constraint publik_sesuai_jawaban check (
    (izin_publik and sosmed is not null and cardinality(sosmed) >= 1 and email is not null)
    or (not izin_publik and sosmed is null and email is null)
  )
);

alter table public.persetujuan_pewarta1 enable row level security;

-- Pengunjung hanya boleh MENGIRIM jawaban (tidak bisa membaca).
revoke all on public.persetujuan_pewarta1 from anon, authenticated;
grant insert (pd, nama, nama_di_daftar, izin_publik, sosmed, email, izin_koordinator)
  on public.persetujuan_pewarta1 to anon, authenticated;

-- Buka/tutup: pengaturan.persetujuan1_buka (ya/tidak)
insert into public.pengaturan (kunci, nilai, keterangan)
values ('persetujuan1_buka', 'ya', 'Formulir Persetujuan-1 (formulir-1): ya = menerima isian; tidak = ditutup')
on conflict (kunci) do nothing;

create or replace function public.persetujuan1_buka()
returns boolean language sql stable security definer set search_path = ''
as $$
  select coalesce((select lower(btrim(nilai)) from public.pengaturan where kunci = 'persetujuan1_buka'), 'ya') = 'ya'
$$;
revoke all on function public.persetujuan1_buka() from public;
grant execute on function public.persetujuan1_buka() to anon, authenticated;

drop policy if exists "kirim formulir" on public.persetujuan_pewarta1;
create policy "kirim formulir" on public.persetujuan_pewarta1
  for insert to anon, authenticated
  with check (public.persetujuan1_buka());

-- Untuk admin: jawaban TERBARU per nama (dibuka dari dasbor Supabase saja).
create or replace view public.persetujuan_pewarta1_terbaru
with (security_invoker = true) as
select distinct on (lower(btrim(nama)))
  pd, nama, nama_di_daftar, izin_publik, sosmed, email, izin_koordinator, dikirim
from public.persetujuan_pewarta1
order by lower(btrim(nama)), dikirim desc;

revoke all on public.persetujuan_pewarta1_terbaru from anon, authenticated;

select 'Selesai: tabel persetujuan_pewarta1 siap' as hasil;

-- ---------------------------------------------------------------------------
-- 21 Des 2026: tombol buka/tutup Persetujuan-1 di member/admin/ (khusus admin). Aman dijalankan ulang.
create or replace function public.atur_persetujuan1(p_buka boolean)
returns boolean language plpgsql security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.member m where m.user_id = auth.uid() and m.admin) then
    raise exception 'Hanya admin yang boleh membuka/menutup formulir' using errcode = '42501';
  end if;
  insert into public.pengaturan (kunci, nilai, keterangan)
  values ('persetujuan1_buka', case when p_buka then 'ya' else 'tidak' end,
          'Formulir Persetujuan-1 (formulir-1): ya = menerima isian; tidak = ditutup')
  on conflict (kunci) do update set nilai = excluded.nilai;
  return p_buka;
end
$$;
revoke all on function public.atur_persetujuan1(boolean) from public, anon;
grant execute on function public.atur_persetujuan1(boolean) to authenticated;

create or replace function public.jumlah_persetujuan1()
returns json language plpgsql stable security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.member m where m.user_id = auth.uid() and m.admin) then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  return json_build_object(
    'jawaban', (select count(*) from public.persetujuan_pewarta1),
    'orang',   (select count(distinct lower(btrim(nama))) from public.persetujuan_pewarta1),
    'terakhir',(select max(dikirim) from public.persetujuan_pewarta1));
end
$$;
revoke all on function public.jumlah_persetujuan1() from public, anon;
grant execute on function public.jumlah_persetujuan1() to authenticated;

-- ---------------------------------------------------------------------------
-- 21 Des 2026: Persetujuan-1 menanyakan nomor HP (WhatsApp) & tanggal lahir bila izin koordinator = Ya. Aman diulang.
alter table public.persetujuan_pewarta1
  add column if not exists whatsapp text check (whatsapp is null or whatsapp ~ '^62[0-9]{8,13}$'),
  add column if not exists tanggal_lahir date check (tanggal_lahir is null or tanggal_lahir between date '1920-01-01' and current_date);

alter table public.persetujuan_pewarta1 drop constraint if exists wa_lahir_hanya_jika_izin_koordinator;
alter table public.persetujuan_pewarta1 add constraint wa_lahir_hanya_jika_izin_koordinator
  check (izin_koordinator or (whatsapp is null and tanggal_lahir is null));
alter table public.persetujuan_pewarta1 drop constraint if exists wa_lahir_wajib_jika_izin_koordinator;
alter table public.persetujuan_pewarta1 add constraint wa_lahir_wajib_jika_izin_koordinator
  check (not izin_koordinator or (whatsapp is not null and tanggal_lahir is not null));

grant insert (whatsapp, tanggal_lahir) on public.persetujuan_pewarta1 to anon, authenticated;

create or replace view public.persetujuan_pewarta1_terbaru
with (security_invoker = true) as
select distinct on (lower(btrim(nama)))
  pd, nama, nama_di_daftar, izin_publik, sosmed, email, izin_koordinator, dikirim,
  whatsapp, tanggal_lahir,
  extract(year from age(current_date, tanggal_lahir))::int as usia
from public.persetujuan_pewarta1
order by lower(btrim(nama)), dikirim desc;
revoke all on public.persetujuan_pewarta1_terbaru from anon, authenticated;

-- ---------------------------------------------------------------------------
-- 21 Des 2026: tombol "Lihat hasil" di member/admin/ (khusus admin). Jawaban terbaru per nama. Aman diulang.
create or replace function public.hasil_persetujuan1()
returns json language plpgsql stable security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.member m where m.user_id = auth.uid() and m.admin) then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  return coalesce((select json_agg(t order by t.dikirim desc) from public.persetujuan_pewarta1_terbaru t), '[]'::json);
end
$$;
revoke all on function public.hasil_persetujuan1() from public, anon;
grant execute on function public.hasil_persetujuan1() to authenticated;

create or replace function public.hasil_persetujuan2()
returns json language plpgsql stable security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.member m where m.user_id = auth.uid() and m.admin) then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  return coalesce((select json_agg(t order by t.dikirim desc) from public.persetujuan_pewarta2_terbaru t), '[]'::json);
end
$$;
revoke all on function public.hasil_persetujuan2() from public, anon;
grant execute on function public.hasil_persetujuan2() to authenticated;

-- ---------------------------------------------------------------------------
-- 21 Des 2026: usia minimal 20 tahun untuk tanggal lahir (formulir-1 & formulir-2). Aman diulang.
-- "not valid": jawaban lama yang sudah masuk tidak ikut diperiksa (hanya jawaban baru).
alter table public.persetujuan_pewarta1 drop constraint if exists usia_minimal_20;
alter table public.persetujuan_pewarta1 add constraint usia_minimal_20
  check (tanggal_lahir is null or tanggal_lahir <= current_date - interval '20 years') not valid;
alter table public.persetujuan_pewarta2 drop constraint if exists usia_minimal_20;
alter table public.persetujuan_pewarta2 add constraint usia_minimal_20
  check (tanggal_lahir is null or tanggal_lahir <= current_date - interval '20 years') not valid;

-- ---------------------------------------------------------------------------
-- 23 Des 2026: foto di Formulir Persetujuan-1 (sesudah email, muncul & wajib di halaman bila izin publik = Ya). Aman diulang.
-- Bucket privat yang sama dengan Persetujuan-2 ("foto-persetujuan"), folder p1/. Pengunjung hanya boleh mengunggah.
-- Kewajiban foto diperiksa di halaman saja, supaya halaman lama yang masih tersimpan di browser tetap bisa mengirim.
alter table public.persetujuan_pewarta1 add column if not exists foto text;
alter table public.persetujuan_pewarta1 drop constraint if exists foto_nama_file;
alter table public.persetujuan_pewarta1 add constraint foto_nama_file
  check (foto is null or (izin_publik and foto ~ '^p1/[0-9a-f-]{36}\.jpg$'));
grant insert (foto) on public.persetujuan_pewarta1 to anon, authenticated;

create or replace view public.persetujuan_pewarta1_terbaru with (security_invoker = true) as
select distinct on (lower(btrim(nama)))
  pd, nama, nama_di_daftar, izin_publik, sosmed, email, izin_koordinator, dikirim, whatsapp, tanggal_lahir,
  extract(year from age(current_date, tanggal_lahir))::int as usia, foto
from public.persetujuan_pewarta1
order by lower(btrim(nama)), dikirim desc;
revoke all on public.persetujuan_pewarta1_terbaru from anon, authenticated;

drop policy if exists "unggah foto persetujuan 1" on storage.objects;
create policy "unggah foto persetujuan 1" on storage.objects
  for insert to anon, authenticated
  with check (bucket_id = 'foto-persetujuan'
              and name ~ '^p1/[0-9a-f-]{36}\.jpg$'
              and public.persetujuan1_buka());

-- ---------------------------------------------------------------------------
-- 23 Des 2026 (2): foto Persetujuan-1 tidak wajib; "Kirim foto saja" untuk yang sudah mengisi -> tabel foto_susulan1;
-- tombol "Lihat foto" di member/admin/ (admin boleh membaca bucket foto-persetujuan). Aman diulang.
create table if not exists public.foto_susulan1 (
  id uuid primary key default gen_random_uuid(),
  dikirim timestamptz not null default now(),
  pd text not null check (char_length(pd) between 1 and 200),
  nama text not null check (char_length(btrim(nama)) between 2 and 120),
  nama_di_daftar boolean not null default true,
  foto text not null check (foto ~ '^p1/[0-9a-f-]{36}\.jpg$')
);
alter table public.foto_susulan1 enable row level security;
revoke all on public.foto_susulan1 from anon, authenticated;
grant insert (pd, nama, nama_di_daftar, foto) on public.foto_susulan1 to anon, authenticated;
drop policy if exists "kirim foto susulan" on public.foto_susulan1;
create policy "kirim foto susulan" on public.foto_susulan1
  for insert to anon, authenticated with check (public.persetujuan1_buka());

-- foto = foto terbaru orang itu (dari formulir atau susulan). Kalau jawaban terakhir menolak publikasi
-- dan dikirim sesudah fotonya, foto tidak ditampilkan.
create or replace view public.persetujuan_pewarta1_terbaru with (security_invoker = true) as
select t.pd, t.nama, t.nama_di_daftar, t.izin_publik, t.sosmed, t.email, t.izin_koordinator, t.dikirim, t.whatsapp, t.tanggal_lahir,
  extract(year from age(current_date, t.tanggal_lahir))::int as usia,
  (select x.foto from (
      select a.foto, a.dikirim from public.persetujuan_pewarta1 a where a.foto is not null and lower(btrim(a.nama)) = lower(btrim(t.nama))
      union all
      select b.foto, b.dikirim from public.foto_susulan1 b where lower(btrim(b.nama)) = lower(btrim(t.nama))) x
    where t.izin_publik or x.dikirim > t.dikirim
    order by x.dikirim desc limit 1) as foto
from (select distinct on (lower(btrim(nama))) * from public.persetujuan_pewarta1 order by lower(btrim(nama)), dikirim desc) t
order by lower(btrim(t.nama));
revoke all on public.persetujuan_pewarta1_terbaru from anon, authenticated;

-- Hasil untuk admin: jawaban terbaru + foto susulan yang namanya tidak ada di jawaban (catatan terisi)
create or replace function public.hasil_persetujuan1()
returns json language plpgsql stable security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.member m where m.user_id = auth.uid() and m.admin) then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  return (select coalesce(json_agg(q.j order by q.dikirim desc), '[]'::json) from (
    select to_jsonb(t) as j, t.dikirim from public.persetujuan_pewarta1_terbaru t
    union all
    select to_jsonb(s) - 'id' || jsonb_build_object('catatan', 'Foto saja, nama belum ada di jawaban'), s.dikirim
    from (select distinct on (lower(btrim(nama))) * from public.foto_susulan1 order by lower(btrim(nama)), dikirim desc) s
    where not exists (select 1 from public.persetujuan_pewarta1 p where lower(btrim(p.nama)) = lower(btrim(s.nama)))) q);
end
$$;
revoke all on function public.hasil_persetujuan1() from public, anon;
grant execute on function public.hasil_persetujuan1() to authenticated;

drop policy if exists "admin lihat foto persetujuan" on storage.objects;
create policy "admin lihat foto persetujuan" on storage.objects
  for select to authenticated
  using (bucket_id = 'foto-persetujuan'
         and exists (select 1 from public.member m where m.user_id = (select auth.uid()) and m.admin));
