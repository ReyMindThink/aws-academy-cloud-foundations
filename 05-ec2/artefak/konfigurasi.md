# Catatan konfigurasi - Lab 3 (Pengantar Amazon EC2)

Region: N. Virginia (us-east-1). Semua dikerjakan lewat AWS Management Console.

## Peluncuran instance (Task 1)

| Item | Nilai |
|---|---|
| Name (tag) | `Web Server` |
| AMI | Amazon Linux 2023 (default Quick Start) |
| Instance type | `t2.micro` |
| Key pair | `vockey` (tidak dipakai untuk login di lab ini) |
| VPC | `Lab VPC` (10.0.0.0/16) |
| Subnet | `PublicSubnet1` (10.0.1.0/28, us-east-1a) |
| Auto-assign public IP | Enable |
| Security group | `Web Server security group` (deskripsi: `Security group for my web server`) |
| Inbound rule saat launch | tidak ada (rule SSH bawaan dihapus) |
| Storage | 8 GiB gp3 (root volume, default) |
| Termination protection | Enable |
| User data | lihat `user-data.sh` |

## Perubahan selama lab

| Task | Perubahan | Sebelum | Sesudah |
|---|---|---|---|
| 3 | Inbound rule security group | kosong | HTTP / TCP / 80 / 0.0.0.0/0 |
| 4 | Instance type | t2.micro (1 GiB RAM) | t2.small (2 GiB RAM) |
| 4 | Ukuran root volume | 8 GiB | 10 GiB |
| 4 | Stop protection | Disabled | Enabled |
| 6 | Stop protection | Enabled | Disabled |

Status akhir: instance Stopped, t2.small, volume 10 GiB, termination protection Enabled, stop protection Disabled.

## Pesan error yang dipakai untuk membuktikan stop protection (Task 6)

```
Failed to stop the instance <instance-id>
The instance '<instance-id>' may not be stopped. Modify its 'disableApiStop' instance attribute and try again.
```

## Koreksi yang sempat saya lakukan

| Masalah | Penyebab | Perbaikan |
|---|---|---|
| Termination protection belum aktif setelah launch | Opsi di Advanced details tidak sempat aktif | Actions > Instance settings > Change termination protection > Enable |
| Nama security group tertulis `Web Server`, bukan `Web Server security group` | Salah isi nama di form launch | Nama tidak bisa diedit, jadi buat security group baru lalu ganti lewat Actions > Security > Change security groups |
| Stop masih gagal setelah "mematikan" stop protection | Kotak Enable masih tercentang saat Save | Hilangkan centang Enable, lalu Save |

## Quota yang diamati (Task 5)

Running On-Demand Standard (A, C, D, H, I, M, R, T, Z) instances: applied quota 256 vCPU, default AWS 5 vCPU. Keluarga G/VT, P, X, dan High Memory punya batas 0 di akun lab ini.
