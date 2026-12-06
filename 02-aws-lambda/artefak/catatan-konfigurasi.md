# Catatan konfigurasi: AWS Lambda (myStopinator)

## Fungsi Lambda
| Item | Nilai |
|---|---|
| Nama fungsi | `myStopinator` |
| Cara membuat | Author from scratch |
| Runtime | Python 3.11 |
| Execution role | Existing role: `myStopinatorRole` (lewat toggle Custom execution role) |
| Region | `us-east-1` (N. Virginia) |
| Handler | `lambda_function.lambda_handler` |

## Trigger EventBridge
| Item | Nilai |
|---|---|
| Rule | Create a new rule |
| Rule name | `everyMinute` |
| Rule type | Schedule expression |
| Schedule expression | `rate(1 minute)` |
| Status rule | ENABLED |

## Target
- Instance bernama `instance1` (t2.micro, us-east-1a), dihentikan lewat `stop_instances`.
- Instance `Bastion Host` tidak ikut berhenti karena ID-nya tidak ada di kode.

## Kode
Lihat `lambda_function.py` di folder ini. ID instance diganti placeholder.

## Hasil
- Invocations di tab Monitor: 15 pemanggilan, Errors 0, success rate 100%.
- `instance1` berubah Running, Stopping, lalu Stopped tanpa tindakan manual.
- Setelah dinyalakan manual, instance dihentikan lagi dalam sekitar satu menit.
- Skor lab: 20/20.

## Catatan error
- Error `iam:CreateRole`: muncul bila fungsi dibuat tanpa mengaktifkan Custom execution role, karena Lambda mencoba membuat role baru dan izin itu tidak diberikan di lab.
