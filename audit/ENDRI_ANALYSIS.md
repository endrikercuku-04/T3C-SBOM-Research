# Independent verification: Endri Apps 1–5

Recalculated from the original CycloneDX files and the verified package reference lists, with final App5 repetitions merged without changing baseline evidence. All 90 repeated CycloneDX scans (5 apps × 3 tools × 2 scopes × 3 runs) are present. All 30 combinations have zero count variance and stable component identity multisets. Endri also recorded execution seconds; an auxiliary per-app/tool/scope summary is in `analysis/verified_outputs/tables/endri_execution_time_seconds.csv`. Do not compare this to Altonel's missing timings or interpret cache-sensitive times as a universal benchmark.

| App | Language reference | Syft source / image recall | Trivy source / image recall | cdxgen source / image recall |
|---|---:|---:|---:|---:|
| 1 | 8 | 25.00% / 100% | 25.00% / 100% | 100% / 100% |
| 2 | 22 | 22.73% / 100% | 22.73% / 100% | 90.91% / 100% |
| 3 | 42 | 100% / 100% | 100% / 100% | 100% / 100% |
| 4 | 103 | 100% / 100% | 100% / 100% | 100% / 100% |
| 5 | 107 | 1.87% / 61.68% | 99.07% / 85.98% | 100% / 86.92% |

Macro average across 15 tool/application measurements per scope: source precision 88.23%, recall 72.49%, F1 69.68%; image precision 67.14%, recall 95.64%, F1 76.20%. Source scans miss 154 reference occurrences; images miss 70. The entire team's 70 image missing occurrences arise in App5's resolved Maven reference, not other language references. The Maven reference is resolved coordinates and may include dependencies not packaged in the runtime JAR; lower measured recall therefore is not automatic proof of generator error.

App4 Syft image had 288 unique npm identity/version pairs and 103 matches. The earlier Colab count of 289 was corrected in the independent analysis; recall is unchanged. Apps 1 and 2 have no verified OS reference, so they are excluded from OS accuracy (rather than treated as zero). Source vulnerability scans are available for App1 only among Endri's apps. App5's direct HIGH/CRITICAL baseline is empty, so vulnerability ID recall is undefined. Image overlap for the remaining 4 applications is 6/13, 7/15, 12/23 and 31/31 for Syft; 13/13, 15/15, 23/23 and 31/31 for Trivy; and 0/13, 2/15, 2/23 and 31/31 for cdxgen. Trivy is also the direct baseline scanner, which limits independent interpretation.

## App5 completion and integrity
The final archive includes all 18 standard repeat files. All 422 shared baseline files agree byte-for-byte with the earlier Endri archive. The six repeated component counts are Syft source/image 36/899, Trivy source/image 108/239, cdxgen source/image 159/2314. The final resume script records the offline Trivy source scan (`--offline-scan`, `--network none`, read-only Maven cache). Three no-cache diagnostic files and one separate offline test JSON are retained and excluded from the 300 standard files. App5's timing varies between runs; the final analysis measures component stability, not performance equivalence.

## Items requiring confirmation
App3/4 upstream remote URLs should be confirmed from the original Git checkouts. Apps1–2 are custom demonstrations and have no upstream commit. The source snapshots, recorded commits, raw outputs and collection scripts are included; original archives remain the primary evidence. Local demonstration credentials were screened and are documented in the separate security review. No private Git push was performed.
