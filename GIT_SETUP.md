# Private Git publication checklist (Windows PowerShell)

Do not run a push until the credential review is signed off by both authors. Use a new **private** GitHub repository or the existing course repository if already created. Do not delete or reinitialize the actual application checkouts. The extracted package is a separate working tree. If the course repo already contains commits, clone it and copy these files into that clone; do not overwrite history, force-push, or invent older commits.

## 1. Confirm source provenance on the original computers
Altonel, from `C:\Users\nelia\T3C-Research`:

```powershell
6..10 | ForEach-Object {
    Write-Host "`nApp$_"
    git -C ".\app$_" remote -v
    git -C ".\app$_" rev-parse HEAD
    git -C ".\app$_" status --short
}
```

Endri should run `git remote -v`, `git rev-parse HEAD` and `git status --short` inside the actual original App3, App4 and App5 checkouts. Apps 1–2 are custom demos, not upstream Git repositories. Confirm exact App3/App4 remote URLs before finalizing `audit/application_manifest.csv`.

## 2. Initialize only a new empty course repository
Extract this package into a new folder. Open PowerShell in the extracted folder containing `README.md`. If you already have the course repository, skip `git init` and use its clone.

```powershell
git init -b main
git config core.autocrlf false
python analysis/verify_raw_hashes.py
git status --short --untracked-files=all
```

Set a byte-preserving local attributes rule for the evidence tree before staging (the upstream `.gitattributes` files may otherwise normalize line endings):

```powershell
Add-Content .git/info/attributes "data/** -text -eol"
```

The raw evidence must not be edited or normalized. A later clone should be compared against the hash manifest; the original input ZIPs are the authority if line endings change. The root `.gitattributes` is also included. A Git tree may not preserve original file timestamps, or Windows execution permissions. Preserve the original archives locally.

## 3. Stage only after review
The source snapshots include upstream ignore rules that may hide legitimate raw evidence. Start with `git add -A` after approving the security review. Use `git status --short` and compare the staged list to `audit/raw_file_hashes.csv`; inspect any ignored files individually and add verified necessary files explicitly (e.g. `git add -f -- path/to/approved/file`). Never use a blanket `git add -f .` to bypass protection for credentials or database files. Do not stage the ignored environment or key files listed in `.gitignore`.

```powershell
git add -A
git diff --cached --stat
git diff --cached --name-only
```

Check for missing raw files (paths in the manifest are UTF-8 and slash-normalized):

```powershell
$tracked = @(git ls-files)
Import-Csv audit/raw_file_hashes.csv | Where-Object { $_.Path -notin $tracked } | Select-Object Path
```

If results appear, review those paths. Do not blindly commit files found by a security screen. Retain any excluded files in the local archive and update the documented exclusion list only after review. If all approved material is staged:

```powershell
git commit -m "Add T3-C experimental evidence, analysis and research documents"
```

## 4. Add the private remote and push only when approved
Create an empty **private** repository in GitHub if there is no existing one. Invite the teammate and professor as required. Copy the actual HTTPS or SSH URL; do not put a token in the URL. Use Git Credential Manager or your existing secure authentication method.

```powershell
git remote add origin YOUR_PRIVATE_REPOSITORY_URL
git remote -v
# Verify the remote is correct and private before executing the next line.
git push -u origin main
```

If the repository already has remote history, fetch and merge through the normal workflow instead of forcing it. Make separate genuine commits by each member to represent their actual contribution; do not forge past history. Keep source and raw evidence, not real credentials. The 67 MB generated App5 JAR is retained separately; add via approved private artifact storage or Git LFS only if required.

## 5. Final submission without T3-A
The T3-A dataset was unavailable at submission. The paper, presentation and integration note document the limitation. No placeholder or fabricated cross-group results are submitted. Proceed with the approved private Git publication after the remaining provenance and credential checks.
