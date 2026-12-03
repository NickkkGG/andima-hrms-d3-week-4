-- D3: buka lagi periode presensi yang dikunci sebelum harinya lewat, dan
-- cegah hal itu terulang.
--
-- Latar: pada 1 Des 2026 tanggal 2, 3, dan 5 Des ditutup lebih dulu. Trigger
-- d3_reject_closed_attendance_write lalu menolak semua clock in/clock out di
-- tanggal itu (403). Tombol buka lagi di web sudah dihapus (revisi Iceng,
-- 27 Nov), jadi perbaikannya di database.
--
-- Hanya menyentuh public.d3_attendance_closings (3 baris) dan membuat satu
-- fungsi + satu trigger baru di tabel yang sama. Tidak ada tabel di luar d3_*.
-- Jalankan sekali di Supabase SQL Editor.

begin;

-- Catat pelaku di audit log sebagai Nick Nelson (HR). Trigger
-- d3_log_attendance_closing_change mengambil pelaku dari auth.uid().
select set_config(
  'request.jwt.claims',
  '{"sub":"0e11502a-ee9a-48ef-8a6c-f531fbbfb315","role":"authenticated"}',
  true
);

-- 1) Buka lagi periode yang ditutup sebelum harinya selesai (WIB):
--    2 Des, 3 Des, dan 5 Des. Periode 16-27 Nov tidak disentuh.
update public.d3_attendance_closings
set status = 'OPEN',
    reopened_at = now(),
    reopened_by_b2_register_id = '0e11502a-ee9a-48ef-8a6c-f531fbbfb315'
where status = 'CLOSED'
  and period_end >= (closed_at at time zone 'Asia/Jakarta')::date
  and id in (
    '81c245fb-fba0-43cd-b4e1-581c6b829c91', -- 2026-12-02
    '32951b22-fd21-4b4b-86ac-d216483fda24', -- 2026-12-03
    '15e7a611-e663-439a-a7e4-e0423180e28c'  -- 2026-12-05
  );

-- 2) Mulai sekarang periode hanya bisa ditutup sampai kemarin (WIB).
create or replace function private.d3_reject_premature_attendance_closing()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.status = 'CLOSED'
     and new.period_end >= (now() at time zone 'Asia/Jakarta')::date then
    raise exception 'Attendance period can only be closed up to yesterday'
      using errcode = '22023';
  end if;
  return new;
end;
$$;

revoke all on function private.d3_reject_premature_attendance_closing() from public;

drop trigger if exists d3_reject_premature_attendance_closing on public.d3_attendance_closings;
create trigger d3_reject_premature_attendance_closing
  before insert or update of period_start, period_end, status
  on public.d3_attendance_closings
  for each row
  execute function private.d3_reject_premature_attendance_closing();

-- Cek hasil: 2, 3, 5 Des harus OPEN; 16-27 Nov tetap CLOSED.
select period_start, period_end, status, reopened_at
from public.d3_attendance_closings
where period_start >= '2026-11-16'
order by period_start;

commit;
