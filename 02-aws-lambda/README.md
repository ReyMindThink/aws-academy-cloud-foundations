# 02 - Aktivitas AWS Lambda

Aktivitas ini membangun fungsi AWS Lambda yang menghentikan sebuah instance EC2 secara otomatis. Pemicunya adalah jadwal Amazon EventBridge yang berjalan setiap satu menit. Tidak ada server yang saya kelola sendiri: kode hanya berjalan saat dipanggil.

- Region: `us-east-1` (N. Virginia)
- Skor lab: **20/20**

## Tujuan

- Memahami pola serverless dan event-driven di AWS.
- Menghubungkan tiga layanan: EventBridge (pemicu), Lambda (logika), EC2 (target).
- Memahami peran IAM execution role dalam memberi izin ke fungsi Lambda.

## Arsitektur

![Arsitektur](diagram/arsitektur.png)

Alurnya: EventBridge memicu fungsi `myStopinator` setiap satu menit. Fungsi berjalan memakai izin dari role `myStopinatorRole`, lalu memanggil API EC2 `stop_instances` untuk menghentikan `instance1`.

## Ringkasan langkah

1. **Membuat fungsi.** Fungsi `myStopinator` dibuat dari awal dengan runtime Python 3.11. Execution role memakai role yang sudah tersedia (`myStopinatorRole`), dipilih lewat toggle *Custom execution role*.
2. **Menambah trigger.** Trigger EventBridge dengan rule baru `everyMinute` dan schedule expression `rate(1 minute)`.
3. **Mengisi kode.** Kode bawaan diganti dengan skrip boto3 yang menghentikan instance. Region diisi `us-east-1` dan instance ID diisi dengan ID `instance1`, lalu fungsi di-Deploy.
4. **Verifikasi.** `instance1` di EC2 berubah menjadi Stopped tanpa saya sentuh. Saat saya nyalakan lagi, instance dihentikan ulang dalam sekitar satu menit.

## Konfigurasi penting

| Item | Nilai |
|---|---|
| Fungsi | `myStopinator` |
| Runtime | Python 3.11 |
| Execution role | `myStopinatorRole` |
| Rule EventBridge | `everyMinute` |
| Schedule expression | `rate(1 minute)` |
| Target | `instance1` (t2.micro) |

Kode lengkap ada di [`artefak/lambda_function.py`](artefak/lambda_function.py), catatan konfigurasi di [`artefak/catatan-konfigurasi.md`](artefak/catatan-konfigurasi.md).

## Hasil

| Bukti | Gambar |
|---|---|
| Fungsi berhasil dibuat | ![](screenshots/03-function-created.png) |
| Trigger EventBridge aktif | ![](screenshots/05-trigger-enabled.png) |
| Kode ter-deploy | ![](screenshots/07-kode-deploy.png) |
| Metrik pemanggilan tanpa error | ![](screenshots/08-monitor-metrics.png) |
| `instance1` berhasil dihentikan | ![](screenshots/09-instance1-stopped.png) |
| Skor lab | ![](screenshots/12-skor-lab.png) |

Screenshot lain (form pembuatan, error, dan siklus start-stop) ada di folder [`screenshots`](screenshots).

## Masalah yang ditemui

**Error `iam:CreateRole`.** Saat membuat fungsi tanpa mengaktifkan *Custom execution role*, Lambda mencoba membuat role baru dan ditolak karena akun lab tidak punya izin itu. Tampilan konsol sekarang juga berbeda dari panduan lab: tombolnya bernama *Create Event Function* dan pilihan role ada di *Additional settings*. Solusinya adalah mengaktifkan toggle *Custom execution role* dan memilih `myStopinatorRole`.

Screenshot: [`02-error-iam-createrole.png`](screenshots/02-error-iam-createrole.png).

## Pelajaran

- **Serverless:** AWS mengelola server dan skalanya, saya hanya menyediakan kode dan izin. Biaya dihitung per eksekusi.
- **Event-driven:** Lambda harus dipanggil oleh sumber event. Di sini sumbernya jadwal EventBridge. `rate` cocok untuk interval tetap, sedangkan `cron` untuk jadwal jam dan hari tertentu.
- **Execution role dan least privilege:** kredensial tidak ditulis di kode. Izin datang dari role, dan sebaiknya hanya seluas yang dibutuhkan.
- **Idempoten:** menghentikan instance yang sudah berhenti tidak menimbulkan error, sehingga fungsi aman dipanggil berulang.
- **Pemakaian nyata:** pola yang sama dipakai untuk mematikan server dev di luar jam kerja agar biaya turun, dengan jadwal `cron`.
