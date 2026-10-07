# Bellcom customizations

This installation of CONSUL Democracy contains local customizations used by
Bellcom for the municipal installation.

These files are application-specific additions on top of upstream CONSUL
Democracy.

## Runtime configuration

Production environment variables are stored outside the repository in:

    /etc/consul/consul.env

A template containing variable names only is available in:

    config/consul.env.example

Do not commit production credentials, UUIDs, certificates, private keys,
CPR numbers or other secrets to the repository.

Changes to `/etc/consul/consul.env` require a restart of:

    consul-web.service

## NemLogin

NemLogin integration is implemented primarily in:

    config/initializers/nemlogin.rb
    app/controllers/custom/users/registrations_controller.rb
    app/controllers/custom/users/sessions_controller.rb

The NemLogin callback receives the authenticated identity from the Bellcom
NemLogin proxy.

The CPR number is used only for the Serviceplatformen residence lookup. It
must not be stored in the database, registration state or application logs.

NemLogin identity verification and residence verification are separate:

- `verified_at` represents identity verification through NemLogin.
- `residence_verified_at` is set only after successful residence verification.

## Serviceplatformen

Residence verification is implemented in:

    config/initializers/serviceplatformen.rb
    app/services/serviceplatformen/cpr_lookup.rb

The integration uses:

    /service/CPR/PersonBaseDataExtended/5

against:

    prod.serviceplatformen.dk

Authentication uses the configured Serviceplatformen client certificate and
service agreement identifiers.

The certificate is stored outside the repository:

    /etc/consul/certs/Borgerinddragelse_2024.pem

The certificate file contains a private key and must not be committed.

### Configuration

Relevant environment variables:

    SERVICEPLATFORMEN_ENABLED
    SERVICEPLATFORMEN_ENFORCE_RESIDENCE
    SERVICEPLATFORMEN_HOST
    SERVICEPLATFORMEN_CERT_PATH
    SERVICEPLATFORMEN_KEY_PATH
    SERVICEPLATFORMEN_ACCOUNTING_INFO
    SERVICEPLATFORMEN_ALLOWED_MUNICIPALITIES
    SERVICEPLATFORMEN_SERVICE_AGREEMENT_UUID
    SERVICEPLATFORMEN_USER_SYSTEM_UUID
    SERVICEPLATFORMEN_USER_UUID
    SERVICEPLATFORMEN_SERVICE_UUID

Production currently runs with residence enforcement enabled.

Municipality code 621 is intentionally not included in the allowed
municipality list.

### Failure behaviour

With `SERVICEPLATFORMEN_ENFORCE_RESIDENCE=true`:

- A successful lookup with an allowed municipality permits login.
- A successful lookup with a municipality outside the allowed list denies
  login.
- A failed Serviceplatformen lookup denies login.

Successful residence verification is logged at INFO level.
Residence rejection is logged at WARN level.
Technical failures are logged at ERROR level.

CPR numbers and full SOAP request/response bodies must never be logged.

### Character encoding

Responses from Serviceplatformen are parsed as ISO-8859-1. This is required
because responses have been observed to contain bytes which are invalid when
parsed as UTF-8.

## SAML

SAML authentication is implemented through CONSUL's OmniAuth/SAML support.

Custom callback handling is located in:

    app/controllers/custom/users/omniauth_callbacks_controller.rb

The current implementation performs direct sign-in after successful SAML
authentication rather than requiring an additional confirmation email.

## Background workers

Delayed Job workers are managed by:

    consul-worker@.service

During migration/testing the old queue was cleared. Workers should only be
enabled when the new installation is intended to process production jobs.

## Security

Never commit:

- `/etc/consul/consul.env`
- Serviceplatformen certificates/private keys
- production UUID values
- CPR numbers
- NemLogin secrets
- SAML private credentials
- Rails production secrets

Only example/template configuration without credentials should be stored in
Git.
