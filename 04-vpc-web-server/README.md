# Lab 2 - Membangun VPC dan Meluncurkan Server Web

Catatan praktikum AWS Academy Cloud Foundations. Di lab ini saya membuat jaringan sendiri di AWS (VPC) lengkap dengan subnet publik dan privat di dua Availability Zone, lalu meluncurkan satu server web di subnet publik.

Skor akhir: **30/30**

## Tujuan

- Membuat VPC dan memahami komponen dasarnya: subnet, route table, Internet gateway, NAT gateway.
- Menambah subnet di Availability Zone kedua agar jaringan siap untuk high availability.
- Membuat security group sebagai firewall untuk instance.
- Meluncurkan EC2 instance ke subnet publik dan menjalankan web server otomatis lewat user data.

## Arsitektur

![Arsitektur Lab 2](diagram/arsitektur-vpc-web-server.png)

Cara membaca: kotak hijau adalah subnet publik (punya rute ke Internet gateway), kotak biru adalah subnet privat (keluar lewat NAT gateway). `Web Server 1` berada di `lab-subnet-public2` di AZ kedua (us-east-1b).

| Komponen | Nilai |
|---|---|
| VPC | lab-vpc, 10.0.0.0/16 |
| Subnet publik | 10.0.0.0/24 (us-east-1a) dan 10.0.2.0/24 (us-east-1b) |
| Subnet privat | 10.0.1.0/24 (us-east-1a) dan 10.0.3.0/24 (us-east-1b) |
| Gateway | lab-igw (Internet gateway), lab-nat-public1-us-east-1a (NAT gateway) |
| Security group | Web Security Group, HTTP port 80 |
| Instance | Web Server 1, t2.micro, Amazon Linux 2023 |

## Ringkasan langkah

**1. Membuat VPC.** Saya memakai wizard *VPC and more* dengan awalan nama `lab`, CIDR 10.0.0.0/16, satu AZ, satu subnet publik dan satu privat, dan satu NAT gateway. Wizard sekaligus membuat Internet gateway dan dua route table. ([preview](screenshots/01-vpc-preview.png), [hasil](screenshots/03-vpc-workflow-sukses.png), [detail VPC](screenshots/04-vpc-detail-resource-map-1az.png))

**2. Menambah subnet di AZ kedua.** Saya membuat `lab-subnet-public2` dan `lab-subnet-private2` di us-east-1b. Subnet baru otomatis memakai main route table yang tidak punya jalur ke internet, jadi saya mengasosiasikan subnet privat ke route table privat dan subnet publik ke route table publik secara manual. ([form public2](screenshots/05-subnet-public2-form.png), [form private2](screenshots/06-subnet-private2-form.png), [asosiasi privat](screenshots/09-route-table-privat-asosiasi.png), [asosiasi publik](screenshots/11-route-table-publik-asosiasi.png), [main route table kosong](screenshots/12-main-route-table-kosong.png), [resource map](screenshots/13-resource-map-2az.png))

**3. Membuat security group.** `Web Security Group` di dalam lab-vpc dengan satu aturan inbound: HTTP port 80 dari Anywhere-IPv4. ([form](screenshots/14-security-group-form.png), [inbound rule](screenshots/15-security-group-inbound.png))

**4. Meluncurkan web server.** Instance `Web Server 1` di `lab-subnet-public2` dengan public IP aktif dan skrip user data yang memasang Apache dan PHP lalu mengunduh aplikasi contoh. Setelah status check 2/2, halaman web terbuka dan menampilkan instance ID serta AZ us-east-1b. ([konfigurasi jaringan](screenshots/17-ec2-network.png), [user data](screenshots/18-ec2-user-data.png), [status instance](screenshots/19-ec2-daftar-instance.png), [detail](screenshots/20-ec2-details.png), [halaman web](screenshots/22-halaman-web-server.png))

**5. Penilaian.** Submit di halaman lab menghasilkan 30/30. ([nilai](screenshots/23-nilai-30-30.png))

## Konfigurasi penting

Nilai lengkap ada di [artefak/konfigurasi.md](artefak/konfigurasi.md), dan skrip user data ada di [artefak/user-data.sh](artefak/user-data.sh).

## Kendala yang saya temui

**Subnet kedua masuk AZ yang salah.** Dropdown AZ menampilkan zone ID di depan nama AZ (misalnya `use1-az2 (us-east-1c)`) dan urutannya tidak alfabetis, sehingga `lab-subnet-public2` sempat terbuat di us-east-1c, bukan us-east-1b. Pelajarannya: baca nama AZ di dalam tanda kurung.

**Beberapa subnet terhapus sekaligus.** Saat menghapus subnet yang salah, ternyata empat subnet terpilih bersamaan. Tiga terhapus, sedangkan `lab-subnet-public1-us-east-1a` gagal dihapus karena masih berisi network interface milik NAT gateway ([dialog Delete](screenshots/24-troubleshoot-delete-subnet.png)). Saya membuat ulang tiga subnet dengan nama dan CIDR yang sama, lalu mengasosiasikannya lagi ke route table. Pelajarannya: periksa jumlah item terpilih di header daftar sebelum menekan Delete.

## Hal yang saya pelajari

- Subnet disebut publik karena route table-nya punya rute `0.0.0.0/0` ke Internet gateway, bukan karena namanya.
- Subnet hidup di tepat satu AZ. High availability dicapai dengan menyebar subnet dan instance ke beberapa AZ.
- Instance di subnet publik baru bisa diakses dari internet kalau tiga hal terpenuhi sekaligus: rute ke Internet gateway, public IP, dan security group yang membuka port.
- Security group bersifat stateful dan hanya punya aturan allow, sedangkan network ACL bekerja di level subnet dan stateless.
- NAT gateway membuat instance di subnet privat bisa keluar ke internet tanpa bisa diakses dari luar. NAT gateway ditagih per jam, jadi harus dihapus kalau tidak dipakai di akun sungguhan.
- Aturan `0.0.0.0/0` di port 80 wajar untuk web server publik. Untuk port administrasi seperti SSH (22) atau RDP (3389), jangan dibuka ke seluruh internet.

## Struktur folder

```
04-vpc-web-server/
  README.md
  diagram/        diagram arsitektur
  screenshots/    bukti pengerjaan (sudah disamarkan)
  artefak/        user data dan catatan konfigurasi
```
