# Lab 06: Bekerja dengan Amazon EBS

Lab ini membahas Amazon Elastic Block Store (EBS), penyimpanan blok untuk instance EC2. Saya membuat volume baru, memasangnya ke server, memformatnya, membuat snapshot sebagai cadangan, lalu memulihkan data dari snapshot ke volume baru.

**Hasil: skor 25/25** (6 task, semua penuh).

## Gambaran besar

Analogi yang saya pakai: volume EBS itu seperti flashdisk yang dicolok ke server lewat jaringan. Snapshot adalah foto cadangan isi flashdisk itu, dan dari foto tersebut saya bisa "mencetak" flashdisk baru dengan isi yang sama.

![Arsitektur Lab EBS](diagram/arsitektur-ebs.svg)

Cara membaca diagram: kotak putus-putus adalah satu Availability Zone (AZ). Instance dan semua volume harus ada di AZ yang sama. Dari My Volume dibuat snapshot (Task 5), lalu snapshot dipulihkan menjadi Restored Volume (Task 6).

## Konsep inti

- **EBS volume** adalah disk jaringan yang umurnya terpisah dari instance. Volume berupa block device mentah, jadi harus diberi sistem file dulu sebelum bisa menyimpan file.
- **Attach vs mount.** Attach adalah urusan AWS (volume dicolokkan ke instance). Mount adalah urusan sistem operasi (disk dipasang ke sebuah folder). Keduanya perlu dilakukan.
- **Availability Zone.** Volume hidup di satu AZ dan hanya bisa dipasang ke instance di AZ yang sama. EBS direplikasi otomatis di dalam satu AZ saja.
- **Snapshot** adalah cadangan point-in-time yang disimpan di S3 dan hanya menyalin blok yang terpakai. Dari snapshot bisa dibuat volume baru, bahkan di AZ lain.
- **/etc/fstab** berisi daftar disk yang dipasang otomatis saat server menyala.
- **Session Manager** dipakai untuk masuk ke server lewat konsol AWS dengan autentikasi IAM, tanpa membuka port SSH dan tanpa file kunci.

## Ringkasan langkah

### Task 1: Membuat volume

Saya mencatat AZ instance Lab (us-east-1a), lalu membuat volume gp2 berukuran 1 GiB di AZ yang sama dengan tag `Name = My Volume`. Status volume berubah dari Creating menjadi Available.

<img src="screenshots/01-ebs-task1-instance-lab-az.png" width="600">
<img src="screenshots/03-ebs-task1-form-create-volume.png" width="600">
<img src="screenshots/04-ebs-task1-my-volume-available.png" width="600">

### Task 2: Memasang volume ke instance

Volume dipasang ke instance Lab dengan device name `/dev/sdb`. Statusnya menjadi In-use.

<img src="screenshots/05-ebs-task2-form-attach-sdb.png" width="600">
<img src="screenshots/06-ebs-task2-attach-berhasil.png" width="600">

### Task 3: Masuk ke instance

Saya menunggu status check instance menjadi 2/2, lalu masuk lewat Session Manager dan berpindah ke user `ec2-user`.

<img src="screenshots/07-ebs-task3-status-check-2of2.png" width="600">
<img src="screenshots/08-ebs-task3-connect-session-manager.png" width="600">
<img src="screenshots/09-ebs-task3-terminal-ec2-user.png" width="600">

### Task 4: Membuat sistem file dan mount

Saya memformat volume dengan ext3, membuat folder `/mnt/data-store`, lalu mount volume ke folder itu. Satu baris ditambahkan ke `/etc/fstab` agar mount otomatis saat boot. Setelah itu saya menulis `file.txt` sebagai data uji.

<img src="screenshots/10-ebs-task4-df-sebelum.png" width="600">
<img src="screenshots/11-ebs-task4-mkfs-mkdir-mount.png" width="600">
<img src="screenshots/12-ebs-task4-fstab.png" width="600">
<img src="screenshots/13-ebs-task4-df-sesudah.png" width="600">
<img src="screenshots/14-ebs-task4-file-txt.png" width="600">

### Task 5: Membuat snapshot

Dari My Volume saya membuat snapshot dengan tag `Name = My Snapshot` dan menunggu statusnya Completed. Setelah itu `file.txt` saya hapus dari volume asli untuk menguji apakah cadangan benar-benar berguna.

