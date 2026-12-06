#!/bin/bash
# Perintah yang dijalankan di instance Lab lewat Session Manager (Amazon Linux).
# Disusun sesuai urutan task. Dicatat sebagai dokumentasi, bukan untuk dijalankan sekaligus.

# Task 3: masuk sebagai user standar
sudo su -l ec2-user

# Task 4: cek disk sebelum volume baru dipakai
df -h

# Buat sistem file ext3 di volume baru (menghapus isi disk, aman karena volume masih kosong)
sudo mkfs -t ext3 /dev/sdb

# Buat folder tempat disk dipasang, lalu mount
sudo mkdir /mnt/data-store
sudo mount /dev/sdb /mnt/data-store

# Supaya otomatis terpasang saat instance menyala (jalankan sekali saja, -a berarti menambah baris)
echo "/dev/sdb   /mnt/data-store ext3 defaults,noatime 1 2" | sudo tee -a /etc/fstab
cat /etc/fstab

# Cek disk sesudah mount (muncul sebagai xvdb)
df -h

# Tulis file uji ke volume, lalu baca kembali
sudo sh -c "echo some text has been written > /mnt/data-store/file.txt"
cat /mnt/data-store/file.txt

# Task 5: setelah snapshot berstatus Completed, hapus file untuk menguji pemulihan
sudo rm /mnt/data-store/file.txt
ls /mnt/data-store/

# Task 6: pasang volume hasil restore (sudah berisi sistem file, jangan diformat lagi)
sudo mkdir /mnt/data-store2
sudo mount /dev/sdc /mnt/data-store2
ls /mnt/data-store2/
