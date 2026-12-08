# Changelog

## 1.0.1 (2) — 2026-12-08

- Trip form: the end date must be after the start date. A trip has at least one night, so the same day is rejected too. Validator `validateEndDate` with 5 unit tests.
- Version bumped to 1.0.1+2; release built with `env/prod.json`.

## 1.0.0 (1) — 2026-12-08

- Countries catalogue from REST Countries v5: search through the API, region filter, list → grid at 600 px, offline cache with a banner.
- My trips on MockAPI: create, edit and delete, with a form (validators, date pickers, dropdowns, unsaved-changes dialog).
- Sign-in with the token in secure storage; settings (dark mode, default region, profile photo); About screen.
- Signed release APK with my own key, obfuscated, symbols archived.
