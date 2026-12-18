# Inventaris Laboratorium

Aplikasi inventaris sederhana menggunakan PHP 8.1+, MySQL, PDO, dan skema dari `database_inventaris_laboratorium.sql`.

## Menjalankan aplikasi

1. Pastikan PHP dengan ekstensi `pdo_mysql` dan MySQL/MariaDB sudah berjalan (misalnya melalui XAMPP).
2. Buka phpMyAdmin, pilih **Import**, lalu impor `database_inventaris_laboratorium.sql`.
   - Impor ini membuat database `db_inventaris_laboratorium` dan mengisi contoh data.
   - **Peringatan:** SQL sumber berisi perintah `DROP TABLE IF EXISTS`; impor ulang pada database yang sudah berisi data akan menghapus tabel-tabel tersebut beserta datanya.
3. Jika kredensial MySQL Anda berbeda dari bawaan XAMPP, sesuaikan `DB_HOST`, `DB_NAME`, `DB_USER`, dan `DB_PASS` di `config.php`.
4. Jalankan server dari folder proyek:

   ```sh
   php -S localhost:8000
   ```

5. Buka `http://localhost:8000`.

## Akun demo

- Halaman publik: langsung buka katalog, tidak perlu login.
- Admin: buka **Masuk Admin** atau `http://localhost:8000/login.php`.
- Username: `admin1`
- Password: `admin123`

Untuk pemakaian nyata, ganti `password_hash` admin melalui PHP `password_hash()` dan perbarui nilainya di tabel `admin_laboratorium`. Data admin contoh lainnya pada SQL sumber menggunakan hash placeholder dan tidak dapat digunakan untuk login.

## Fitur

- Katalog publik inventaris, pencarian, dan filter kategori.
- Login khusus admin dan logout.
- Admin dapat menambah, mengedit, dan menghapus barang.
- Penghapusan barang akan menghapus detail dan riwayat yang khusus terkait dengan barang tersebut dalam satu transaksi; header pengadaan dan pemeriksaan tetap disimpan. Konfirmasi sebelum menghapus karena detail terkait tidak dapat dipulihkan.
- Form memvalidasi kecocokan subkategori dengan kategori dan model dengan merek.
