"""Recalculate all scientific result tables from the unpacked data, without modifying it."""
from pathlib import Path
import zipfile,tempfile,subprocess,sys
root=Path(__file__).resolve().parent.parent
with tempfile.TemporaryDirectory() as td:
    td=Path(td); paths=[]
    for owner in ("Endri","Altonel"):
        archive=td/(owner+".zip"); base=root/"data"/owner
        with zipfile.ZipFile(archive,"w",zipfile.ZIP_STORED) as z:
            for f in sorted(base.rglob("*")):
                if f.is_file(): z.write(f,f.relative_to(base).as_posix())
        paths.append(archive)
    subprocess.run([sys.executable,str(root/"analysis/analyze.py"),*map(str,paths),str(root/"integration/T3-B/REPORT.md"),str(root/"analysis/reproduced")],check=True)
# Ancillary runtime summary (Endri only, because Altonel did not record comparable times).
import pandas as pd
rows=[]
for app in range(1,6):
    frame=pd.read_csv(root/'data/Endri/Repeated-Experiments'/f'App{app}'/'execution-metrics.csv')
    frame['Tool']=frame.Tool.str.lower()
    frame['Scope']=frame.Scope.str.lower()
    rows.append(frame)
frame=pd.concat(rows,ignore_index=True)
assert len(frame)==90
frame.groupby(['Application','Tool','Scope']).Seconds.agg(['count','mean','std','min','max']).to_csv(root/'analysis/reproduced/tables/endri_execution_time_seconds.csv')
