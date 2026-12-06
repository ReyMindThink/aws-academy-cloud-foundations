# Hasil uji akses (Task 3)

Semua pengujian dilakukan di region US East (N. Virginia).

| User | Group | Aksi yang dicoba | Hasil |
|---|---|---|---|
| user-1 | S3-Support | Buka bucket S3 | Berhasil (bucket kosong) |
| user-1 | S3-Support | Buka daftar instance EC2 | Ditolak, tidak ada policy yang mengizinkan `ec2:DescribeInstances` |
| user-2 | EC2-Support | Lihat instance LabHost | Berhasil |
| user-2 | EC2-Support | Stop instance LabHost | Ditolak, tidak ada policy yang mengizinkan `ec2:StopInstances` |
| user-2 | EC2-Support | Buka daftar bucket S3 | Ditolak, tidak punya izin list bucket |
| user-3 | EC2-Admin | Stop instance LabHost | Berhasil, status berubah menjadi Stopping |

## Catatan kesalahan yang sempat terjadi

Saat pertama kali login sebagai user-2 dan user-3, konsol terbuka di region Asia Pacific (Sydney). Di sana semua aksi EC2 ditolak, termasuk untuk user-3, dengan pesan "explicit deny in a service control policy". Penyebabnya aturan tingkat akun lab, bukan izin group. Setelah region diganti ke N. Virginia, hasilnya sesuai rencana.
