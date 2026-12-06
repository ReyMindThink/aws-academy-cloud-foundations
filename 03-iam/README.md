# Lab 1 - Pengenalan AWS IAM

Catatan praktikum AWS Academy Cloud Foundations, Desember 2026.
**Hasil: skor 40/40.**

## Tujuan

Memahami cara AWS IAM mengatur siapa boleh melakukan apa. Di lab ini saya memeriksa user dan group yang sudah disediakan, memasangkan user ke group sesuai pekerjaannya, lalu membuktikan lewat login bahwa izin dari group benar-benar bekerja.

## Gambaran besar

![Diagram arsitektur IAM](diagram/arsitektur-iam.svg)

Analogi yang saya pakai: IAM seperti sistem kartu akses kantor. User adalah karyawan, group adalah departemen, dan policy adalah aturan ruangan mana yang boleh dimasuki departemen itu. Karyawan baru cukup dimasukkan ke departemen yang tepat, izinnya ikut.

| User | Group | Policy | Izin |
|---|---|---|---|
| user-1 | S3-Support | AmazonS3ReadOnlyAccess (managed) | Lihat dan baca S3 |
| user-2 | EC2-Support | AmazonEC2ReadOnlyAccess (managed) | Hanya lihat EC2 |
| user-3 | EC2-Admin | EC2-Admin-Policy (inline) | Lihat, Start, dan Stop EC2 |

## Ringkasan langkah

**Task 1 - Menjelajah user dan group.** Ketiga user awalnya tidak punya izin dan bukan anggota group mana pun. Saya memeriksa isi policy tiap group. Dua group memakai managed policy (dibuat AWS), sedangkan EC2-Admin memakai inline policy yang hanya berlaku untuk group itu.

![Daftar user di awal](screenshots/02-iam-users-awal.png)
![Inline policy EC2-Admin](screenshots/08-grup-ec2-admin-inline-policy.png)

**Task 2 - Memasukkan user ke group.** user-1 ke S3-Support, user-2 ke EC2-Support, dan user-3 ke EC2-Admin. Setelah itu tiap group berisi satu user.

![Ringkasan user group](screenshots/12-task2-user-groups-ringkasan.png)

**Task 3 - Menguji izin.** Saya login sebagai tiap user lewat sign-in URL IAM di jendela Incognito, lalu mencoba aksi yang boleh dan tidak boleh. Hasil lengkap ada di [artefak/hasil-uji-akses.md](artefak/hasil-uji-akses.md).

![user-1 ditolak di EC2](screenshots/14-task3-user1-ec2-ditolak.png)
![user-2 gagal Stop instance](screenshots/17-task3-user2-stop-gagal.png)
![user-3 berhasil Stop instance](screenshots/19-task3-user3-stop-berhasil.png)

## Konfigurasi penting

- Region pengujian: US East (N. Virginia).
- Inline policy EC2-Admin: [artefak/ec2-admin-inline-policy.json](artefak/ec2-admin-inline-policy.json).
- Statement policy punya tiga bagian utama: `Effect` (Allow atau Deny), `Action` (aksi API), dan `Resource` (objek yang dicakup, `*` berarti semua).

## Hasil

Semua tugas mendapat nilai penuh. Satu pemeriksaan (user-3 melakukan Stop) awalnya 0 karena saya menekan Submit terlalu cepat. Penilaian otomatis butuh jeda sekitar 5 menit, jadi setelah Submit ulang nilainya menjadi 40/40.

![Skor lab](screenshots/20-skor-lab.png)

## Pelajaran

1. **Least privilege.** Beri izin sekecil mungkin yang dibutuhkan pekerjaan. Itu sebabnya ada group yang hanya bisa melihat dan group yang boleh mengubah.
2. **Default deny.** Tanpa izin yang jelas, akses ditolak. User yang belum punya group tidak bisa melakukan apa pun.
3. **Kelola izin lewat group, bukan per orang.** Lebih rapi dan mudah diubah.
4. **Managed vs inline policy.** Managed policy bisa dipakai banyak group dan ikut berubah saat diperbarui. Inline policy hanya untuk satu group atau user.
5. **Explicit deny selalu menang.** Saat saya sempat login di region Sydney, semua aksi EC2 ditolak oleh aturan tingkat akun (service control policy), walaupun user-3 punya izin admin.
6. **Pesan error membantu diagnosis.** "No identity-based policy allows" berarti izin IAM tidak ada, sedangkan "explicit deny in a service control policy" berarti ada larangan dari tingkat akun.

## Catatan keamanan

Semua screenshot sudah disamarkan (account ID, email, access key, ARN, dan alamat IP ditutup). Tidak ada kredensial di folder ini.

## Struktur folder

```
03-iam/
  README.md
  diagram/arsitektur-iam.svg
  artefak/ec2-admin-inline-policy.json
  artefak/hasil-uji-akses.md
  screenshots/   (20 gambar bukti)
```
