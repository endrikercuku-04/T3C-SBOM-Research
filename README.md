# T3-C — How Complete Is the SBOM?
Altonel Alushi (Apps 6–10) and Endri Kercuku (Apps 1–5) | Software and Database Security | December 2026

**Status: experimental dataset complete; submission finalized without T3-A; private Git publication pending.** This is a local pre-publication package, not a repository that has already been pushed. Keep it private until both authors have checked credential and personal-data findings.

## Results and scope
- 10 database-backed cases (8 open-source projects and 2 local demonstrations), 3 generators, 3 language ecosystems.
- 60 original CycloneDX + 60 original SPDX + 180 repeated CycloneDX = 300 standard SBOMs.
- 60 application accuracy and 24 OS accuracy measurements; 48 available SBOM vulnerability measurements, 45 with nonempty baseline IDs.
- All 60 tool/scope/application combinations had 3 repeated component counts with zero variance and identical identity multisets (type, group, name, version, PURL).
- The independent analysis and the final Colab export agree on all 180 repeated component counts. App4 Syft image contains 288 unique npm pairs, not 289; its recall is unchanged. Use `analysis/verified_outputs` for the paper; the original Colab export is preserved unchanged.
- Source scans averaged 61.59% application-dependency recall versus 97.82% for image scans. Extra reported identities are outside the verified reference, not automatically false packages. Vulnerability ID recall is relative to Trivy's direct-image baseline, not a measure of true exploitability.

## Repository layout
| Path | Contents |
|---|---|
| `data/Endri/App1`–`App5` | Source snapshots, Dockerfiles, Compose settings, original baseline results, commit and change records |
| `data/Endri/Repeated-Experiments` | Apps 1–5 repeats, original scripts, source/image hashes; App5 replaced with complete final repeat set; diagnostic artifacts kept separately |
| `data/Altonel/app6`–`app10` | Source snapshots and application configuration |
| `data/Altonel/results` | Ground truth, baseline SBOMs, vulnerability reports, logs, image inspection, study configuration and commit records |
| `data/Altonel/repetitions` | 90 repeated CycloneDX outputs and execution metrics |
| `data/Altonel/scripts` | Original PowerShell collection scripts |
| `analysis` | Original Colab notebook, original final export, independently verified output, analysis code and one-command rerun |
| `documents` | Six-page IEEE-style paper, technical appendix with original application evidence, defence presentation; PDF previews |
| `evidence` | Original application reports and selected analysis screenshots, including final combined outputs |
| `integration/T3-B` | Supplied T3-B report and findings CSV |
| `integration/T3-A` | Statement of data unavailability; no measurements included |
| `audit` | Baseline manifest, raw SHA-256 hashes, credential screen, excluded-files record and repository manifest |

## Reproduce the numerical analysis
Requirements: Python 3.11+ and the Python packages in `analysis/requirements.txt` (pandas, matplotlib). No Docker is required for this analysis of recorded data. From the repository root:

```powershell
python -m pip install -r analysis/requirements.txt
python analysis/verify_raw_hashes.py
python analysis/reproduce.py
```

The last command reconstructs temporary input archives from the preserved source and raw results and regenerates paper tables and charts in `analysis/reproduced/`. It does not alter the raw dataset or run new scans. See `analysis/verified_outputs/` for the reference export and `analysis/colab_export_original/` for the untouched Colab output. Minor floating-point/rounding differences can occur across versions. The Endri runtime summary is ancillary and is produced by the same reproduction wrapper; the study does not compare runtimes across hosts because Altonel's timings were not systematically recorded. The supplied original notebook has 41 executed code cells and no stored error outputs; a fresh original Colab session has not been rerun here. The offline analysis is the portable alternative.

## Reproduce collection on Docker
Keep each existing source checkout and image/volume locally. Application versions, configuration, raw results, image identities and commit records are preserved. The supplied application manifest identifies the sources and hashes; confirm exact remotes for Endri Apps 3–4. Apps 1–2 are custom, so no upstream Git commit was recorded. Retain all upstream licences. Syft 1.55.0 (native Windows for Endri; Docker for Altonel), Trivy 0.76.2, and cdxgen 13.2.0 were recorded. Use tool image IDs and database snapshots where available. A fresh image build can resolve different dependencies even from the same source commit. The source snapshots are independent of the live upstream repository state.

The actual collection scripts are in both members' data trees. Review their fixed paths, Docker image tags, prerequisite volumes, screenshot pauses and overwrite behavior before running. `run-app6.ps1` was reconstructed and syntax-checked during collection but not fully execution-tested. App5's final `resume-app5.ps1` uses Trivy offline source scanning, a read-only Maven cache and disabled networking after HTTP 429. Three no-cache diagnostic runs and one additional offline test file are retained but not included in standard counts. A one-command rerun of the *Docker collection* on a clean machine has not been demonstrated. The offline `reproduce.py` command is not a claim that the Docker experiments can be reproduced bit-for-bit from a fresh build.

The original archive contains a 66,873,073-byte App5 compiled JAR. It is not in the proposed Git tree, because it is a generated build artifact over 50 MB; it remains unchanged in the original App5/Endri archives. Full Docker image TARs and the Maven cache were not supplied and remain on the experiment machines. If the professor requires the exact image artifact, keep it locally and coordinate private Git LFS or another approved private artifact location rather than uploading Docker images blindly. The analysis has no dependency on these omitted artifacts.

## Normalization and interpretation
Exact package identity/version is the unit. Python names normalize punctuation/case; npm scopes and Maven coordinates are retained. Debian architecture suffixes are stripped, and Alpine virtual packages remain. The Maven reference includes resolved compile/runtime coordinates (including an optional entry) and is not necessarily identical to the deployed JAR. Source directness is classified by the top-level manifest, not a complete dependency graph. The explicit DB package name allowlist is not exhaustive. The App6 vendored pip analysis tests identity overlap only, not file location. Precision/F1 are zero for empty source outputs in App7 under the original convention. Vulnerability recall is undefined when the baseline has zero IDs. Separate service/database images are outside the accuracy scope. SPDX is generated, not evaluated for equivalent numerical accuracy. The App2 metadata intervention is separate from baseline measurements.

## T3-A and T3-B
T3-B's supplied report contains 60 reviewed cases; 59 runtime cases remain after excluding one development-only finding (12 reachable, 44 not reachable, 3 uncertain). This is contextual integration only, not a joined per-CVE comparison. T3-A data were unavailable at the submission deadline. RQ3 is addressed using our own direct-image baseline; no independent T3-A comparison is claimed. A future extension would require matched repository/commit, image digest, scanner/date/database and exact ecosystem/package/version/advisory/severity records. The corpus contains 8 OSS projects and 2 demos, not a verified shared 15-OSS-project baseline; discuss this limitation with the professor.

## Before pushing to the private Git repository
Read `audit/SECURITY_REVIEW.md` and `GIT_SETUP.md`. The screen found development-only defaults and a false-positive token-shaped SPDX component identifier; no confirmed live credential was found in the scanned patterns. This is not a comprehensive secret audit. Review the flagged files, notebook outputs, archived logs, screenshots and third-party source/licence obligations. Do not use any recorded lab credentials on real services. Record both members' contributions truthfully; do not fabricate historical commits. Private Git publication is not yet done.

## Academic integrity and ethics
Experiments used local deployments and public source code, not third-party exploitation. No new verified vulnerability requiring disclosure was claimed. OpenAI ChatGPT assisted with scripting, analysis, writing and preparation of these deliverables; the authors must validate the evidence and manuscript. Cite upstream projects and peer-reviewed sources in the paper. No unsupported results are inserted for T3-A.
