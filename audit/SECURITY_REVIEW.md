# Pre-push security review — both members

Scope: the three supplied experimental ZIPs (Endri Apps 1–5, final App5, Altonel Apps 6–10). All three ZIP integrity checks passed. The automated screen inspected text-like source, configuration, scripts, logs and JSON files for recognized private-key headers, GitHub/AWS/API token shapes, credential-bearing URLs, password/secret assignments and sensitive path names. The exact file paths and rule names are in `credential_screen.csv`; values are not reproduced here. All 422 shared App5 baseline files were unchanged.

## Results
- No actual `.env` or `.env.dev` file, private key file, database state file, or recognized GitHub/AWS key was identified by the path/token patterns. App3 `.env.example` is an example file and was retained. Altonel's `env.example` is also an example file.
- 76 archive/path findings: 75 context-review occurrences and one token-shaped match in `results/app8/cdxgen-image-spdx.json`. The latter was inspected in context and is an SPDX package identifier associated with an SSH component, not an API token.
- Endri's App1/2 Compose files contain hardcoded local demonstration database passwords. App4 Compose contains a local database connection URI and a local JWT signing default. App5 Compose and Kubernetes demo config contain local database defaults. These must not be reused outside isolated local labs. App3 uses environment-variable lookups. Repeated and source-clean copies explain many duplicate hits.
- Altonel's App6 config includes an explicitly development-only JWT placeholder; App7 uses environment-variable lookup and insecure fallback; App8 study Compose uses a lab-only database password; App9 uses environment-variable lookups and a fallback signing key. These are development defaults, not evidence of an exposed real service, but both authors should confirm no reuse.
- Image inspect JSON for Altonel contains base-image `GPG_KEY` environment metadata, a public key fingerprint identifier used to verify software, not a private signing key. The inspected image `Config.Env` entries did not reveal password/token key names. This does not cover all nested image history or image layers.
- No real credential is confirmed by the inspected matches. This is a targeted review, not an exhaustive secret scan. Unrecognized token formats, binary documents, screenshots, private data embedded in logs/JSON and upstream licence conditions remain subject to review. Do not claim that the full dataset has been certified secret-free.

## Required checks before private push
1. Both authors confirm the local demonstration passwords and fallback keys were never used on live services, and rotate any real or reused secret if found.
2. Visually review original reports, notebook output and screenshots for real tokens, names not intended for the submission, private messages, email addresses or irrelevant personal information. Preserve original evidence privately; if necessary, create clearly labeled redacted sharing copies rather than modifying raw experiment measurements.
3. Review source and raw evidence with a dedicated local secret scanner if available; inspect every candidate, not only the automated rule label. GitHub secret scanning is an additional safeguard, not a substitute for this check.
4. Check the remote is the intended private course repo, disable unnecessary workflows, review Git staged file list, verify SHA-256 raw files, and only then push. No actual push was performed during this preparation.
5. Keep the original input ZIPs and the App5 JAR locally. The proposed tree excludes one large generated JAR (see `excluded_files.csv`); no standard SBOM file has been excluded.

## GitHub repository exclusions

155 generated build files were excluded:
- App4/dist: 31 files
- App4/tmp: 1 file
- App5/target: 123 files

The original 1629-file manifest is preserved locally.
The GitHub manifest contains 1474 raw files.
No experimental measurements were modified.
