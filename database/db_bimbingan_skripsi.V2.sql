-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 02, 2026 at 02:28 AM
-- Server version: 8.4.3
-- PHP Version: 8.3.16

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `db_bimbingan_skripsi`
--

-- --------------------------------------------------------

--
-- Table structure for table `admin`
--

CREATE TABLE `admin` (
  `id_admin` int NOT NULL,
  `id_user` int NOT NULL,
  `level_akses` enum('super','regular') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'regular',
  `departemen` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Data administrator sistem';

--
-- Dumping data for table `admin`
--

INSERT INTO `admin` (`id_admin`, `id_user`, `level_akses`, `departemen`) VALUES
(1, 1, 'super', 'Bagian Akademik');

-- --------------------------------------------------------

--
-- Table structure for table `agenda_akademik`
--

CREATE TABLE `agenda_akademik` (
  `id_agenda` int NOT NULL,
  `nama` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tgl_mulai` date NOT NULL,
  `tgl_selesai` date DEFAULT NULL,
  `keterangan` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Tanggal penting semester';

-- --------------------------------------------------------

--
-- Table structure for table `bimbingan`
--

CREATE TABLE `bimbingan` (
  `id_bimbingan` int NOT NULL,
  `id_mahasiswa` int NOT NULL,
  `id_dosen` int NOT NULL,
  `id_judul` int NOT NULL,
  `no_sk` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `file_sk` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sk_tahun` smallint UNSIGNED DEFAULT NULL COMMENT 'Tahun pada nomor SK',
  `sk_urut` int UNSIGNED DEFAULT NULL COMMENT 'Nomor urut SK dalam tahun tsb',
  `tgl_sk` date DEFAULT NULL COMMENT 'Tanggal SK ditetapkan',
  `kode_verifikasi` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Kode verifikasi keaslian SK',
  `semester` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tgl_mulai` date NOT NULL,
  `tgl_selesai` date DEFAULT NULL,
  `total_sesi` smallint UNSIGNED NOT NULL DEFAULT '0',
  `status` enum('aktif','selesai','dihentikan') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'aktif'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Relasi aktif bimbingan mahasiswa–dosen';

--
-- Triggers `bimbingan`
--
DELIMITER $$
CREATE TRIGGER `trg_bimbingan_insert` AFTER INSERT ON `bimbingan` FOR EACH ROW BEGIN
    IF NEW.status = 'aktif' THEN
        UPDATE dosen SET terisi = terisi + 1
        WHERE id_dosen = NEW.id_dosen;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_bimbingan_update` AFTER UPDATE ON `bimbingan` FOR EACH ROW BEGIN
    IF OLD.status = 'aktif'
       AND NEW.status IN ('selesai','dihentikan') THEN
        UPDATE dosen SET terisi = GREATEST(terisi - 1, 0)
        WHERE id_dosen = NEW.id_dosen;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `catatan_bimbingan`
--

CREATE TABLE `catatan_bimbingan` (
  `id_catatan` int NOT NULL,
  `id_sesi` int NOT NULL,
  `isi_catatan` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `keputusan` enum('disetujui','revisi','ditolak') COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_lampiran` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bab_terkait` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Catatan dosen setelah sesi bimbingan';

-- --------------------------------------------------------

--
-- Table structure for table `dokumen`
--

CREATE TABLE `dokumen` (
  `id_dokumen` int NOT NULL,
  `id_mahasiswa` int NOT NULL,
  `nama_dokumen` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `jenis_bab` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `versi` tinyint UNSIGNED NOT NULL DEFAULT '1',
  `file_path` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ukuran_kb` int UNSIGNED NOT NULL,
  `format_file` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pdf',
  `status` enum('menunggu','direvisi','disetujui') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'menunggu',
  `tgl_upload` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Dokumen skripsi yang diunggah mahasiswa';

-- --------------------------------------------------------

--
-- Table structure for table `dosen`
--

CREATE TABLE `dosen` (
  `id_dosen` int NOT NULL,
  `id_user` int NOT NULL,
  `id_prodi` int NOT NULL,
  `nip` varchar(20) COLLATE utf8mb4_general_ci NOT NULL,
  `jabatan_fungsional` enum('Tenaga Pengajar','Asisten Ahli','Lektor','Lektor Kepala','Guru Besar') COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'Jabatan Fungsional Akademik Dosen',
  `keahlian` enum('Rekayasa Perangkat Lunak & Web','Pemrograman Mobile','Kecerdasan Buatan & Machine Learning','Data Science & Analitik','Internet of Things (IoT)','Keamanan Siber & Jaringan','Manajemen Sistem Informasi') COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'Bidang Keahlian Dosen Ilkom',
  `kuota_bimbingan` tinyint UNSIGNED NOT NULL DEFAULT '10',
  `terisi` tinyint UNSIGNED NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `dosen`
--

INSERT INTO `dosen` (`id_dosen`, `id_user`, `id_prodi`, `nip`, `jabatan_fungsional`, `keahlian`, `kuota_bimbingan`, `terisi`) VALUES
(5, 18, 1, '1000010326', 'Tenaga Pengajar', 'Internet of Things (IoT)', 10, 0),
(6, 20, 2, '1980020221', 'Tenaga Pengajar', 'Rekayasa Perangkat Lunak & Web', 3, 0);

-- --------------------------------------------------------

--
-- Table structure for table `judul_skripsi`
--

CREATE TABLE `judul_skripsi` (
  `id_judul` int NOT NULL,
  `id_mahasiswa` int NOT NULL,
  `judul_indonesia` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `judul_alternatif_1` text COLLATE utf8mb4_unicode_ci,
  `judul_alternatif_2` text COLLATE utf8mb4_unicode_ci,
  `bidang_penelitian` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `latar_belakang` text COLLATE utf8mb4_unicode_ci,
  `metode_penelitian` enum('Agile Software Development','Waterfall Model','RAD (Rapid Application Development)','Prototyping','CRISP-DM (Data Science)','Riset Eksperimental','Kuantitatif','Kualitatif','Lainnya') COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Metode pengembangan aplikasi atau penelitian',
  `iterasi` tinyint UNSIGNED NOT NULL DEFAULT '1',
  `usulan_dosen` int DEFAULT NULL COMMENT 'ID Dosen yang diusulkan oleh mahasiswa',
  `status` enum('draft','diajukan','revisi','disetujui','ditolak') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'draft',
  `tgl_pengajuan` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `file_proposal` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `file_transkrip` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Riwayat pengajuan judul skripsi';

--
-- Dumping data for table `judul_skripsi`
--

INSERT INTO `judul_skripsi` (`id_judul`, `id_mahasiswa`, `judul_indonesia`, `judul_alternatif_1`, `judul_alternatif_2`, `bidang_penelitian`, `latar_belakang`, `metode_penelitian`, `iterasi`, `usulan_dosen`, `status`, `tgl_pengajuan`, `file_proposal`, `file_transkrip`) VALUES
(9, 8, 'Rancang Bangun Prototipe Sistem Keamanan Rumah Pintar Berbasis IoT Menggunakan Pengenalan Wajah dan Notifikasi Telegram.', 'Pengembangan Purwarupa Sistem Otomatisasi Pencahayaan dan Pendingin Ruangan Berbasis IoT untuk Efisiensi Energi Rumah Pintar.', 'Prototipe Alat Deteksi Kebocoran Gas LPG dan Kebakaran pada Smart Home Berbasis IoT Menggunakan Sensor MQ-2.', 'Internet of Things (IoT)', 'Rumah merupakan aset berharga yang berfungsi sebagai tempat berlindung sekaligus ruang privasi utama bagi setiap keluarga. Seiring dengan peningkatan mobilitas masyarakat, rumah sering kali ditinggalkan dalam keadaan kosong dalam waktu yang cukup lama. Kondisi ini memicu berbagai risiko domestik yang mengancam rumah tinggal, yang secara garis besar dikelompokkan ke dalam tiga masalah utama: ancaman kriminalitas (keamanan), pemborosan konsumsi listrik (efisiensi energi), dan risiko bencana internal seperti kebakaran (keselamatan).Dari sisi keamanan, metode konvensional seperti kunci manual dan kamera CCTV statis dinilai kurang optimal karena tidak mampu memberikan peringatan dini (real-time) saat terjadi pembobolan. Dari sisi efisiensi energi, kelalaian penghuni dalam mematikan perangkat elektronik seperti lampu dan pendingin ruangan (AC) saat bepergian memicu pembengkakan tagihan listrik secara signifikan. Sementara dari sisi keselamatan, kebocoran gas LPG dan hubungan arus pendek listrik yang terlambat disadari sering kali menjadi pemicu utama kebakaran hebat yang menimbulkan kerugian materiil hingga korban jiwa. Selama ini, solusi untuk ketiga masalah tersebut masih bersifat parsial atau berdiri sendiri-sendiri, sehingga kurang praktis dan mahal dalam implementasinya.\r\n\r\nPerkembangan teknologi Internet of Things (IoT) membuka peluang besar untuk mengintegrasikan solusi-solusi tersebut ke dalam satu kesatuan sistem rumah pintar (smart home). Dengan memanfaatkan mikrokontroler sebagai pusat kendali yang terhubung ke internet, berbagai parameter rumah dapat dipantau dari jarak jauh. Keamanan dapat ditingkatkan melalui teknologi pemindaian wajah (face recognition) yang mengirimkan notifikasi instan ke ponsel pemilik rumah. Efisiensi energi dapat dicapai melalui otomatisasi lampu dan AC menggunakan sensor kehadiran manusia dan sensor suhu. Sedangkan aspek keselamatan dapat dijamin dengan menempatkan sensor pendeteksi gas dan asap yang mampu memicu alarm serta mengirim peringatan darurat secara otomatis saat potensi kebakaran terdeteksi.Oleh karena itu, penelitian ini bertujuan untuk mengembangkan sebuah prototipe ekosistem smart home yang terintegrasi secara menyeluruh. Pendekatan metode prototyping dipilih dalam penelitian ini agar setiap sub-sistem—baik fitur keamanan, efisiensi, maupun keselamatan—dapat dirancang, diuji, dan dievaluasi secara bertahap. Melalui metode ini, interaksi antar-sensor dan ketepatan respons sistem dapat divalidasi dengan optimal sebelum diimplementasikan pada skala rumah tinggal yang sebenarnya.', 'Prototyping', 1, NULL, 'disetujui', '2026-06-02 07:46:42', NULL, 'uploads/syarat_8_6a1e27f2a97d3.pdf');

-- --------------------------------------------------------

--
-- Table structure for table `komentar_dokumen`
--

CREATE TABLE `komentar_dokumen` (
  `id_komentar` int NOT NULL,
  `id_dokumen` int NOT NULL,
  `id_revisi` int DEFAULT NULL COMMENT 'Diisi jika menanggapi catatan revisi tertentu',
  `id_user` int NOT NULL,
  `isi` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Diskusi mahasiswa-dosen per dokumen';

-- --------------------------------------------------------

--
-- Table structure for table `mahasiswa`
--

CREATE TABLE `mahasiswa` (
  `id_mahasiswa` int NOT NULL,
  `id_user` int NOT NULL,
  `id_prodi` int NOT NULL,
  `nim` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `angkatan` year NOT NULL,
  `status_skripsi` enum('belum','proses','selesai') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'belum',
  `no_telepon` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Data profil mahasiswa';

--
-- Dumping data for table `mahasiswa`
--

INSERT INTO `mahasiswa` (`id_mahasiswa`, `id_user`, `id_prodi`, `nim`, `angkatan`, `status_skripsi`, `no_telepon`) VALUES
(8, 15, 1, '231011403449', '2023', 'belum', NULL),
(9, 16, 1, '231011403460', '2023', 'belum', NULL),
(10, 17, 1, '231011403426', '2023', 'belum', NULL),
(11, 19, 1, '231011401421', '2023', 'belum', NULL),
(12, 21, 1, '231011402222', '2023', 'belum', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `nilai_ujian`
--

CREATE TABLE `nilai_ujian` (
  `id_ujian` int NOT NULL,
  `id_dosen` int NOT NULL,
  `peran` enum('pembimbing','penguji') COLLATE utf8mb4_unicode_ci NOT NULL,
  `n_penulisan` tinyint UNSIGNED NOT NULL,
  `n_presentasi` tinyint UNSIGNED NOT NULL,
  `n_penguasaan` tinyint UNSIGNED NOT NULL,
  `n_metodologi` tinyint UNSIGNED NOT NULL,
  `catatan` text COLLATE utf8mb4_unicode_ci,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Nilai rubrik per dosen per ujian';

-- --------------------------------------------------------

--
-- Table structure for table `notifikasi`
--

CREATE TABLE `notifikasi` (
  `id_notif` int NOT NULL,
  `id_user` int NOT NULL,
  `judul` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pesan` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipe` enum('info','sukses','peringatan','error') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'info',
  `tautan` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `modul` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Log notifikasi untuk semua pengguna';

--
-- Dumping data for table `notifikasi`
--

INSERT INTO `notifikasi` (`id_notif`, `id_user`, `judul`, `pesan`, `tipe`, `tautan`, `modul`, `is_read`, `created_at`) VALUES
(25, 15, 'Judul Skripsi Disetujui!', 'Selamat! Judul Anda telah disetujui. Silakan tunggu penetapan Dosen Pembimbing.', 'sukses', NULL, 'judul', 0, '2026-06-02 08:39:46'),
(26, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 22:42:12'),
(28, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-01 22:42:33'),
(29, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 22:48:13'),
(31, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-01 22:48:34'),
(32, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 22:55:55'),
(34, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-01 22:56:15'),
(35, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 23:00:05'),
(37, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-01 23:00:26'),
(38, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 23:31:21'),
(40, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-01 23:31:42'),
(41, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 23:40:08'),
(43, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-01 23:40:24'),
(44, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 23:48:31'),
(46, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 23:51:36'),
(48, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 23:52:36'),
(50, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 23:53:30'),
(52, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 23:53:48'),
(54, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-01 23:57:20'),
(56, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 00:01:04'),
(58, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 00:02:41'),
(60, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-02 00:03:01'),
(61, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-02 00:04:22'),
(62, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-02 00:06:06'),
(63, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 00:10:13'),
(65, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 00:12:51'),
(67, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 00:19:25'),
(69, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 00:19:30'),
(71, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-02 00:19:34'),
(72, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 00:29:29'),
(74, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 00:29:34'),
(76, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-02 00:29:38'),
(77, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 05:39:16'),
(79, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 05:39:21'),
(81, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-02 05:39:25'),
(84, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 08:21:58'),
(86, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 08:22:04'),
(88, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-02 08:22:08'),
(89, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 08:50:30'),
(91, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 08:50:35'),
(93, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-02 08:50:40'),
(94, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 09:01:45'),
(96, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 09:01:50'),
(98, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-02 09:01:54'),
(103, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 09:24:48'),
(105, 1, 'Pengajuan judul baru', 'Mhs Uji mengajukan judul: Sistem Informasi Bimbingan Skripsi Berbasis Web', 'info', 'admin/validasi_judul.php', 'judul', 1, '2026-12-02 09:24:54'),
(107, 1, 'Usulan pembimbing baru', 'Mhs Uji mengusulkan dosen pembimbing dan menunggu penerbitan SK.', 'info', 'admin/relasi.php', 'relasi', 0, '2026-12-02 09:24:58');

-- --------------------------------------------------------

--
-- Table structure for table `pengaturan`
--

CREATE TABLE `pengaturan` (
  `nama_key` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nilai_value` text COLLATE utf8mb4_unicode_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Tabel konfigurasi umum sistem';

--
-- Dumping data for table `pengaturan`
--

INSERT INTO `pengaturan` (`nama_key`, `nilai_value`) VALUES
('batas_tidak_aktif_hari', '30'),
('default_kuota_dosen', '10'),
('kontak_prodi', 'Bagian Akademik Fakultas Ilmu Komputer, Gedung A Lt. 1 (Seninâ€“Jumat, 08.00â€“15.00)'),
('maksimal_kuota_dosen', '20'),
('nama_institusi', 'University of Birmingham'),
('pengingat_terakhir', '2026-12-02 02:23:27'),
('semester_aktif', 'Genap'),
('sk_alamat', 'Edgbaston, Birmingham B15 2TT, United Kingdom'),
('sk_institusi', 'University of Birmingham'),
('sk_jabatan_ttd', 'Dean of School of Computing and Digital Technology'),
('sk_penandatangan', 'Dr. Sarah J. Williams'),
('sk_tempat', 'Birmingham, United Kingdom'),
('sk_unit', 'School of Computing and Digital Technology'),
('tahun_akademik', '2025/2026');

-- --------------------------------------------------------

--
-- Table structure for table `pengingat_log`
--

CREATE TABLE `pengingat_log` (
  `jenis` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ref_id` int NOT NULL,
  `id_user` int NOT NULL,
  `periode` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Pengingat otomatis yang sudah terkirim';

-- --------------------------------------------------------

--
-- Table structure for table `penguji_ujian`
--

CREATE TABLE `penguji_ujian` (
  `id_ujian` int NOT NULL,
  `id_dosen` int NOT NULL,
  `peran` enum('ketua','anggota') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'anggota'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Dosen penguji per ujian';

-- --------------------------------------------------------

--
-- Table structure for table `pengumuman`
--

CREATE TABLE `pengumuman` (
  `id_pengumuman` int NOT NULL,
  `judul` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `isi` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `target_role` enum('semua','mahasiswa','dosen') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'semua',
  `id_prodi` int DEFAULT NULL COMMENT 'NULL = semua prodi',
  `disematkan` tinyint(1) NOT NULL DEFAULT '0',
  `berlaku_sampai` date DEFAULT NULL COMMENT 'NULL = tidak kedaluwarsa',
  `dibuat_oleh` int NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Pengumuman dari admin';

-- --------------------------------------------------------

--
-- Table structure for table `permintaan_reset`
--

CREATE TABLE `permintaan_reset` (
  `id_permintaan` int NOT NULL,
  `id_user` int NOT NULL,
  `status` enum('menunggu','selesai','ditolak') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'menunggu',
  `catatan` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `diproses_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Permintaan reset kata sandi ke admin';

-- --------------------------------------------------------

--
-- Table structure for table `program_studi`
--

CREATE TABLE `program_studi` (
  `id_prodi` int NOT NULL,
  `kode_prodi` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nama_prodi` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `jenjang` enum('D3','S1','S2','S3') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'S1',
  `fakultas` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `akreditasi` char(1) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Referensi program studi yang tersedia';

--
-- Dumping data for table `program_studi`
--

INSERT INTO `program_studi` (`id_prodi`, `kode_prodi`, `nama_prodi`, `jenjang`, `fakultas`, `akreditasi`, `created_at`, `updated_at`) VALUES
(1, 'TIF', 'Teknik Informatika', 'S1', 'Fakultas Ilmu Komputer', 'A', '2026-03-09 22:41:38', '2026-03-09 22:41:38'),
(2, 'SIF', 'Sistem Informasi', 'S1', 'Fakultas Ilmu Komputer', 'A', '2026-03-09 22:41:38', '2026-03-09 22:41:38');

-- --------------------------------------------------------

--
-- Table structure for table `revisi`
--

CREATE TABLE `revisi` (
  `id_revisi` int NOT NULL,
  `id_dokumen` int NOT NULL,
  `id_dosen` int NOT NULL,
  `catatan_revisi` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `halaman_revisi` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `prioritas` enum('minor','mayor','kritis') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'minor',
  `status` enum('belum','sudah') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'belum',
  `tgl_revisi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Catatan revisi dosen untuk dokumen mahasiswa';

-- --------------------------------------------------------

--
-- Table structure for table `sesi_bimbingan`
--

CREATE TABLE `sesi_bimbingan` (
  `id_sesi` int NOT NULL,
  `id_bimbingan` int NOT NULL,
  `id_slot` int DEFAULT NULL,
  `tgl_sesi` date NOT NULL,
  `waktu_mulai` time NOT NULL,
  `durasi_menit` smallint UNSIGNED DEFAULT NULL,
  `topik` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `metode` enum('tatap_muka','zoom','gmeet','lainnya') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'tatap_muka',
  `lokasi_link` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('dijadwalkan','dikonfirmasi','selesai','batal') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'dijadwalkan'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Setiap pertemuan sesi bimbingan';

--
-- Triggers `sesi_bimbingan`
--
DELIMITER $$
CREATE TRIGGER `trg_sesi_selesai` AFTER UPDATE ON `sesi_bimbingan` FOR EACH ROW BEGIN
    IF NEW.status = 'selesai' AND OLD.status != 'selesai' THEN
        UPDATE bimbingan
        SET total_sesi = total_sesi + 1
        WHERE id_bimbingan = NEW.id_bimbingan;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `sk_nomor`
--

CREATE TABLE `sk_nomor` (
  `tahun` smallint UNSIGNED NOT NULL,
  `terakhir` int UNSIGNED NOT NULL DEFAULT '0' COMMENT 'Nomor urut terakhir yang terbit'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Penghitung nomor SK bimbingan per tahun';

-- --------------------------------------------------------

--
-- Table structure for table `slot_dosen`
--

CREATE TABLE `slot_dosen` (
  `id_slot` int NOT NULL,
  `id_dosen` int NOT NULL,
  `tgl` date NOT NULL,
  `jam_mulai` time NOT NULL,
  `jam_selesai` time NOT NULL,
  `kuota` tinyint UNSIGNED NOT NULL DEFAULT '1',
  `metode` enum('tatap_muka','zoom','gmeet','lainnya') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'tatap_muka',
  `lokasi_link` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Jam konsultasi yang dibuka dosen';

-- --------------------------------------------------------

--
-- Table structure for table `template_dokumen`
--

CREATE TABLE `template_dokumen` (
  `id_template` int NOT NULL,
  `nama` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kategori` enum('proposal','bab','pengesahan','formulir','lainnya') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'lainnya',
  `keterangan` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `file_path` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ukuran_kb` int UNSIGNED NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Template dokumen skripsi';

-- --------------------------------------------------------

--
-- Table structure for table `ujian`
--

CREATE TABLE `ujian` (
  `id_ujian` int NOT NULL,
  `id_bimbingan` int NOT NULL,
  `jenis` enum('seminar_proposal','sidang_akhir') COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('diajukan','disetujui_pembimbing','terjadwal','selesai','ditolak') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'diajukan',
  `file_berkas` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `catatan_mhs` text COLLATE utf8mb4_unicode_ci,
  `catatan_pembimbing` text COLLATE utf8mb4_unicode_ci,
  `tgl_ujian` date DEFAULT NULL,
  `waktu_mulai` time DEFAULT NULL,
  `ruang` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hasil` enum('lulus','lulus_revisi','tidak_lulus') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nilai_akhir` decimal(5,2) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Pendaftaran seminar proposal dan sidang';

-- --------------------------------------------------------

--
-- Table structure for table `user`
--

CREATE TABLE `user` (
  `id_user` int NOT NULL,
  `nama_lengkap` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('mahasiswa','dosen','admin') COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('aktif','nonaktif') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'aktif',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `last_login` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Tabel induk autentikasi semua pengguna';

--
-- Dumping data for table `user`
--

INSERT INTO `user` (`id_user`, `nama_lengkap`, `email`, `password_hash`, `role`, `status`, `created_at`, `updated_at`, `last_login`) VALUES
(1, 'Admin Akademik', 'admin@univ.ac.id', '$2y$10$4Sn1FJutYp8uq2yWaOytP.q/YvP/DHqDb8IMjHoKqXnOaa98efmoK', 'admin', 'aktif', '2026-03-09 22:41:38', '2026-12-02 02:27:24', '2026-12-02 09:27:24'),
(15, 'Muhammad Keisa Nabhan', 'kaisanabhan@univ.ac.id', '$2y$10$Ak7TyHqtJlThVluGnG2Q/OnlDVYsI50qsV3JSmuCniujDRDfD7xi6', 'mahasiswa', 'aktif', '2026-06-01 16:13:01', '2026-12-01 10:49:59', '2026-12-01 17:49:59'),
(16, 'Danang Wijanarko', 'danangw@univ.ac.id', '$2y$10$XqI07x35CSqIT5YPL6GOlu36HDZA22aGgf/MsVvPpiT4m/3tyNisC', 'mahasiswa', 'aktif', '2026-06-01 16:15:08', '2026-12-01 09:05:57', '2026-12-01 16:05:57'),
(17, 'Marfin Nurhidayat', 'marfinn@univ.ac.id', '$2y$10$qR/q9k.eRuBa.Tj3p4M.p.SBUgCSYRaah0/9HUfrj.OAfEwPsQJ0a', 'mahasiswa', 'aktif', '2026-06-01 16:15:48', '2026-12-02 02:24:32', '2026-12-02 09:24:32'),
(18, 'Mahabarata', 'maha@univ.ac.id', '6a43336baf50915c0042ba1ccecc7c75072763569bf8ad735bd7f6b4419ceb67', 'dosen', 'aktif', '2026-06-02 00:54:58', '2026-06-02 01:18:32', '2026-06-02 08:18:32'),
(19, 'Fajar Firdaus', 'fajarf@univ.ac.id', 'eb67db6839be4d7309b3a070101dc9756e443291a945df9d0b8afa433678cb44', 'mahasiswa', 'aktif', '2026-06-02 01:13:33', '2026-12-02 02:24:35', '2026-06-02 08:14:03'),
(20, 'Carrick Michael', 'michaelc@univ.ac.id', '$2y$10$d8nJ1GW5YLbsUQlm1NP4tO0YMXF102StkI5DVW.5hcJdzhNPWB7s2', 'dosen', 'aktif', '2026-06-02 02:29:01', '2026-12-02 02:26:01', '2026-12-02 09:26:01'),
(21, 'Rizki Indra Jaya', 'rizkyjaya@univ.ac.id', 'eb67db6839be4d7309b3a070101dc9756e443291a945df9d0b8afa433678cb44', 'mahasiswa', 'aktif', '2026-06-02 02:36:42', '2026-06-02 02:36:42', NULL);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin`
--
ALTER TABLE `admin`
  ADD PRIMARY KEY (`id_admin`),
  ADD UNIQUE KEY `uq_user_admin` (`id_user`);

--
-- Indexes for table `agenda_akademik`
--
ALTER TABLE `agenda_akademik`
  ADD PRIMARY KEY (`id_agenda`),
  ADD KEY `idx_agenda_tgl` (`tgl_mulai`);

--
-- Indexes for table `bimbingan`
--
ALTER TABLE `bimbingan`
  ADD PRIMARY KEY (`id_bimbingan`),
  ADD UNIQUE KEY `uq_bimbingan_sk_nomor` (`sk_tahun`,`sk_urut`),
  ADD UNIQUE KEY `uq_bimbingan_sk_kode` (`kode_verifikasi`),
  ADD KEY `idx_bimb_mhs` (`id_mahasiswa`),
  ADD KEY `idx_bimb_dosen` (`id_dosen`),
  ADD KEY `idx_bimb_judul` (`id_judul`),
  ADD KEY `idx_bimb_status` (`status`);

--
-- Indexes for table `catatan_bimbingan`
--
ALTER TABLE `catatan_bimbingan`
  ADD PRIMARY KEY (`id_catatan`),
  ADD KEY `idx_cat_sesi` (`id_sesi`),
  ADD KEY `idx_cat_keputusan` (`keputusan`);

--
-- Indexes for table `dokumen`
--
ALTER TABLE `dokumen`
  ADD PRIMARY KEY (`id_dokumen`),
  ADD KEY `idx_dok_mhs` (`id_mahasiswa`),
  ADD KEY `idx_dok_status` (`status`);

--
-- Indexes for table `dosen`
--
ALTER TABLE `dosen`
  ADD PRIMARY KEY (`id_dosen`),
  ADD UNIQUE KEY `uq_nip` (`nip`),
  ADD UNIQUE KEY `uq_user_dosen` (`id_user`),
  ADD KEY `idx_prodi_dsn` (`id_prodi`);

--
-- Indexes for table `judul_skripsi`
--
ALTER TABLE `judul_skripsi`
  ADD PRIMARY KEY (`id_judul`),
  ADD KEY `idx_judul_mhs` (`id_mahasiswa`),
  ADD KEY `idx_judul_status` (`status`);

--
-- Indexes for table `komentar_dokumen`
--
ALTER TABLE `komentar_dokumen`
  ADD PRIMARY KEY (`id_komentar`),
  ADD KEY `idx_kom_dok` (`id_dokumen`,`created_at`),
  ADD KEY `fk_kom_rev` (`id_revisi`),
  ADD KEY `fk_kom_user` (`id_user`);

--
-- Indexes for table `mahasiswa`
--
ALTER TABLE `mahasiswa`
  ADD PRIMARY KEY (`id_mahasiswa`),
  ADD UNIQUE KEY `uq_nim` (`nim`),
  ADD UNIQUE KEY `uq_user_mahasiswa` (`id_user`),
  ADD KEY `idx_prodi_mhs` (`id_prodi`),
  ADD KEY `idx_angkatan` (`angkatan`);

--
-- Indexes for table `nilai_ujian`
--
ALTER TABLE `nilai_ujian`
  ADD PRIMARY KEY (`id_ujian`,`id_dosen`),
  ADD KEY `fk_nu_dosen` (`id_dosen`);

--
-- Indexes for table `notifikasi`
--
ALTER TABLE `notifikasi`
  ADD PRIMARY KEY (`id_notif`),
  ADD KEY `idx_notif_user` (`id_user`),
  ADD KEY `idx_notif_read` (`is_read`),
  ADD KEY `idx_notif_tipe` (`tipe`);

--
-- Indexes for table `pengaturan`
--
ALTER TABLE `pengaturan`
  ADD PRIMARY KEY (`nama_key`);

--
-- Indexes for table `pengingat_log`
--
ALTER TABLE `pengingat_log`
  ADD PRIMARY KEY (`jenis`,`ref_id`,`id_user`,`periode`);

--
-- Indexes for table `penguji_ujian`
--
ALTER TABLE `penguji_ujian`
  ADD PRIMARY KEY (`id_ujian`,`id_dosen`),
  ADD KEY `fk_pu_dosen` (`id_dosen`);

--
-- Indexes for table `pengumuman`
--
ALTER TABLE `pengumuman`
  ADD PRIMARY KEY (`id_pengumuman`),
  ADD KEY `idx_peng_aktif` (`berlaku_sampai`),
  ADD KEY `fk_peng_user` (`dibuat_oleh`),
  ADD KEY `fk_peng_prodi` (`id_prodi`);

--
-- Indexes for table `permintaan_reset`
--
ALTER TABLE `permintaan_reset`
  ADD PRIMARY KEY (`id_permintaan`),
  ADD KEY `idx_reset_status` (`status`),
  ADD KEY `fk_reset_user` (`id_user`);

--
-- Indexes for table `program_studi`
--
ALTER TABLE `program_studi`
  ADD PRIMARY KEY (`id_prodi`),
  ADD UNIQUE KEY `uq_kode_prodi` (`kode_prodi`);

--
-- Indexes for table `revisi`
--
ALTER TABLE `revisi`
  ADD PRIMARY KEY (`id_revisi`),
  ADD KEY `idx_rev_dok` (`id_dokumen`),
  ADD KEY `idx_rev_dosen` (`id_dosen`),
  ADD KEY `idx_rev_status` (`status`);

--
-- Indexes for table `sesi_bimbingan`
--
ALTER TABLE `sesi_bimbingan`
  ADD PRIMARY KEY (`id_sesi`),
  ADD KEY `idx_sesi_bimb` (`id_bimbingan`),
  ADD KEY `idx_sesi_tgl` (`tgl_sesi`),
  ADD KEY `idx_sesi_status` (`status`),
  ADD KEY `idx_sesi_slot` (`id_slot`);

--
-- Indexes for table `sk_nomor`
--
ALTER TABLE `sk_nomor`
  ADD PRIMARY KEY (`tahun`);

--
-- Indexes for table `slot_dosen`
--
ALTER TABLE `slot_dosen`
  ADD PRIMARY KEY (`id_slot`),
  ADD KEY `idx_slot_dosen_tgl` (`id_dosen`,`tgl`);

--
-- Indexes for table `template_dokumen`
--
ALTER TABLE `template_dokumen`
  ADD PRIMARY KEY (`id_template`);

--
-- Indexes for table `ujian`
--
ALTER TABLE `ujian`
  ADD PRIMARY KEY (`id_ujian`),
  ADD KEY `idx_ujian_bimb` (`id_bimbingan`);

--
-- Indexes for table `user`
--
ALTER TABLE `user`
  ADD PRIMARY KEY (`id_user`),
  ADD UNIQUE KEY `uq_email` (`email`),
  ADD KEY `idx_role` (`role`),
  ADD KEY `idx_status` (`status`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admin`
--
ALTER TABLE `admin`
  MODIFY `id_admin` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `agenda_akademik`
--
ALTER TABLE `agenda_akademik`
  MODIFY `id_agenda` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `bimbingan`
--
ALTER TABLE `bimbingan`
  MODIFY `id_bimbingan` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `catatan_bimbingan`
--
ALTER TABLE `catatan_bimbingan`
  MODIFY `id_catatan` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `dokumen`
--
ALTER TABLE `dokumen`
  MODIFY `id_dokumen` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `dosen`
--
ALTER TABLE `dosen`
  MODIFY `id_dosen` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT for table `judul_skripsi`
--
ALTER TABLE `judul_skripsi`
  MODIFY `id_judul` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=40;

--
-- AUTO_INCREMENT for table `komentar_dokumen`
--
ALTER TABLE `komentar_dokumen`
  MODIFY `id_komentar` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `mahasiswa`
--
ALTER TABLE `mahasiswa`
  MODIFY `id_mahasiswa` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=36;

--
-- AUTO_INCREMENT for table `notifikasi`
--
ALTER TABLE `notifikasi`
  MODIFY `id_notif` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=109;

--
-- AUTO_INCREMENT for table `pengumuman`
--
ALTER TABLE `pengumuman`
  MODIFY `id_pengumuman` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `permintaan_reset`
--
ALTER TABLE `permintaan_reset`
  MODIFY `id_permintaan` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `program_studi`
--
ALTER TABLE `program_studi`
  MODIFY `id_prodi` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `revisi`
--
ALTER TABLE `revisi`
  MODIFY `id_revisi` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `sesi_bimbingan`
--
ALTER TABLE `sesi_bimbingan`
  MODIFY `id_sesi` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `slot_dosen`
--
ALTER TABLE `slot_dosen`
  MODIFY `id_slot` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `template_dokumen`
--
ALTER TABLE `template_dokumen`
  MODIFY `id_template` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `ujian`
--
ALTER TABLE `ujian`
  MODIFY `id_ujian` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `user`
--
ALTER TABLE `user`
  MODIFY `id_user` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=67;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `admin`
--
ALTER TABLE `admin`
  ADD CONSTRAINT `fk_admin_user` FOREIGN KEY (`id_user`) REFERENCES `user` (`id_user`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `bimbingan`
--
ALTER TABLE `bimbingan`
  ADD CONSTRAINT `fk_bimb_dosen` FOREIGN KEY (`id_dosen`) REFERENCES `dosen` (`id_dosen`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_bimb_judul` FOREIGN KEY (`id_judul`) REFERENCES `judul_skripsi` (`id_judul`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_bimb_mhs` FOREIGN KEY (`id_mahasiswa`) REFERENCES `mahasiswa` (`id_mahasiswa`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `catatan_bimbingan`
--
ALTER TABLE `catatan_bimbingan`
  ADD CONSTRAINT `fk_cat_sesi` FOREIGN KEY (`id_sesi`) REFERENCES `sesi_bimbingan` (`id_sesi`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `dokumen`
--
ALTER TABLE `dokumen`
  ADD CONSTRAINT `fk_dok_mhs` FOREIGN KEY (`id_mahasiswa`) REFERENCES `mahasiswa` (`id_mahasiswa`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `dosen`
--
ALTER TABLE `dosen`
  ADD CONSTRAINT `fk_dsn_prodi` FOREIGN KEY (`id_prodi`) REFERENCES `program_studi` (`id_prodi`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_dsn_user` FOREIGN KEY (`id_user`) REFERENCES `user` (`id_user`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `judul_skripsi`
--
ALTER TABLE `judul_skripsi`
  ADD CONSTRAINT `fk_judul_mhs` FOREIGN KEY (`id_mahasiswa`) REFERENCES `mahasiswa` (`id_mahasiswa`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `komentar_dokumen`
--
ALTER TABLE `komentar_dokumen`
  ADD CONSTRAINT `fk_kom_dok` FOREIGN KEY (`id_dokumen`) REFERENCES `dokumen` (`id_dokumen`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_kom_rev` FOREIGN KEY (`id_revisi`) REFERENCES `revisi` (`id_revisi`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_kom_user` FOREIGN KEY (`id_user`) REFERENCES `user` (`id_user`) ON DELETE CASCADE;

--
-- Constraints for table `mahasiswa`
--
ALTER TABLE `mahasiswa`
  ADD CONSTRAINT `fk_mhs_prodi` FOREIGN KEY (`id_prodi`) REFERENCES `program_studi` (`id_prodi`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_mhs_user` FOREIGN KEY (`id_user`) REFERENCES `user` (`id_user`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `nilai_ujian`
--
ALTER TABLE `nilai_ujian`
  ADD CONSTRAINT `fk_nu_dosen` FOREIGN KEY (`id_dosen`) REFERENCES `dosen` (`id_dosen`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_nu_ujian` FOREIGN KEY (`id_ujian`) REFERENCES `ujian` (`id_ujian`) ON DELETE CASCADE;

--
-- Constraints for table `notifikasi`
--
ALTER TABLE `notifikasi`
  ADD CONSTRAINT `fk_notif_user` FOREIGN KEY (`id_user`) REFERENCES `user` (`id_user`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `penguji_ujian`
--
ALTER TABLE `penguji_ujian`
  ADD CONSTRAINT `fk_pu_dosen` FOREIGN KEY (`id_dosen`) REFERENCES `dosen` (`id_dosen`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_pu_ujian` FOREIGN KEY (`id_ujian`) REFERENCES `ujian` (`id_ujian`) ON DELETE CASCADE;

--
-- Constraints for table `pengumuman`
--
ALTER TABLE `pengumuman`
  ADD CONSTRAINT `fk_peng_prodi` FOREIGN KEY (`id_prodi`) REFERENCES `program_studi` (`id_prodi`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_peng_user` FOREIGN KEY (`dibuat_oleh`) REFERENCES `user` (`id_user`) ON DELETE CASCADE;

--
-- Constraints for table `permintaan_reset`
--
ALTER TABLE `permintaan_reset`
  ADD CONSTRAINT `fk_reset_user` FOREIGN KEY (`id_user`) REFERENCES `user` (`id_user`) ON DELETE CASCADE;

--
-- Constraints for table `revisi`
--
ALTER TABLE `revisi`
  ADD CONSTRAINT `fk_rev_dok` FOREIGN KEY (`id_dokumen`) REFERENCES `dokumen` (`id_dokumen`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_rev_dosen` FOREIGN KEY (`id_dosen`) REFERENCES `dosen` (`id_dosen`) ON UPDATE CASCADE;

--
-- Constraints for table `sesi_bimbingan`
--
ALTER TABLE `sesi_bimbingan`
  ADD CONSTRAINT `fk_sesi_bimb` FOREIGN KEY (`id_bimbingan`) REFERENCES `bimbingan` (`id_bimbingan`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `slot_dosen`
--
ALTER TABLE `slot_dosen`
  ADD CONSTRAINT `fk_slot_dosen` FOREIGN KEY (`id_dosen`) REFERENCES `dosen` (`id_dosen`) ON DELETE CASCADE;

--
-- Constraints for table `ujian`
--
ALTER TABLE `ujian`
  ADD CONSTRAINT `fk_ujian_bimb` FOREIGN KEY (`id_bimbingan`) REFERENCES `bimbingan` (`id_bimbingan`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
