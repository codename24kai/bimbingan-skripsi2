describe('JDM & JDD — Pengajuan Judul (Mahasiswa) & Validasi Kaprodi', () => {
    const MHS_EMAIL = 'mhsuji@univ.ac.id';
    const MHS_PASS = 'Rahasia#2026';
    const ADMIN_EMAIL = 'admin@univ.ac.id';
    const ADMIN_PASS = 'Rahasia#2026';

    const bukaPengajuanMhsDiValidasi = () => {
        cy.contains('tr:visible, .card:visible', 'Mhs Uji')
            .filter(':has("a, button")')
            .first()
            .within(() => {
                cy.contains('Tinjau & Validasi').click();
            });
    };

    it('JDM-01: Menolak pengajuan jika Judul Alternatif 1 kosong', () => {
        cy.loginMahasiswa(MHS_EMAIL, MHS_PASS);
        cy.visit('/mahasiswa/pengajuan.php');

        cy.get('#f_judul_indonesia').type('Sistem Informasi Bimbingan Skripsi Berbasis Web');
        cy.get('#f_judul_alternatif_1').invoke('removeAttr', 'required');
        cy.get('#f_bidang_penelitian').select('Rekayasa Perangkat Lunak & Web');
        cy.get('#f_metode_penelitian').select('Waterfall Model');
        cy.get('#f_latar_belakang').type('Latar belakang uji JDM-01.');
        cy.get('input[name="file_transkrip"]').selectFile('cypress/fixtures/transkrip.pdf', { force: true });
        cy.get('button[type="submit"]').click();

        cy.contains('Judul Utama, Judul Alternatif 1, Bidang, Metode, dan Latar Belakang wajib diisi!').should('be.visible');
    });

    it('JDM-02: Menolak pengajuan tanpa unggah transkrip', () => {
        cy.loginMahasiswa(MHS_EMAIL, MHS_PASS);
        cy.visit('/mahasiswa/pengajuan.php');

        cy.get('#f_judul_indonesia').type('Sistem Informasi Bimbingan Skripsi Berbasis Web');
        cy.get('#f_judul_alternatif_1').type('Aplikasi Monitoring Skripsi Mahasiswa');
        cy.get('#f_bidang_penelitian').select('Rekayasa Perangkat Lunak & Web');
        cy.get('#f_metode_penelitian').select('Waterfall Model');
        cy.get('#f_latar_belakang').type('Latar belakang uji JDM-02.');
        cy.get('input[name="file_transkrip"]').invoke('removeAttr', 'required');
        cy.get('button[type="submit"]').click();

        cy.contains('Dokumen Persyaratan (Transkrip/KRS) wajib diunggah.').should('be.visible');
    });

    it('JDM-03: Menolak transkrip selain PDF (.docx)', () => {
        cy.loginMahasiswa(MHS_EMAIL, MHS_PASS);
        cy.visit('/mahasiswa/pengajuan.php');

        cy.get('#f_judul_indonesia').type('Sistem Informasi Bimbingan Skripsi Berbasis Web');
        cy.get('#f_judul_alternatif_1').type('Aplikasi Monitoring Skripsi Mahasiswa');
        cy.get('#f_bidang_penelitian').select('Rekayasa Perangkat Lunak & Web');
        cy.get('#f_metode_penelitian').select('Waterfall Model');
        cy.get('#f_latar_belakang').type('Latar belakang uji JDM-03.');
        cy.get('input[name="file_transkrip"]').selectFile('cypress/fixtures/transkrip.docx', { force: true });
        cy.get('button[type="submit"]').click();

        cy.contains('Transkrip Nilai wajib berformat PDF.').should('be.visible');
    });

    it('JDM-04: Menolak judul utama dan alternatif yang sama (case-insensitive)', () => {
        cy.loginMahasiswa(MHS_EMAIL, MHS_PASS);
        cy.visit('/mahasiswa/pengajuan.php');

        cy.get('#f_judul_indonesia').type('Sistem Informasi Bimbingan Skripsi Berbasis Web');
        cy.get('#f_judul_alternatif_1').type('SISTEM INFORMASI BIMBINGAN SKRIPSI BERBASIS WEB');
        cy.get('#f_bidang_penelitian').select('Rekayasa Perangkat Lunak & Web');
        cy.get('#f_metode_penelitian').select('Waterfall Model');
        cy.get('#f_latar_belakang').type('Latar belakang uji JDM-04.');
        cy.get('input[name="file_transkrip"]').selectFile('cypress/fixtures/transkrip.pdf', { force: true });
        cy.get('button[type="submit"]').click();

        cy.contains('Pilihan judul tidak boleh sama satu sama lain.').should('be.visible');
    });

    it('JDM-05: Menampilkan peringatan judul mirip saat mengetik', () => {
        cy.loginMahasiswa(MHS_EMAIL, MHS_PASS);
        cy.visit('/mahasiswa/pengajuan.php');

        cy.get('#f_judul_indonesia').type('Sistem Keamanan Rumah Pintar Berbasis IoT dengan Pengenalan Wajah');
        cy.get('#cekJudulHasil', { timeout: 5000 })
            .should('contain', 'Judul serupa yang sudah ada')
            .and('contain', 'Disetujui')
            .and('contain', '2023');
    });

    it('JDM-06: Mengajukan judul dengan data lengkap berhasil', () => {
        cy.loginMahasiswa(MHS_EMAIL, MHS_PASS);
        cy.visit('/mahasiswa/pengajuan.php');

        cy.get('#f_judul_indonesia').type('Sistem Informasi Bimbingan Skripsi Berbasis Web');
        cy.get('#f_judul_alternatif_1').type('Aplikasi Monitoring Skripsi Mahasiswa');
        cy.get('#f_bidang_penelitian').select('Rekayasa Perangkat Lunak & Web');
        cy.get('#f_metode_penelitian').select('Waterfall Model');
        cy.get('#f_latar_belakang').type('Pengelolaan bimbingan skripsi memerlukan sistem informasi terpadu.');
        cy.get('input[name="file_transkrip"]').selectFile('cypress/fixtures/transkrip.pdf', { force: true });
        cy.get('button[type="submit"]').click();

        cy.contains('Pengajuan dengan opsi judul berhasil dikirim! Menunggu verifikasi Kaprodi.').should('be.visible');
        cy.contains('Diajukan').should('be.visible');
    });

    it('JDM-07: Menolak pengajuan ulang lewat request manual saat masih menunggu', () => {
        cy.loginMahasiswa(MHS_EMAIL, MHS_PASS);
        cy.visit('/mahasiswa/pengajuan.php');
        cy.contains('Pengajuan sedang divalidasi').should('be.visible');

        cy.postDenganCsrf('/mahasiswa/pengajuan.php', {
            judul_indonesia: 'Judul Lain Sekali',
            judul_alternatif_1: 'Alternatif Lain',
            bidang_penelitian: 'Rekayasa Perangkat Lunak & Web',
            metode_penelitian: 'Waterfall Model',
            latar_belakang: 'Uji bypass pending',
        }).then((resp) => {
            expect(resp.status).to.be.oneOf([200, 302]);
            const teksBersih = resp.body.replace(/\s+/g, ' ');
            expect(teksBersih).to.not.include('SQLSTATE');
        });

        cy.visit('/mahasiswa/pengajuan.php');
        cy.contains('Judul Lain Sekali').should('not.exist');
    });

    it('JDD-01: Kaprodi meninjau pengajuan judul & memeriksa berkas transkrip PDF', () => {
        cy.loginStaff(ADMIN_EMAIL, ADMIN_PASS);
        cy.visit('/admin/validasi_judul.php');

        cy.get('table tbody tr').contains('Mhs Uji').parents('tr').within(() => {
            cy.contains('a', 'Transkrip')
                .invoke('attr', 'href')
                .then((href) => {
                    expect(href).to.include('download.php');
                    cy.request(href).its('status').should('eq', 200);
                });
            cy.contains('button', 'Tinjau & Validasi').click();
        });

        cy.get('#modalReview').should('be.visible').within(() => {
            cy.contains('#text_j1', 'Sistem Informasi Bimbingan Skripsi Berbasis Web').should('be.visible');
            cy.contains('#text_j2', 'Aplikasi Monitoring Skripsi Mahasiswa').should('be.visible');
        });
    });

    it('JDD-02: Kaprodi menolak judul dengan catatan', () => {
        cy.loginStaff(ADMIN_EMAIL, ADMIN_PASS);
        cy.visit('/admin/validasi_judul.php');

        cy.get('table tbody tr').contains('Mhs Uji').parents('tr').within(() => {
            cy.contains('button', 'Tinjau & Validasi').click();
        });

        cy.get('#modalReview').should('be.visible');
        cy.get('textarea[name="catatan_penolakan"]').invoke('show').clear({ force: true }).type('Topik terlalu umum', { force: true });
        cy.contains('#modalReview button', 'Tolak Pengajuan').click();
        cy.get('#confirmDialog').should('be.visible').contains('button', 'Tolak judul').click();

        cy.contains('Pengajuan judul telah ditolak.').should('be.visible');
    });

    it('JDM-08: Mahasiswa melihat notifikasi penolakan & mengajukan ulang (Iterasi 2)', () => {
        cy.loginMahasiswa(MHS_EMAIL, MHS_PASS);
        cy.visit('/notifikasi.php');
        cy.get('.content').contains('Pengajuan Judul Ditolak').should('be.visible');
        cy.get('.content').contains('Topik terlalu umum').should('be.visible');

        cy.visit('/mahasiswa/pengajuan.php');
        cy.get('.content').contains(/ditolak/i).should('be.visible');

        cy.get('#f_judul_indonesia').clear().type('Sistem Informasi Bimbingan Skripsi Berbasis Web');
        cy.get('#f_judul_alternatif_1').clear().type('Aplikasi Monitoring Skripsi Mahasiswa');
        cy.get('#f_bidang_penelitian').select('Rekayasa Perangkat Lunak & Web');
        cy.get('#f_metode_penelitian').select('Waterfall Model');
        cy.get('#f_latar_belakang').clear().type('Perbaikan latar belakang pengajuan iterasi kedua.');
        cy.get('input[name="file_transkrip"]').selectFile('cypress/fixtures/transkrip.pdf', { force: true });
        cy.get('button[type="submit"]').click();

        cy.get('.content').contains('Iterasi ke-2').should('be.visible');
    });

    it('JDD-04: Menolak validasi jika radio judul_terpilih dimanipulasi', () => {
        cy.loginStaff(ADMIN_EMAIL, ADMIN_PASS);
        cy.visit('/admin/validasi_judul.php');

        cy.get('table tbody tr').contains('Mhs Uji').parents('tr').within(() => {
            cy.contains('button', 'Tinjau & Validasi').click();
        });

        cy.get('#radio_j1').invoke('val', 'Judul Buatan Admin').check({ force: true });
        cy.contains('#modalReview button[type="submit"]', 'Setujui Pilihan').click();

        cy.contains('Gagal memproses validasi: Judul yang dipilih tidak sesuai dengan opsi yang diajukan mahasiswa.').should(
            'be.visible'
        );
    });

    it('JDD-03 & JDD-05: Kaprodi menyetujui judul alternatif 1 & menolak validasi ulang', () => {
        cy.loginStaff(ADMIN_EMAIL, ADMIN_PASS);
        cy.visit('/admin/validasi_judul.php');

        cy.get('table tbody tr').contains('Mhs Uji').parents('tr').within(() => {
            cy.contains('button', 'Tinjau & Validasi').click();
        });

        cy.get('#val_id_judul')
            .invoke('val')
            .then((idJudul) => {
                cy.get('#radio_j2').check({ force: true });
                cy.contains('#modalReview button[type="submit"]', 'Setujui Pilihan').click();
                cy.contains('Judul berhasil disetujui dan diteruskan ke antrean plotting pembimbing.').should('be.visible');

                cy.postDenganCsrf('/admin/validasi_judul.php', {
                    id_judul: idJudul,
                    aksi: 'setujui',
                    judul_terpilih: 'Aplikasi Monitoring Skripsi Mahasiswa',
                }).then((resp) => {
                    expect(resp.body).to.include('Pengajuan judul tidak ditemukan atau sudah divalidasi.');
                });
            });
    });

    it('JDM-09: Menolak pengajuan baru setelah judul disetujui (UI & request manual)', () => {
        cy.loginMahasiswa(MHS_EMAIL, MHS_PASS);
        cy.visit('/mahasiswa/pengajuan.php');

        cy.contains('Judul Anda sudah disetujui').should('be.visible');
        cy.get('#f_judul_indonesia').should('not.exist');

        cy.postDenganCsrf('/mahasiswa/pengajuan.php', {
            judul_indonesia: 'Judul Baru Setelah Disetujui',
            judul_alternatif_1: 'Alternatif Baru',
            bidang_penelitian: 'Rekayasa Perangkat Lunak & Web',
            metode_penelitian: 'Waterfall Model',
            latar_belakang: 'Uji bypass setelah disetujui',
        }).then((resp) => {
            expect(resp.body).to.include('Pengajuan ditutup. Anda sudah memiliki judul disetujui.');
        });
    });

    it('JDM-10: Mahasiswa mengusulkan dosen pembimbing (Dosen Uji)', () => {
        cy.loginMahasiswa(MHS_EMAIL, MHS_PASS);
        cy.visit('/mahasiswa/pengajuan_dosen.php');

        cy.get('select[name="id_dosen"], input[name="id_dosen"]').then(($el) => {
            if ($el.is('select')) {
                cy.contains('option', 'Dosen Uji').then((opt) => cy.wrap($el).select(opt.val()));
            } else {
                cy.contains('Dosen Uji').click();
            }
        });
        cy.get('button[type="submit"]').click();

        cy.contains('Usulan dosen pembimbing berhasil dikirim dan akan ditinjau oleh Kaprodi.').should('be.visible');
    });
});