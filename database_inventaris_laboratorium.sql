-- Basis Data Sistem Informasi Pengelolaan Inventaris Laboratorium
-- Dibuat berdasarkan daftar 32 entitas + 2 relasi M:N pada proposal.
-- Jalankan satu kali melalui phpMyAdmin > Import.
-- Seluruh tabel menggunakan InnoDB agar foreign key dapat diterapkan.

CREATE DATABASE IF NOT EXISTS db_inventaris_laboratorium
 CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE db_inventaris_laboratorium;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS perawatan_suku_cadang;
DROP TABLE IF EXISTS barang_komponen;
DROP TABLE IF EXISTS riwayat_status;
DROP TABLE IF EXISTS mutasi_barang;
DROP TABLE IF EXISTS foto_barang;
DROP TABLE IF EXISTS dokumen_barang;
DROP TABLE IF EXISTS garansi;
DROP TABLE IF EXISTS perawatan;
DROP TABLE IF EXISTS kerusakan;
DROP TABLE IF EXISTS detail_pemeriksaan;
DROP TABLE IF EXISTS pemeriksaan;
DROP TABLE IF EXISTS detail_pengadaan;
DROP TABLE IF EXISTS pengadaan;
DROP TABLE IF EXISTS barang;
DROP TABLE IF EXISTS pengguna_umum;
DROP TABLE IF EXISTS komponen;
DROP TABLE IF EXISTS suku_cadang;
DROP TABLE IF EXISTS vendor_service;
DROP TABLE IF EXISTS jenis_perawatan;
DROP TABLE IF EXISTS tingkat_kerusakan;
DROP TABLE IF EXISTS jenis_kerusakan;
DROP TABLE IF EXISTS status_barang;
DROP TABLE IF EXISTS kondisi_barang;
DROP TABLE IF EXISTS supplier;
DROP TABLE IF EXISTS sumber_dana;
DROP TABLE IF EXISTS spesifikasi_barang;
DROP TABLE IF EXISTS model_barang;
DROP TABLE IF EXISTS merek;
DROP TABLE IF EXISTS subkategori_barang;
DROP TABLE IF EXISTS kategori_barang;
DROP TABLE IF EXISTS lokasi_penyimpanan;
DROP TABLE IF EXISTS ruangan;
DROP TABLE IF EXISTS laboratorium;
DROP TABLE IF EXISTS admin_laboratorium;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE admin_laboratorium (
 id_admin INT AUTO_INCREMENT PRIMARY KEY,
 nama_admin VARCHAR(100) NOT NULL,
 username VARCHAR(50) NOT NULL UNIQUE,
 password_hash VARCHAR(255) NOT NULL,
 email VARCHAR(100) UNIQUE,
 no_telepon VARCHAR(20)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE laboratorium (
 id_laboratorium INT AUTO_INCREMENT PRIMARY KEY,
 nama_laboratorium VARCHAR(100) NOT NULL,
 kode_laboratorium VARCHAR(20) NOT NULL UNIQUE,
 keterangan TEXT

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE ruangan (
 id_ruangan INT AUTO_INCREMENT PRIMARY KEY,
 id_laboratorium INT NOT NULL,
 nama_ruangan VARCHAR(100) NOT NULL,
 kode_ruangan VARCHAR(20) NOT NULL UNIQUE,
 kapasitas INT DEFAULT 0,
 CONSTRAINT fk_ruangan_lab FOREIGN KEY (id_laboratorium) REFERENCES laboratorium(id_laboratorium)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE lokasi_penyimpanan (
 id_lokasi INT AUTO_INCREMENT PRIMARY KEY,
 id_ruangan INT NOT NULL,
 nama_lokasi VARCHAR(100) NOT NULL,
 keterangan_lokasi TEXT,
 CONSTRAINT fk_lokasi_ruangan FOREIGN KEY (id_ruangan) REFERENCES ruangan(id_ruangan)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE kategori_barang (
 id_kategori INT AUTO_INCREMENT PRIMARY KEY,
 nama_kategori VARCHAR(100) NOT NULL UNIQUE,
 deskripsi TEXT

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE subkategori_barang (
 id_subkategori INT AUTO_INCREMENT PRIMARY KEY,
 id_kategori INT NOT NULL,
 nama_subkategori VARCHAR(100) NOT NULL,
 deskripsi TEXT,
 CONSTRAINT fk_subkategori_kategori FOREIGN KEY (id_kategori) REFERENCES kategori_barang(id_kategori),
 CONSTRAINT uq_subkategori_kategori UNIQUE (id_kategori, nama_subkategori)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE merek (
 id_merek INT AUTO_INCREMENT PRIMARY KEY,
 nama_merek VARCHAR(100) NOT NULL UNIQUE

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE model_barang (
 id_model INT AUTO_INCREMENT PRIMARY KEY,
 id_merek INT NOT NULL,
 nama_model VARCHAR(100) NOT NULL,
 nomor_model VARCHAR(50),
 CONSTRAINT fk_model_merek FOREIGN KEY (id_merek) REFERENCES merek(id_merek)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE spesifikasi_barang (
 id_spesifikasi INT AUTO_INCREMENT PRIMARY KEY,
 prosesor VARCHAR(100),
 ram VARCHAR(50),
 kapasitas_penyimpanan VARCHAR(50),
 ukuran_layar VARCHAR(30),
 keterangan TEXT

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE sumber_dana (
 id_sumber_dana INT AUTO_INCREMENT PRIMARY KEY,
 nama_sumber VARCHAR(100) NOT NULL,
 keterangan TEXT

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE supplier (
 id_supplier INT AUTO_INCREMENT PRIMARY KEY,
 nama_supplier VARCHAR(100) NOT NULL,
 alamat TEXT,
 telepon VARCHAR(20),
 email VARCHAR(100)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE kondisi_barang (
 id_kondisi INT AUTO_INCREMENT PRIMARY KEY,
 nama_kondisi VARCHAR(50) NOT NULL UNIQUE,
 deskripsi TEXT

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE status_barang (
 id_status INT AUTO_INCREMENT PRIMARY KEY,
 nama_status VARCHAR(50) NOT NULL UNIQUE,
 keterangan TEXT

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE jenis_kerusakan (
 id_jenis_kerusakan INT AUTO_INCREMENT PRIMARY KEY,
 nama_jenis VARCHAR(100) NOT NULL,
 deskripsi TEXT

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE tingkat_kerusakan (
 id_tingkat INT AUTO_INCREMENT PRIMARY KEY,
 nama_tingkat VARCHAR(50) NOT NULL,
 keterangan TEXT

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE jenis_perawatan (
 id_jenis_perawatan INT AUTO_INCREMENT PRIMARY KEY,
 nama_jenis_perawatan VARCHAR(100) NOT NULL,
 deskripsi TEXT

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE vendor_service (
 id_vendor INT AUTO_INCREMENT PRIMARY KEY,
 nama_vendor VARCHAR(100) NOT NULL,
 alamat TEXT,
 telepon VARCHAR(20),
 email VARCHAR(100)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE suku_cadang (
 id_suku_cadang INT AUTO_INCREMENT PRIMARY KEY,
 nama_suku_cadang VARCHAR(100) NOT NULL,
 kode_suku_cadang VARCHAR(30) NOT NULL UNIQUE,
 stok INT NOT NULL DEFAULT 0

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE komponen (
 id_komponen INT AUTO_INCREMENT PRIMARY KEY,
 nama_komponen VARCHAR(100) NOT NULL,
 spesifikasi TEXT,
 nomor_seri VARCHAR(50)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE pengguna_umum (
 id_pengguna_umum INT AUTO_INCREMENT PRIMARY KEY,
 nama_pengguna VARCHAR(100) NOT NULL,
 nim_nip VARCHAR(30) NOT NULL UNIQUE,
 email VARCHAR(100),
 password_hash VARCHAR(255) NOT NULL,
 jenis_pengguna ENUM('mahasiswa','dosen') NOT NULL

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE barang (
 id_barang INT AUTO_INCREMENT PRIMARY KEY,
 id_lokasi INT NOT NULL,
 id_kategori INT NOT NULL,
 id_subkategori INT NOT NULL,
 id_merek INT NOT NULL,
 id_model INT NOT NULL,
 id_spesifikasi INT NOT NULL,
 id_kondisi INT NOT NULL,
 id_status INT NOT NULL,
 kode_inventaris VARCHAR(40) NOT NULL UNIQUE,
 nama_barang VARCHAR(120) NOT NULL,
 gambar VARCHAR(255) DEFAULT NULL,
 nomor_seri VARCHAR(80),
 tanggal_perolehan DATE NOT NULL,
 nilai_perolehan DECIMAL(14,2) NOT NULL DEFAULT 0,
 CONSTRAINT fk_barang_lokasi FOREIGN KEY (id_lokasi) REFERENCES lokasi_penyimpanan(id_lokasi),
 CONSTRAINT fk_barang_kategori FOREIGN KEY (id_kategori) REFERENCES kategori_barang(id_kategori),
 CONSTRAINT fk_barang_subkategori FOREIGN KEY (id_subkategori) REFERENCES subkategori_barang(id_subkategori),
 CONSTRAINT fk_barang_merek FOREIGN KEY (id_merek) REFERENCES merek(id_merek),
 CONSTRAINT fk_barang_model FOREIGN KEY (id_model) REFERENCES model_barang(id_model),
 CONSTRAINT fk_barang_spesifikasi FOREIGN KEY (id_spesifikasi) REFERENCES spesifikasi_barang(id_spesifikasi),
 CONSTRAINT fk_barang_kondisi FOREIGN KEY (id_kondisi) REFERENCES kondisi_barang(id_kondisi),
 CONSTRAINT fk_barang_status FOREIGN KEY (id_status) REFERENCES status_barang(id_status)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE pengadaan (
 id_pengadaan INT AUTO_INCREMENT PRIMARY KEY,
 id_supplier INT NOT NULL,
 id_sumber_dana INT NOT NULL,
 id_admin INT NOT NULL,
 nomor_pengadaan VARCHAR(40) NOT NULL UNIQUE,
 tanggal_pengadaan DATE NOT NULL,
 total_biaya DECIMAL(14,2) NOT NULL DEFAULT 0,
 CONSTRAINT fk_pengadaan_supplier FOREIGN KEY (id_supplier) REFERENCES supplier(id_supplier),
 CONSTRAINT fk_pengadaan_sumber FOREIGN KEY (id_sumber_dana) REFERENCES sumber_dana(id_sumber_dana),
 CONSTRAINT fk_pengadaan_admin FOREIGN KEY (id_admin) REFERENCES admin_laboratorium(id_admin)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE detail_pengadaan (
 id_detail_pengadaan INT AUTO_INCREMENT PRIMARY KEY,
 id_pengadaan INT NOT NULL,
 id_barang INT NOT NULL,
 jumlah INT NOT NULL,
 harga_satuan DECIMAL(14,2) NOT NULL,
 subtotal DECIMAL(14,2) NOT NULL,
 CONSTRAINT fk_detail_pengadaan_pengadaan FOREIGN KEY (id_pengadaan) REFERENCES pengadaan(id_pengadaan),
 CONSTRAINT fk_detail_pengadaan_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE pemeriksaan (
 id_pemeriksaan INT AUTO_INCREMENT PRIMARY KEY,
 id_admin INT NOT NULL,
 tanggal_pemeriksaan DATE NOT NULL,
 catatan_umum TEXT,
 CONSTRAINT fk_pemeriksaan_admin FOREIGN KEY (id_admin) REFERENCES admin_laboratorium(id_admin)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE detail_pemeriksaan (
 id_detail_pemeriksaan INT AUTO_INCREMENT PRIMARY KEY,
 id_pemeriksaan INT NOT NULL,
 id_barang INT NOT NULL,
 id_kondisi INT NOT NULL,
 id_status INT NOT NULL,
 hasil_pemeriksaan TEXT,
 catatan TEXT,
 tindakan_lanjutan TEXT,
 CONSTRAINT fk_detail_pemeriksaan_pemeriksaan FOREIGN KEY (id_pemeriksaan) REFERENCES pemeriksaan(id_pemeriksaan),
 CONSTRAINT fk_detail_pemeriksaan_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang),
 CONSTRAINT fk_detail_pemeriksaan_kondisi FOREIGN KEY (id_kondisi) REFERENCES kondisi_barang(id_kondisi),
 CONSTRAINT fk_detail_pemeriksaan_status FOREIGN KEY (id_status) REFERENCES status_barang(id_status)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE kerusakan (
 id_kerusakan INT AUTO_INCREMENT PRIMARY KEY,
 id_barang INT NOT NULL,
 id_jenis_kerusakan INT NOT NULL,
 id_tingkat INT NOT NULL,
 tanggal_ditemukan DATE NOT NULL,
 uraian_kerusakan TEXT,
 status_penanganan VARCHAR(50) NOT NULL,
 CONSTRAINT fk_kerusakan_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang),
 CONSTRAINT fk_kerusakan_jenis FOREIGN KEY (id_jenis_kerusakan) REFERENCES jenis_kerusakan(id_jenis_kerusakan),
 CONSTRAINT fk_kerusakan_tingkat FOREIGN KEY (id_tingkat) REFERENCES tingkat_kerusakan(id_tingkat)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE perawatan (
 id_perawatan INT AUTO_INCREMENT PRIMARY KEY,
 id_barang INT NOT NULL,
 id_kerusakan INT,
 id_jenis_perawatan INT NOT NULL,
 id_vendor INT,
 id_admin INT NOT NULL,
 tanggal_perawatan DATE NOT NULL,
 uraian_tindakan TEXT,
 biaya DECIMAL(14,2) NOT NULL DEFAULT 0,
 CONSTRAINT fk_perawatan_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang),
 CONSTRAINT fk_perawatan_kerusakan FOREIGN KEY (id_kerusakan) REFERENCES kerusakan(id_kerusakan),
 CONSTRAINT fk_perawatan_jenis FOREIGN KEY (id_jenis_perawatan) REFERENCES jenis_perawatan(id_jenis_perawatan),
 CONSTRAINT fk_perawatan_vendor FOREIGN KEY (id_vendor) REFERENCES vendor_service(id_vendor),
 CONSTRAINT fk_perawatan_admin FOREIGN KEY (id_admin) REFERENCES admin_laboratorium(id_admin)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE garansi (
 id_garansi INT AUTO_INCREMENT PRIMARY KEY,
 id_barang INT NOT NULL,
 nomor_garansi VARCHAR(50) NOT NULL,
 tanggal_mulai DATE NOT NULL,
 tanggal_akhir DATE NOT NULL,
 keterangan TEXT,
 CONSTRAINT fk_garansi_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE dokumen_barang (
 id_dokumen INT AUTO_INCREMENT PRIMARY KEY,
 id_barang INT NOT NULL,
 nama_dokumen VARCHAR(120) NOT NULL,
 jenis_dokumen VARCHAR(60) NOT NULL,
 tanggal_dokumen DATE,
 lokasi_file VARCHAR(255),
 CONSTRAINT fk_dokumen_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE foto_barang (
 id_foto INT AUTO_INCREMENT PRIMARY KEY,
 id_barang INT NOT NULL,
 nama_file VARCHAR(150) NOT NULL,
 tanggal_unggah DATE NOT NULL,
 keterangan TEXT,
 CONSTRAINT fk_foto_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE mutasi_barang (
 id_mutasi INT AUTO_INCREMENT PRIMARY KEY,
 id_barang INT NOT NULL,
 id_lokasi_asal INT NOT NULL,
 id_lokasi_tujuan INT NOT NULL,
 id_admin INT NOT NULL,
 tanggal_mutasi DATE NOT NULL,
 alasan_mutasi TEXT,
 keterangan TEXT,
 CONSTRAINT fk_mutasi_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang),
 CONSTRAINT fk_mutasi_lokasi_asal FOREIGN KEY (id_lokasi_asal) REFERENCES lokasi_penyimpanan(id_lokasi),
 CONSTRAINT fk_mutasi_lokasi_tujuan FOREIGN KEY (id_lokasi_tujuan) REFERENCES lokasi_penyimpanan(id_lokasi),
 CONSTRAINT fk_mutasi_admin FOREIGN KEY (id_admin) REFERENCES admin_laboratorium(id_admin)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE riwayat_status (
 id_riwayat_status INT AUTO_INCREMENT PRIMARY KEY,
 id_barang INT NOT NULL,
 id_status INT NOT NULL,
 id_admin INT NOT NULL,
 tanggal_perubahan DATE NOT NULL,
 catatan TEXT,
 CONSTRAINT fk_riwayat_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang),
 CONSTRAINT fk_riwayat_status FOREIGN KEY (id_status) REFERENCES status_barang(id_status),
 CONSTRAINT fk_riwayat_admin FOREIGN KEY (id_admin) REFERENCES admin_laboratorium(id_admin)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE barang_komponen (
 id_barang INT NOT NULL,
 id_komponen INT NOT NULL,
 jumlah INT NOT NULL DEFAULT 1,
 keterangan TEXT,
 PRIMARY KEY (id_barang, id_komponen),
 CONSTRAINT fk_barang_komponen_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang),
 CONSTRAINT fk_barang_komponen_komponen FOREIGN KEY (id_komponen) REFERENCES komponen(id_komponen)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE perawatan_suku_cadang (
 id_perawatan INT NOT NULL,
 id_suku_cadang INT NOT NULL,
 jumlah_digunakan INT NOT NULL DEFAULT 1,
 harga_satuan DECIMAL(14,2) NOT NULL DEFAULT 0,
 PRIMARY KEY (id_perawatan, id_suku_cadang),
 CONSTRAINT fk_perawatan_sukucadang_perawatan FOREIGN KEY (id_perawatan) REFERENCES perawatan(id_perawatan),
 CONSTRAINT fk_perawatan_sukucadang_suku FOREIGN KEY (id_suku_cadang) REFERENCES suku_cadang(id_suku_cadang)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO admin_laboratorium (nama_admin, username, password_hash, email, no_telepon) VALUES
('Admin Laboratorium 1', 'admin1', '$2y$10$q.YehtFysdVwZe5NJuYKX.VB2sBnmkvpsZwBywJxiT5hJgyqYNdVu', 'admin1@kampus.ac.id', '08120000001'),
('Admin Laboratorium 2', 'admin2', 'hash_demo_2', 'admin2@kampus.ac.id', '08120000002'),
('Admin Laboratorium 3', 'admin3', 'hash_demo_3', 'admin3@kampus.ac.id', '08120000003'),
('Admin Laboratorium 4', 'admin4', 'hash_demo_4', 'admin4@kampus.ac.id', '08120000004'),
('Admin Laboratorium 5', 'admin5', 'hash_demo_5', 'admin5@kampus.ac.id', '08120000005'),
('Admin Laboratorium 6', 'admin6', 'hash_demo_6', 'admin6@kampus.ac.id', '08120000006'),
('Admin Laboratorium 7', 'admin7', 'hash_demo_7', 'admin7@kampus.ac.id', '08120000007'),
('Admin Laboratorium 8', 'admin8', 'hash_demo_8', 'admin8@kampus.ac.id', '08120000008'),
('Admin Laboratorium 9', 'admin9', 'hash_demo_9', 'admin9@kampus.ac.id', '08120000009'),
('Admin Laboratorium 10', 'admin10', 'hash_demo_10', 'admin10@kampus.ac.id', '08120000010'),
('Admin Laboratorium 11', 'admin11', 'hash_demo_11', 'admin11@kampus.ac.id', '08120000011'),
('Admin Laboratorium 12', 'admin12', 'hash_demo_12', 'admin12@kampus.ac.id', '08120000012'),
('Admin Laboratorium 13', 'admin13', 'hash_demo_13', 'admin13@kampus.ac.id', '08120000013'),
('Admin Laboratorium 14', 'admin14', 'hash_demo_14', 'admin14@kampus.ac.id', '08120000014'),
('Admin Laboratorium 15', 'admin15', 'hash_demo_15', 'admin15@kampus.ac.id', '08120000015'),
('Admin Laboratorium 16', 'admin16', 'hash_demo_16', 'admin16@kampus.ac.id', '08120000016'),
('Admin Laboratorium 17', 'admin17', 'hash_demo_17', 'admin17@kampus.ac.id', '08120000017'),
('Admin Laboratorium 18', 'admin18', 'hash_demo_18', 'admin18@kampus.ac.id', '08120000018'),
('Admin Laboratorium 19', 'admin19', 'hash_demo_19', 'admin19@kampus.ac.id', '08120000019'),
('Admin Laboratorium 20', 'admin20', 'hash_demo_20', 'admin20@kampus.ac.id', '08120000020');

INSERT INTO laboratorium (nama_laboratorium, kode_laboratorium, keterangan) VALUES
('Laboratorium Komputer 1', 'LAB-001', 'Laboratorium untuk praktikum ke-1'),
('Laboratorium Komputer 2', 'LAB-002', 'Laboratorium untuk praktikum ke-2'),
('Laboratorium Komputer 3', 'LAB-003', 'Laboratorium untuk praktikum ke-3'),
('Laboratorium Komputer 4', 'LAB-004', 'Laboratorium untuk praktikum ke-4'),
('Laboratorium Komputer 5', 'LAB-005', 'Laboratorium untuk praktikum ke-5'),
('Laboratorium Komputer 6', 'LAB-006', 'Laboratorium untuk praktikum ke-6'),
('Laboratorium Komputer 7', 'LAB-007', 'Laboratorium untuk praktikum ke-7'),
('Laboratorium Komputer 8', 'LAB-008', 'Laboratorium untuk praktikum ke-8'),
('Laboratorium Komputer 9', 'LAB-009', 'Laboratorium untuk praktikum ke-9'),
('Laboratorium Komputer 10', 'LAB-010', 'Laboratorium untuk praktikum ke-10'),
('Laboratorium Komputer 11', 'LAB-011', 'Laboratorium untuk praktikum ke-11'),
('Laboratorium Komputer 12', 'LAB-012', 'Laboratorium untuk praktikum ke-12'),
('Laboratorium Komputer 13', 'LAB-013', 'Laboratorium untuk praktikum ke-13'),
('Laboratorium Komputer 14', 'LAB-014', 'Laboratorium untuk praktikum ke-14'),
('Laboratorium Komputer 15', 'LAB-015', 'Laboratorium untuk praktikum ke-15'),
('Laboratorium Komputer 16', 'LAB-016', 'Laboratorium untuk praktikum ke-16'),
('Laboratorium Komputer 17', 'LAB-017', 'Laboratorium untuk praktikum ke-17'),
('Laboratorium Komputer 18', 'LAB-018', 'Laboratorium untuk praktikum ke-18'),
('Laboratorium Komputer 19', 'LAB-019', 'Laboratorium untuk praktikum ke-19'),
('Laboratorium Komputer 20', 'LAB-020', 'Laboratorium untuk praktikum ke-20');

INSERT INTO ruangan (id_laboratorium, nama_ruangan, kode_ruangan, kapasitas) VALUES
(1, 'Ruang Komputer 1', 'RK-001', 21),
(2, 'Ruang Komputer 2', 'RK-002', 22),
(3, 'Ruang Komputer 3', 'RK-003', 23),
(4, 'Ruang Komputer 4', 'RK-004', 24),
(5, 'Ruang Komputer 5', 'RK-005', 25),
(6, 'Ruang Komputer 6', 'RK-006', 26),
(7, 'Ruang Komputer 7', 'RK-007', 27),
(8, 'Ruang Komputer 8', 'RK-008', 28),
(9, 'Ruang Komputer 9', 'RK-009', 29),
(10, 'Ruang Komputer 10', 'RK-010', 30),
(11, 'Ruang Komputer 11', 'RK-011', 31),
(12, 'Ruang Komputer 12', 'RK-012', 32),
(13, 'Ruang Komputer 13', 'RK-013', 33),
(14, 'Ruang Komputer 14', 'RK-014', 34),
(15, 'Ruang Komputer 15', 'RK-015', 35),
(16, 'Ruang Komputer 16', 'RK-016', 36),
(17, 'Ruang Komputer 17', 'RK-017', 37),
(18, 'Ruang Komputer 18', 'RK-018', 38),
(19, 'Ruang Komputer 19', 'RK-019', 39),
(20, 'Ruang Komputer 20', 'RK-020', 40);

INSERT INTO lokasi_penyimpanan (id_ruangan, nama_lokasi, keterangan_lokasi) VALUES
(1, 'Rak Penyimpanan 1', 'Lokasi penyimpanan perangkat nomor 1'),
(2, 'Rak Penyimpanan 2', 'Lokasi penyimpanan perangkat nomor 2'),
(3, 'Rak Penyimpanan 3', 'Lokasi penyimpanan perangkat nomor 3'),
(4, 'Rak Penyimpanan 4', 'Lokasi penyimpanan perangkat nomor 4'),
(5, 'Rak Penyimpanan 5', 'Lokasi penyimpanan perangkat nomor 5'),
(6, 'Rak Penyimpanan 6', 'Lokasi penyimpanan perangkat nomor 6'),
(7, 'Rak Penyimpanan 7', 'Lokasi penyimpanan perangkat nomor 7'),
(8, 'Rak Penyimpanan 8', 'Lokasi penyimpanan perangkat nomor 8'),
(9, 'Rak Penyimpanan 9', 'Lokasi penyimpanan perangkat nomor 9'),
(10, 'Rak Penyimpanan 10', 'Lokasi penyimpanan perangkat nomor 10'),
(11, 'Rak Penyimpanan 11', 'Lokasi penyimpanan perangkat nomor 11'),
(12, 'Rak Penyimpanan 12', 'Lokasi penyimpanan perangkat nomor 12'),
(13, 'Rak Penyimpanan 13', 'Lokasi penyimpanan perangkat nomor 13'),
(14, 'Rak Penyimpanan 14', 'Lokasi penyimpanan perangkat nomor 14'),
(15, 'Rak Penyimpanan 15', 'Lokasi penyimpanan perangkat nomor 15'),
(16, 'Rak Penyimpanan 16', 'Lokasi penyimpanan perangkat nomor 16'),
(17, 'Rak Penyimpanan 17', 'Lokasi penyimpanan perangkat nomor 17'),
(18, 'Rak Penyimpanan 18', 'Lokasi penyimpanan perangkat nomor 18'),
(19, 'Rak Penyimpanan 19', 'Lokasi penyimpanan perangkat nomor 19'),
(20, 'Rak Penyimpanan 20', 'Lokasi penyimpanan perangkat nomor 20');

INSERT INTO kategori_barang (nama_kategori, deskripsi) VALUES
('Komputer', 'Perangkat komputer dan perlengkapan utama'),
('Perangkat Input', 'Perangkat untuk memasukkan data'),
('Perangkat Output', 'Perangkat untuk menampilkan atau mencetak data'),
('Jaringan', 'Perangkat konektivitas dan jaringan'),
('Audio Visual', 'Perangkat suara dan visual');

INSERT INTO subkategori_barang (id_kategori, nama_subkategori, deskripsi) VALUES
(1, 'Desktop', 'Komputer desktop'),
(1, 'Laptop', 'Komputer jinjing'),
(2, 'Keyboard', 'Perangkat pengetikan'),
(2, 'Mouse', 'Perangkat penunjuk'),
(3, 'Monitor', 'Perangkat tampilan'),
(3, 'Printer', 'Perangkat pencetak'),
(4, 'Router', 'Perangkat pengarah jaringan'),
(4, 'Switch', 'Perangkat penghubung jaringan'),
(5, 'Proyektor', 'Perangkat proyeksi'),
(5, 'Speaker', 'Perangkat pengeras suara');

INSERT INTO merek (nama_merek) VALUES
('Dell'),
('HP'),
('Lenovo'),
('Asus'),
('Acer');

INSERT INTO model_barang (id_merek, nama_model, nomor_model) VALUES
(1, 'OptiPlex', 'MDL-001'),
(2, 'EliteDesk', 'MDL-002'),
(3, 'ThinkCentre', 'MDL-003'),
(4, 'ExpertCenter', 'MDL-004'),
(5, 'Veriton', 'MDL-005');

INSERT INTO spesifikasi_barang (prosesor, ram, kapasitas_penyimpanan, ukuran_layar, keterangan) VALUES
('Intel Core i4', '8 GB', '512 GB', '15 inci', 'Spesifikasi contoh perangkat 1'),
('Intel Core i5', '12 GB', '256 GB', '16 inci', 'Spesifikasi contoh perangkat 2'),
('Intel Core i6', '16 GB', '512 GB', '14 inci', 'Spesifikasi contoh perangkat 3'),
('Intel Core i7', '4 GB', '256 GB', '15 inci', 'Spesifikasi contoh perangkat 4'),
('Intel Core i3', '8 GB', '512 GB', '16 inci', 'Spesifikasi contoh perangkat 5'),
('Intel Core i4', '12 GB', '256 GB', '14 inci', 'Spesifikasi contoh perangkat 6'),
('Intel Core i5', '16 GB', '512 GB', '15 inci', 'Spesifikasi contoh perangkat 7'),
('Intel Core i6', '4 GB', '256 GB', '16 inci', 'Spesifikasi contoh perangkat 8'),
('Intel Core i7', '8 GB', '512 GB', '14 inci', 'Spesifikasi contoh perangkat 9'),
('Intel Core i3', '12 GB', '256 GB', '15 inci', 'Spesifikasi contoh perangkat 10'),
('Intel Core i4', '16 GB', '512 GB', '16 inci', 'Spesifikasi contoh perangkat 11'),
('Intel Core i5', '4 GB', '256 GB', '14 inci', 'Spesifikasi contoh perangkat 12'),
('Intel Core i6', '8 GB', '512 GB', '15 inci', 'Spesifikasi contoh perangkat 13'),
('Intel Core i7', '12 GB', '256 GB', '16 inci', 'Spesifikasi contoh perangkat 14'),
('Intel Core i3', '16 GB', '512 GB', '14 inci', 'Spesifikasi contoh perangkat 15'),
('Intel Core i4', '4 GB', '256 GB', '15 inci', 'Spesifikasi contoh perangkat 16'),
('Intel Core i5', '8 GB', '512 GB', '16 inci', 'Spesifikasi contoh perangkat 17'),
('Intel Core i6', '12 GB', '256 GB', '14 inci', 'Spesifikasi contoh perangkat 18'),
('Intel Core i7', '16 GB', '512 GB', '15 inci', 'Spesifikasi contoh perangkat 19'),
('Intel Core i3', '4 GB', '256 GB', '16 inci', 'Spesifikasi contoh perangkat 20');

INSERT INTO sumber_dana (nama_sumber, keterangan) VALUES
('DIPA', 'Sumber dana contoh 1'),
('Hibah', 'Sumber dana contoh 2'),
('Dana Fakultas', 'Sumber dana contoh 3'),
('Operasional', 'Sumber dana contoh 4'),
('Pengadaan Kampus', 'Sumber dana contoh 5'),
('DIPA', 'Sumber dana contoh 6'),
('Hibah', 'Sumber dana contoh 7'),
('Dana Fakultas', 'Sumber dana contoh 8'),
('Operasional', 'Sumber dana contoh 9'),
('Pengadaan Kampus', 'Sumber dana contoh 10'),
('DIPA', 'Sumber dana contoh 11'),
('Hibah', 'Sumber dana contoh 12'),
('Dana Fakultas', 'Sumber dana contoh 13'),
('Operasional', 'Sumber dana contoh 14'),
('Pengadaan Kampus', 'Sumber dana contoh 15'),
('DIPA', 'Sumber dana contoh 16'),
('Hibah', 'Sumber dana contoh 17'),
('Dana Fakultas', 'Sumber dana contoh 18'),
('Operasional', 'Sumber dana contoh 19'),
('Pengadaan Kampus', 'Sumber dana contoh 20');

INSERT INTO supplier (nama_supplier, alamat, telepon, email) VALUES
('Supplier Perangkat 1', 'Jl. Pendidikan No. 1', '02180000001', 'supplier1@contoh.co.id'),
('Supplier Perangkat 2', 'Jl. Pendidikan No. 2', '02180000002', 'supplier2@contoh.co.id'),
('Supplier Perangkat 3', 'Jl. Pendidikan No. 3', '02180000003', 'supplier3@contoh.co.id'),
('Supplier Perangkat 4', 'Jl. Pendidikan No. 4', '02180000004', 'supplier4@contoh.co.id'),
('Supplier Perangkat 5', 'Jl. Pendidikan No. 5', '02180000005', 'supplier5@contoh.co.id'),
('Supplier Perangkat 6', 'Jl. Pendidikan No. 6', '02180000006', 'supplier6@contoh.co.id'),
('Supplier Perangkat 7', 'Jl. Pendidikan No. 7', '02180000007', 'supplier7@contoh.co.id'),
('Supplier Perangkat 8', 'Jl. Pendidikan No. 8', '02180000008', 'supplier8@contoh.co.id'),
('Supplier Perangkat 9', 'Jl. Pendidikan No. 9', '02180000009', 'supplier9@contoh.co.id'),
('Supplier Perangkat 10', 'Jl. Pendidikan No. 10', '02180000010', 'supplier10@contoh.co.id'),
('Supplier Perangkat 11', 'Jl. Pendidikan No. 11', '02180000011', 'supplier11@contoh.co.id'),
('Supplier Perangkat 12', 'Jl. Pendidikan No. 12', '02180000012', 'supplier12@contoh.co.id'),
('Supplier Perangkat 13', 'Jl. Pendidikan No. 13', '02180000013', 'supplier13@contoh.co.id'),
('Supplier Perangkat 14', 'Jl. Pendidikan No. 14', '02180000014', 'supplier14@contoh.co.id'),
('Supplier Perangkat 15', 'Jl. Pendidikan No. 15', '02180000015', 'supplier15@contoh.co.id'),
('Supplier Perangkat 16', 'Jl. Pendidikan No. 16', '02180000016', 'supplier16@contoh.co.id'),
('Supplier Perangkat 17', 'Jl. Pendidikan No. 17', '02180000017', 'supplier17@contoh.co.id'),
('Supplier Perangkat 18', 'Jl. Pendidikan No. 18', '02180000018', 'supplier18@contoh.co.id'),
('Supplier Perangkat 19', 'Jl. Pendidikan No. 19', '02180000019', 'supplier19@contoh.co.id'),
('Supplier Perangkat 20', 'Jl. Pendidikan No. 20', '02180000020', 'supplier20@contoh.co.id');

INSERT INTO kondisi_barang (nama_kondisi, deskripsi) VALUES
('Baik', 'Deskripsi kondisi 1'),
('Rusak Ringan', 'Deskripsi kondisi 2'),
('Rusak Sedang', 'Deskripsi kondisi 3'),
('Rusak Berat', 'Deskripsi kondisi 4'),
('Dalam Perbaikan', 'Deskripsi kondisi 5');

INSERT INTO status_barang (nama_status, keterangan) VALUES
('Aktif', 'Keterangan status 1'),
('Dipinjam', 'Keterangan status 2'),
('Dalam Pemeriksaan', 'Keterangan status 3'),
('Dalam Perbaikan', 'Keterangan status 4'),
('Tidak Aktif', 'Keterangan status 5');

INSERT INTO jenis_kerusakan (nama_jenis, deskripsi) VALUES
('Kerusakan Layar', 'Deskripsi kerusakan 1'),
('Kerusakan Keyboard', 'Deskripsi kerusakan 2'),
('Kerusakan Baterai', 'Deskripsi kerusakan 3'),
('Kerusakan Port', 'Deskripsi kerusakan 4'),
('Kerusakan Jaringan', 'Deskripsi kerusakan 5'),
('Kerusakan Layar', 'Deskripsi kerusakan 6'),
('Kerusakan Keyboard', 'Deskripsi kerusakan 7'),
('Kerusakan Baterai', 'Deskripsi kerusakan 8'),
('Kerusakan Port', 'Deskripsi kerusakan 9'),
('Kerusakan Jaringan', 'Deskripsi kerusakan 10'),
('Kerusakan Layar', 'Deskripsi kerusakan 11'),
('Kerusakan Keyboard', 'Deskripsi kerusakan 12'),
('Kerusakan Baterai', 'Deskripsi kerusakan 13'),
('Kerusakan Port', 'Deskripsi kerusakan 14'),
('Kerusakan Jaringan', 'Deskripsi kerusakan 15'),
('Kerusakan Layar', 'Deskripsi kerusakan 16'),
('Kerusakan Keyboard', 'Deskripsi kerusakan 17'),
('Kerusakan Baterai', 'Deskripsi kerusakan 18'),
('Kerusakan Port', 'Deskripsi kerusakan 19'),
('Kerusakan Jaringan', 'Deskripsi kerusakan 20');

INSERT INTO tingkat_kerusakan (nama_tingkat, keterangan) VALUES
('Ringan', 'Tingkat kerusakan contoh 1'),
('Sedang', 'Tingkat kerusakan contoh 2'),
('Berat', 'Tingkat kerusakan contoh 3'),
('Kritis', 'Tingkat kerusakan contoh 4'),
('Minor', 'Tingkat kerusakan contoh 5'),
('Ringan', 'Tingkat kerusakan contoh 6'),
('Sedang', 'Tingkat kerusakan contoh 7'),
('Berat', 'Tingkat kerusakan contoh 8'),
('Kritis', 'Tingkat kerusakan contoh 9'),
('Minor', 'Tingkat kerusakan contoh 10'),
('Ringan', 'Tingkat kerusakan contoh 11'),
('Sedang', 'Tingkat kerusakan contoh 12'),
('Berat', 'Tingkat kerusakan contoh 13'),
('Kritis', 'Tingkat kerusakan contoh 14'),
('Minor', 'Tingkat kerusakan contoh 15'),
('Ringan', 'Tingkat kerusakan contoh 16'),
('Sedang', 'Tingkat kerusakan contoh 17'),
('Berat', 'Tingkat kerusakan contoh 18'),
('Kritis', 'Tingkat kerusakan contoh 19'),
('Minor', 'Tingkat kerusakan contoh 20');

INSERT INTO jenis_perawatan (nama_jenis_perawatan, deskripsi) VALUES
('Pembersihan', 'Deskripsi perawatan 1'),
('Penggantian Komponen', 'Deskripsi perawatan 2'),
('Pembaruan Sistem', 'Deskripsi perawatan 3'),
('Pengecekan', 'Deskripsi perawatan 4'),
('Perbaikan', 'Deskripsi perawatan 5'),
('Pembersihan', 'Deskripsi perawatan 6'),
('Penggantian Komponen', 'Deskripsi perawatan 7'),
('Pembaruan Sistem', 'Deskripsi perawatan 8'),
('Pengecekan', 'Deskripsi perawatan 9'),
('Perbaikan', 'Deskripsi perawatan 10'),
('Pembersihan', 'Deskripsi perawatan 11'),
('Penggantian Komponen', 'Deskripsi perawatan 12'),
('Pembaruan Sistem', 'Deskripsi perawatan 13'),
('Pengecekan', 'Deskripsi perawatan 14'),
('Perbaikan', 'Deskripsi perawatan 15'),
('Pembersihan', 'Deskripsi perawatan 16'),
('Penggantian Komponen', 'Deskripsi perawatan 17'),
('Pembaruan Sistem', 'Deskripsi perawatan 18'),
('Pengecekan', 'Deskripsi perawatan 19'),
('Perbaikan', 'Deskripsi perawatan 20');

INSERT INTO vendor_service (nama_vendor, alamat, telepon, email) VALUES
('Vendor Servis 1', 'Jl. Teknologi No. 1', '02190000001', 'service1@contoh.co.id'),
('Vendor Servis 2', 'Jl. Teknologi No. 2', '02190000002', 'service2@contoh.co.id'),
('Vendor Servis 3', 'Jl. Teknologi No. 3', '02190000003', 'service3@contoh.co.id'),
('Vendor Servis 4', 'Jl. Teknologi No. 4', '02190000004', 'service4@contoh.co.id'),
('Vendor Servis 5', 'Jl. Teknologi No. 5', '02190000005', 'service5@contoh.co.id'),
('Vendor Servis 6', 'Jl. Teknologi No. 6', '02190000006', 'service6@contoh.co.id'),
('Vendor Servis 7', 'Jl. Teknologi No. 7', '02190000007', 'service7@contoh.co.id'),
('Vendor Servis 8', 'Jl. Teknologi No. 8', '02190000008', 'service8@contoh.co.id'),
('Vendor Servis 9', 'Jl. Teknologi No. 9', '02190000009', 'service9@contoh.co.id'),
('Vendor Servis 10', 'Jl. Teknologi No. 10', '02190000010', 'service10@contoh.co.id'),
('Vendor Servis 11', 'Jl. Teknologi No. 11', '02190000011', 'service11@contoh.co.id'),
('Vendor Servis 12', 'Jl. Teknologi No. 12', '02190000012', 'service12@contoh.co.id'),
('Vendor Servis 13', 'Jl. Teknologi No. 13', '02190000013', 'service13@contoh.co.id'),
('Vendor Servis 14', 'Jl. Teknologi No. 14', '02190000014', 'service14@contoh.co.id'),
('Vendor Servis 15', 'Jl. Teknologi No. 15', '02190000015', 'service15@contoh.co.id'),
('Vendor Servis 16', 'Jl. Teknologi No. 16', '02190000016', 'service16@contoh.co.id'),
('Vendor Servis 17', 'Jl. Teknologi No. 17', '02190000017', 'service17@contoh.co.id'),
('Vendor Servis 18', 'Jl. Teknologi No. 18', '02190000018', 'service18@contoh.co.id'),
('Vendor Servis 19', 'Jl. Teknologi No. 19', '02190000019', 'service19@contoh.co.id'),
('Vendor Servis 20', 'Jl. Teknologi No. 20', '02190000020', 'service20@contoh.co.id');

INSERT INTO suku_cadang (nama_suku_cadang, kode_suku_cadang, stok) VALUES
('Suku Cadang 1', 'SC-0001', 11),
('Suku Cadang 2', 'SC-0002', 12),
('Suku Cadang 3', 'SC-0003', 13),
('Suku Cadang 4', 'SC-0004', 14),
('Suku Cadang 5', 'SC-0005', 15),
('Suku Cadang 6', 'SC-0006', 16),
('Suku Cadang 7', 'SC-0007', 17),
('Suku Cadang 8', 'SC-0008', 18),
('Suku Cadang 9', 'SC-0009', 19),
('Suku Cadang 10', 'SC-0010', 20),
('Suku Cadang 11', 'SC-0011', 21),
('Suku Cadang 12', 'SC-0012', 22),
('Suku Cadang 13', 'SC-0013', 23),
('Suku Cadang 14', 'SC-0014', 24),
('Suku Cadang 15', 'SC-0015', 25),
('Suku Cadang 16', 'SC-0016', 26),
('Suku Cadang 17', 'SC-0017', 27),
('Suku Cadang 18', 'SC-0018', 28),
('Suku Cadang 19', 'SC-0019', 29),
('Suku Cadang 20', 'SC-0020', 30);

INSERT INTO komponen (nama_komponen, spesifikasi, nomor_seri) VALUES
('Komponen Perangkat 1', 'Spesifikasi komponen 1', 'SN-KMP-0001'),
('Komponen Perangkat 2', 'Spesifikasi komponen 2', 'SN-KMP-0002'),
('Komponen Perangkat 3', 'Spesifikasi komponen 3', 'SN-KMP-0003'),
('Komponen Perangkat 4', 'Spesifikasi komponen 4', 'SN-KMP-0004'),
('Komponen Perangkat 5', 'Spesifikasi komponen 5', 'SN-KMP-0005'),
('Komponen Perangkat 6', 'Spesifikasi komponen 6', 'SN-KMP-0006'),
('Komponen Perangkat 7', 'Spesifikasi komponen 7', 'SN-KMP-0007'),
('Komponen Perangkat 8', 'Spesifikasi komponen 8', 'SN-KMP-0008'),
('Komponen Perangkat 9', 'Spesifikasi komponen 9', 'SN-KMP-0009'),
('Komponen Perangkat 10', 'Spesifikasi komponen 10', 'SN-KMP-0010'),
('Komponen Perangkat 11', 'Spesifikasi komponen 11', 'SN-KMP-0011'),
('Komponen Perangkat 12', 'Spesifikasi komponen 12', 'SN-KMP-0012'),
('Komponen Perangkat 13', 'Spesifikasi komponen 13', 'SN-KMP-0013'),
('Komponen Perangkat 14', 'Spesifikasi komponen 14', 'SN-KMP-0014'),
('Komponen Perangkat 15', 'Spesifikasi komponen 15', 'SN-KMP-0015'),
('Komponen Perangkat 16', 'Spesifikasi komponen 16', 'SN-KMP-0016'),
('Komponen Perangkat 17', 'Spesifikasi komponen 17', 'SN-KMP-0017'),
('Komponen Perangkat 18', 'Spesifikasi komponen 18', 'SN-KMP-0018'),
('Komponen Perangkat 19', 'Spesifikasi komponen 19', 'SN-KMP-0019'),
('Komponen Perangkat 20', 'Spesifikasi komponen 20', 'SN-KMP-0020');

INSERT INTO pengguna_umum (nama_pengguna, nim_nip, email, password_hash, jenis_pengguna) VALUES
('Pengguna Umum 1', '250100001', 'pengguna1@kampus.ac.id', 'hash_pengguna_1', 'mahasiswa'),
('Pengguna Umum 2', '250100002', 'pengguna2@kampus.ac.id', 'hash_pengguna_2', 'dosen'),
('Pengguna Umum 3', '250100003', 'pengguna3@kampus.ac.id', 'hash_pengguna_3', 'mahasiswa'),
('Pengguna Umum 4', '250100004', 'pengguna4@kampus.ac.id', 'hash_pengguna_4', 'dosen'),
('Pengguna Umum 5', '250100005', 'pengguna5@kampus.ac.id', 'hash_pengguna_5', 'mahasiswa'),
('Pengguna Umum 6', '250100006', 'pengguna6@kampus.ac.id', 'hash_pengguna_6', 'dosen'),
('Pengguna Umum 7', '250100007', 'pengguna7@kampus.ac.id', 'hash_pengguna_7', 'mahasiswa'),
('Pengguna Umum 8', '250100008', 'pengguna8@kampus.ac.id', 'hash_pengguna_8', 'dosen'),
('Pengguna Umum 9', '250100009', 'pengguna9@kampus.ac.id', 'hash_pengguna_9', 'mahasiswa'),
('Pengguna Umum 10', '250100010', 'pengguna10@kampus.ac.id', 'hash_pengguna_10', 'dosen'),
('Pengguna Umum 11', '250100011', 'pengguna11@kampus.ac.id', 'hash_pengguna_11', 'mahasiswa'),
('Pengguna Umum 12', '250100012', 'pengguna12@kampus.ac.id', 'hash_pengguna_12', 'dosen'),
('Pengguna Umum 13', '250100013', 'pengguna13@kampus.ac.id', 'hash_pengguna_13', 'mahasiswa'),
('Pengguna Umum 14', '250100014', 'pengguna14@kampus.ac.id', 'hash_pengguna_14', 'dosen'),
('Pengguna Umum 15', '250100015', 'pengguna15@kampus.ac.id', 'hash_pengguna_15', 'mahasiswa'),
('Pengguna Umum 16', '250100016', 'pengguna16@kampus.ac.id', 'hash_pengguna_16', 'dosen'),
('Pengguna Umum 17', '250100017', 'pengguna17@kampus.ac.id', 'hash_pengguna_17', 'mahasiswa'),
('Pengguna Umum 18', '250100018', 'pengguna18@kampus.ac.id', 'hash_pengguna_18', 'dosen'),
('Pengguna Umum 19', '250100019', 'pengguna19@kampus.ac.id', 'hash_pengguna_19', 'mahasiswa'),
('Pengguna Umum 20', '250100020', 'pengguna20@kampus.ac.id', 'hash_pengguna_20', 'dosen');

INSERT INTO barang (id_lokasi, id_kategori, id_subkategori, id_merek, id_model, id_spesifikasi, id_kondisi, id_status, kode_inventaris, nama_barang, nomor_seri, tanggal_perolehan, nilai_perolehan) VALUES
(1, 1, 1, 1, 1, 1, 1, 1, 'INV-0001', 'Komputer Desktop', 'SN-BRG-0001', '2026-11-09', 2625000.0),
(2, 3, 5, 2, 2, 2, 2, 2, 'INV-0002', 'Monitor', 'SN-BRG-0002', '2026-10-10', 2750000.0),
(3, 2, 3, 3, 3, 3, 3, 3, 'INV-0003', 'Keyboard', 'SN-BRG-0003', '2026-09-10', 2875000.0),
(4, 2, 4, 4, 4, 4, 4, 4, 'INV-0004', 'Mouse', 'SN-BRG-0004', '2026-08-11', 3000000.0),
(5, 3, 6, 5, 5, 5, 5, 5, 'INV-0005', 'Printer', 'SN-BRG-0005', '2026-07-12', 3125000.0),
(6, 1, 2, 1, 1, 6, 1, 1, 'INV-0006', 'Laptop', 'SN-BRG-0006', '2026-06-12', 3250000.0),
(7, 3, 5, 2, 2, 7, 2, 2, 'INV-0007', 'Monitor', 'SN-BRG-0007', '2026-05-13', 3375000.0),
(8, 2, 3, 3, 3, 8, 3, 3, 'INV-0008', 'Keyboard', 'SN-BRG-0008', '2026-04-13', 3500000.0),
(9, 2, 4, 4, 4, 9, 4, 4, 'INV-0009', 'Mouse', 'SN-BRG-0009', '2026-03-14', 3625000.0),
(10, 3, 6, 5, 5, 10, 5, 5, 'INV-0010', 'Printer', 'SN-BRG-0010', '2026-02-12', 3750000.0),
(11, 1, 1, 1, 1, 11, 1, 1, 'INV-0011', 'Komputer Desktop', 'SN-BRG-0011', '2026-01-13', 3875000.0),
(12, 3, 5, 2, 2, 12, 2, 2, 'INV-0012', 'Monitor', 'SN-BRG-0012', '2025-12-14', 4000000.0),
(13, 2, 3, 3, 3, 13, 3, 3, 'INV-0013', 'Keyboard', 'SN-BRG-0013', '2025-11-14', 4125000.0),
(14, 2, 4, 4, 4, 14, 4, 4, 'INV-0014', 'Mouse', 'SN-BRG-0014', '2025-10-15', 4250000.0),
(15, 3, 6, 5, 5, 15, 5, 5, 'INV-0015', 'Printer', 'SN-BRG-0015', '2025-09-15', 4375000.0),
(16, 4, 7, 1, 1, 16, 1, 1, 'INV-0016', 'Router', 'SN-BRG-0016', '2025-08-16', 4500000.0),
(17, 4, 8, 2, 2, 17, 2, 2, 'INV-0017', 'Switch', 'SN-BRG-0017', '2025-07-17', 4625000.0),
(18, 5, 9, 3, 3, 18, 3, 3, 'INV-0018', 'Proyektor', 'SN-BRG-0018', '2025-06-17', 4750000.0),
(19, 5, 10, 4, 4, 19, 4, 4, 'INV-0019', 'Speaker', 'SN-BRG-0019', '2025-05-18', 4875000.0),
(20, 1, 1, 5, 5, 20, 5, 5, 'INV-0020', 'Komputer Desktop', 'SN-BRG-0020', '2025-04-18', 5000000.0);

INSERT INTO pengadaan (id_supplier, id_sumber_dana, id_admin, nomor_pengadaan, tanggal_pengadaan, total_biaya) VALUES
(1, 1, 1, 'PGD-0001', '2026-11-09', 5250000.0),
(2, 2, 2, 'PGD-0002', '2026-10-10', 5500000.0),
(3, 3, 3, 'PGD-0003', '2026-09-10', 5750000.0),
(4, 4, 4, 'PGD-0004', '2026-08-11', 6000000.0),
(5, 5, 5, 'PGD-0005', '2026-07-12', 6250000.0),
(6, 6, 6, 'PGD-0006', '2026-06-12', 6500000.0),
(7, 7, 7, 'PGD-0007', '2026-05-13', 6750000.0),
(8, 8, 8, 'PGD-0008', '2026-04-13', 7000000.0),
(9, 9, 9, 'PGD-0009', '2026-03-14', 7250000.0),
(10, 10, 10, 'PGD-0010', '2026-02-12', 7500000.0),
(11, 11, 11, 'PGD-0011', '2026-01-13', 7750000.0),
(12, 12, 12, 'PGD-0012', '2025-12-14', 8000000.0),
(13, 13, 13, 'PGD-0013', '2025-11-14', 8250000.0),
(14, 14, 14, 'PGD-0014', '2025-10-15', 8500000.0),
(15, 15, 15, 'PGD-0015', '2025-09-15', 8750000.0),
(16, 16, 16, 'PGD-0016', '2025-08-16', 9000000.0),
(17, 17, 17, 'PGD-0017', '2025-07-17', 9250000.0),
(18, 18, 18, 'PGD-0018', '2025-06-17', 9500000.0),
(19, 19, 19, 'PGD-0019', '2025-05-18', 9750000.0),
(20, 20, 20, 'PGD-0020', '2025-04-18', 10000000.0);

INSERT INTO detail_pengadaan (id_pengadaan, id_barang, jumlah, harga_satuan, subtotal) VALUES
(1, 1, 1, 2510000.0, 2510000.0),
(2, 2, 1, 2520000.0, 2520000.0),
(3, 3, 1, 2530000.0, 2530000.0),
(4, 4, 1, 2540000.0, 2540000.0),
(5, 5, 1, 2550000.0, 2550000.0),
(6, 6, 1, 2560000.0, 2560000.0),
(7, 7, 1, 2570000.0, 2570000.0),
(8, 8, 1, 2580000.0, 2580000.0),
(9, 9, 1, 2590000.0, 2590000.0),
(10, 10, 1, 2600000.0, 2600000.0),
(11, 11, 1, 2610000.0, 2610000.0),
(12, 12, 1, 2620000.0, 2620000.0),
(13, 13, 1, 2630000.0, 2630000.0),
(14, 14, 1, 2640000.0, 2640000.0),
(15, 15, 1, 2650000.0, 2650000.0),
(16, 16, 1, 2660000.0, 2660000.0),
(17, 17, 1, 2670000.0, 2670000.0),
(18, 18, 1, 2680000.0, 2680000.0),
(19, 19, 1, 2690000.0, 2690000.0),
(20, 20, 1, 2700000.0, 2700000.0);

INSERT INTO pemeriksaan (id_admin, tanggal_pemeriksaan, catatan_umum) VALUES
(1, '2026-11-09', 'Pemeriksaan inventaris ke-1'),
(2, '2026-10-10', 'Pemeriksaan inventaris ke-2'),
(3, '2026-09-10', 'Pemeriksaan inventaris ke-3'),
(4, '2026-08-11', 'Pemeriksaan inventaris ke-4'),
(5, '2026-07-12', 'Pemeriksaan inventaris ke-5'),
(6, '2026-06-12', 'Pemeriksaan inventaris ke-6'),
(7, '2026-05-13', 'Pemeriksaan inventaris ke-7'),
(8, '2026-04-13', 'Pemeriksaan inventaris ke-8'),
(9, '2026-03-14', 'Pemeriksaan inventaris ke-9'),
(10, '2026-02-12', 'Pemeriksaan inventaris ke-10'),
(11, '2026-01-13', 'Pemeriksaan inventaris ke-11'),
(12, '2025-12-14', 'Pemeriksaan inventaris ke-12'),
(13, '2025-11-14', 'Pemeriksaan inventaris ke-13'),
(14, '2025-10-15', 'Pemeriksaan inventaris ke-14'),
(15, '2025-09-15', 'Pemeriksaan inventaris ke-15'),
(16, '2025-08-16', 'Pemeriksaan inventaris ke-16'),
(17, '2025-07-17', 'Pemeriksaan inventaris ke-17'),
(18, '2025-06-17', 'Pemeriksaan inventaris ke-18'),
(19, '2025-05-18', 'Pemeriksaan inventaris ke-19'),
(20, '2025-04-18', 'Pemeriksaan inventaris ke-20');

INSERT INTO detail_pemeriksaan (id_pemeriksaan, id_barang, id_kondisi, id_status, hasil_pemeriksaan, catatan, tindakan_lanjutan) VALUES
(1, 1, 1, 1, 'Hasil pemeriksaan barang 1', 'Catatan pemeriksaan 1', 'Tindak lanjut 1'),
(2, 2, 2, 2, 'Hasil pemeriksaan barang 2', 'Catatan pemeriksaan 2', 'Tindak lanjut 2'),
(3, 3, 3, 3, 'Hasil pemeriksaan barang 3', 'Catatan pemeriksaan 3', 'Tindak lanjut 3'),
(4, 4, 4, 4, 'Hasil pemeriksaan barang 4', 'Catatan pemeriksaan 4', 'Tindak lanjut 4'),
(5, 5, 5, 5, 'Hasil pemeriksaan barang 5', 'Catatan pemeriksaan 5', 'Tindak lanjut 5'),
(6, 6, 1, 1, 'Hasil pemeriksaan barang 6', 'Catatan pemeriksaan 6', 'Tindak lanjut 6'),
(7, 7, 2, 2, 'Hasil pemeriksaan barang 7', 'Catatan pemeriksaan 7', 'Tindak lanjut 7'),
(8, 8, 3, 3, 'Hasil pemeriksaan barang 8', 'Catatan pemeriksaan 8', 'Tindak lanjut 8'),
(9, 9, 4, 4, 'Hasil pemeriksaan barang 9', 'Catatan pemeriksaan 9', 'Tindak lanjut 9'),
(10, 10, 5, 5, 'Hasil pemeriksaan barang 10', 'Catatan pemeriksaan 10', 'Tindak lanjut 10'),
(11, 11, 1, 1, 'Hasil pemeriksaan barang 11', 'Catatan pemeriksaan 11', 'Tindak lanjut 11'),
(12, 12, 2, 2, 'Hasil pemeriksaan barang 12', 'Catatan pemeriksaan 12', 'Tindak lanjut 12'),
(13, 13, 3, 3, 'Hasil pemeriksaan barang 13', 'Catatan pemeriksaan 13', 'Tindak lanjut 13'),
(14, 14, 4, 4, 'Hasil pemeriksaan barang 14', 'Catatan pemeriksaan 14', 'Tindak lanjut 14'),
(15, 15, 5, 5, 'Hasil pemeriksaan barang 15', 'Catatan pemeriksaan 15', 'Tindak lanjut 15'),
(16, 16, 1, 1, 'Hasil pemeriksaan barang 16', 'Catatan pemeriksaan 16', 'Tindak lanjut 16'),
(17, 17, 2, 2, 'Hasil pemeriksaan barang 17', 'Catatan pemeriksaan 17', 'Tindak lanjut 17'),
(18, 18, 3, 3, 'Hasil pemeriksaan barang 18', 'Catatan pemeriksaan 18', 'Tindak lanjut 18'),
(19, 19, 4, 4, 'Hasil pemeriksaan barang 19', 'Catatan pemeriksaan 19', 'Tindak lanjut 19'),
(20, 20, 5, 5, 'Hasil pemeriksaan barang 20', 'Catatan pemeriksaan 20', 'Tindak lanjut 20');

INSERT INTO kerusakan (id_barang, id_jenis_kerusakan, id_tingkat, tanggal_ditemukan, uraian_kerusakan, status_penanganan) VALUES
(1, 1, 1, '2026-11-09', 'Uraian kerusakan barang 1', 'Menunggu Penanganan'),
(2, 2, 2, '2026-10-10', 'Uraian kerusakan barang 2', 'Menunggu Penanganan'),
(3, 3, 3, '2026-09-10', 'Uraian kerusakan barang 3', 'Menunggu Penanganan'),
(4, 4, 4, '2026-08-11', 'Uraian kerusakan barang 4', 'Menunggu Penanganan'),
(5, 5, 5, '2026-07-12', 'Uraian kerusakan barang 5', 'Menunggu Penanganan'),
(6, 6, 6, '2026-06-12', 'Uraian kerusakan barang 6', 'Menunggu Penanganan'),
(7, 7, 7, '2026-05-13', 'Uraian kerusakan barang 7', 'Menunggu Penanganan'),
(8, 8, 8, '2026-04-13', 'Uraian kerusakan barang 8', 'Menunggu Penanganan'),
(9, 9, 9, '2026-03-14', 'Uraian kerusakan barang 9', 'Menunggu Penanganan'),
(10, 10, 10, '2026-02-12', 'Uraian kerusakan barang 10', 'Menunggu Penanganan'),
(11, 11, 11, '2026-01-13', 'Uraian kerusakan barang 11', 'Menunggu Penanganan'),
(12, 12, 12, '2025-12-14', 'Uraian kerusakan barang 12', 'Menunggu Penanganan'),
(13, 13, 13, '2025-11-14', 'Uraian kerusakan barang 13', 'Menunggu Penanganan'),
(14, 14, 14, '2025-10-15', 'Uraian kerusakan barang 14', 'Menunggu Penanganan'),
(15, 15, 15, '2025-09-15', 'Uraian kerusakan barang 15', 'Menunggu Penanganan'),
(16, 16, 16, '2025-08-16', 'Uraian kerusakan barang 16', 'Menunggu Penanganan'),
(17, 17, 17, '2025-07-17', 'Uraian kerusakan barang 17', 'Menunggu Penanganan'),
(18, 18, 18, '2025-06-17', 'Uraian kerusakan barang 18', 'Menunggu Penanganan'),
(19, 19, 19, '2025-05-18', 'Uraian kerusakan barang 19', 'Menunggu Penanganan'),
(20, 20, 20, '2025-04-18', 'Uraian kerusakan barang 20', 'Menunggu Penanganan');

INSERT INTO perawatan (id_barang, id_kerusakan, id_jenis_perawatan, id_vendor, id_admin, tanggal_perawatan, uraian_tindakan, biaya) VALUES
(1, 1, 1, 1, 1, '2026-11-09', 'Tindakan perawatan barang 1', 160000.0),
(2, 2, 2, 2, 2, '2026-10-10', 'Tindakan perawatan barang 2', 170000.0),
(3, 3, 3, 3, 3, '2026-09-10', 'Tindakan perawatan barang 3', 180000.0),
(4, 4, 4, 4, 4, '2026-08-11', 'Tindakan perawatan barang 4', 190000.0),
(5, 5, 5, 5, 5, '2026-07-12', 'Tindakan perawatan barang 5', 200000.0),
(6, 6, 6, 6, 6, '2026-06-12', 'Tindakan perawatan barang 6', 210000.0),
(7, 7, 7, 7, 7, '2026-05-13', 'Tindakan perawatan barang 7', 220000.0),
(8, 8, 8, 8, 8, '2026-04-13', 'Tindakan perawatan barang 8', 230000.0),
(9, 9, 9, 9, 9, '2026-03-14', 'Tindakan perawatan barang 9', 240000.0),
(10, 10, 10, 10, 10, '2026-02-12', 'Tindakan perawatan barang 10', 250000.0),
(11, 11, 11, 11, 11, '2026-01-13', 'Tindakan perawatan barang 11', 260000.0),
(12, 12, 12, 12, 12, '2025-12-14', 'Tindakan perawatan barang 12', 270000.0),
(13, 13, 13, 13, 13, '2025-11-14', 'Tindakan perawatan barang 13', 280000.0),
(14, 14, 14, 14, 14, '2025-10-15', 'Tindakan perawatan barang 14', 290000.0),
(15, 15, 15, 15, 15, '2025-09-15', 'Tindakan perawatan barang 15', 300000.0),
(16, 16, 16, 16, 16, '2025-08-16', 'Tindakan perawatan barang 16', 310000.0),
(17, 17, 17, 17, 17, '2025-07-17', 'Tindakan perawatan barang 17', 320000.0),
(18, 18, 18, 18, 18, '2025-06-17', 'Tindakan perawatan barang 18', 330000.0),
(19, 19, 19, 19, 19, '2025-05-18', 'Tindakan perawatan barang 19', 340000.0),
(20, 20, 20, 20, 20, '2025-04-18', 'Tindakan perawatan barang 20', 350000.0);

INSERT INTO garansi (id_barang, nomor_garansi, tanggal_mulai, tanggal_akhir, keterangan) VALUES
(1, 'GR-0001', '2026-11-09', '2027-12-09', 'Garansi perangkat 1'),
(2, 'GR-0002', '2026-10-10', '2027-12-09', 'Garansi perangkat 2'),
(3, 'GR-0003', '2026-09-10', '2027-12-09', 'Garansi perangkat 3'),
(4, 'GR-0004', '2026-08-11', '2027-12-09', 'Garansi perangkat 4'),
(5, 'GR-0005', '2026-07-12', '2027-12-09', 'Garansi perangkat 5'),
(6, 'GR-0006', '2026-06-12', '2027-12-09', 'Garansi perangkat 6'),
(7, 'GR-0007', '2026-05-13', '2027-12-09', 'Garansi perangkat 7'),
(8, 'GR-0008', '2026-04-13', '2027-12-09', 'Garansi perangkat 8'),
(9, 'GR-0009', '2026-03-14', '2027-12-09', 'Garansi perangkat 9'),
(10, 'GR-0010', '2026-02-12', '2027-12-09', 'Garansi perangkat 10'),
(11, 'GR-0011', '2026-01-13', '2027-12-09', 'Garansi perangkat 11'),
(12, 'GR-0012', '2025-12-14', '2027-12-09', 'Garansi perangkat 12'),
(13, 'GR-0013', '2025-11-14', '2027-12-09', 'Garansi perangkat 13'),
(14, 'GR-0014', '2025-10-15', '2027-12-09', 'Garansi perangkat 14'),
(15, 'GR-0015', '2025-09-15', '2027-12-09', 'Garansi perangkat 15'),
(16, 'GR-0016', '2025-08-16', '2027-12-09', 'Garansi perangkat 16'),
(17, 'GR-0017', '2025-07-17', '2027-12-09', 'Garansi perangkat 17'),
(18, 'GR-0018', '2025-06-17', '2027-12-09', 'Garansi perangkat 18'),
(19, 'GR-0019', '2025-05-18', '2027-12-09', 'Garansi perangkat 19'),
(20, 'GR-0020', '2025-04-18', '2027-12-09', 'Garansi perangkat 20');

INSERT INTO dokumen_barang (id_barang, nama_dokumen, jenis_dokumen, tanggal_dokumen, lokasi_file) VALUES
(1, 'Dokumen Barang 1', 'Nota Pembelian', '2026-11-09', 'uploads/dokumen/dokumen_1.pdf'),
(2, 'Dokumen Barang 2', 'Nota Pembelian', '2026-10-10', 'uploads/dokumen/dokumen_2.pdf'),
(3, 'Dokumen Barang 3', 'Nota Pembelian', '2026-09-10', 'uploads/dokumen/dokumen_3.pdf'),
(4, 'Dokumen Barang 4', 'Nota Pembelian', '2026-08-11', 'uploads/dokumen/dokumen_4.pdf'),
(5, 'Dokumen Barang 5', 'Nota Pembelian', '2026-07-12', 'uploads/dokumen/dokumen_5.pdf'),
(6, 'Dokumen Barang 6', 'Nota Pembelian', '2026-06-12', 'uploads/dokumen/dokumen_6.pdf'),
(7, 'Dokumen Barang 7', 'Nota Pembelian', '2026-05-13', 'uploads/dokumen/dokumen_7.pdf'),
(8, 'Dokumen Barang 8', 'Nota Pembelian', '2026-04-13', 'uploads/dokumen/dokumen_8.pdf'),
(9, 'Dokumen Barang 9', 'Nota Pembelian', '2026-03-14', 'uploads/dokumen/dokumen_9.pdf'),
(10, 'Dokumen Barang 10', 'Nota Pembelian', '2026-02-12', 'uploads/dokumen/dokumen_10.pdf'),
(11, 'Dokumen Barang 11', 'Nota Pembelian', '2026-01-13', 'uploads/dokumen/dokumen_11.pdf'),
(12, 'Dokumen Barang 12', 'Nota Pembelian', '2025-12-14', 'uploads/dokumen/dokumen_12.pdf'),
(13, 'Dokumen Barang 13', 'Nota Pembelian', '2025-11-14', 'uploads/dokumen/dokumen_13.pdf'),
(14, 'Dokumen Barang 14', 'Nota Pembelian', '2025-10-15', 'uploads/dokumen/dokumen_14.pdf'),
(15, 'Dokumen Barang 15', 'Nota Pembelian', '2025-09-15', 'uploads/dokumen/dokumen_15.pdf'),
(16, 'Dokumen Barang 16', 'Nota Pembelian', '2025-08-16', 'uploads/dokumen/dokumen_16.pdf'),
(17, 'Dokumen Barang 17', 'Nota Pembelian', '2025-07-17', 'uploads/dokumen/dokumen_17.pdf'),
(18, 'Dokumen Barang 18', 'Nota Pembelian', '2025-06-17', 'uploads/dokumen/dokumen_18.pdf'),
(19, 'Dokumen Barang 19', 'Nota Pembelian', '2025-05-18', 'uploads/dokumen/dokumen_19.pdf'),
(20, 'Dokumen Barang 20', 'Nota Pembelian', '2025-04-18', 'uploads/dokumen/dokumen_20.pdf');

INSERT INTO foto_barang (id_barang, nama_file, tanggal_unggah, keterangan) VALUES
(1, 'barang_1.jpg', '2026-11-09', 'Foto inventaris barang 1'),
(2, 'barang_2.jpg', '2026-10-10', 'Foto inventaris barang 2'),
(3, 'barang_3.jpg', '2026-09-10', 'Foto inventaris barang 3'),
(4, 'barang_4.jpg', '2026-08-11', 'Foto inventaris barang 4'),
(5, 'barang_5.jpg', '2026-07-12', 'Foto inventaris barang 5'),
(6, 'barang_6.jpg', '2026-06-12', 'Foto inventaris barang 6'),
(7, 'barang_7.jpg', '2026-05-13', 'Foto inventaris barang 7'),
(8, 'barang_8.jpg', '2026-04-13', 'Foto inventaris barang 8'),
(9, 'barang_9.jpg', '2026-03-14', 'Foto inventaris barang 9'),
(10, 'barang_10.jpg', '2026-02-12', 'Foto inventaris barang 10'),
(11, 'barang_11.jpg', '2026-01-13', 'Foto inventaris barang 11'),
(12, 'barang_12.jpg', '2025-12-14', 'Foto inventaris barang 12'),
(13, 'barang_13.jpg', '2025-11-14', 'Foto inventaris barang 13'),
(14, 'barang_14.jpg', '2025-10-15', 'Foto inventaris barang 14'),
(15, 'barang_15.jpg', '2025-09-15', 'Foto inventaris barang 15'),
(16, 'barang_16.jpg', '2025-08-16', 'Foto inventaris barang 16'),
(17, 'barang_17.jpg', '2025-07-17', 'Foto inventaris barang 17'),
(18, 'barang_18.jpg', '2025-06-17', 'Foto inventaris barang 18'),
(19, 'barang_19.jpg', '2025-05-18', 'Foto inventaris barang 19'),
(20, 'barang_20.jpg', '2025-04-18', 'Foto inventaris barang 20');

INSERT INTO mutasi_barang (id_barang, id_lokasi_asal, id_lokasi_tujuan, id_admin, tanggal_mutasi, alasan_mutasi, keterangan) VALUES
(1, 1, 2, 1, '2026-11-09', 'Alasan mutasi 1', 'Mutasi lokasi barang 1'),
(2, 2, 3, 2, '2026-10-10', 'Alasan mutasi 2', 'Mutasi lokasi barang 2'),
(3, 3, 4, 3, '2026-09-10', 'Alasan mutasi 3', 'Mutasi lokasi barang 3'),
(4, 4, 5, 4, '2026-08-11', 'Alasan mutasi 4', 'Mutasi lokasi barang 4'),
(5, 5, 6, 5, '2026-07-12', 'Alasan mutasi 5', 'Mutasi lokasi barang 5'),
(6, 6, 7, 6, '2026-06-12', 'Alasan mutasi 6', 'Mutasi lokasi barang 6'),
(7, 7, 8, 7, '2026-05-13', 'Alasan mutasi 7', 'Mutasi lokasi barang 7'),
(8, 8, 9, 8, '2026-04-13', 'Alasan mutasi 8', 'Mutasi lokasi barang 8'),
(9, 9, 10, 9, '2026-03-14', 'Alasan mutasi 9', 'Mutasi lokasi barang 9'),
(10, 10, 11, 10, '2026-02-12', 'Alasan mutasi 10', 'Mutasi lokasi barang 10'),
(11, 11, 12, 11, '2026-01-13', 'Alasan mutasi 11', 'Mutasi lokasi barang 11'),
(12, 12, 13, 12, '2025-12-14', 'Alasan mutasi 12', 'Mutasi lokasi barang 12'),
(13, 13, 14, 13, '2025-11-14', 'Alasan mutasi 13', 'Mutasi lokasi barang 13'),
(14, 14, 15, 14, '2025-10-15', 'Alasan mutasi 14', 'Mutasi lokasi barang 14'),
(15, 15, 16, 15, '2025-09-15', 'Alasan mutasi 15', 'Mutasi lokasi barang 15'),
(16, 16, 17, 16, '2025-08-16', 'Alasan mutasi 16', 'Mutasi lokasi barang 16'),
(17, 17, 18, 17, '2025-07-17', 'Alasan mutasi 17', 'Mutasi lokasi barang 17'),
(18, 18, 19, 18, '2025-06-17', 'Alasan mutasi 18', 'Mutasi lokasi barang 18'),
(19, 19, 20, 19, '2025-05-18', 'Alasan mutasi 19', 'Mutasi lokasi barang 19'),
(20, 20, 1, 20, '2025-04-18', 'Alasan mutasi 20', 'Mutasi lokasi barang 20');

INSERT INTO riwayat_status (id_barang, id_status, id_admin, tanggal_perubahan, catatan) VALUES
(1, 1, 1, '2026-11-09', 'Perubahan status barang 1'),
(2, 2, 2, '2026-10-10', 'Perubahan status barang 2'),
(3, 3, 3, '2026-09-10', 'Perubahan status barang 3'),
(4, 4, 4, '2026-08-11', 'Perubahan status barang 4'),
(5, 5, 5, '2026-07-12', 'Perubahan status barang 5'),
(6, 6, 1, '2026-06-12', 'Perubahan status barang 6'),
(7, 7, 2, '2026-05-13', 'Perubahan status barang 7'),
(8, 8, 3, '2026-04-13', 'Perubahan status barang 8'),
(9, 9, 4, '2026-03-14', 'Perubahan status barang 9'),
(10, 10, 5, '2026-02-12', 'Perubahan status barang 10'),
(11, 11, 1, '2026-01-13', 'Perubahan status barang 11'),
(12, 12, 2, '2025-12-14', 'Perubahan status barang 12'),
(13, 13, 3, '2025-11-14', 'Perubahan status barang 13'),
(14, 14, 4, '2025-10-15', 'Perubahan status barang 14'),
(15, 15, 5, '2025-09-15', 'Perubahan status barang 15'),
(16, 16, 1, '2025-08-16', 'Perubahan status barang 16'),
(17, 17, 2, '2025-07-17', 'Perubahan status barang 17'),
(18, 18, 3, '2025-06-17', 'Perubahan status barang 18'),
(19, 19, 4, '2025-05-18', 'Perubahan status barang 19'),
(20, 20, 5, '2025-04-18', 'Perubahan status barang 20');

INSERT INTO barang_komponen (id_barang, id_komponen, jumlah, keterangan) VALUES
(1, 1, 1, 'Komponen terpasang pada barang 1'),
(2, 2, 1, 'Komponen terpasang pada barang 2'),
(3, 3, 1, 'Komponen terpasang pada barang 3'),
(4, 4, 1, 'Komponen terpasang pada barang 4'),
(5, 5, 1, 'Komponen terpasang pada barang 5'),
(6, 6, 1, 'Komponen terpasang pada barang 6'),
(7, 7, 1, 'Komponen terpasang pada barang 7'),
(8, 8, 1, 'Komponen terpasang pada barang 8'),
(9, 9, 1, 'Komponen terpasang pada barang 9'),
(10, 10, 1, 'Komponen terpasang pada barang 10'),
(11, 11, 1, 'Komponen terpasang pada barang 11'),
(12, 12, 1, 'Komponen terpasang pada barang 12'),
(13, 13, 1, 'Komponen terpasang pada barang 13'),
(14, 14, 1, 'Komponen terpasang pada barang 14'),
(15, 15, 1, 'Komponen terpasang pada barang 15'),
(16, 16, 1, 'Komponen terpasang pada barang 16'),
(17, 17, 1, 'Komponen terpasang pada barang 17'),
(18, 18, 1, 'Komponen terpasang pada barang 18'),
(19, 19, 1, 'Komponen terpasang pada barang 19'),
(20, 20, 1, 'Komponen terpasang pada barang 20');

INSERT INTO perawatan_suku_cadang (id_perawatan, id_suku_cadang, jumlah_digunakan, harga_satuan) VALUES
(1, 1, 1, 55000.0),
(2, 2, 1, 60000.0),
(3, 3, 1, 65000.0),
(4, 4, 1, 70000.0),
(5, 5, 1, 75000.0),
(6, 6, 1, 80000.0),
(7, 7, 1, 85000.0),
(8, 8, 1, 90000.0),
(9, 9, 1, 95000.0),
(10, 10, 1, 100000.0),
(11, 11, 1, 105000.0),
(12, 12, 1, 110000.0),
(13, 13, 1, 115000.0),
(14, 14, 1, 120000.0),
(15, 15, 1, 125000.0),
(16, 16, 1, 130000.0),
(17, 17, 1, 135000.0),
(18, 18, 1, 140000.0),
(19, 19, 1, 145000.0),
(20, 20, 1, 150000.0);


-- Pemeriksaan hasil:
-- USE database_inventaris_laboratorium;
-- SHOW TABLES;
-- SELECT COUNT(*) AS jumlah_tabel FROM information_schema.tables
-- WHERE table_schema = 'database_inventaris_laboratorium';
-- Contoh melihat data:
-- SELECT * FROM barang;
-- SELECT * FROM pengadaan;
