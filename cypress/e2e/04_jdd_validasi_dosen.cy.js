describe('JDD — Validasi Judul (Dosen Pembimbing)', () => {
    const DOSEN_UJI_EMAIL = 'dosenuji@univ.ac.id';
    const DOSEN_UJI_PASS = 'Rahasia#2026';
    const DOSEN_LAIN_EMAIL = 'michaelc@univ.ac.id';
    const DOSEN_LAIN_PASS = 'Rahasia#2026';

    it('JDD-06: Dosen membuka halaman Validasi Judul (antrean kosong, riwayat Mhs Uji tampil)', () => {
        cy.request('/_test_seed.php?status=disetujui');

        cy.loginStaff(DOSEN_UJI_EMAIL, DOSEN_UJI_PASS, 'dosen');
        cy.visit('/dosen/validasi.php');

        cy.contains('Tidak ada pengajuan yang menunggu validasi saat ini.').should('be.visible');
        cy.contains('Mhs Uji').should('be.visible');
    });

    it('JDD-08: Dosen lain (michaelc) ditolak memvalidasi judul bukan bimbingannya', () => {
        cy.request('/_test_seed.php?status=diajukan');

        cy.loginStaff(DOSEN_UJI_EMAIL, DOSEN_UJI_PASS, 'dosen');
        cy.visit('/dosen/validasi.php');

        cy.get('input[name="id_judul"]')
            .invoke('val')
            .then((idJudul) => {
                cy.visit('/logout.php');
                cy.loginStaff(DOSEN_LAIN_EMAIL, DOSEN_LAIN_PASS, 'dosen');
                cy.visit('/dosen/validasi.php');

                cy.postDenganCsrf('/dosen/validasi.php', {
                    id_judul: idJudul,
                    aksi: 'setujui',
                }).then((resp) => {
                    expect(resp.body).to.include(
                        'Pengajuan judul tidak ditemukan atau bukan milik mahasiswa bimbingan Anda.'
                    );
                });
            });
    });
});

    it('JDD-07 & JDD-09: Dosen meminta revisi & menolak validasi ulang pada status Perlu revisi', () => {
        cy.loginStaff('dosenuji@univ.ac.id', 'Rahasia#2026', 'dosen');
        cy.visit('/dosen/validasi.php');

        cy.contains('1 pengajuan menunggu validasi').should('be.visible');

        cy.get('input[name="id_judul"]')
            .invoke('val')
            .then((idJudul) => {
                cy.get('input[name="csrf_token"]')
                    .invoke('val')
                    .then((csrfToken) => {
                        // JDD-07: Minta Revisi
                        cy.contains('button', 'Minta Revisi').click();
                        cy.contains('Pengajuan dikembalikan untuk direvisi.').should('be.visible');

                        // JDD-09: Kirim ulang aksi setujui pada id_judul yang sudah Perlu revisi
                        cy.request({
                            method: 'POST',
                            url: '/dosen/validasi.php',
                            form: true,
                            body: {
                                csrf_token: csrfToken,
                                id_judul: idJudul,
                                aksi: 'setujui',
                            },
                            followRedirect: true,
                            failOnStatusCode: false,
                            }).then((resp) => {
                            expect(resp.body).to.match(
                                /Judul ini sudah berstatus (&quot;|")Perlu revisi(&quot;|") dan tidak bisa divalidasi ulang\.|Pengajuan judul tidak ditemukan atau sudah divalidasi\./
                            );
                        });
                        });
                    });
            });