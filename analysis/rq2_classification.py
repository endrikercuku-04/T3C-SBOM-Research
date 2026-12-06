"""Reproduce RQ2 package classification from the two supplied baseline archives.
Usage: python rq2_classification.py END_RI_ZIP ALTONEL_ZIP OUTPUT_DIR
Uses standard library only. No scans, downloads or source changes.
"""
import sys, csv, json, re, zipfile, io, collections, pathlib, xml.etree.ElementTree as ET
try:
    import tomllib
except ImportError:
    raise RuntimeError('Python 3.11+ required')
from urllib.parse import unquote

def normalize(s): return re.sub(r'[-_.]+','-',s.lower())
class Archive:
    def __init__(self,p):
        self.z=zipfile.ZipFile(p); self.names={n.replace('\\','/'):n for n in self.z.namelist()}
    def read(self,n): return self.z.read(self.names[n]).decode('utf-8-sig')
    def json(self,n): return json.loads(self.read(n))
    def csv(self,n): return list(csv.DictReader(io.StringIO(self.read(n))))

def python_truth(t):
    return {(normalize(n.strip()),v.strip()) for line in t.splitlines() if '==' in line for n,v in [line.strip().split('==',1)]}
def requirement_names(t):
    return {normalize(m.group()) for l in t.splitlines() if (m:=re.match(r'[A-Za-z0-9][A-Za-z0-9_.-]*',l.strip()))}
def npm_truth(tree):
    out=set()
    for name, child in (tree.get('dependencies') or {}).items():
        if child.get('version'): out.add((name,child['version']))
        out.update(npm_truth(child))
    return out

def maven_truth(text):
    out=set()
    for line in text.splitlines():
        parts=line.strip().split(' -- ',1)[0].split(':')
        if len(parts) in (5,6) and parts[-1].split()[0] in ('compile','runtime'):
            out.add((parts[0]+':'+parts[1],parts[-2]))
    return out

def detected(sbom,ecosystem):
    out=set()
    prefix={'Python':'pkg:pypi/','npm':'pkg:npm/','Maven':'pkg:maven/'}[ecosystem]
    for c in sbom.get('components') or []:
        p=c.get('purl') or ''
        if not p.startswith(prefix): continue
        v=c.get('version') or ''
        if not v or v.upper()=='UNKNOWN': continue
        if ecosystem=='Python': name=normalize(c['name'])
        elif ecosystem=='Maven': name=unquote(p[len(prefix):].split('@',1)[0]).replace('/',':',1)
        else:
            name=unquote(p[len(prefix):].split('@',1)[0]) if not p[len(prefix):].startswith('@') else unquote(p[len(prefix):].rsplit('@',1)[0])
        out.add((name,v))
    return out

DB_PY={'sqlalchemy','psycopg','psycopg-binary','psycopg2','psycopg2-binary','asyncpg','aiosqlite','alembic','greenlet','flask-sqlalchemy','flask-migrate','flask-db','sqlalchemy-utils','databases','sqlparse','pymysql','mysqlclient','pg8000','sqlmodel'}
DB_JAVA={'com.zaxxer:HikariCP','org.hibernate.orm:hibernate-core','org.hibernate.orm:hibernate-envers','org.hibernate.common:hibernate-commons-annotations','org.postgresql:postgresql','com.mysql:mysql-connector-j','com.h2database:h2','org.springframework:spring-jdbc','org.springframework:spring-orm','org.springframework.data:spring-data-jpa','org.springframework.data:spring-data-commons','org.springframework.boot:spring-boot-starter-data-jpa','org.springframework.boot:spring-boot-starter-jdbc','org.springframework.boot:spring-boot-jdbc','org.springframework.boot:spring-boot-data-jpa','org.springframework.boot:spring-boot-data-commons','org.springframework.boot:spring-boot-hibernate','org.springframework.boot:spring-boot-jpa','jakarta.persistence:jakarta.persistence-api','jakarta.transaction:jakarta.transaction-api','org.hibernate.models:hibernate-models','org.springframework.boot:spring-boot-persistence','org.springframework.boot:spring-boot-sql','org.springframework.boot:spring-boot-transaction','org.springframework:spring-tx'}
DB_NPM={'@prisma/client','prisma','pg','pg-pool','mysql2','sequelize','typeorm','knex','mongodb','mongoose'}

