from pathlib import Path
import csv,hashlib
root=Path(__file__).resolve().parent.parent
with (root/'audit/raw_file_hashes.csv').open(newline='') as f:
    records=list(csv.DictReader(f))
for row in records:
    p=root/row['Path']
    assert p.stat().st_size==int(row['Bytes']), row['Path']
    assert hashlib.sha256(p.read_bytes()).hexdigest()==row['SHA256'], row['Path']
print(f'{len(records)} raw files verified against recorded SHA-256 values.')
