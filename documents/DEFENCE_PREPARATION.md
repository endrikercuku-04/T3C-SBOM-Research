# Defence preparation — 10 minutes

The PowerPoint contains timed speaker notes. Use the slides as a guide; explain the experiments in your own words instead of reading the paper.

| Time | Speaker | Topic |
|---|---|---|
| 0:00–1:20 | Endri | Problem and research questions |
| 1:20–3:00 | Endri | Apps 1–10, ground truth, tools and metrics |
| 3:00–4:40 | Endri | RQ1 and RQ2 |
| 4:40–6:30 | Altonel | RQ3 and practical application evidence |
| 6:30–8:15 | Altonel | Repeatability and T3 group integration |
| 8:15–10:00 | Altonel / both | Limitations, conclusion, artifact and questions |

## Likely questions

**Why is T3-A absent?** The dataset was not available before submission. We completed the T3-C measurements and retained T3-B as a contextual comparison. We cannot claim an independent T3-A comparison or full completion of the cross-group part of RQ3.

**Why are there 300 SBOMs?** Ten cases × three generators × two scan scopes × two formats = 120 baseline files. Ten × three × two × three further CycloneDX scans = 180 repeat files. Diagnostic/metadata variants are not counted.

**What is ground truth?** The reference list is verified from resolved or installed package inventories. The match unit is an exact identity/version pair within the language or OS ecosystem. It is a scoped reference, not a perfect whole-image inventory.

**Why did precision decrease with image scanning?** The image contains additional reported components beyond the reference. Those extra identities may be real packages not represented in the reference, so we call them scope extras rather than confirmed errors. Recall increased from 61.59% to 97.82%.

**Which tool is best?** cdxgen had the highest mean source recall (86.75%). Image recall was 96.17% Syft, 98.60% Trivy, 98.69% cdxgen. The tool choice depends on scope and matching goal. The image differences are small and the corpus is not representative of all software.

**Why does App5 have missed packages even in the image?** The Maven ground truth contains resolved compile/runtime coordinates. Some of these may not be packaged in the deployed runtime JAR. We do not infer that all missing reference entries are tool errors. HTTP 429 also complicated repeated source collection; the final Trivy source runs used the Maven cache and offline scanning.

**Why do OS and application package recall not guarantee vulnerability recall?** Advisory matching depends on package versions, ecosystem/distribution metadata and scanner interpretation. The denominator includes OS-related IDs. Trivy's own direct baseline is not independent, so the 100% match for its image output is not proof that it finds all real vulnerabilities.

**What does 100% stability mean?** Within each of the 60 combinations, all three repeats had the same counts and multiset of type, group, name, version and PURL. It does not mean the full SBOM JSON is byte-identical, that the inventories are complete, that timing is identical, or that vulnerability DB drift was tested.

**What is the contribution of T3-B?** T3-B separately examined 59 runtime cases after removing a development-only finding. Twelve were reachable, 44 not reachable and three uncertain. We use this as contextual evidence that reachability is a separate stage; no verified same-revision per-CVE join is claimed. T3-A data were unavailable at submission. RQ3 is addressed with our own direct-image baseline; no independent T3-A comparison is claimed.

**What is novel in your work?** The contribution is the reproducible comparison of verified package inventories, source/image scopes, and advisory matching for the chosen database-backed corpus. It is a focused measurement and artifact, not a claim to be the first SBOM accuracy study ever.

**Can the study be reproduced?** The offline analysis was rerun from the packaged raw data; all 27 CSV output tables matched. The Docker setup and scripts are preserved, but a clean-host end-to-end collection rerun has not been established. Exact image TARs and database snapshots are not included in the supplied data.

**What limitations would you improve?** Larger and more balanced OSS corpus, common revisions across the T3 groups, package–advisory tuple matching instead of only IDs, independent vulnerability baselines, complete dependency graphs, OS inventories for Apps 1–2, frozen DB versions and comparable execution timings.

**How did you split the work?** Endri collected Apps 1–5, Altonel collected Apps 6–10. Both should review the combined analysis, explain their own setup and be ready to interpret the shared results. AI assistance with scripts, analysis and writing is disclosed in the paper.