<img src="screenshots/15-ebs-task5-form-create-snapshot.png" width="600">
<img src="screenshots/16-ebs-task5-snapshot-dibuat.png" width="600">
<img src="screenshots/17-ebs-task5-snapshot-completed.png" width="600">
<img src="screenshots/18-ebs-task5-hapus-file.png" width="600">

### Task 6: Memulihkan dari snapshot

Dari My Snapshot saya membuat volume baru di AZ yang sama (tag `Name = Restored Volume`), memasangnya sebagai `/dev/sdc`, lalu mount ke `/mnt/data-store2`. Isi folder itu menampilkan `file.txt` kembali, jadi data berhasil dipulihkan.

<img src="screenshots/19-ebs-task6-form-restore-volume.png" width="600">
<img src="screenshots/20-ebs-task6-form-restore-tag.png" width="600">
<img src="screenshots/21-ebs-task6-restored-volume-dibuat.png" width="600">
<img src="screenshots/22-ebs-task6-form-attach-sdc.png" width="600">
<img src="screenshots/23-ebs-task6-mount-file-pulih.png" width="600">

### Hasil akhir

<img src="screenshots/24-ebs-hasil-tiga-volume-in-use.png" width="600">
<img src="screenshots/25-ebs-hasil-df-dua-volume.png" width="600">
<img src="screenshots/26-ebs-hasil-semua-perintah.png" width="600">
<img src="screenshots/27-ebs-nilai-25-25.png" width="600">

## Konfigurasi penting

| Resource | Nilai |
|---|---|
| Volume baru | My Volume, gp2, 1 GiB, /dev/sdb, mount /mnt/data-store |
| Snapshot | My Snapshot (sekitar 53 MiB tersimpan dari volume 1 GiB) |
| Volume restore | Restored Volume, 1 GiB, /dev/sdc, mount /mnt/data-store2 |
| AZ | us-east-1a, sama dengan instance Lab |
| Akses server | Session Manager, tanpa SSH |

Detail lengkapnya ada di folder [artefak](artefak/).

## Catatan dan hal yang saya temui

- **Nama device berubah.** Saya memilih `/dev/sdb` di konsol, tetapi di dalam Linux disk itu terbaca sebagai `/dev/xvdb`. Keduanya volume yang sama, karena kernel Linux memberi nama sendiri.
- **Folder `lost+found`.** Setelah file dihapus, `ls` tetap menampilkan folder ini. Itu folder bawaan ext3, bukan sisa file.
- **Pesan error merah saat restore.** Form pembuatan volume dari snapshot menampilkan pesan "not authorized" untuk fitur Fast Snapshot Restore. Itu pembatasan lingkungan lab (service control policy). Fitur tersebut tidak dipakai, dan pembuatan volume tetap berhasil.
- **Tipe volume restore.** Form restore memakai gp3 secara bawaan, sedangkan volume pertama gp2 sesuai instruksi lab. Ini tidak memengaruhi hasil.
- **Jangan format ulang volume restore.** Volume dari snapshot sudah membawa sistem file dan datanya. Menjalankan `mkfs` lagi akan menghapus semuanya.

## Keamanan dan biaya

- Volume tidak dienkripsi di lab ini. Di sistem nyata, enkripsi EBS sebaiknya diaktifkan untuk data penting.
- Volume ditagih per GB selama masih ada, dipakai atau tidak, dan snapshot ditagih per GB yang tersimpan. Volume dan snapshot yang tidak terpakai sebaiknya dihapus.
- Perintah `mkfs` menghapus isi disk. Selalu pastikan nama device benar sebelum menjalankannya.
- Masuk lewat Session Manager lebih aman daripada SSH biasa karena tidak ada port masuk yang dibuka dan akses diatur lewat IAM.

## Yang saya pelajari

- Urutan kerja disk baru di cloud: buat, attach, format, mount. Ada dua sisi (AWS dan sistem operasi) yang harus sama-sama beres.
- Snapshot melindungi dari file yang terhapus dan memungkinkan pemindahan data ke AZ lain, sesuatu yang tidak bisa dilakukan replikasi bawaan EBS.
- Pentingnya AZ: kesalahan memilih AZ adalah penyebab paling umum volume tidak bisa dipasang.

## Isi folder

```
06-ebs/
  README.md
  diagram/        diagram arsitektur
  screenshots/    bukti pengerjaan (sudah disamarkan)
  artefak/        perintah terminal, konfigurasi, dan output penting
```
