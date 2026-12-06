# Konfigurasi Lab 5 - RDS MySQL Multi-AZ

Catatan nilai konfigurasi yang saya pakai. Kredensial dan endpoint lengkap sengaja tidak dicantumkan.

## 1. Security group

| Item | Nilai |
|---|---|
| Nama | `DB Security Group` |
| Deskripsi | `Permit access from Web Security Group` |
| VPC | Lab VPC |
| Inbound | MySQL/Aurora, TCP 3306, source: Web Security Group |
| Outbound | bawaan (semua lalu lintas) |

## 2. DB subnet group

| Item | Nilai |
|---|---|
| Nama | `DB-Subnet-Group` (disimpan RDS sebagai huruf kecil: `db-subnet-group`) |
| Deskripsi | `DB Subnet Group` |
| VPC | Lab VPC |
| Availability Zone | us-east-1a, us-east-1b |
| Subnet | Private Subnet 1 (`10.0.1.0/24`), Private Subnet 2 (`10.0.3.0/24`) |

## 3. DB instance

| Item | Nilai |
|---|---|
| Engine | MySQL Community |
| Metode pembuatan | Full configuration |
| Template | Dev/Test |
| Deployment | Multi-AZ DB instance (2 instance) |
| Identifier | `lab-db` |
| Master username | `main` |
| Kelas instance | `db.t3.micro` (burstable) |
| Storage | General Purpose SSD (gp3), 20 GiB |
| VPC / subnet group | Lab VPC / `db-subnet-group` |
| Public access | No |
| Security group | `DB Security Group` |
| Initial database | `lab` |
| Enhanced monitoring | dimatikan (akun lab tidak boleh membuat IAM role) |
| Automated backup | dimatikan (hanya untuk lab, supaya cepat selesai) |
| Encryption | dimatikan (hanya untuk lab) |
| Deletion protection | dimatikan |

Catatan: di bagian Connectivity, opsi "Connect to an EC2 compute resource" ikut terpilih dengan Web Server 1. Akibatnya RDS menambahkan dua security group otomatis (`rds-ec2-1` pada database dan `ec2-rds-1` pada web server). Koneksi tetap berjalan dan skor lab 20/20.

## 4. Konfigurasi aplikasi Address Book

| Isian | Nilai |
|---|---|
| Endpoint | nama host `lab-db.<kode-acak>.us-east-1.rds.amazonaws.com` |
| Database | `lab` |
| Username | `main` |
| Password | tidak dicantumkan |

Saat form dikirim, web server menjalankan perintah `mysql` ke endpoint RDS untuk memuat skrip `sql/addressbook.sql`, lalu menyimpan konfigurasi koneksi ke file `rds.conf.php`.

## 5. Contoh perintah koneksi dari terminal (format umum)

```bash
mysql -h <endpoint-rds> -P 3306 -u main -p lab
```

Perintah ini hanya contoh bentuk, tidak dijalankan di lab ini.

## 6. Hasil uji aplikasi

| Uji | Hasil |
|---|---|
| Halaman utama web server | tampil, menunjukkan instance di us-east-1b |
| Hubungkan ke RDS | berhasil, tabel Address Book terbentuk |
| Tambah kontak | berhasil |
| Edit kontak | berhasil, pesan "Data Updated!" |
| Hapus kontak | berhasil, pesan "Entry has been removed" |
