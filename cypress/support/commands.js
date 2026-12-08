// ***********************************************
// This example commands.js shows you how to
// create various custom commands and overwrite
// existing commands.
//
// For more comprehensive examples of custom
// commands please read more here:
// https://on.cypress.io/custom-commands
// ***********************************************
//
//
// -- This is a parent command --
// Cypress.Commands.add('login', (email, password) => { ... })
//
//
// -- This is a child command --
// Cypress.Commands.add('drag', { prevSubject: 'element'}, (subject, options) => { ... })
//
//
// -- This is a dual command --
// Cypress.Commands.add('dismiss', { prevSubject: 'optional'}, (subject, options) => { ... })
//
//
// -- This will overwrite an existing command --
// Cypress.Commands.overwrite('visit', (originalFn, url, options) => { ... })

// Login Mahasiswa lewat index.php
Cypress.Commands.add('loginMahasiswa', (email, password) => {
    cy.visit('/index.php');
    cy.get('#f_email').clear().type(email);
    cy.get('#password').clear().type(password);
    cy.get('button[type="submit"]').click();
});

// Login Admin / Dosen lewat login-staff.php
Cypress.Commands.add('loginStaff', (email, password, role = 'admin') => {
    cy.visit('/login-staff.php');
    if (role) {
        cy.get('body').then(($body) => {
            if ($body.find('select[name="role"]').length > 0) {
                cy.get('select[name="role"]').select(role);
            } else if ($body.find(`input[name="role"][value="${role}"]`).length > 0) {
                cy.get(`input[name="role"][value="${role}"]`).check({ force: true });
            }
        });
    }
    cy.get('input[name="email"]').clear().type(email);
    cy.get('input[name="password"]').clear().type(password);
    cy.get('button[type="submit"]').click();

    cy.url().should('not.include', 'login-staff.php');
});

// Kirim POST manual dengan CSRF token aktif (untuk uji negatif bypass form)
Cypress.Commands.add('postDenganCsrf', (url, body) => {
    return cy.document().then((doc) => {
        const inputToken = doc.querySelector('input[name="csrf_token"]');
        const metaToken = doc.querySelector('meta[name="csrf-token"]');
        const existingToken = inputToken ? inputToken.value : metaToken ? metaToken.content : '';

        const kirimPost = (token) =>
            cy.request({
                method: 'POST',
                url,
                form: true,
                body: { csrf_token: token, ...body },
                followRedirect: true,
                failOnStatusCode: false,
            });

        if (existingToken) {
            return kirimPost(existingToken);
        }

        return cy.request('/profil.php').then((res) => {
            const match = res.body.match(/name="csrf_token"\s+value="([^"]+)"/);
            const fallbackToken = match ? match[1] : '';
            return kirimPost(fallbackToken);
        });
    });
});