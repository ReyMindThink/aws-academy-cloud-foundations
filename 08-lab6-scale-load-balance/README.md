# Lab 6 - Menskalakan dan Menyeimbangkan Beban Arsitektur

Mata kuliah AWS Academy Cloud Foundations. Skor akhir: **35/35**.

Di lab ini saya mengubah satu server web tunggal menjadi arsitektur yang membagi beban ke beberapa server dan bisa menambah atau mengurangi jumlah servernya sendiri. Layanan yang dipakai: EC2 (AMI dan launch template), Elastic Load Balancing (Application Load Balancer), EC2 Auto Scaling, dan CloudWatch.

## Arsitektur

Server web (Web Server 1) di public subnet saya jadikan cetakan (AMI). Dari cetakan itu Auto Scaling meluncurkan minimal dua server di private subnet pada dua Availability Zone. Pintu masuk satu-satunya adalah Application Load Balancer di public subnet.

![Arsitektur akhir](diagram/arsitektur-akhir.svg)

Cara membaca: permintaan dari internet masuk ke `LabELB`, lalu diteruskan ke salah satu `Lab Instance`. Garis putus-putus oranye menandai Auto Scaling group yang menjaga jumlah server antara 2 dan 6.

Alur saat beban naik:

![Alur auto scaling](diagram/alur-auto-scaling.svg)

## Ringkasan langkah

### Task 1 - Membuat AMI
Setelah status check Web Server 1 menunjukkan 2/2 lolos, saya membuat image dengan nama `WebServerAMI`. AMI menyimpan salinan disk server, sehingga server baru yang diluncurkan nanti punya aplikasi yang sama persis.

![Form create image](screenshots/02-create-image-form.png)
![AMI sedang dibuat](screenshots/03-ami-sedang-dibuat.png)

### Task 2 - Target group dan load balancer
Saya membuat target group `LabGroup` (tipe Instances, HTTP:80, Lab VPC) tanpa mendaftarkan target karena belum ada server aplikasi. Lalu saya membuat Application Load Balancer `LabELB` yang internet-facing, memakai kedua public subnet, security group Web Security Group, dan listener HTTP:80 yang meneruskan ke `LabGroup`.

![Target group dibuat](screenshots/06-target-group-dibuat.png)
![Subnet dan security group ALB](screenshots/08-alb-subnet-security-group.png)
![Listener forward ke LabGroup](screenshots/09-alb-listener-forward.png)
![ALB berhasil dibuat](screenshots/10-alb-dibuat.png)

### Task 3 - Launch template dan Auto Scaling group
Launch template `LabConfig` memakai `WebServerAMI`, instance `t2.micro`, key pair `vockey`, Web Security Group, dan detailed monitoring CloudWatch. Auto Scaling group `Lab Auto Scaling Group` memakai template itu di dua private subnet, ditempelkan ke `LabGroup`, dengan kapasitas min 2, desired 2, max 6. Kebijakannya target tracking `LabScalingPolicy` dengan target rata-rata CPU 60%.

![Launch template](screenshots/11-launch-template-ami.png)
![Detailed monitoring](screenshots/14-launch-template-detailed-monitoring.png)
![Subnet private untuk ASG](screenshots/18-asg-step2-private-subnet.png)
![Ukuran grup dan scaling policy](screenshots/20-asg-step4-ukuran-scaling-policy.png)
![ASG berhasil dibuat](screenshots/23-asg-dibuat.png)

### Task 4 - Verifikasi load balancing
Dua `Lab Instance` muncul di dua AZ dan keduanya berstatus healthy di `LabGroup`. Aplikasi bisa dibuka lewat DNS name ALB dan menampilkan ID instance serta AZ yang melayani permintaan.

![Instance hasil Auto Scaling](screenshots/24-instances-lab-instance.png)
![Target healthy](screenshots/25-target-group-healthy.png)
![Aplikasi lewat ALB](screenshots/27-aplikasi-via-alb.png)

### Task 5 - Uji auto scaling
Auto Scaling membuat dua alarm CloudWatch sendiri (AlarmHigh dan AlarmLow). Saya menekan Load Test di aplikasi sehingga CPU naik ke 100%. AlarmHigh masuk status In alarm dan Auto Scaling menambah dua instance baru, satu di tiap AZ.

![CPU 100 persen](screenshots/29-load-test-cpu-100.png)
![Grafik CPU melonjak](screenshots/30-alarm-low-grafik-cpu.png)
![AlarmHigh In alarm](screenshots/31-alarm-high-in-alarm.png)
![Instance bertambah](screenshots/32-instances-scale-out.png)

### Task 6 - Menghapus Web Server 1
Web Server 1 hanya dipakai sebagai sumber AMI. Setelah semua server dikelola Auto Scaling, instance itu saya terminate.

![Dialog terminate](screenshots/33-terminate-web-server-1-dialog.png)
![Shutting-down](screenshots/34-web-server-1-shutting-down.png)

## Hasil

Semua task mendapat nilai penuh.

![Skor 35 dari 35](screenshots/35-skor-35-dari-35.png)

Daftar konfigurasi lengkap ada di [artefak/konfigurasi-lab6.md](artefak/konfigurasi-lab6.md) dan catatan hasil uji di [artefak/hasil-uji.md](artefak/hasil-uji.md).

## Yang saya pelajari

- **AMI** adalah cara membuat server yang identik berulang kali. Tanpa AMI, setiap server baru harus dipasang aplikasinya dari nol.
- **Target group** dan **health check** menentukan ke mana load balancer boleh mengirim lalu lintas. Hanya target berstatus healthy yang menerima permintaan.
- Server ditaruh di **private subnet** dan hanya bisa dijangkau lewat ALB, sehingga permukaan serangannya lebih kecil.
- **Launch template** menjelaskan apa yang diluncurkan, sedangkan **Auto Scaling group** menentukan berapa banyak, di subnet mana, dan kapan jumlahnya berubah.
- Auto Scaling bergantung pada **alarm CloudWatch**. Alarm baru berbunyi setelah CPU melewati batas dalam beberapa datapoint berturut-turut, jadi lonjakan sesaat tidak langsung memicu penambahan server.
- Kombinasi load balancer, Auto Scaling, dan dua AZ mendukung pilar Reliability dan Performance Efficiency pada AWS Well-Architected Framework.

## Catatan dan pengamatan

- Di konsol saya, Web Server 1 berada di Public Subnet 1 (alamat privat `10.0.0.63`), sedangkan gambar arsitektur awal di instruksi menggambarkannya di Public Subnet 2. Perbedaan ini tidak memengaruhi hasil lab.
- AMI saya beri nama `WebServerAMI` sesuai Task 1. Saat membuat launch template, AMI yang dipilih adalah AMI yang sama.
- Ambang AlarmLow awalnya terlihat `< 54`, lalu pada screenshot saat AlarmHigh berbunyi terlihat `< 45`. Saya hanya mencatat pengamatannya tanpa menarik kesimpulan tentang cara AWS menghitungnya.
- Alarm tidak perlu dipancing dengan mengubah target value menjadi 50, karena kedua alarm sudah muncul sendiri.

## Keamanan dan biaya

- Load balancer ini terbuka ke internet lewat HTTP port 80. Itu sesuai kebutuhan lab, tetapi di sistem nyata sebaiknya memakai HTTPS dan aturan akses yang lebih ketat.
- ALB dan instance tambahan ditagih per jam, jadi semuanya dihapus otomatis saat lab diakhiri.
- Semua screenshot sudah disamarkan (account ID, email, alamat IP publik, dan ARN yang memuat account ID).