def write_csv(path, rows):
    with path.open('w',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)

def main(endri,altonel,out):
    a,b=Archive(endri),Archive(altonel); out=pathlib.Path(out); out.mkdir(parents=True,exist_ok=True)
    rows=[]; checks=[]; vendored=[]
    for app in range(1,11):
        z=a if app<=5 else b; pref=f'App{app}/sbom-results/' if app<=5 else f'results/app{app}/'
        eco='npm' if app==4 else 'Maven' if app==5 else 'Python'
        if eco=='Python':
            truth=python_truth(z.read(pref+'ground-truth-python.txt'))
            if app==3:
                manifest='App3/pyproject.toml'; direct=requirement_names('\n'.join(tomllib.loads(z.read(manifest))['project']['dependencies']))
            else:
                manifest=f'App{app}/requirements.txt' if app<=2 else f'app{app}/'+('app/' if app==7 else '')+'requirements.txt'
                direct=requirement_names(z.read(manifest))
        elif eco=='npm':
            truth=npm_truth(z.json(pref+'ground-truth-npm.json')); manifest='App4/package.json'; direct=set(z.json(manifest).get('dependencies',{}))
        else:
            truth=maven_truth(z.read(pref+'ground-truth-java.txt')); manifest='App5/pom.xml'; xml=ET.fromstring(z.read(manifest)); ns={'m':'http://maven.apache.org/POM/4.0.0'}
            direct={d.findtext('m:groupId',namespaces=ns)+':'+d.findtext('m:artifactId',namespaces=ns) for d in xml.findall('m:dependencies/m:dependency',ns)}
        db={'Python':DB_PY,'Maven':DB_JAVA,'npm':DB_NPM}[eco]
        for tool in ['syft','trivy','cdxgen']:
            for scope in ['source','image']:
                fn=f'{tool}-{scope}-'+('cdx.json' if app<=5 else 'cyclonedx.json')
                if app==1 and tool=='syft': fn=scope+'-cdx.json'
                found=detected(z.json(pref+fn),eco); missing=truth-found
                checks.append(dict(Application=f'App{app}',Tool=tool,Scan=scope,Ecosystem=eco,GroundTruth=len(truth),TP=len(truth&found),FN=len(missing)))
                for name,ver in sorted(missing):
                    status='Declared in manifest' if name in direct else 'Not directly declared (transitive candidate)'
                    if app==9: status='Listed in pinned requirements; directness unresolved' if name in direct else 'Not listed; directness unresolved'
                    rows.append(dict(Application=f'App{app}',Tool=tool,Scan=scope,Ecosystem=eco,Package=name,Version=ver,Declaration=status,FunctionalCategory='Database-related' if name in db else 'Other/unclassified',Manifest=manifest))
    # Vendored pip evidence: identity overlap only, not proof of file-level detection.
    for origin in ['system','venv']:
        truth=python_truth(b.read(f'results/app6/pip-{origin}-vendored.txt'))
        for tool in ['syft','trivy','cdxgen']:
            found=detected(b.json(f'results/app6/{tool}-image-cyclonedx.json'),'Python')
            vendored.append(dict(Application='App6',Origin=origin,Tool=tool,ReferencePairs=len(truth),IdentityMatches=len(truth&found),NotMatched=len(truth-found),Interpretation='Identity overlap only; location/vendoring not verified'))
    write_csv(out/'rq2_missing_packages_all.csv',rows); write_csv(out/'rq2_recomputed_counts.csv',checks); write_csv(out/'rq2_app6_vendored_identity.csv',vendored)
    c=collections.Counter((r['Tool'],r['Scan'],r['Declaration'],r['FunctionalCategory']) for r in rows)
    summary=[dict(Tool=k[0],Scan=k[1],Declaration=k[2],FunctionalCategory=k[3],Occurrences=v) for k,v in sorted(c.items())]; write_csv(out/'rq2_classification_summary.csv',summary)
    print('Missing occurrences:',len(rows)); print(collections.Counter((r['Tool'],r['Scan']) for r in rows)); print(collections.Counter(r['Declaration'] for r in rows)); print(collections.Counter(r['FunctionalCategory'] for r in rows)); print('Vendored:',vendored)
if __name__=='__main__': main(*sys.argv[1:])
