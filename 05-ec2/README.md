# Lab 3 - Pengantar Amazon EC2

Praktikum AWS Academy Cloud Foundations. Di lab ini saya meluncurkan satu server web di Amazon EC2, memantaunya, membuka akses HTTP lewat security group, mengubah ukuran instance dan disk, lalu mencoba dua jenis proteksi (termination dan stop). Skor akhir: **25/25**.

![Arsitektur](diagram/arsitektur-ec2.png)

Cara membaca diagram: pengguna dari internet masuk lewat port 80. Trafik harus melewati security group (firewall) dulu sebelum sampai ke instance di PublicSubnet1. Instance memakai satu volume EBS sebagai root disk. Dua kotak biru di bawah menunjukkan proteksi yang saya aktifkan.

## Yang dibangun

Satu instance EC2 bernama `Web Server` di Lab VPC, region us-east-1. Saat pertama boot, skrip user data memasang Apache (`httpd`) dan membuat halaman sederhana. Skripnya ada di [artefak/user-data.sh](artefak/user-data.sh), dan seluruh nilai konfigurasi ada di [artefak/konfigurasi.md](artefak/konfigurasi.md).

## Ringkasan langkah

**Task 1 - Launch instance.** Saya mengisi nama, memakai AMI Amazon Linux 2023 dan t2.micro, memilih key pair `vockey`, menaruh instance di Lab VPC / PublicSubnet1, membuat security group baru tanpa inbound rule, mengaktifkan termination protection, dan menempel user data.

![Form launch](screenshots/t1-02-launch-type-keypair-network.png)
![User data](screenshots/t1-04-launch-user-data.png)
![Instance running](screenshots/t1-07-running-termination-protection-enabled.png)

**Task 2 - Monitoring.** Saya melihat status checks, grafik CloudWatch, system log, dan instance screenshot. System log memuat instalasi `httpd`, jadi user data benar-benar berjalan.

![Status checks](screenshots/t2-01-status-checks.png)
![System log](screenshots/t2-03-system-log.png)

**Task 3 - Security group.** Saat IP instance dibuka di browser, halaman timeout karena belum ada rule yang mengizinkan port 80. Setelah saya menambah rule HTTP dari `0.0.0.0/0`, halaman langsung tampil.

![Timeout sebelum rule](screenshots/t3-01-akses-sebelum-rule-timeout.png)
![Rule HTTP](screenshots/t3-02-edit-inbound-rule-http.png)
![Hello setelah rule](screenshots/t3-04-akses-sesudah-rule-hello.png)

**Task 4 - Resize.** Instance di-stop, tipe diganti ke t2.small, stop protection diaktifkan, volume diperbesar dari 8 ke 10 GiB, lalu instance dinyalakan lagi.

![Ganti tipe](screenshots/t4-03-change-instance-type.png)
![Volume 10 GiB](screenshots/t4-07-volume-10gib.png)
![Start t2.small](screenshots/t4-08-instance-start-t2small.png)

**Task 5 - Limits.** Di Service Quotas saya melihat batas instance On-Demand per region.

![Service Quotas](screenshots/t5-01-service-quotas.png)

**Task 6 - Stop protection.** Perintah stop ditolak karena stop protection aktif. Setelah proteksi dimatikan, instance berhasil di-stop.

![Stop gagal](screenshots/t6-02-stop-gagal-disableApiStop.png)
![Instance stopped](screenshots/t6-06-instance-stopped.png)

Semua screenshot ada di folder [screenshots](screenshots), dinamai `t<nomor task>-<urutan>`. Hasil penilaian ada di `t9-hasil-nilai-25-25.png`.

## Sebelum dan sesudah resize

| | Sebelum | Sesudah |
|---|---|---|
| Instance type | t2.micro, 1 vCPU, 1 GiB RAM | t2.small, 1 vCPU, 2 GiB RAM |
| Harga On-Demand Linux | 0,0116 USD/jam | 0,0230 USD/jam |
| Root volume | 8 GiB | 10 GiB |
| Public IPv4 | satu alamat | berubah setelah stop dan start |
| Private IPv4 | 10.0.1.14 | 10.0.1.14 (tidak berubah) |

## Yang saya pelajari

- Security group bersifat default deny untuk trafik masuk. Tanpa rule HTTP, server tetap jalan tapi tidak bisa dijangkau. Security group juga stateful, jadi respons otomatis boleh keluar.
- User data hanya berjalan sekali saat boot pertama, dan dijalankan sebagai root. Cocok untuk instalasi otomatis.
- Mengubah tipe instance harus dalam keadaan Stopped. Volume EBS bisa diperbesar tanpa dilepas, tapi tidak bisa diperkecil.
- Public IP otomatis tidak permanen dan berubah setelah stop-start, sedangkan private IP tetap. Untuk alamat tetap dipakai Elastic IP.
- Instance yang Stopped tidak ditagih biaya komputasi, tapi volume EBS-nya tetap ditagih.
- Termination protection dan stop protection adalah dua pengaman terpisah. Keduanya mencegah kesalahan manusia, bukan pengaman dari pihak yang punya izin penuh.
- Status check sistem memeriksa infrastruktur milik AWS, sedangkan status check instance memeriksa OS di dalam instance. Ini contoh model tanggung jawab bersama.
- Quota On-Demand dihitung per vCPU dan per region, dan bisa diajukan kenaikannya.

## Masalah yang sempat muncul

1. **Termination protection belum aktif** setelah launch. Saya aktifkan lewat Actions > Instance settings.
2. **Nama security group salah** (`Web Server`, seharusnya `Web Server security group`). Nama tidak bisa diedit, jadi saya buat security group baru dan menggantinya di instance. Security group lama masih ada di akun tapi sudah tidak terpasang.
3. **Stop masih gagal di Task 6** pada percobaan pertama karena kotak Enable masih tercentang saat Save. Setelah centangnya dihilangkan, stop berhasil.

## Isi folder

```
05-ec2/
  README.md
  diagram/arsitektur-ec2.svg, .png
  screenshots/  bukti pengerjaan (sudah disamarkan)
  artefak/user-data.sh, konfigurasi.md, padanan-aws-cli.md
```
