<?php
require 'config/db.php';

// 1. Pastikan password kedua dosen diset ke Rahasia#2026 dan status aktif
$cols = fetchAll('DESCRIBE user');
$colPass = 'password';
foreach ($cols as $c) {
    if (str_contains($c['Field'], 'pass') || str_contains($c['Field'], 'sandi')) {
        $colPass = $c['Field'];
        break;
    }
}
$hash = password_hash('Rahasia#2026', PASSWORD_DEFAULT);
execute("UPDATE user SET `$colPass`=?, status='aktif' WHERE email IN ('dosenuji@univ.ac.id', 'michaelc@univ.ac.id')", [$hash]);

// 2. Pastikan relasi bimbingan aktif antara Mhs Uji dan Dosen Uji tersedia
$mhs = fetchOne('SELECT m.id_mahasiswa FROM mahasiswa m JOIN user u ON u.id_user=m.id_user WHERE u.email=?', ['mhsuji@univ.ac.id']);
$dsn = fetchOne('SELECT d.id_dosen FROM dosen d JOIN user u ON u.id_user=d.id_user WHERE u.email=?', ['dosenuji@univ.ac.id']);

if ($mhs && $dsn) {
    $status = $_GET['status'] ?? 'disetujui';
    $cekJudul = fetchOne('SELECT id_judul FROM judul_skripsi WHERE id_mahasiswa=? ORDER BY id_judul DESC LIMIT 1', [$mhs['id_mahasiswa']]);
    if (!$cekJudul) {
        execute('INSERT INTO judul_skripsi (id_mahasiswa, judul_indonesia, judul_alternatif_1, bidang_penelitian, metode_penelitian, latar_belakang, status, iterasi) VALUES (?, ?, ?, ?, ?, ?, ?, 2)', [
            $mhs['id_mahasiswa'],
            'Aplikasi Monitoring Skripsi Mahasiswa',
            'Sistem Informasi Bimbingan Skripsi Berbasis Web',
            'Rekayasa Perangkat Lunak & Web',
            'Waterfall Model',
            'Latar belakang uji validasi dosen.',
            $status
        ]);
        $cekJudul = fetchOne('SELECT id_judul FROM judul_skripsi WHERE id_mahasiswa=? ORDER BY id_judul DESC LIMIT 1', [$mhs['id_mahasiswa']]);
    } else {
        execute('UPDATE judul_skripsi SET status=? WHERE id_judul=?', [$status, $cekJudul['id_judul']]);
    }

    $cekBim = fetchOne('SELECT id_bimbingan FROM bimbingan WHERE id_mahasiswa=? AND id_dosen=?', [$mhs['id_mahasiswa'], $dsn['id_dosen']]);
    if (!$cekBim) {
        $bCols = fetchAll('DESCRIBE bimbingan');
        $data = [
            'id_mahasiswa' => $mhs['id_mahasiswa'],
            'id_dosen'     => $dsn['id_dosen'],
            'id_judul'     => $cekJudul['id_judul'],
            'semester'     => '2026/2027 Ganjil',
            'tahun_ajaran' => '2026/2027',
            'peran'        => 'pembimbing_1',
            'status'       => 'aktif',
        ];
        $iCols = [];
        $iVals = [];
        foreach ($bCols as $c) {
            $f = $c['Field'];
            if ($c['Extra'] === 'auto_increment') continue;
            if (array_key_exists($f, $data)) {
                $iCols[] = "`$f`";
                $iVals[] = $data[$f];
            } elseif ($c['Null'] === 'NO' && $c['Default'] === null) {
                $iCols[] = "`$f`";
                $t = strtolower($c['Type']);
                $iVals[] = str_contains($t, 'date') ? date('Y-m-d') : ((str_contains($t, 'int') || str_contains($t, 'decimal')) ? 1 : 'aktif');
            }
        }
        execute('INSERT INTO bimbingan (' . implode(',', $iCols) . ') VALUES (' . implode(',', array_fill(0, count($iCols), '?')) . ')', $iVals);
    } else {
        execute('UPDATE bimbingan SET id_judul=?, status="aktif" WHERE id_bimbingan=?', [$cekJudul['id_judul'], $cekBim['id_bimbingan']]);
    }
}

echo "OK: $status";