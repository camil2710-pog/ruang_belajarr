-- Jalankan di Supabase: SQL Editor > New query > paste > Run

create table if not exists app_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  state jsonb not null,
  updated_at timestamptz default now()
);
alter table app_state enable row level security;
create policy "baca data sendiri" on app_state for select using (auth.uid() = user_id);
create policy "tambah data sendiri" on app_state for insert with check (auth.uid() = user_id);
create policy "ubah data sendiri" on app_state for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

create table if not exists catalog (
  id text primary key,
  kind text not null check (kind in ('beasiswa','kampus')),
  data jsonb not null,
  updated_at timestamptz default now()
);
alter table catalog enable row level security;
create policy "katalog boleh dibaca semua" on catalog for select to anon, authenticated using (true);
-- tidak ada policy tulis: katalog hanya bisa diubah dari dashboard Supabase

insert into catalog (id, kind, data) values
('djarum','beasiswa','{"id": "djarum", "sem": [4, 4], "ipk": 3, "nama": "Djarum Beasiswa Plus", "link": "https://djarumbeasiswaplus.org", "buka": "", "tutup": "", "note": "Beasiswa prestasi, SKTM tidak diminta. Syarat siklus 2026: S1/D4 semester 4, IPK min 3,00, aktif organisasi, kuliah di kampus mitra. Siklus 2026 dibuka 8 Apr sampai 10 Jun. Jadwal 2027 belum diumumkan.", "docs": ["KTM", "Transkrip nilai", "Resume dan bukti organisasi", "Surat keterangan tidak menerima beasiswa lain"]}'::jsonb),
('bi','beasiswa','{"id": "bi", "sem": [4, 6], "ipk": 3.5, "prodi": ["sistem informasi", "informatika", "teknologi informasi", "ilmu komputer"], "nama": "Beasiswa Bank Indonesia", "link": "", "buka": "", "tutup": "", "note": "Daftar lewat portal kampus masing-masing, tidak ada satu link nasional. Tanya Kemahasiswaan kampus lu. SKTM opsional, Sistem Informasi termasuk prodi prioritas. Syarat 2026 yang gw temukan: semester IV sampai VI, IPK min 3,5, bisa beda per kampus.", "docs": ["KTM", "Transkrip nilai", "Resume pribadi", "Motivation letter", "Dokumen prestasi"]}'::jsonb),
('kse','beasiswa','{"id": "kse", "nama": "Karya Salemba Empat (KSE)", "link": "https://www.beasiswa.or.id", "buka": "", "tutup": "", "note": "Daftar online di beasiswa.or.id, jadwalnya mengikuti kampus mitra (siklus 2026 sekitar Feb sampai Mar). Cek apakah kampus lu mitra dan apakah SKTM diminta, karena gw belum bisa memastikan.", "docs": ["KTM", "Transkrip nilai"]}'::jsonb),
('tanoto','beasiswa','{"id": "tanoto", "nama": "Tanoto TELADAN", "link": "https://rri.co.id/iptek/2554178/simak-syarat-beasiswa-teladan-2027-tanoto-foundation-bagi-mahasiswa", "buka": "2026-07-01", "tutup": "2026-09-07", "note": "Cohort 2027 sudah tutup 7 Sep 2026, khusus S1 di 10 kampus mitra. Pantau cohort berikutnya. Link ini artikel berita, bukan situs resmi.", "docs": ["KTM", "Transkrip nilai"]}'::jsonb),
('itpln','kampus','{"k": ["itpln", "it pln", "institut teknologi pln"], "nama": "Institut Teknologi PLN (ITPLN)", "items": [{"nama": "Beasiswa KTI Gemilang (PLN EPI)", "untuk": "aktif", "note": "Beasiswa penuh untuk 10 mahasiswa berprestasi asal Kawasan Timur Indonesia di ITPLN, diberitakan Okt 2026. Syarat dan jadwal belum gw temukan, tanya Kemahasiswaan ITPLN.", "link": "https://rm.id/baca-berita/ekonomi-bisnis/330615/pln-epi-beri-beasiswa-penuh-kepada-10-mahasiswa-dari-indonesia-timur"}, {"nama": "Beasiswa APERTI BUMN", "untuk": "baru", "note": "Tahun 2026 diberikan ke 312 mahasiswa di enam kampus anggota, ITPLN dapat alokasi terbanyak. Jalurnya untuk calon mahasiswa baru.", "link": "https://rri.co.id/surabaya/iptek/2546108/aperti-bumn-anugerahkan-beasiswa-kepada-312-mahasiswa-terpilih"}, {"nama": "Ikatan Kerja PLN Group", "untuk": "baru", "note": "Jalur masuk dengan kontrak kerja ke PLN (150 kursi, PMB 2026/2027). Ini bukan beasiswa biasa, baca isi kontraknya dulu.", "link": "https://www.jpnn.com/news/itpln-buka-150-kursi-ikatan-kerja-buruan-daftar"}]}'::jsonb)
on conflict (id) do update set data = excluded.data, updated_at = now();

-- ===== Notifikasi saat web ditutup =====
create table if not exists push_subs (
  endpoint text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  sub jsonb not null,
  tz int not null default -420,
  updated_at timestamptz default now()
);
alter table push_subs enable row level security;
create policy "kelola langganan sendiri" on push_subs for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create table if not exists push_sent (
  user_id uuid not null,
  key text not null,
  sent_at timestamptz default now(),
  primary key (user_id, key)
);
alter table push_sent enable row level security; -- tanpa policy: hanya server (service_role) yang bisa akses
