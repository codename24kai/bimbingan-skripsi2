describe('Pengujian Fitur Pengajuan Judul Skripsi (Mahasiswa)', () => {
  const EMAIL_MHS = 'kaisanabhan@univ.ac.id';
  const PASSWORD_MHS = 'password123'; // Ganti dengan password akun mahasiswa di database kamu

  beforeEach(() => {
    // 1. Login sebagai Mahasiswa
    cy.visit('/');
    cy.get('#f_email').type(EMAIL_MHS);
    cy.get('#password').type(PASSWORD_MHS);
    cy.get('button[type="submit"]').click();

    // 2. Pastikan berhasil masuk dashboard lalu buka menu Pengajuan Judul
    cy.url().should('include', '/dashboard.php');
    cy.contains('a', 'Pengajuan Judul').click();
    cy.url().should('include', '/mahasiswa/pengajuan.php');
  });

  it('TC-01: Menampilkan halaman dan form pengajuan judul dengan benar', () => {
    cy.get('h1').should('contain', 'Pengajuan Judul Skripsi');
    cy.get('#f_judul_indonesia').should('be.visible');
    cy.get('#f_judul_alternatif_1').should('be.visible');
    cy.get('#f_bidang_penelitian').should('be.visible');
    cy.get('#f_metode_penelitian').should('be.visible');
    cy.get('#f_latar_belakang').should('be.visible');
  });

  it('TC-02: Validasi gagal jika pilihan judul utama dan cadangan sama persis', () => {
    const judulSama = 'Implementasi Sistem Informasi Manajemen Skripsi';

    cy.get('#f_judul_indonesia').type(judulSama);
    cy.get('#f_judul_alternatif_1').type(judulSama);

    // Pilih opsi pertama yang valid (index 1 karena index 0 disabled)
    cy.get('#f_bidang_penelitian option').eq(1).then((opt) => {
      cy.get('#f_bidang_penelitian').select(opt.val());
    });
    cy.get('#f_metode_penelitian option').eq(1).then((opt) => {
      cy.get('#f_metode_penelitian').select(opt.val());
    });

    cy.get('#f_latar_belakang').type('Latar belakang penelitian untuk pengujian validasi.');

    // Upload file transkrip dummy
    cy.get('input[name="file_transkrip"]').selectFile('cypress/fixtures/transkrip_dummy.pdf', {
      force: true,
    });

    cy.get('button[type="submit"]').click();

    // Verifikasi pesan error dari PHP muncul
    cy.contains('Pilihan judul tidak boleh sama satu sama lain.').should('be.visible');
  });

  it('TC-03: Validasi gagal jika file transkrip bukan format PDF', () => {
    cy.get('#f_judul_indonesia').type('Analisis Performa Aplikasi Web Berbasis Laravel');
    cy.get('#f_judul_alternatif_1').type('Pengembangan Sistem Monitoring Tugas Akhir');

    cy.get('#f_bidang_penelitian option').eq(1).then((opt) => {
      cy.get('#f_bidang_penelitian').select(opt.val());
    });
    cy.get('#f_metode_penelitian option').eq(1).then((opt) => {
      cy.get('#f_metode_penelitian').select(opt.val());
    });

    cy.get('#f_latar_belakang').type('Latar belakang pengujian format file transkrip.');

    // Simulasi upload file non-PDF
    cy.get('input[name="file_transkrip"]').selectFile(
      {
        contents: Cypress.Buffer.from('isi file teks biasa'),
        fileName: 'bukan_pdf.txt',
        mimeType: 'text/plain',
      },
      { force: true }
    );

    cy.get('button[type="submit"]').click();

    cy.contains('Transkrip Nilai wajib berformat PDF.').should('be.visible');
  });

  it('TC-04: Berhasil mengirim pengajuan judul skripsi lengkap dengan berkas PDF', () => {
    const timestamp = Date.now();

    cy.get('#f_judul_indonesia').type(`Rancang Bangun Aplikasi Pengelolaan Data Warga (${timestamp})`);
    cy.get('#f_judul_alternatif_1').type(`Sistem Informasi Administrasi Kependudukan (${timestamp})`);
    cy.get('#f_judul_alternatif_2').type(`Implementasi Metode Agile pada Aplikasi RT (${timestamp})`);

    cy.get('#f_bidang_penelitian option').eq(1).then((opt) => {
      cy.get('#f_bidang_penelitian').select(opt.val());
    });
    cy.get('#f_metode_penelitian option').eq(1).then((opt) => {
      cy.get('#f_metode_penelitian').select(opt.val());
    });

    cy.get('#f_latar_belakang').type(
      'Pengelolaan data kependudukan di tingkat RT masih dilakukan secara manual menggunakan buku catatan sehingga rawan terjadi duplikasi dan kehilangan data.'
    );

    // Upload file transkrip PDF
    cy.get('input[name="file_transkrip"]').selectFile('cypress/fixtures/transkrip_dummy.pdf', {
      force: true,
    });

    cy.get('button[type="submit"]').click();

    // Verifikasi flash message sukses dan status berubah menjadi sedang divalidasi
    cy.contains('Pengajuan dengan opsi judul berhasil dikirim! Menunggu verifikasi Kaprodi.').should(
      'be.visible'
    );
    cy.contains('Pengajuan sedang divalidasi').should('be.visible');
  });
});