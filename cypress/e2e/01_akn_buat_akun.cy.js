describe('AKN — Buat Akun (Admin)', () => {
  const ADMIN_EMAIL = 'admin@univ.ac.id'; // Sesuaikan jika email admin kamu berbeda
  const ADMIN_PASS = 'Rahasia#2026';

  beforeEach(() => {
    cy.loginStaff(ADMIN_EMAIL, ADMIN_PASS);
    cy.visit('/admin/pengguna.php');
  });

  it('AKN-01: Membuat akun mahasiswa baru dengan data valid', () => {
    cy.contains('button', 'Tambah Mahasiswa').click();
    cy.get('#t_nama_lengkap').clear().type('Mhs Uji');
    cy.get('#t_email').clear().type('mhsuji@univ.ac.id');
    cy.get('#t_nim').clear().type('231011400099');
    cy.get('#t_id_prodi').select('Teknik Informatika');
    cy.get('#t_angkatan').clear().type('2023');
    cy.get('#modalTambah button[type="submit"]').click();

    cy.contains('Mahasiswa berhasil ditambahkan').should('be.visible');
    cy.contains('uab#400099').should('be.visible');
    cy.contains('tr', 'mhsuji@univ.ac.id').should('contain', 'Aktif');
  });

  it('AKN-02: Membuat akun dosen baru dengan data valid', () => {
    cy.visit('/admin/pengguna.php?peran=dosen');
    cy.contains('button', 'Tambah Dosen').click();
    cy.get('#t_nama_lengkap').clear().type('Dosen Uji');
    cy.get('#t_email').clear().type('dosenuji@univ.ac.id');
    cy.get('#t_nip').clear().type('198501012010');
    cy.get('#t_id_prodi').select('Teknik Informatika');
    cy.get('#t_jabatan').select('Lektor');
    cy.get('#t_keahlian').select('Rekayasa Perangkat Lunak & Web');
    cy.get('#t_kuota').clear().type('1');
    cy.get('#modalTambah button[type="submit"]').click();

    cy.contains('Dosen berhasil ditambahkan').should('be.visible');
    cy.contains('uab#012010').should('be.visible');
  });

  it('AKN-03: Email sudah dipakai akun lain', () => {
    cy.contains('button', 'Tambah Mahasiswa').click();
    cy.get('#t_nama_lengkap').clear().type('Mhs Dua');
    cy.get('#t_email').clear().type('mhsuji@univ.ac.id');
    cy.get('#t_nim').clear().type('231011400098');
    cy.get('#t_id_prodi').select('Teknik Informatika');
    cy.get('#t_angkatan').clear().type('2023');
    cy.get('#modalTambah button[type="submit"]').click();

    cy.contains('Gagal: Email mhsuji@univ.ac.id sudah dipakai akun lain.').should('be.visible');
    cy.get('body').should('not.contain', 'SQLSTATE');
  });

  it('AKN-04: NIM sudah terdaftar', () => {
    cy.contains('button', 'Tambah Mahasiswa').click();
    cy.get('#t_nama_lengkap').clear().type('Mhs Dua');
    cy.get('#t_email').clear().type('mhsuji2@univ.ac.id');
    cy.get('#t_nim').clear().type('231011400099');
    cy.get('#t_id_prodi').select('Teknik Informatika');
    cy.get('#t_angkatan').clear().type('2023');
    cy.get('#modalTambah button[type="submit"]').click();

    cy.contains('Gagal: NIM 231011400099 sudah terdaftar.').should('be.visible');
    cy.get('body').should('not.contain', 'SQLSTATE');
  });

  it('AKN-05: NIM tidak mengandung angka', () => {
    cy.contains('button', 'Tambah Mahasiswa').click();
    cy.get('#t_nama_lengkap').clear().type('Mhs Huruf');
    cy.get('#t_email').clear().type('mhsuji2@univ.ac.id');
    cy.get('#t_nim').clear().type('ABCDE');
    cy.get('#t_id_prodi').select('Teknik Informatika');
    cy.get('#t_angkatan').clear().type('2023');
    cy.get('#modalTambah button[type="submit"]').click();

    cy.contains('Gagal: NIM harus 5–20 karakter dan mengandung angka.').should('be.visible');
  });

  it('AKN-06: Angkatan di luar rentang (1980)', () => {
    cy.contains('button', 'Tambah Mahasiswa').click();
    cy.get('#t_nama_lengkap').clear().type('Mhs Lama');
    cy.get('#t_email').clear().type('mhsuji2@univ.ac.id');
    cy.get('#t_nim').clear().type('231011400098');
    cy.get('#t_id_prodi').select('Teknik Informatika');
    cy.get('#t_angkatan').invoke('removeAttr', 'min').clear().type('1980');
    cy.get('#modalTambah button[type="submit"]').click();

    cy.contains('Gagal: Angkatan harus tahun antara 1990 dan 2027.').should('be.visible');
  });

  it('AKN-07: NIP dosen sudah terdaftar', () => {
    cy.visit('/admin/pengguna.php?peran=dosen');
    cy.contains('button', 'Tambah Dosen').click();
    cy.get('#t_nama_lengkap').clear().type('Dosen Dua');
    cy.get('#t_email').clear().type('dosendua@univ.ac.id');
    cy.get('#t_nip').clear().type('1000010326');
    cy.get('#t_id_prodi').select('Teknik Informatika');
    cy.get('#t_jabatan').select('Lektor');
    cy.get('#t_keahlian').select('Rekayasa Perangkat Lunak & Web');
    cy.get('#t_kuota').clear().type('5');
    cy.get('#modalTambah button[type="submit"]').click();

    cy.contains('Gagal: NIP 1000010326 sudah terdaftar.').should('be.visible');
  });

  it('AKN-08: Kuota bimbingan di luar batas pengaturan (0 dan 21)', () => {
    cy.visit('/admin/pengguna.php?peran=dosen');
    cy.contains('button', 'Tambah Dosen').click();
    cy.get('#t_nama_lengkap').clear().type('Dosen Kuota');
    cy.get('#t_email').clear().type('dosendua@univ.ac.id');
    cy.get('#t_nip').clear().type('198501012011');
    cy.get('#t_id_prodi').select('Teknik Informatika');
    cy.get('#t_jabatan').select('Lektor');
    cy.get('#t_keahlian').select('Rekayasa Perangkat Lunak & Web');

    cy.get('#t_kuota').invoke('removeAttr', 'min').clear().type('0');
    cy.get('#modalTambah button[type="submit"]').click();
    cy.contains('Gagal: Kuota bimbingan harus 1–20 (batas di Pengaturan).').should('be.visible');

    // Modal otomatis terbuka lagi dengan isian sebelumnya
    cy.get('#t_kuota').invoke('removeAttr', 'max').clear().type('21');
    cy.get('#modalTambah button[type="submit"]').click();
    cy.contains('Gagal: Kuota bimbingan harus 1–20 (batas di Pengaturan).').should('be.visible');
  });

  it('AKN-09: Edit email akun ke email milik akun lain', () => {
    cy.contains('tr', 'Mhs Uji').find('button[title="Edit"]').click();
    cy.get('#e_email').clear().type('maha@univ.ac.id');
    cy.get('#modalEdit button[type="submit"]').click();

    cy.contains('Gagal: Email maha@univ.ac.id sudah dipakai akun lain.').should('be.visible');
    cy.contains('tr', 'Mhs Uji').should('contain', 'mhsuji@univ.ac.id');
  });
});