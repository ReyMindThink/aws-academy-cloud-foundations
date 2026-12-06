# Catatan konfigurasi Lab 2

Wilayah: us-east-1 (N. Virginia)

## VPC (dibuat lewat wizard "VPC and more")

| Item | Nilai |
|---|---|
| Nama | lab-vpc |
| IPv4 CIDR | 10.0.0.0/16 |
| IPv6 | tidak dipakai |
| DNS hostnames / DNS resolution | aktif / aktif |
| Jumlah AZ awal | 1 |
| NAT gateway | 1 buah, mode Zonal (In 1 AZ) |
| VPC endpoint | None |

## Subnet

| Nama | AZ | CIDR | Route table |
|---|---|---|---|
| lab-subnet-public1-us-east-1a | us-east-1a | 10.0.0.0/24 | lab-rtb-public |
| lab-subnet-private1-us-east-1a | us-east-1a | 10.0.1.0/24 | lab-rtb-private1-us-east-1a |
| lab-subnet-public2 | us-east-1b | 10.0.2.0/24 | lab-rtb-public |
| lab-subnet-private2 | us-east-1b | 10.0.3.0/24 | lab-rtb-private1-us-east-1a |

## Route table

| Route table | Destination | Target |
|---|---|---|
| lab-rtb-public | 10.0.0.0/16 | local |
| lab-rtb-public | 0.0.0.0/0 | lab-igw (Internet gateway) |
| lab-rtb-private1-us-east-1a | 10.0.0.0/16 | local |
| lab-rtb-private1-us-east-1a | 0.0.0.0/0 | lab-nat-public1-us-east-1a (NAT gateway) |

Main route table hanya berisi rute local dan tidak punya subnet yang diasosiasikan.

## Security group

| Item | Nilai |
|---|---|
| Nama | Web Security Group |
| Deskripsi | Enable HTTP access |
| VPC | lab-vpc |
| Inbound | HTTP, TCP 80, sumber 0.0.0.0/0 (Anywhere-IPv4), deskripsi "Permit web requests" |
| Outbound | All traffic ke 0.0.0.0/0 (default) |

## EC2 instance

| Item | Nilai |
|---|---|
| Nama | Web Server 1 |
| AMI | Amazon Linux 2023 |
| Tipe | t2.micro |
| Key pair | vockey |
| VPC / subnet | lab-vpc / lab-subnet-public2 |
| Auto-assign public IP | Enable |
| Security group | Web Security Group |
| Storage | 8 GiB gp3 (default) |
| Metadata version | IMDSv2 wajib (default) |
| User data | lihat user-data.sh |

## Hasil penilaian

Skor akhir 30/30 (Task 1, 2a, 2b, 3, 4a, 4b masing-masing 5/5).
