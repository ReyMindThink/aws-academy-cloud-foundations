# Lab 01 - AWS Elastic Beanstalk

Aktivitas AWS Academy Cloud Foundations, dikerjakan pada 6 Desember 2026 di region US East (N. Virginia), `us-east-1`. Hasil akhir: **25/25**.

## Tujuan

Mencoba Elastic Beanstalk dari sisi pengguna: ada environment yang sudah siap, saya hanya perlu mengunggah kode, lalu melihat resource apa saja yang dibuat Beanstalk di belakangnya. Intinya, saya tidak mengatur server, load balancer, dan scaling satu per satu. Beanstalk yang menyusunnya dari satu paket kode.

## Arsitektur

![Arsitektur environment Elastic Beanstalk](diagram/arsitektur.png)

Alur permintaan: browser masuk ke Classic Load Balancer lewat port 80, lalu load balancer membagi trafik ke dua instance EC2 yang ada di Availability Zone berbeda (`us-east-1a` dan `us-east-1c`). Kedua instance berada dalam satu Auto Scaling group dengan batas 2 sampai 6 instance. Security group instance hanya menerima HTTP port 80 dari security group load balancer, jadi instance tidak bisa diakses langsung dari internet.

## Ringkasan langkah

1. **Cek environment.** Membuka Elastic Beanstalk, memastikan status Health `Ok`, lalu membuka domain environment. Hasilnya HTTP 404, karena server sudah hidup tetapi belum ada aplikasi.
2. **Deploy aplikasi sample.** Mengunggah `tomcat.zip` lewat Upload and deploy. Kebijakan deploy yang dipakai `AllAtOnce`, jadi kedua instance diperbarui bersamaan. Setelah deploy selesai dan Health kembali `Ok`, halaman domain menampilkan aplikasi sample.
3. **Lihat konfigurasi dan monitoring.** Membuka halaman Configuration dan Health & monitoring tanpa mengubah apa pun.
4. **Telusuri resource di EC2.** Memeriksa dua instance yang berjalan, security group dengan aturan port 80, load balancer beserta target instance-nya, dan Auto Scaling group.

## Konfigurasi penting

| Komponen | Nilai |
|----------|-------|
| Platform | Tomcat 9 with Corretto 11, 64bit Amazon Linux 2023 (versi 5.15.5) |
| Tipe instance | t3.micro dan t3.small tersedia, yang berjalan t3.micro |
| Auto Scaling | minimum 2, maksimum 6 |
| Metrik scaling | NetworkOut, statistik Average, satuan Bytes |
| Batas scaling | atas 6.000.000, bawah 2.000.000, naik 1, turun 1, cooldown 360 detik |
| Load balancer | Classic, publik, listener HTTP 80 ke 80 |
| Health check LB | timeout 5 detik, interval 10 detik |
| Security group instance | inbound HTTP (TCP 80) dari security group load balancer |
| Kebijakan deploy | AllAtOnce |

Rincian lengkap ada di [artefak/catatan-konfigurasi.md](artefak/catatan-konfigurasi.md).

## Bukti

| Langkah | Screenshot |
|---------|------------|
| Environment sehat sebelum deploy | [01](screenshots/01-environments-health-ok.png) |
| Domain sebelum deploy (404) | [02](screenshots/02-domain-404.png) |
| Dialog upload dan deploy | [03](screenshots/03-upload-and-deploy.png) |
| Aplikasi berjalan setelah deploy | [04](screenshots/04-aplikasi-berjalan.png) |
| Konfigurasi scaling dan compute | [05](screenshots/05-config-infrastructure.png) |
| Konfigurasi networking dan load balancer | [06](screenshots/06-config-networking.png) |
| Grafik monitoring | [07](screenshots/07-health-monitoring.png) |
| Dua instance EC2 berjalan | [08](screenshots/08-ec2-instances.png) |
| Aturan inbound security group | [09](screenshots/09-sg-inbound-rules.png) |
| Target instance di load balancer | [10](screenshots/10-lb-target-instances.png) |
| Auto Scaling group | [11](screenshots/11-auto-scaling-group.png) |
| Dashboard setelah deploy | [12](screenshots/12-dashboard-health-ok.png) |
| Skor akhir | [13](screenshots/13-skor-lab.png) |

Tampilan sebelum dan sesudah deploy:

![Sebelum deploy, HTTP 404](screenshots/02-domain-404.png)

![Sesudah deploy, aplikasi berjalan](screenshots/04-aplikasi-berjalan.png)

## Yang saya pelajari

- Elastic Beanstalk termasuk PaaS. Kode diunggah, sedangkan EC2, load balancer, Auto Scaling, dan security group dibuat dan dikelola otomatis. Resource-nya tetap terlihat dan bisa diakses di layanan masing-masing.
- Respons 404 sebelum deploy bukan tanda environment rusak. Itu tanda server berjalan tetapi belum ada aplikasi yang dilayani.
- Dua instance di dua Availability Zone membuat aplikasi tetap hidup kalau satu zona bermasalah. Load balancer hanya mengirim trafik ke instance yang sehat.
- Scaling di environment ini dipicu alarm CloudWatch dari metrik NetworkOut, bukan CPU.
- Kebijakan deploy AllAtOnce paling cepat, tetapi instance sempat tidak melayani selama proses. Untuk produksi ada pilihan yang lebih aman seperti rolling atau immutable.
- Security group bisa memakai security group lain sebagai sumber. Dengan begitu instance hanya bisa dijangkau lewat load balancer.

## Catatan keamanan dan biaya

- Aturan port 80 di load balancer terbuka untuk publik karena ini web server demo. Untuk sistem nyata sebaiknya HTTPS dan akses dibatasi sesuai kebutuhan.
- Lab ini berjalan di akun sementara dari AWS Academy, dan semua resource ikut dihapus saat sesi lab diakhiri.

## Kendala yang saya temui

Tampilan konsol AWS berbeda dari teks instruksi lab, jadi beberapa menu harus dicari dengan nama lain:

| Di instruksi | Di konsol |
|--------------|-----------|
| Panel Instance traffic and scaling | Halaman Configuration, kartu Infrastructure |
| Panel Networking, database, and tags | Kartu Networking di halaman Configuration |
| Monitoring | Health & monitoring |
| Edit | Membuka form Configure environment satu halaman penuh |

Form Configure environment hanya dilihat lalu ditutup dengan Cancel, tanpa menekan Apply.
