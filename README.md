<div align="center">

# Andima HRMS: Squad D3

Modul HRMS Squad D3 untuk PT Andima Transportindo: profil pegawai, absensi wajah, riwayat dan koreksi presensi,
produktivitas, laporan dan tiket pegawai, serta feedback dan reward.

[![Next.js](https://img.shields.io/badge/Next.js-16.4.6-000000?logo=nextdotjs&logoColor=white)](https://nextjs.org)
[![React](https://img.shields.io/badge/React-19.2.8-61DAFB?logo=react&logoColor=black)](https://react.dev)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.9.3-3178C6?logo=typescript&logoColor=white)](https://www.typescriptlang.org)
[![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL_17-3FCF8E?logo=supabase&logoColor=white)](https://supabase.com)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-4.3.3-06B6D4?logo=tailwindcss&logoColor=white)](https://tailwindcss.com)
[![Node.js](https://img.shields.io/badge/Node.js-%3E%3D20.9-339933?logo=nodedotjs&logoColor=white)](https://nodejs.org)

</div>

---

## Daftar Isi

- [Tentang Squad D3](#tentang-squad-d3)
- [Fitur Utama](#fitur-utama)
- [Tech Stack dan Versi Software](#tech-stack-dan-versi-software)
- [Struktur Direktori](#struktur-direktori)
- [Skema Database](#skema-database)
- [Instalasi dan Pengembangan Lokal](#instalasi-dan-pengembangan-lokal)
- [Menjalankan Aplikasi dan Verifikasi](#menjalankan-aplikasi-dan-verifikasi)
- [Deploy dengan Nginx](#deploy-dengan-nginx)
- [Migrasi ke Neon](#migrasi-ke-neon)
- [Masalah yang Sering Muncul](#masalah-yang-sering-muncul)
- [Aturan Branch dan Commit](#aturan-branch-dan-commit)

---

## Tentang Squad D3

Squad D3 adalah bagian dari Tribe HRMS pada proyek Andima HRMS (mata kuliah Proyek Integratif Solusi Digital,
Universitas Atma Jaya Yogyakarta). Aplikasi ini dibangun dengan Next.js App Router dan Supabase. Login dan registrasi
akun dikelola tim MID lewat tabel `b2_register`; Squad D3 memakai akun tersebut dan tidak membuat akun sendiri.

Repository ini punya dua versi aplikasi:

| Branch | Database | Status |
| :--- | :--- | :--- |
| `D3-revision-done` (branch ini) | Supabase (PostgreSQL 17.6) lewat `@supabase/supabase-js` | Versi utama, sudah memuat perbaikan hasil QA |
| `D3-neon-version` | Neon (PostgreSQL 18.7) lewat Prisma 7 | Versi migrasi, dipakai setelah login MID versi Neon siap |

---

## Fitur Utama

| Modul | Halaman | Pengguna |
| :--- | :--- | :--- |
| Employee Profile Management | `/employee-profile`, `/employees` | Pegawai (profil sendiri), HR (semua pegawai) |
| Face Biometric Attendance | `/biometric-enrollment`, `/face-biometric-attendance` | Semua pegawai |
| Attendance History & Correction | `/attendance` | Pegawai, Manajer, HR |
| Attendance & Productivity | `/attendance-productivity` | Manajer, HR, Manajemen |
| Employee Report & Ticket | `/employee-report-ticket` | Pegawai (lapor), HR (tindak lanjut) |
| Feedback & Reward | `/feedback-reward` | Manajer, HR, Manajemen, Pegawai |

### 1. Employee Profile Management
- Direktori pegawai yang disinkronkan otomatis dari registrasi B2, lengkap dengan riwayat sinkronisasi.
- Profil 360 per pegawai: data kerja, kehadiran, feedback, reward, keahlian, dan sertifikasi.
- HR dapat mengubah profil dan status kerja, serta menyembunyikan pegawai dari direktori tanpa menonaktifkan akunnya.
- Pegawai dengan role Employee hanya dapat membuka profilnya sendiri.

### 2. Face Biometric Attendance
- Registrasi wajah dengan pemeriksaan liveness (gerakan kepala) dan batas waktu 90 detik.
- Clock in dan clock out dengan pencocokan wajah, liveness, dan lokasi GPS; batas waktu verifikasi 60 detik.
- Pengenalan wajah berjalan di browser (`@vladmandic/human`). Yang disimpan adalah template angka (descriptor) dan
  paling banyak 5 foto audit di storage privat.

### 3. Attendance History & Correction
- Riwayat presensi per pegawai dengan peta lokasi clock in dan clock out.
- Pengajuan koreksi (jam masuk, jam pulang, atau satu hari penuh) yang ditinjau dan disetujui HR.
- Audit trail setiap perubahan dan penutupan periode (attendance closing) yang mengunci data lama.

### 4. Attendance & Productivity
- Ringkasan kehadiran, grafik rata-rata jam kerja harian, dan rata-rata jam kerja per pegawai.
- Filter periode dan pencarian pegawai, beserta detail presensi dan lokasinya.

### 5. Employee Report & Ticket
- Pegawai membuat laporan dengan kategori, waktu kejadian, dan lampiran gambar (JPEG, PNG, atau WebP).
- HR mengatur status dan due date, menambah tindak lanjut, dan melihat riwayat lengkap setiap tiket.
- Notifikasi tiket di header untuk perubahan status dan tindak lanjut baru.

### 6. Feedback & Reward
- Manajer dan HR memberi feedback dan reward kepada pegawai, dengan dashboard ringkasan.
- Pegawai memperbarui status tindak lanjut feedback; setiap aksi tercatat di audit log dan dikirim sebagai notifikasi.

### Fitur pendukung
- Logout otomatis setelah tidak aktif, mengikuti zona waktu lokasi kerja pegawai.
- Antarmuka dua bahasa (Indonesia dan Inggris) dengan format jam 24 jam.
- Akses data dibatasi per role melalui Row Level Security (RLS) Supabase.

---

## Tech Stack dan Versi Software

### Kebutuhan software

| Software | Versi | Untuk apa |
| :--- | :--- | :--- |
| Node.js | minimal 20.9 (syarat Next.js 16); disarankan 24 LTS (dipakai saat pengembangan: 24.22.0) | Menjalankan dan build aplikasi |
| npm | 10 atau lebih baru (dipakai: 11.19.1); ikut terpasang bersama Node | Pasang dependensi. Pakai npm karena repo memakai `package-lock.json`; `pnpm-lock.yaml` tidak dipakai |
| Git | 2.x | Ambil kode |
| Browser | Chrome, Edge, atau Safari versi terbaru | Absensi wajah butuh kamera; lokasi butuh izin GPS. Keduanya hanya jalan di HTTPS atau `localhost` |
| Database | Supabase, PostgreSQL 17.6 (sekarang); Neon, PostgreSQL 18.7 (target) | Data aplikasi |
| psql | 18 | Hanya untuk migrasi dan simulasi database |
| Server | Ubuntu 24.04 LTS, Nginx 1.24+, systemd, certbot | Menyajikan aplikasi |

CI GitHub Actions (`.github/workflows/ci.yml`) memakai Node 20 dan menjalankan `npm ci`, lint, typecheck, dan build
setiap ada push atau pull request ke `development`, `staging`, dan `main`.

### Dependensi (`package.json`)

Versi di bawah adalah yang terkunci di `package-lock.json`. `npm ci` memasang persis versi ini.

| Paket | Versi | Fungsi |
| :--- | :--- | :--- |
| `next` | 16.4.6 | Framework (App Router, Turbopack) |
| `react`, `react-dom` | 19.2.8 | UI |
| `@supabase/supabase-js` | 2.117.2 | Client database dan Auth Supabase |
| `@supabase/ssr` | 0.12.7 | Sesi Supabase lewat cookie di server |
| `@vladmandic/human` | 3.3.6 | Deteksi dan pencocokan wajah di browser |
| `lucide-react` | 1.47.0 | Ikon |
| `@fontsource/*` | 5.3.x | Font Poppins, Inter, Geist (dibundel, tidak dari Google Fonts) |
| `typescript` | 5.9.3 | Pemeriksaan tipe |
| `tailwindcss`, `@tailwindcss/postcss` | 4.3.3 | Styling |
| `eslint`, `eslint-config-next` | 9.39.5, 16.4.6 | Lint |
| `@types/node`, `@types/react` | 20.x, 19.x | Tipe TypeScript |

Tambahan di branch Neon (`D3-neon-version`): `prisma`, `@prisma/client`, `@prisma/adapter-pg` 7.10.1,
`pg` 8.16.3, `vitest` 3.2.4. Prisma 7 butuh Node minimal 20.19. Paket `@supabase/*` dihapus di branch itu.

### Layanan luar yang dipanggil dari browser

- Model biometrik `@vladmandic/human` diunduh dari `https://vladmandic.github.io/human-models/models` saat halaman absensi
  wajah dibuka. Komputer pengguna perlu akses internet ke alamat itu.
- Peta lokasi absensi memakai embed OpenStreetMap (`openstreetmap.org`).

---

## Struktur Direktori

```text
squad_d3/
├── app/                              # Halaman Next.js App Router, satu folder per modul
│   ├── employee-profile/, employees/ # Profil pegawai dan direktori (detail, edit, status)
│   ├── biometric-enrollment/         # Registrasi wajah
│   ├── face-biometric-attendance/    # Clock in dan clock out dengan wajah
│   ├── attendance/                   # Riwayat, koreksi, audit trail, attendance closing
│   ├── attendance-productivity/      # Dashboard kehadiran dan produktivitas
│   ├── employee-report-ticket/       # Laporan dan tiket pegawai
│   ├── feedback-reward/              # Dashboard, feedback, reward, audit
│   ├── login/, register/, auth/      # Halaman masuk dan registrasi (akun dari MID)
│   └── layout.tsx                    # Root layout dan font
├── components/
│   ├── biometric/                    # FaceBiometricWorkspace (kamera, liveness, pencocokan)
│   ├── attendance/                   # Peta lokasi presensi
│   ├── feedback-reward/              # Form, daftar, dan panel tindak lanjut
│   ├── hrms/                         # Shell halaman, skeleton, pagination, TimeSelect
│   ├── i18n/                         # Penyedia bahasa dan tombol ID/EN
│   └── ui/                           # Kelas gaya bersama (styles.ts)
├── lib/                              # Teks dua bahasa, label, notifikasi tiket
├── utils/                            # Aturan akses, validasi, client Supabase
├── types/                            # Tipe data pegawai dan feedback/reward
├── supabase/                         # 44 file migrasi Supabase dan uji SQL (sudah dijalankan)
├── scripts/                          # Skrip uji RLS dan logout otomatis
├── proxy.ts                          # Penjaga sesi di setiap request (pengganti middleware di Next.js 16)
└── next.config.ts                    # Header keamanan dan konfigurasi Next.js
```

---

## Skema Database

Semua tabel Squad D3 memakai awalan `d3_`. Database Supabase dipakai bersama tribe lain, jadi Squad D3 hanya mengubah
tabel `d3_*` dan schema `private`, dan setiap perubahan direview dulu.

| Kelompok | Tabel |
| :--- | :--- |
| Pegawai dan organisasi | `d3_employee`, `d3_departments`, `d3_positions`, `d3_employee_reporting`, `d3_b2_employee_sources`, `d3_employee_sync_events`, `d3_employee_directory_hidden`, `d3_employee_skills`, `d3_employee_certifications`, `d3_competencies`, `d3_employee_audit_log`, `d3_user_access` |
| Pemetaan ke D1 | `d3_d1_department_mappings`, `d3_d1_position_mappings` |
| Biometrik | `d3_face_biometric_templates`, `d3_face_biometric_events` |
| Presensi | `d3_attendances`, `d3_attendance_corrections`, `d3_attendance_closings`, `d3_attendance_audit_log` |
| Tiket | `d3_tickets`, `d3_ticket_history`, `d3_ticket_followups`, `d3_ticket_attachments` |
| Feedback dan reward | `d3_employee_feedback`, `d3_employee_rewards`, `d3_feedback_reward_audit_log`, `d3_feedback_reward_notifications` |
| Sesi (schema `private`) | `d3_idle_sessions`, `d3_idle_logout_policy`, `d3_work_location_timezones` |
| View | `d3_view_employee_360` |

Struktur tabel, fungsi, trigger, dan aturan RLS tercatat di `supabase/migrations/` (44 file). Semuanya sudah dijalankan di
project Supabase; jangan dijalankan ulang. File storage (foto audit wajah dan lampiran tiket) disimpan di bucket privat
`d3-biometric-face-samples` dan `d3-ticket-attachments`.

---

## Instalasi dan Pengembangan Lokal

### 1. Clone dan pasang dependensi

```bash
git clone https://github.com/PISD-X-ANDIMA/Andima-HRMS.git
cd Andima-HRMS
git checkout D3-revision-done
npm ci
```

### 2. Variabel lingkungan

Buat file `.env.local` di root proyek:

```bash
# Ambil dari Supabase Dashboard -> Project Settings -> API
NEXT_PUBLIC_SUPABASE_URL=https://<project-ref>.supabase.co
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=<publishable key>
```

| Variabel | Wajib | Keterangan |
| :--- | :---: | :--- |
| `NEXT_PUBLIC_SUPABASE_URL` | Ya | URL project Supabase |
| `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` | Ya | Publishable key; aman dipakai di browser karena data dijaga RLS |

- Simpan di `.env.local` (laptop) atau `.env.production.local` (server). Jangan di-commit; `.gitignore` sudah menutup `.env*`.
- Nilai `NEXT_PUBLIC_*` ditanam ke hasil build. Kalau nilainya berubah, jalankan `npm run build` lagi.
- Versi Neon memakai `DATABASE_URL` (connection string Neon versi pooled) dan tidak memakai variabel Supabase. Variabel itu
  hanya dibaca di server, jadi jangan diberi awalan `NEXT_PUBLIC_`.

---

## Menjalankan Aplikasi dan Verifikasi

### Mode pengembangan

```bash
npm run dev
```

Buka http://localhost:3000. Kamera dan lokasi boleh dipakai di `localhost` tanpa HTTPS.

### Build dan mode produksi

```bash
npm ci            # pasang dependensi persis sesuai package-lock.json
npm run build     # hasilnya di folder .next/
npm run start     # menyajikan di port 3000
```

Ganti port dengan `PORT=3001 npm run start`. Di server, aplikasi dijalankan oleh systemd dan diakses lewat Nginx.

### Lint, typecheck, dan pengujian

```bash
npm run lint
npm run typecheck
npm run build
npm run test:rls:d3          # uji aturan akses profil pegawai (butuh koneksi database)
npm run test:session-idle    # uji logout otomatis (butuh koneksi database)
```

Lint, typecheck, dan build juga dijalankan CI. Pull request yang gagal salah satunya jangan di-merge.

---

## Deploy dengan Nginx

```text
Browser ──HTTPS 443──▶ Nginx ──HTTP 127.0.0.1:3000──▶ Next.js (systemd) ──▶ Supabase / Neon
```

Nginx menerima request dari internet, memegang sertifikat HTTPS, lalu meneruskannya ke aplikasi. Next.js hanya mendengar
di `127.0.0.1:3000` sehingga tidak bisa diakses langsung dari luar, dan systemd menyalakan ulang aplikasi kalau crash atau
server restart. HTTPS wajib karena browser menolak akses kamera dan lokasi di situs HTTP.

Contoh di bawah memakai domain `hrms-d3.example.com`, user `andima`, dan folder `/opt/andima-hrms-d3`. Ganti sesuai server.

### 1. Siapkan server (Ubuntu 24.04)

```bash
ssh nama-user@IP-SERVER

sudo apt update
sudo apt install -y git nginx curl ca-certificates certbot python3-certbot-nginx
curl -fsSL https://deb.nodesource.com/setup_24.x -o /tmp/nodesource_setup.sh
sudo bash /tmp/nodesource_setup.sh
sudo apt install -y nodejs
node -v    # v24.x (minimal v20.9)
```

Build Next.js butuh sekitar 2 GB RAM. Kalau RAM server 1 GB, tambahkan swap.

### 2. Ambil kode, isi env, build

```bash
sudo useradd --system --create-home --shell /bin/bash andima
sudo mkdir -p /opt/andima-hrms-d3 && sudo chown andima:andima /opt/andima-hrms-d3
sudo -iu andima
git clone --branch D3-revision-done \
  https://github.com/PISD-X-ANDIMA/Andima-HRMS.git /opt/andima-hrms-d3
cd /opt/andima-hrms-d3
nano .env.production.local      # isi dua variabel Supabase, lalu: chmod 600 .env.production.local
npm ci
npm run build
exit
```

### 3. Jalankan sebagai service systemd

Buat `/etc/systemd/system/andima-hrms-d3.service`:

```ini
[Unit]
Description=Andima HRMS Squad D3 (Next.js)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=andima
Group=andima
WorkingDirectory=/opt/andima-hrms-d3
Environment=NODE_ENV=production
ExecStart=/usr/bin/node node_modules/next/dist/bin/next start -H 127.0.0.1 -p 3000
Restart=on-failure
RestartSec=5
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=full
ProtectHome=read-only

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now andima-hrms-d3
sudo systemctl status andima-hrms-d3      # harus "active (running)"
curl -I http://127.0.0.1:3000/login        # harus HTTP/1.1 200 OK
```

### 4. Sertifikat HTTPS dan Nginx

Domain harus sudah mengarah ke IP server. Ambil sertifikat:

```bash
sudo certbot certonly --nginx -d hrms-d3.example.com
```

Buat `/etc/nginx/sites-available/andima-hrms-d3.conf`:

```nginx
upstream andima_hrms_d3 {
    server 127.0.0.1:3000;
    keepalive 16;
}

server {
    listen 80;
    listen [::]:80;
    server_name hrms-d3.example.com;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl http2;           # Nginx 1.25.1+: "listen 443 ssl;" ditambah "http2 on;"
    listen [::]:443 ssl http2;
    server_name hrms-d3.example.com;

    ssl_certificate     /etc/letsencrypt/live/hrms-d3.example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/hrms-d3.example.com/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    add_header Strict-Transport-Security "max-age=31536000" always;

    client_max_body_size 10m;       # lampiran tiket dan foto wajah

    access_log /var/log/nginx/andima-hrms-d3.access.log;
    error_log  /var/log/nginx/andima-hrms-d3.error.log warn;

    location / {
        proxy_pass http://andima_hrms_d3;
        proxy_http_version 1.1;
        proxy_set_header Connection        "";
        proxy_set_header Host              $host;
        proxy_set_header X-Real-IP         $remote_addr;
        proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-Host  $host;
        proxy_read_timeout 60s;
    }
}
```

Header keamanan lain (nosniff, X-Frame-Options, Permissions-Policy kamera dan lokasi) sudah dikirim Next.js dari
`next.config.ts`.

```bash
sudo ln -s /etc/nginx/sites-available/andima-hrms-d3.conf /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t                    # harus "syntax is ok"
sudo systemctl reload nginx
sudo ufw allow OpenSSH && sudo ufw allow 'Nginx Full' && sudo ufw enable
```

Port 3000 tidak perlu dibuka. Cek dengan membuka `https://hrms-d3.example.com/login`.

### 5. Update ke versi terbaru

```bash
sudo -iu andima
cd /opt/andima-hrms-d3
git pull --ff-only
npm ci
npm run build
exit
sudo systemctl restart andima-hrms-d3
```

Untuk kembali ke versi sebelumnya: `git checkout <commit-sebelumnya>`, lalu `npm ci`, `npm run build`, dan restart service.

| Yang dicek | Perintah |
|---|---|
| Status aplikasi | `sudo systemctl status andima-hrms-d3` |
| Log aplikasi | `journalctl -u andima-hrms-d3 -n 100` |
| Log Nginx | `sudo tail -f /var/log/nginx/andima-hrms-d3.error.log` |
| Config Nginx valid | `sudo nginx -t` |

---

## Migrasi ke Neon

### Yang berubah dari Supabase ke Neon

| Bagian | Supabase | Neon |
|---|---|---|
| Tabel | 31 tabel `d3_*` (28 di `public`, 3 di `private`), 3 enum, relasi, index | Sama, dipindah apa adanya; id setiap baris tetap |
| File (lampiran tiket, foto sampel wajah) | Supabase Storage | Tabel `d3_files` (`bytea`, JPEG/PNG/WebP, maks. 2 MB) |
| Identitas pelaku di trigger audit | `auth.uid()` | Server mengisi `d3.actor_b2_register_id` di awal transaksi tulis lewat `set_config` |
| Hak akses | 69 policy RLS, browser memanggil database langsung | Dicek di server; browser tidak terhubung ke database |
| Akun | Supabase Auth + `b2_register` | Hanya `b2_register` milik MID; pegawai D3 disinkronkan dari tabel itu |
| Zona waktu | UTC | Database GMT; Prisma (adapter `pg`) membaca `timestamptz` sebagai UTC |

### Urutan file migrasi

File SQL ada di branch `D3-neon-version`, folder `database/neon/`. Setiap file punya `begin; ... commit;`
sendiri. Status di bawah sesuai kondisi Neon per 3 Desember 2026.

| File | Isi | Status di Neon |
|---|---|---|
| `01_tabel.sql` | Schema `private`, enum, 31 tabel, primary key, unique, check | Sudah |
| `02_data.sql` | Data lama dari Supabase (berisi data pribadi, tidak ada di repo) | Sudah |
| `03_relasi_index.sql` | Relasi antar tabel D3 dan index | Sudah |
| `04_fungsi_trigger_view.sql` | 6 fungsi, 8 trigger, 2 view | Sudah |
| `05_b2_register.sql` | Fungsi sinkron pegawai dari `b2_register` (hanya membaca tabel MID) | Sudah |
| `06_relasi_ke_b2_register.sql` | 7 relasi dari tabel D3 ke `b2_register` | Menunggu persetujuan MID |
| `07_trigger_di_b2_register.sql` | 3 trigger di tabel MID `b2_register` (sinkron otomatis) | Sudah (1 Desember 2026) |
| `08_actor_neon.sql`, `09_files.sql` | Fungsi actor dan tabel `d3_files` | Belum; ikut bersama kode Neon |
| `90_ditunda_auth.sql` | Auth, RLS, dan policy Supabase | Tidak dijalankan di Neon |

06 menambah relasi ke tabel MID sehingga perlu izin MID. Dengan 07 terpasang, akun baru di `b2_register` otomatis menjadi
pegawai D3. Akun lama yang belum tersambung bisa disinkronkan dengan `select private.d3_reconcile_b2_employee_sources();`.

### Menjalankan migrasi

1. Di console Neon, buat branch dari `main` sebagai titik pulih (Branches → Create branch).
2. Ambil connection string versi direct (host tanpa `-pooler`) dari menu Connect. Jangan simpan di file yang ikut Git.
3. Jalankan file berikutnya satu per satu:
   ```bash
   psql "$NEON_DIRECT_URL" -v ON_ERROR_STOP=1 -f database/neon/06_relasi_ke_b2_register.sql
   ```
   `ON_ERROR_STOP` menghentikan psql di error pertama, dan transaksinya batal, jadi database kembali seperti sebelum file itu.
4. Cek hasilnya:
   ```sql
   select count(*) from information_schema.tables
   where table_schema in ('public', 'private') and table_name like 'd3\_%' and table_type = 'BASE TABLE';
   show timezone;   -- harus GMT
   ```

### Simulasi migrasi di laptop

Simulasi menjalankan urutan yang sama di PostgreSQL 18 lokal yang kosong, jadi aman dicoba berulang kali.
Di Mac pakai Postgres.app; di Ubuntu `sudo apt install postgresql-18` (repo PGDG).

```bash
git fetch origin D3-neon-version
git worktree add ../d3-neon origin/D3-neon-version
cd ../d3-neon

psql -h 127.0.0.1 -U postgres -c "create role neondb_owner nologin" \
  -c "create database d3_simulasi owner neondb_owner" \
  -c "alter database d3_simulasi set timezone to 'GMT'"
```

Di Neon, enum `d3_app_role` dan tabel `b2_register` sudah dibuat MID. Di database lokal, buat tiruannya dulu:

```sql
-- psql -h 127.0.0.1 -U postgres -d d3_simulasi
set role neondb_owner;
create type public.d3_app_role as enum ('EMPLOYEE', 'HR', 'MANAGER', 'STAFF', 'MANAGEMENT');
create table public.b2_register (
  id uuid primary key default gen_random_uuid(), created_at timestamptz default now(),
  employee_id varchar, full_name varchar, email varchar, phone varchar, employment_status varchar,
  position_id uuid, departement_id uuid, password text, is_active boolean, auth_user_id uuid,
  registration_status text, resolved_role text, approved_at timestamptz, app_role public.d3_app_role
);
```

Lalu jalankan file migrasi berurutan sebagai `neondb_owner` (role biasa, sama seperti di Neon):

```bash
for f in 01_tabel 03_relasi_index 04_fungsi_trigger_view 05_b2_register 06_relasi_ke_b2_register 07_trigger_di_b2_register; do
  PGOPTIONS="-c role=neondb_owner" psql -h 127.0.0.1 -U postgres -d d3_simulasi -v ON_ERROR_STOP=1 -f "database/neon/$f.sql" || break
done
```

Hasil yang benar: semua file selesai tanpa error, query hitung tabel di atas menghasilkan 31, dan semua tabel dimiliki
`neondb_owner`.

Melihat trigger 07 bekerja (akun baru di `b2_register` otomatis menjadi pegawai D3):

```sql
set role neondb_owner;
insert into d3_departments (id, code, name) values ('00000000-0000-4000-8000-00000000d001', 'OPS', 'Operations');
insert into d3_positions (id, code, title, department_id)
values ('00000000-0000-4000-8000-00000000a001', 'OPS-STF', 'Operations Staff', '00000000-0000-4000-8000-00000000d001');
insert into b2_register (employee_id, full_name, email, employment_status, position_id, departement_id, is_active, app_role)
values ('SIM-001', 'Pegawai Simulasi', 'simulasi@test.invalid', 'CONTRACT',
        '00000000-0000-4000-8000-00000000a001', '00000000-0000-4000-8000-00000000d001', true, 'EMPLOYEE');
select employee_id, full_name, employment_status from d3_employee;   -- SIM-001 | Pegawai Simulasi | CONTRACT
```

Membuktikan file yang gagal tidak mengubah apa pun: jalankan ulang `01_tabel.sql`. File berhenti di
`relation ... already exists`, dan isi tabel tetap sama.

Bersihkan dengan `dropdb -h 127.0.0.1 -U postgres d3_simulasi` dan `git worktree remove ../d3-neon`.

### Prisma di versi Neon

Versi Neon membaca dan menulis database lewat Prisma 7 (`@prisma/adapter-pg`). Prisma hanya dipakai sebagai client query:

- Schema ada di `prisma/schema/` (`d3.prisma` untuk tabel D3, `shared-b2.prisma` untuk `b2_register` milik MID yang hanya dibaca).
- `npm ci` otomatis menjalankan `prisma generate`; client ditulis ke `lib/generated/prisma` dan tidak di-commit.
- Semua penulisan lewat `withActor(account, ...)` supaya trigger audit tahu pelakunya.
- Jangan jalankan `prisma migrate`, `prisma db push`, atau `prisma init` ke Neon. Database dipakai bersama, dan Prisma
  tidak mengenal trigger, fungsi, check constraint, dan schema `private`, sehingga perintah itu bisa menghapus objek yang
  tidak ada di schema.
- Kalau tabel perlu diubah: tulis file SQL baru di `database/neon/`, uji di simulasi, review, jalankan di Neon dengan psql,
  lalu `npx prisma db pull` dan `npx prisma generate`, dan commit SQL serta schema bersama-sama.

---

## Masalah yang Sering Muncul

| Gejala | Penyebab dan solusi |
|---|---|
| `npm ci` gagal dengan pesan engine/versi | Node terlalu lama. Cek `node -v`; minimal 20.9 (branch Neon: 20.19) |
| Error `Konfigurasi Supabase belum tersedia` saat buka halaman | `.env.local` belum diisi, atau build dijalankan sebelum env ada. Isi env lalu `npm run build` ulang |
| Kamera tidak menyala di server | Situs dibuka lewat HTTP. Pasang HTTPS, lalu izinkan kamera di browser |
| Model wajah gagal dimuat | Browser tidak bisa mengakses `vladmandic.github.io`. Cek internet atau firewall kantor |
| `Port 3000 is already in use` | Ada proses lain di port itu. Hentikan, atau jalankan `PORT=3001 npm run start` |
| Nginx menampilkan `502 Bad Gateway` | Aplikasi tidak jalan. Cek `sudo systemctl status andima-hrms-d3` dan `journalctl -u andima-hrms-d3 -n 100` |

---

## Aturan Branch dan Commit

- Buat branch sebelum push dengan format `[grup-nomeralur-namafitur]`, misalnya `D3-005-employee-report-ticket`
  (lihat `peraturan.txt`).
- Jangan commit file rahasia (`.env*`, connection string, password) atau data pribadi pegawai.
- Gabung ke `development` lewat pull request yang lulus CI.
