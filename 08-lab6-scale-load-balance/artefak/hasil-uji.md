# Hasil uji lab 6

## Verifikasi load balancing
- Dua `Lab Instance` diluncurkan Auto Scaling, satu di us-east-1a dan satu di us-east-1b.
- Keduanya berstatus Healthy di target group `LabGroup`.
- Aplikasi terbuka lewat DNS name ALB dan menampilkan ID instance, AZ, dan CPU load (awalnya 0%).

## Uji auto scaling (waktu dalam UTC, 6 Desember 2026)

| Waktu | Kejadian |
|---|---|
| 16:39 | AlarmLow dibuat, status Insufficient data |
| 16:40 | AlarmHigh dibuat, status OK |
| sekitar 16:45 | Load Test dijalankan, CPU load aplikasi 100% |
| 16:48 | AlarmLow berubah ke OK |
| 16:50 | AlarmHigh berubah ke In alarm (CPUUtilization > 60 selama 3 datapoint) |
| setelah itu | Jumlah Lab Instance bertambah dari 2 menjadi 4 (satu per AZ) |

Kondisi alarm yang teramati:
- AlarmHigh: `CPUUtilization > 60 for 3 datapoints`
- AlarmLow: `CPUUtilization < 54 for 15 datapoints` (terlihat `< 45` pada pengamatan berikutnya)

## Penutupan
- Web Server 1 di-terminate (status Shutting-down).
- Submit lab: skor 35/35 (Task 1, 2, 3a, 3b, 4, 5, dan 6 masing-masing 5/5).
