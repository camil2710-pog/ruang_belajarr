# Ruang Belajar: setup lengkap

Isi folder:
- public/ : web (index.html, sw.js, manifest, ikon)
- netlify/functions/push.mjs : pengirim notifikasi terjadwal (jalan tiap 5 menit)
- supabase-setup.sql : semua tabel dan aturan keamanan
- netlify.toml, package.json : konfigurasi deploy

PENTING: fitur notifikasi saat web ditutup butuh fungsi server, jadi TIDAK bisa lewat drag and drop Netlify. Pakai GitHub (langkah 4).

## 1. Supabase (gratis)
1. Buat project di supabase.com.
2. SQL Editor > New query > paste seluruh isi supabase-setup.sql > Run.
3. Project Settings > API, catat: Project URL, anon public key, service_role key.
   service_role itu rahasia. Cuma boleh dipasang di Netlify (langkah 5), jangan di kode atau GitHub publik.

## 2. Buat kunci VAPID (sekali saja)
Di terminal (butuh Node.js): npx web-push generate-vapid-keys
Hasilnya Public Key dan Private Key. Simpan keduanya.

## 3. Isi kode
Buka public/index.html, cari baris:
var SUPA_URL="ISI_URL_SUPABASE",SUPA_KEY="ISI_ANON_KEY",VAPID_PUBLIC="ISI_VAPID_PUBLIC_KEY",PUSHON=false;
Ganti tiga nilai ISI_... dengan Project URL, anon key, dan Public Key VAPID.

## 4. Deploy lewat GitHub
1. Buat repo GitHub (boleh private), upload seluruh isi folder ini.
2. Netlify > Add new site > Import from Git > pilih repo. Settings build biarkan sesuai netlify.toml.

## 5. Environment variables di Netlify
Site configuration > Environment variables, tambah:
- SUPABASE_URL : Project URL
- SUPABASE_SERVICE_KEY : service_role key
- VAPID_PUBLIC : Public Key VAPID
- VAPID_PRIVATE : Private Key VAPID
- VAPID_SUBJECT : mailto:emaillu@gmail.com
Lalu Deploys > Trigger deploy > Deploy site.

## 6. Sambungkan login
Supabase > Authentication > URL Configuration: isi Site URL dan Redirect URLs dengan alamat Netlify lu.

## 7. Aktifkan di HP
- Android (Chrome): buka webnya, menu > Install app.
- iPhone: wajib iOS 16.4 ke atas, buka di Safari, Share > Add to Home Screen, lalu buka dari ikon di layar utama.
Lalu di web: masuk dengan email (klik link yang dikirim), tekan "Aktifkan pengingat", izinkan.
Kalau berhasil, tulisannya berubah jadi "tetap jalan walau web ditutup".

## 8. Tes
1. Tambah deadline yang jatuh tempo dalam 24 jam ke depan (misal hari ini jam 23.59).
2. Tutup webnya sepenuhnya.
3. Tunggu sampai 5 menit. Notifikasi harus muncul.
Kalau nggak muncul, lihat Netlify > Logs > Functions > push. Fungsi terjadwal cuma jalan di deploy production.

## Jadwal pengingat
- Kelas: 30 menit sebelum mulai
- Deadline: 24 jam sebelum
- Pendaftaran beasiswa/organisasi: 7 hari dan 1 hari sebelum tutup (kalau tanggal tutup diisi)
Pengiriman dicek tiap 5 menit, jadi bisa terlambat sampai 5 menit.

## Update katalog beasiswa
Supabase > Table Editor > tabel catalog. Perubahan langsung muncul di web.
