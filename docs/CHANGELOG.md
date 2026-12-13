# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## Table of contents

- [[Unreleased]](#unreleased)
- [[1.4.3] - 2026-12-13](#143---2026-12-13)
- [[1.4.2] - 2026-11-16](#142---2026-11-16)
- [[1.4.1] - 2026-11-13](#141---2026-11-13)
- [[1.4.0] - 2026-11-13](#140---2026-11-13)
- [[1.3.0] - 2026-11-12](#130---2026-11-12)
- [[1.2.0] - 2026-11-10](#120---2026-11-10)
- [[1.1.0] - 2026-10-22](#110---2026-10-22)
- [[1.0.10] - 2026-10-13](#1010---2026-10-13)
- [[1.0.9] - 2026-10-13](#109---2026-10-13)
- [[1.0.8] - 2026-10-13](#108---2026-10-13)
- [[1.0.7] - 2026-10-13](#107---2026-10-13)
- [[1.0.6] - 2026-10-09](#106---2026-10-09)
- [[1.0.5] - 2026-09-28](#105---2026-09-28)
- [[1.0.4] - 2026-09-27](#104---2026-09-27)
- [[1.0.3] - 2026-09-24](#103---2026-09-24)
- [[1.0.2] - 2026-08-24](#102---2026-08-24)
- [[1.0.1] - 2026-08-21](#101---2026-08-21)
- [[1.0.0] - 2026-08-21](#100---2026-08-21)

## [Unreleased]

## [1.4.3] - 2026-12-13

### Fixed

- Rector (`make rector-dry` failed on 2 files): `Merchant` tests its `?SignerInterface $customSigner` with `instanceof` instead of `null !==` (same result, the property only holds `null` or a `SignerInterface`), and two test constants are typed. No behaviour change.

### Changed

- PHP 8.6: `composer.json` allows PHP below 8.7 (was below 8.6). CI adds a forward-compatibility workflow with a
  PHP 8.6 cell.
- Demo: runs in UiKit's demo platform shell (`nowo-tech/ui-kit-bundle` ^2.60); the demo's own header is gone and the pages use the shell page headers and section cards. Demo only, no bundle change.

### Demo

- The demo is built on UiKit and FormKit (REQ-DEMO-014 / REQ-DEMO-015): the hand-written inline-style shell is replaced by UiKit's admin layout with its default theme, and `PaymentFormType` is a FormKit type on the `demo` profile with UiKit's form theme. Playwright e2e (`make test-e2e` in `demo/symfony8`) and WebP screenshots (`make demo-screenshots`) added (REQ-DEMO-013). No library change.

### Documentation

- README shows the refreshed demo screenshots.
- Demo: Symfony 8.2.

## [1.4.2] - 2026-11-16

### Security

- `Merchant` with a custom signer (HSM / KMS): the secret key is now optional (it defaults to `''` and is only required when no custom signer is passed), so hosts no longer need a guessable placeholder key. For a custom-signer merchant without a key, `Merchant::signer()` throws `RedsysException` instead of building a built-in `Signer` over an empty key. A custom signer with a non-empty key keeps getting the built-in `Signer` from `signer()` (no BC break). Host code should verify through `Merchant::signatureSigner()`, as the library does (audit RF3-L1). Without a custom signer nothing changes. With a custom signer, an empty merchant code or terminal is reported as "Merchant code and terminal are required.".

### Documentation

- Spec Kit baseline: the code inventory maps all 30 files under `src/` (1.3 COF/MIT enums, 1.4 ports and typed exceptions) with `FR-011`–`FR-013` in the spec (REQ-SPECKIT-001/003). README and `docs/COVERAGE.md` show the current CI line count (387/387).

### Changed

- The PHP Lines-coverage gate (`.scripts/php-coverage-percent.sh`) now defaults to **100%** (was 99%). The suite is already at 100%; the gate only stops a regression from merging.

## [1.4.1] - 2026-11-13

### Fixed

- `Version::VERSION` and `extra.nowo-package-version` in `composer.json` had been left at `1.0.10`, so releases v1.0.10 through v1.4.0 reported `1.0.10` in the library's HTTP User-Agent. 1.4.1 corrects both and adds a release-time check (`.scripts/check-version.sh`, run by `release.yml` and `make release-check`, plus `make bump-version`) so they cannot drift from the tag again. No behaviour, interface or payment-flow change.

## [1.4.0] - 2026-11-13

### Added

- `Rest\RestClientInterface` (`init()`, `treat()`) and `Signature\SignerInterface` (`version()`, `sign()`, `verify()`), implemented by `RestClient` and `Signer` (REQ-ARCH-001 rule 1). Type your adapters against them.
- `Merchant` takes an optional custom `SignerInterface` (last constructor argument; its version must equal the merchant's) and `Merchant::signatureSigner()` returns the signer the library uses to sign payloads and verify notifications and REST responses. Without a custom signer nothing changes.
- `docs/ARCHITECTURE.md`: public surface, ports and extension points, standard Symfony and DDD host wiring.

### Security

- `Notification::fromRequest()` and `RestResponse::fromHttp()` no longer call `SignerInterface::verify()`: they recompute the signature with the merchant signer's `sign()` and compare it with `hash_equals()` themselves (standard or URL-safe Base64, padding optional), so a custom signer with a wrong `verify()` (always true, loose comparison, no Base64 normalisation) cannot make them accept a forged notification or REST response (audit OI-R1). The built-in `Signer` gives byte-identical signatures and results; the `Ds_SignatureVersion` match checks are unchanged. `verify()` stays on the interface for hosts.

### Tests

- `SignatureCheckTest`: a signer whose `verify()` always returns true does not let a forged notification or REST response through; the built-in signer signs and verifies identically for every signature version.
- `WorkerKeptAliveTest`: one long-lived process, 1000 payments as two merchants with shared objects, no reset, isolation and memory assertions (REQ-RUNTIME-002); `docs/FRANKENPHP-WORKER-AUDIT.md` refreshed.

[1.4.0]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.4.0

## [1.3.0] - 2026-11-12

Typed helpers for credential-on-file (COF) and merchant-initiated (MIT) payments. Requested by Beacon; `MerchantParameters::with()` keeps working unchanged. See [UPGRADING](UPGRADING.md#to-130).

### Added

- `MerchantParameters` COF / MIT helpers, each encoding exactly like the raw `with('DS_MERCHANT_…', $value)` (equivalence tests in `CofMitHelpersTest`):
  - `identifier(string)` → `DS_MERCHANT_IDENTIFIER` (`MerchantParameters::IDENTIFIER_REQUIRED` = `REQUIRED` to request a card reference, or a stored reference; 1–40 ASCII letters / digits, a lower-case `required` is refused);
  - `cofInit(bool = true)` → `DS_MERCHANT_COF_INI` `S` / `N`;
  - `cofType(CofType|string)` → `DS_MERCHANT_COF_TYPE` (new `CofType` enum: I, R, H, E, D, M, N, C);
  - `excepSca(ScaExemption|string)` → `DS_MERCHANT_EXCEP_SCA` (new `ScaExemption` enum: MIT, LWV, TRA, COR, ATD);
  - `directPayment(bool|DirectPayment|string = true)` → `DS_MERCHANT_DIRECTPAYMENT` `true` / `moto` (new `DirectPayment` enum; `false` removes the field);
  - `cofTxnId(string)` → `DS_MERCHANT_COF_TXNID` (1–15 ASCII letters / digits).
  Each helper first removes every existing key that differs from its own only in case (so `with('Ds_Merchant_Cof_Txnid', $a)->cofTxnId($b)` sends only `$b`); `directPayment(false)` removes every case variant. `with()` is unchanged. Invalid values throw `RedsysException`; the message never echoes the value (only its length for enum fields), and the token and the txn id are `#[\SensitiveParameter]`. Enum values come from the Redsys "Parámetros de entrada y salida" table (cited in each enum).
- `Notification::merchantIdentifier()` / `cofTxnId()` and `RestResponse::merchantIdentifier()` / `cofTxnId()`: `Ds_Merchant_Identifier` and `Ds_Merchant_Cof_Txnid` from verified fields only, keys matched ignoring case, null when two spellings carry different values (`RestResponse` returns null when the signature did not verify; `$decodedParameters` stays untrusted). The `Notification` / `RestResponse` constructors now document that they do not verify anything: use `fromRequest()` / `fromHttp()` / `RestClient`.

### Security

- `MerchantParameters`, `Notification` and `RestResponse` define `__debugInfo()`: `var_dump()` / `print_r()` show the card reference and the COF txn id as `[redacted]` (the `REQUIRED` marker stays visible) and Base64 payloads / raw bodies as their length. `toArray()`, `encode()`, the public properties and the getters keep the real values. `RestClient` logs never contained them (now covered by a test). The redaction is `__debugInfo()` only: `json_encode()`, `var_export()`, `serialize()`, `(array)` and the public `$rawBody` / `$decodedParameters` still carry the raw values.

[1.3.0]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.3.0

## [1.2.0] - 2026-11-10

Typed errors (forged signature vs malformed payload vs transport), verified REST outcome helpers, explicit cURL TLS / redirect settings. See [UPGRADING](https://github.com/nowo-tech/RedsysPhp/blob/v1.2.0/docs/UPGRADING.md#to-120).

### Security

- A forged or downgraded notification signature threw the same `RedsysException` as a missing field or a network failure, so hosts could not tell a security event from a retryable error without parsing messages (DDD audit 2026-11-10, G1). It now throws `Exception\SignatureInvalidException`; malformed payloads throw `Exception\InvalidResponseException`; HTTP failures throw `Exception\TransportException`. All extend `RedsysException` (now non-final), so `catch (RedsysException)` keeps working.
- `RestResponse` filled `$decodedParameters` with unverified fields and only flagged `signatureValid = false` (G2). New trusted view: `isSignatureValid()`, `assertSignatureValid()`, `verifiedParameters()` (null unless verified), `responseCode()`, `transactionType()`, `isAuthorized()`, `isSuccessfulForTransactionType()` — the `Notification` rules, on verified fields only. `$decodedParameters` is unchanged (documented as untrusted).
- `CurlHttpClient` sets TLS peer / host verification, HTTPS-only protocols and no redirects explicitly instead of relying on libcurl / php.ini defaults, and refuses header names / values with CR, LF or NUL (G5). New `CurlHttpClient::securityOptions()`; the scheme restriction uses `CURLOPT_PROTOCOLS_STR` / `CURLOPT_REDIR_PROTOCOLS_STR` when PHP defines them (the bitmask options are deprecated since libcurl 7.85) and `CURLOPT_PROTOCOLS` otherwise. A redirect is not followed: the 3xx answer comes back as an unsigned `RestResponse`.

### Changed

- `Notification` outcome helpers share the internal `ResponseOutcome` with `RestResponse` (same results).
- Docs: USAGE gains "Errors" and "Using it from a DDD / hexagonal application"; SECURITY checklist updated. The DDD example passes the transaction type you sent to `isSuccessfulForTransactionType()` (without it a signed refund `0900` or cancellation `0400` of the same order reads as successful) and compares order, amount, currency and merchant code with what you sent.

[1.2.0]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.2.0

## [1.1.0] - 2026-10-22

REQ wave 2: optional PSR-3 logging in RestClient, PSR-18 adapter, PHP <8.6 ceiling, demo Symfony Form, release gates. See [UPGRADING](UPGRADING.md#to-110).

### Added

- `Http\Psr18HttpClient`: adapter to send REST calls through any PSR-18 client + PSR-17 factories (optional, `suggest`); the cURL client stays the default (REQ-CS-007).
- `RestClient` accepts an optional PSR-3 logger and logs each REST outcome (action, HTTP status, signature validity, Redsys error code) or the exception class — never keys, card or order data; runtime dependency `psr/log` (REQ-OBS-001).

### Changed

- `require.php` capped at `>=8.3 <8.6` (REQ-SF-001, REQ-PKG-004).
- `release-check` in REQ-MAKE-002 order with `check-open-prs`, `check-no-raw-html-form`, `igor`, the demo release-check and `demo-smoke`; new `make demo-smoke` and `.github/workflows/demo-smoke.yml` (REQ-MAKE-002, REQ-CS-008, REQ-TEST-011).
- Demo payment page renders `PaymentFormType` (amount / order, `symfony/form` added) instead of raw `<form>` / `<input>`; DNS override commented (REQ-DEMO-001, REQ-DEMO-009).
- `docs/SECURITY.md`: attack surface, 12.4.1 checklist with the AI-audit row, logging and dependency sections; `.github/SECURITY.md` names the package correctly (clean-room client, not a fork) (REQ-SEC-001/002/003). README states the measured coverage (REQ-TEST-007).
- Rector findings applied and capped at 2 parallel workers; `.scripts/check-no-cursor-coauthor.sh` accepts git worktrees (REQ-GIT-001).
- Dependencies refreshed (Composer and pnpm/npm lock files of the bundle and its demos, campaign 2026-10-19).

### Documentation

- Documentation: wave-1 REQ compliance — README section order (get-started before Documentation), Coverage badge and canonical FrankenPHP claim, English link texts, documentation list order (extras under Additional documentation), canonical issue templates (duplicates removed), full Spec Kit manual and spec-driven development guide, DEMO-FRANKENPHP dev/production start and troubleshooting, commented demo `.env.example`, demo compose project name `redsys-php-demo-symfony-8`, tables of contents on long docs.

[1.1.0]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.1.0

## [1.0.10] - 2026-10-13

### Fixed

- Version metadata now matches the release (1.0.9 shipped with 1.0.8): `Version::VERSION` and `composer.json` `extra.nowo-package-version` are set to `1.0.10` for the next patch (README release line and worker audit revision updated too).

[1.0.10]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.0.10

## [1.0.9] - 2026-10-13

### Added

- `Notification::isSuccessfulForTransactionType(?TransactionType $type = null)`: refunds and confirmations succeed with `Ds_Response` `0900`, cancellations with `0400`; other types use the `0000`–`0099` rule of `isAuthorized()`. `Notification::transactionType()` exposes `Ds_TransactionType`.

### Fixed

- Docs: "To 1.0.4" in UPGRADING no longer tells library users to run `cache:clear`; RELEASE.md uses a generic tag example; FRANKENPHP-WORKER-AUDIT.md audited revision updated to `v1.0.8`.

[1.0.9]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.0.9

## [1.0.8] - 2026-10-13

### Security

- `Notification::fromRequest()` and `RestResponse::fromHttp()` verify signatures with the merchant's configured `SignatureVersion` only; a different (attacker-supplied) `Ds_SignatureVersion` is rejected instead of selecting the verification algorithm (downgrade). **Behaviour change:** notifications whose `Ds_SignatureVersion` differs from `Merchant::signatureVersion()` now throw `RedsysException`; REST responses report `signatureValid = false`.
- Secret key constructor parameters of `Merchant` and `Signer` are marked `#[\SensitiveParameter]` so they are hidden from stack traces.

### Changed

- `Version::VERSION` and `composer.json` `extra.nowo-package-version` set to `1.0.8` (were stuck at `1.0.6`); README release line updated.

[1.0.8]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.0.8

## [1.0.7] - 2026-10-13

### Changed

- Development: `composer.json` pins `config.platform.php` to 8.3.0 so the committed lock stays installable on the minimum PHP.

[1.0.7]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.0.7

## [1.0.6] - 2026-10-09

### Fixed

- CI: `composer.lock` content-hash re-synced after the package identity bump.

### Changed

- **Identity:** `Version::VERSION` and `extra.nowo-package-version` report `1.0.6`.

### Dependencies

- Dev tooling: `igor-php/igor-php` ^0.10 (v0.10.1, Dependabot #12), `nowo-tech/phpstan-frankenphp` v1.2.3 (#13), `phpstan/phpstan` 2.3.1, `rector/rector` 2.7.0, `phpunit/phpunit` 11.5.57.
- Demo (Symfony 8): `twig/twig` v3.30.0, `twig/extra-bundle` v3.29.0, `nowo-tech/hot-reload-bundle` v1.5.5, `nowo-tech/twig-inspector-bundle` v1.1.7.

[1.0.6]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.0.6

## [1.0.5] - 2026-09-28

### Fixed

- Integration test: skip `CurlHttpClient` HTTPS echo assertion when httpbin returns a non-200 (transient upstream), and apply PHP CS Fixer.
- Makefile: point `strip-cursor-coauthor` target at `main`.

### Changed

- Dev dependency: `nowo-tech/phpstan-frankenphp` 1.2.0.
- **Identity:** `Version::VERSION` and `extra.nowo-package-version` report `1.0.5`.

[1.0.5]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.0.5

## [1.0.4] - 2026-09-27

### Added

- **REQ-CS-008:** `igor-php/igor-php` (require-dev only), root `igor.json`, Composer/`Makefile` `igor` target, and `release-check` wiring for FrankenPHP worker-state audit.

[1.0.4]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.0.4

## [1.0.3] - 2026-09-24

### Added

- **Docs:** `docs/FRANKENPHP-WORKER-AUDIT.md` — full audit for FrankenPHP worker with kernel **not** reset (scenario B); verdict **Viable**.

### Changed

- **PHPStan:** include `ruleset-worker-strict.neon` (covers worker rules; no request-superglobal usage in `src/`).
- **Immutability:** core types promoted to `final readonly class` (`Merchant`, `MerchantParameters`, `Notification`, `Signer`, `CurlHttpClient`, `HttpResponse`, `RestClient`, `RestResponse`, `SignedPayload`). `MerchantParameters::with()` returns a new instance (no in-place mutation).
- **Identity:** `Version::VERSION` and `extra.nowo-package-version` report `1.0.3` (were stuck at `1.0.1` after the `v1.0.2` tag).

### Documentation

- **USAGE.md** / **CONFIGURATION.md** / **SECURITY.md** / **README.md**: worker guidance and link to the audit.
- **specs/001-baseline:** status `1.0.3`; US-005 + FR-008 for worker scenario B.

### Notes

- **No public API changes.** Integrators on `^1.0` only need `composer update`.
- Residual **Low** finding: default cURL timeouts (5 s / 30 s) can occupy a worker thread; tune via `CurlHttpClient` if needed.

[1.0.3]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.0.3

## [1.0.2] - 2026-08-24

### Changed

- **Demos:** MySQL env policy in FrankenPHP stack (REQ-DEMO-011).
- **Docs:** English sandbox credentials guide (`docs/SANDBOX.md`).
- **CI:** git hooks and release hygiene (REQ-GIT-001).
- **Docs:** Spec Kit baseline refresh.

### Notes

- **No API or configuration changes** for integrators unless noted above.

### Added

- `docs/SANDBOX.md` — public Redsys test merchant credentials and sandbox test cards

[1.0.2]: https://github.com/nowo-tech/RedsysPhp/releases/tag/v1.0.2

## [1.0.1] - 2026-08-21

### Added

- Symfony 8 + FrankenPHP demo (`demo/symfony8`) with redirect / notify / OK / KO flows
- `docs/DEMO-FRANKENPHP.md`

## [1.0.0] - 2026-08-21

### Added

- Initial public release of the **Nowo clean-room** Redsys TPV SDK.
- Namespace `Nowo\Redsys\`
- License **MIT** (independent protocol implementation; not PHPL_*)
- `Signature\Signer`: `HMAC_SHA512_V2` (default), `HMAC_SHA512_V1`, `HMAC_SHA256_V1`
- Official HMAC_SHA512_V2 vector from Redsys public docs covered by PHPUnit
- `RedirectForm` (FrankenPHP-safe), `Notification`, `RestClient` + cURL timeouts
- PHPStan level 8 + FrankenPHP rulesets
- Spec Kit baseline + Nowo bundle scaffold

### Changed

- GitHub Actions: `actions/checkout@v7`, `actions/github-script@v9`, `actions/stale@v11`
