# Konfigurasi lab 6

Region: us-east-1 (N. Virginia). Lab VPC: 10.0.0.0/16.

## Jaringan

| Subnet | CIDR | AZ | Keterangan |
|---|---|---|---|
| Public Subnet 1 | 10.0.0.0/24 | us-east-1a | NAT gateway, node ALB |
| Public Subnet 2 | 10.0.2.0/24 | us-east-1b | node ALB |
| Private Subnet 1 | 10.0.1.0/24 | us-east-1a | Lab Instance |
| Private Subnet 2 | 10.0.3.0/24 | us-east-1b | Lab Instance |

## Resource yang dibuat

| Resource | Nilai |
|---|---|
| AMI | nama `WebServerAMI`, deskripsi `Lab AMI for Web Server`, dibuat dari Web Server 1 |
| Target group | `LabGroup`, tipe Instances, HTTP:80, IPv4, Lab VPC, health check HTTP path `/` |
| Load balancer | `LabELB`, Application, internet-facing, IPv4 |
| Subnet ALB | Public Subnet 1 dan Public Subnet 2 |
| Security group ALB | Web Security Group (default security group dihapus) |
| Listener | HTTP:80, forward ke `LabGroup` |
| Launch template | `LabConfig`, `WebServerAMI`, `t2.micro`, key pair `vockey`, Web Security Group, detailed CloudWatch monitoring Enable |
| Auto Scaling group | `Lab Auto Scaling Group`, Private Subnet 1 dan 2, attach ke `LabGroup`, group metrics collection aktif |
| Kapasitas | min 2, desired 2, max 6 |
| Scaling policy | `LabScalingPolicy`, target tracking, Average CPU utilization, target 60 |
| Tag | `Name` = `Lab Instance` (diteruskan ke instance) |

## Health check target group (dari halaman review)

| Parameter | Nilai |
|---|---|
| Protokol dan path | HTTP, `/` |
| Port | traffic-port |
| Interval | 30 detik |
| Timeout | 5 detik |
| Healthy threshold | 5 |
| Unhealthy threshold | 2 |
| Success code | 200 |
