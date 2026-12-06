#!/bin/bash
# User data untuk Web Server 1 (dijalankan sebagai root saat boot pertama)

# Pasang Apache, PHP, dan MariaDB client/server
dnf install -y httpd wget php mariadb105-server

# Unduh aplikasi PHP contoh dari lab lalu taruh di folder web
wget https://aws-tc-largeobjects.s3.us-west-2.amazonaws.com/CUR-TF-100-ACCLFO-2/2-lab2-vpc/s3/lab-app.zip
unzip lab-app.zip -d /var/www/html/

# Aktifkan Apache otomatis saat boot, lalu jalankan sekarang
chkconfig httpd on
service httpd start
