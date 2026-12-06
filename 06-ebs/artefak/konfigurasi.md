# Konfigurasi resource Lab EBS

## Volume dan snapshot yang dibuat

| Resource | Nama (tag Name) | Tipe | Ukuran | Device | Titik mount |
|---|---|---|---|---|---|
| Volume baru | My Volume | gp2 | 1 GiB | /dev/sdb (terbaca xvdb) | /mnt/data-store |
| Snapshot | My Snapshot | - | 53 MiB tersimpan (volume 1 GiB) | - | - |
| Volume hasil restore | Restored Volume | gp3 (bawaan form) | 1 GiB | /dev/sdc (terbaca xvdc) | /mnt/data-store2 |
| Volume root bawaan lab | (tanpa nama) | gp3 | 8 GiB | /dev/xvda1 | / |

Semua resource berada di Availability Zone us-east-1a, sama dengan instance Lab (t2.micro).

## Baris /etc/fstab yang ditambahkan

```
/dev/sdb   /mnt/data-store ext3 defaults,noatime 1 2
```

Arti kolomnya: perangkat, titik mount, jenis sistem file, opsi mount, dump (1), urutan fsck (2).

## Catatan tambahan

- File uji berisi satu baris teks: `some text has been written`.
- Folder `lost+found` muncul otomatis di setiap volume ext3, jadi bukan tanda error.
- Akses ke instance memakai Session Manager (peran IAM LabInstanceRole), tanpa SSH dan tanpa file kunci.
