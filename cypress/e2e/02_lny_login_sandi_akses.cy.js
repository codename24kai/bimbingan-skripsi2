describe('LNY — Login, Sandi & Akses', () => {
  const ADMIN_EMAIL = 'admin@univ.ac.id'; // Sesuaikan jika email admin kamu berbeda
  const ADMIN_PASS = 'Rahasia#2026';

  it('LNY-01: Login pertama dengan password awal uab# diarahkan ke profil.php', () => {
    cy.loginMahasiswa('mhsuji@univ.ac.id', 'uab#400099');
    cy.url().should('include', '/profil.php');
    cy.contains('Anda masih memakai password awal/bawaan. Silakan ganti password terlebih dahulu.').should('be.visible');
  });

  it('LNY-02: Melewati paksaan ganti sandi lewat URL tetap dialihkan ke profil.php', () => {
    cy.loginMahasiswa('mhsuji@univ.ac.id', 'uab#400099');
    cy.visit('/mahasiswa/pengajuan.php');
    cy.url().should('include', '/profil.php');

    cy.visit('/dashboard.php');
    cy.url().should('include', '/profil.php');
  });

  it('LNY-03: Sandi baru memakai pola password awal (uab#6digit) ditolak', () => {
    cy.loginMahasiswa('mhsuji@univ.ac.id', 'uab#400099');
    cy.get('#f_old_password').clear().type('uab#400099');
    cy.get('#f_new_password').clear().type('uab#123456');
    cy.get('#f_confirm_password').clear().type('uab#123456');
    cy.contains('button[type="submit"]', 'Simpan Perubahan').click();

    cy.contains('Gunakan password baru yang berbeda dari password lama atau password awal').should('be.visible');
  });

  it('LNY-04: Ganti sandi awal berhasil, sandi lama ditolak, sandi baru ke dashboard', () => {
    cy.loginMahasiswa('mhsuji@univ.ac.id', 'uab#400099');
    cy.get('#f_old_password').clear().type('uab#400099');
    cy.get('#f_new_password').clear().type('Rahasia#2026');
    cy.get('#f_confirm_password').clear().type('Rahasia#2026');
    cy.contains('button[type="submit"]', 'Simpan Perubahan').click();
    cy.contains('Profil berhasil diperbarui!').should('be.visible');

    cy.visit('/logout.php');
    cy.loginMahasiswa('mhsuji@univ.ac.id', 'uab#400099');
    cy.contains('Email atau kata sandi salah').should('be.visible');

    cy.loginMahasiswa('mhsuji@univ.ac.id', 'Rahasia#2026');
    cy.url().should('include', '/dashboard.php');
  });

  it('LNY-05: Admin mereset kata sandi akun mahasiswa (marfinn@univ.ac.id)', () => {
    cy.loginStaff(ADMIN_EMAIL, ADMIN_PASS);
    cy.visit('/admin/pengguna.php');

    cy.contains('tr', 'marfinn@univ.ac.id').find('button[title="Reset kata sandi"]').click();
    cy.contains('button', 'Reset kata sandi').click();

    cy.contains('Kata sandi berhasil direset').should('be.visible');
    cy.contains('uab#403426').should('be.visible');

    cy.visit('/logout.php');
    cy.loginMahasiswa('marfinn@univ.ac.id', 'uab#403426');
    cy.url().should('include', '/profil.php');
  });

  it('LNY-06: Menonaktifkan akun mahasiswa menolak login lalu diaktifkan kembali', () => {
    cy.loginStaff(ADMIN_EMAIL, ADMIN_PASS);
    cy.visit('/admin/pengguna.php');

    cy.contains('tr', 'fajarf@univ.ac.id').find('button[title="Klik untuk mengubah status"]').click();
    cy.contains('button', 'Nonaktifkan').click();
    cy.contains('Fajar Firdaus sekarang nonaktif dan tidak bisa login.').should('be.visible');

    cy.visit('/logout.php');
    cy.loginMahasiswa('fajarf@univ.ac.id', 'mhs123');
    cy.contains('Email atau kata sandi salah').should('be.visible');

    // Aktifkan kembali agar data uji tetap bersih
    cy.loginStaff(ADMIN_EMAIL, ADMIN_PASS);
    cy.visit('/admin/pengguna.php');
    cy.contains('tr', 'fajarf@univ.ac.id').find('button[title="Klik untuk mengubah status"]').click();
    cy.contains('button', 'Aktifkan').click();
  });

  it('LNY-07: Mahasiswa & dosen ditolak mengakses halaman admin', () => {
    cy.loginMahasiswa('mhsuji@univ.ac.id', 'Rahasia#2026');
    cy.visit('/admin/pengguna.php');
    cy.url().should('include', '/dashboard.php');
    cy.visit('/admin/validasi_judul.php');
    cy.url().should('include', '/dashboard.php');
    cy.visit('/logout.php');
    cy.visit('/login-staff.php');
    cy.get('#role').select('admin');
    cy.get('#email').clear().type('maha@univ.ac.id');
    cy.get('#password').clear().type('mahabs123');
    cy.contains('button[type="submit"]', 'Masuk ke Sistem').click();
    cy.contains('Email, kata sandi, atau hak akses tidak sesuai.').should('be.visible');
  });
});