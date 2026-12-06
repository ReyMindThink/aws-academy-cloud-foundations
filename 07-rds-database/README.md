# Lab 5 - Membangun Server Database (Amazon RDS)

Skor: 20/20 (4 task)

## Tujuan

Membuat database MySQL terkelola dengan Amazon RDS yang berjalan Multi-AZ, mengizinkan web server mengaksesnya, lalu membuktikan koneksinya lewat aplikasi Address Book sederhana.

Analoginya: web server adalah kasir toko, database adalah gudang arsip. Security group adalah daftar tamu di pintu gudang. Multi-AZ berarti ada gudang cadangan di gedung lain yang selalu disinkronkan.

## Arsitektur

![Arsitektur Lab 5](diagram/arsitektur.svg)

Cara membaca: web server ada di public subnet 2, sedangkan database ada di private subnet sehingga tidak punya jalur langsung dari internet. Web server bertanya ke RDS primary lewat port 3306. Primary menyalin setiap perubahan ke standby di Availability Zone lain.

## Ringkasan langkah

1. **Security group.** Saya membuat `DB Security Group` di Lab VPC dengan satu aturan masuk: MySQL/Aurora (3306) dari Web Security Group. Sumbernya berupa security group, bukan alamat IP, jadi aturan tetap berlaku walau web server diganti.
2. **DB subnet group.** Saya membuat `DB-Subnet-Group` dari dua subnet privat (`10.0.1.0/24` dan `10.0.3.0/24`) di dua AZ. RDS butuh minimal dua AZ untuk Multi-AZ.
3. **DB instance.** Saya membuat `lab-db` (MySQL, Dev/Test, Multi-AZ DB instance, `db.t3.micro`, gp3 20 GiB) di subnet group tadi, memakai `DB Security Group`, dengan initial database `lab`. Setelah status berubah menjadi Modifying/Available, saya menyalin endpoint-nya.
4. **Uji aplikasi.** Saya membuka web server, mengisi endpoint, database, username, dan password di halaman RDS, lalu menguji tambah, edit, dan hapus kontak.

Detail nilai ada di [artefak/konfigurasi.md](artefak/konfigurasi.md).

## Konfigurasi penting

| Hal | Nilai | Alasan |
|---|---|---|
| Deployment | Multi-AZ DB instance | Standby di AZ lain, failover otomatis |
| Public access | No | Database cukup dijangkau dari dalam VPC |
| Sumber aturan 3306 | Web Security Group | Hanya web server yang boleh masuk |
| Backup, encryption, enhanced monitoring | dimatikan | Khusus lab: deploy lebih cepat dan akun lab tidak boleh membuat IAM role. Di sistem nyata jangan dimatikan |

## Hasil

| Task | Bukti |
|---|---|
| Security group | ![](screenshots/01-task1-security-group-hasil.png) |
| Subnet group | ![](screenshots/03-task2-subnet-group-hasil.png) |
| Pembuatan database (Multi-AZ) | ![](screenshots/04-task3-engine-template-multi-az.png) |
| Detail database | ![](screenshots/11-task3-detail-endpoint.png) |
| Aplikasi terhubung ke RDS | ![](screenshots/15-task4-address-book-awal.png) |
| Skor lab | ![](screenshots/19-submit-skor-20-20.png) |

Screenshot lengkap ada di folder [screenshots](screenshots/). Semua sudah disamarkan (account ID, email akun, password, IP, dan bagian acak endpoint). Email dan nomor di kontak uji adalah data karangan.

## Catatan dan kendala

- Saat membuat database, opsi koneksi ke EC2 ikut terpilih dan menambahkan dua security group otomatis. Koneksi tetap berjalan dan skor tetap penuh.
- Nama subnet group otomatis disimpan RDS dalam huruf kecil.
- Status Modifying sudah cukup untuk lanjut ke task berikutnya. Database tetap bisa dipakai, hanya latensinya agak tinggi selama inisialisasi storage.

## Yang saya pelajari

- RDS itu layanan terkelola: AWS mengurus patch, hardware, dan failover. Saya mengatur skema, query, dan akses.
- Multi-AZ untuk ketersediaan (replikasi sinkron dan failover otomatis), bukan untuk menambah performa baca.
- Aplikasi memakai nama endpoint, bukan IP, sehingga tetap bisa terhubung ketika RDS berpindah ke standby.
- Pola tiga lapis: web server di subnet publik, database di subnet privat, dan dihubungkan dengan security group berantai.
