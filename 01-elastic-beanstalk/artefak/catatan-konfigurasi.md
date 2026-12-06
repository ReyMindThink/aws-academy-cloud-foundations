# Catatan konfigurasi - Lab 01 Elastic Beanstalk

Nilai di bawah saya catat dari halaman konsol selama lab berjalan (6 Desember 2026, region `us-east-1`). Lab ini tidak memakai perintah CLI maupun skrip, jadi artefaknya berupa catatan konfigurasi.

## Environment

| Item | Nilai |
|------|-------|
| Platform | Tomcat 9 with Corretto 11 running on 64bit Amazon Linux 2023 |
| Versi platform | 5.15.5 |
| Status platform | Supported |
| Tier | Web server environment |
| Tipe environment | Load balanced |
| Aplikasi yang di-deploy | `tomcat.zip` (sample, 8,61 KB) |
| Version label | berakhiran `-8` |
| Kebijakan deploy | AllAtOnce, 2 instance |

## Scaling dan compute

| Item | Nilai |
|------|-------|
| Instance minimum | 2 |
| Instance maksimum | 6 |
| Komposisi fleet | On-Demand Instances |
| Arsitektur | x86_64 |
| Tipe instance | t3.micro, t3.small |
| Instance yang berjalan | 2 x t3.micro (`us-east-1a` dan `us-east-1c`) |
| Metrik | NetworkOut |
| Statistik | Average |
| Satuan | Bytes |
| Periode | 5 |
| Breach duration | 5 |
| Upper threshold | 6000000 |
| Lower threshold | 2000000 |
| Scale up increment | 1 |
| Scale down increment | -1 |
| Scaling cooldown | 360 |

## Networking dan load balancer

| Item | Nilai |
|------|-------|
| Tipe load balancer | Classic |
| Visibility | public |
| Availability Zone load balancer | `us-east-1a`, `us-east-1b`, `us-east-1c` |
| Listener | HTTP 80 ke HTTP 80 |
| Cross-zone load balancing | Disabled |
| Connection draining | Disabled (timeout 20 detik) |
| Health check timeout | 5 detik |
| Health check interval | 10 detik |
| Healthy threshold | 3 |
| Unhealthy threshold | 5 |
| Target instance | 2, keduanya In-service |

## Security group instance

| Item | Nilai |
|------|-------|
| Aturan inbound | 1 aturan |
| Tipe, protokol, port | HTTP, TCP, 80 |
| Sumber | security group milik load balancer |

## Monitoring

| Item | Nilai |
|------|-------|
| Interval metrik | 5 menit |
| Alarm CloudWatch | dua alarm (batas atas dan bawah) dibuat otomatis oleh Beanstalk |

## Garis waktu deploy (WIB)

| Waktu | Kejadian |
|-------|----------|
| 11:46 | Update environment dimulai |
| 11:47 | Deploy versi baru ke 2 instance (AllAtOnce) |
| 11:48 | Versi aplikasi baru terpasang, update environment selesai |
| 11:49 | Health kembali dari Info ke Ok |

## Hasil penilaian

| Task | Skor |
|------|------|
| Task 1 - Beanstalk console accessed | 5/5 |
| Task 2 - App deployed | 15/15 |
| Task 3 - EC2 console accessed | 5/5 |
| Total | 25/25 |
