# Local validation record

- Input archives passed ZIP integrity checks. App5 final vs earlier baseline: 422 common files, all byte-identical. Top-level image identities and tool versions also match.
- 120 baseline SBOM files were parsed and checked for their expected CycloneDX or SPDX document structure (not full specification conformance).
- 180 repeated CycloneDX files were independently parsed; 60/60 complete combinations have zero count variance and stable component identity multisets. All 180 counts agree with the final Colab export.
- 1,629 extracted raw files matched the SHA-256 manifest. The sole excluded raw file is the 66,873,073-byte generated App5 JAR; it remains in the original archive. No standard SBOM is excluded.
- The portable `python analysis/reproduce.py` wrapper ran successfully on the actual unpacked package data. All 27 resulting CSV files were byte-identical to `analysis/verified_outputs/tables`. The output directory was omitted from the package to avoid redundant copies. Regenerate it with the command.
- Tested Python 3.13.5, NumPy 2.3.5, pandas 2.2.3, matplotlib 3.10.8. These direct analysis dependency versions are recorded in `requirements.txt`.
- Original Colab notebook: 41 code cells with execution counts; zero saved error outputs. A clean original Colab session was not rerun. The offline wrapper is the tested portable reproduction path.
- Paper: 6 pages in LibreOffice PDF preview; appendix: 13 pages; defence deck: 12 slides with speaker notes. Original evidence images retained. T3-A data were unavailable at submission; all pending placeholders were replaced by a documented limitation. Original figures and numerical outputs were retained. No invented T3-A result or new screenshot.
- Six research-paper DOIs [3]–[8] were checked against published bibliographic records; the standards and supplied T3-B report remain cited in the manuscript.
- Security screen found no confirmed live secret in the inspected matches, but final manual checks and private Git publication remain open. Do not treat this as an exhaustive secret audit.
