"""Rebuild audited paper tables/figures from the two supplied archives.
python analyze.py END_RI_ZIP ALTONEL_ZIP T3B_REPORT OUTPUT_DIR
Requires Python 3.11+, pandas, matplotlib. Does not perform Docker scans.
"""
import sys, re, json, math, pathlib, collections
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from rq2_classification import Archive, detected, main as classify

TOOLS=['syft','trivy','cdxgen']; SCOPES=['source','image']

def metrics(tp,extra,fn):
    p=100*tp/(tp+extra) if tp+extra else 0.0
    r=100*tp/(tp+fn) if tp+fn else float('nan')
    f=2*p*r/(p+r) if p+r else 0.0
    return p,r,f

def prefix(app): return f'App{app}/sbom-results/' if app<=5 else f'results/app{app}/'
def filename(app,tool,scope):
    if app==1 and tool=='syft': return scope+'-cdx.json'
    return f'{tool}-{scope}-'+('cdx.json' if app<=5 else 'cyclonedx.json')

def vuln_ids(z,n):
    return {v['VulnerabilityID'] for r in z.json(n).get('Results') or [] for v in r.get('Vulnerabilities') or [] if v.get('VulnerabilityID')}

def os_truth(text,alpine):
    out=set()
    for l in text.splitlines():
        l=l.strip()
        if not l: continue
        if alpine:
            m=re.match(r'^(.+?)-([0-9].*-r[0-9]+)$',l)
            if not m: m=re.match(r'^(.+?)-([0-9].*)$',l)
            if not m: raise ValueError(l)
            n,v=m.groups()
        else:
            n,v=l.split('@',1) if '@' in l else l.split(None,1)
            n=re.sub(r':(?:amd64|arm64|i386|all)$','',n)
        out.add((n,v))
    return out

def os_detected(sbom,alpine):
    return {(re.sub(r':(?:amd64|arm64|i386|all)$','',c['name']),c.get('version','')) for c in sbom.get('components') or [] if (c.get('purl') or '').startswith('pkg:apk/' if alpine else 'pkg:deb/')}

def identity(sbom):
    return collections.Counter(tuple(c.get(k,'') for k in ('type','group','name','version','purl')) for c in sbom.get('components') or [])

def main(endri,altonel,t3b,out):
    out=pathlib.Path(out); tables=out/'tables'; figs=out/'figures'; tables.mkdir(parents=True,exist_ok=True);figs.mkdir(exist_ok=True)
    classify(endri,altonel,tables)
    a,b=Archive(endri),Archive(altonel)
    checks=pd.read_csv(tables/'rq2_recomputed_counts.csv')
    rows=[]; os_rows=[]; vuln_rows=[]; rep=[]; stab=[]
    for r in checks.itertuples(index=False):
        app=int(r.Application[3:]); z=a if app<=5 else b; pre=prefix(app)
        sbom=z.json(pre+filename(app,r.Tool,r.Scan)); extra=len(detected(sbom,r.Ecosystem))-r.TP
        p,rec,f=metrics(r.TP,extra,r.FN)
        rows.append(dict(Application=r.Application,Tool=r.Tool,Scan=r.Scan,TP=r.TP,FP_scope=extra,FN=r.FN,Precision=p,Recall=rec,F1=f,Ecosystem=r.Ecosystem))
        if app>=3 and r.Scan=='image':
            al=app in (4,7); truth=os_truth(z.read(pre+'ground-truth-os.txt'),al); found=os_detected(sbom,al)
            tp=len(truth&found); ex=len(found-truth); fn=len(truth-found); p,rec,f=metrics(tp,ex,fn)
            os_rows.append(dict(Application=r.Application,Tool=r.Tool,Scope='Alpine' if al else 'Debian-family',TP=tp,FP_scope=ex,FN=fn,Precision=p,Recall=rec,F1=f))
        if app<=5:
            base={1:'trivy-vulnerabilities.json',2:'direct-image-vulnerabilities.json',3:'vuln-direct.json',4:'vuln-direct-image.json',5:'vuln-direct-image.json'}[app]
            vf=f'{r.Tool}-{r.Scan}-vulnerabilities.json' if app<=2 else (f'vuln-{r.Tool}.json' if app==3 and r.Scan=='image' else (f'vuln-{r.Tool}-image.json' if r.Scan=='image' else ''))
            matches=[pre+vf] if vf and pre+vf in z.names else []
        else:
            base='trivy-direct-vulnerabilities.json'; matches=[n for n in z.names if n.startswith(pre+f'{r.Tool}-{r.Scan}') and n.endswith('-vulnerabilities.json')]
        if matches:
            assert len(matches)==1
            bv=vuln_ids(z,pre+base); sv=vuln_ids(z,matches[0]); match=len(bv&sv)
            vuln_rows.append(dict(Application=r.Application,Tool=r.Tool,Scan=r.Scan,**{'Baseline IDs':len(bv),'Detected IDs':len(sv),'Matched IDs':match,'Missed IDs':len(bv-sv),'Recall':100*match/len(bv) if bv else float('nan')}))
    # Read repeated SBOMs directly, not the timing CSVs. Incomplete combinations stay incomplete.
    for app in range(1,11):
        z=a if app<=5 else b
        for tool in TOOLS:
            for scope in SCOPES:
                signatures=[]
                for run in range(1,4):
                    pattern=(rf'Repeated-Experiments/App{app}/Run[-_]?{run}/{tool}-{scope}-cdx.json' if app<=5 else rf'repetitions/app{app}/run{run}/{tool}-{scope}-cyclonedx.json')
                    names=[n for n in z.names if re.fullmatch(pattern,n,re.I)]
                    if not names: continue
                    assert len(names)==1
                    sbom=z.json(names[0]); assert sbom['bomFormat']=='CycloneDX'
                    sig=identity(sbom); signatures.append(sig)
                    rep.append(dict(Application=f'App{app}',Run=run,Tool=tool,Scan=scope,Components=sum(sig.values())))
                if len(signatures)==3: stab.append(dict(Application=f'App{app}',Tool=tool,Scan=scope,Runs=3,IdenticalComponents=signatures[0]==signatures[1]==signatures[2]))
    acc=pd.DataFrame(rows); os=pd.DataFrame(os_rows); vul=pd.DataFrame(vuln_rows); reps=pd.DataFrame(rep); stability=pd.DataFrame(stab)
    assert len(acc)==60 and len(os)==24
    repstats=reps.groupby(['Application','Tool','Scan']).Components.agg(Runs='count',Mean='mean',Std='std',Minimum='min',Maximum='max').reset_index(); repstats['Variance']=repstats.Std**2
    cols=['Precision','Recall','F1']; by=acc.groupby(['Tool','Scan']); summ=by[cols].mean(); summ['Missing Dependencies']=by.FN.sum(); summ['Vulnerability Recall']=vul.groupby(['Tool','Scan']).Recall.mean();summ['Vulnerability Sample Size']=vul.groupby(['Tool','Scan']).Recall.count()
    comp=acc.groupby('Scan')[cols].mean().reindex(SCOPES); gen=by[cols].mean(); missing=by.FN.sum().unstack().reindex(TOOLS)[SCOPES]; eco=acc.groupby(['Ecosystem','Scan']).Recall.mean().unstack().reindex(['Python','npm','Maven'])[SCOPES]; oss=os.groupby('Tool')[cols].mean().reindex(TOOLS); vs=vul.groupby(['Tool','Scan']).Recall.agg(['mean','std','count']); paired=vul.pivot(index=['Application','Tool'],columns='Scan',values='Recall').dropna(); ps=paired.groupby('Tool')[SCOPES].mean().reindex(TOOLS);ps['Improvement (pp)']=ps.image-ps.source
    rs=by.Recall.agg(['mean','std']); stats=by[cols].agg(['mean','std','min','max']); matched=acc.merge(vul,on=['Application','Tool','Scan'],suffixes=('_Dependency','_Vulnerability')); im=matched[(matched.Scan=='image')&matched.Recall_Vulnerability.notna()];gap=im.groupby('Tool')[['Recall_Dependency','Recall_Vulnerability']].mean().reindex(TOOLS);gap.columns=['Dependency Recall','Vulnerability Recall'];gap['Gap (pp)']=gap.iloc[:,0]-gap.iloc[:,1]
    # Parse the supplied report's Appendix A, not an inferred relationship to our own cases.
    b_rows=[]
    for line in pathlib.Path(t3b).read_text(encoding='utf-8-sig').splitlines():
        if not re.match(r'^\|\s*\d+\s*\|',line): continue
        fields=[s.strip() for s in line.strip('|').split('|')]
        if len(fields)!=11 or fields[0] not in [str(x) for x in range(1,61)]: continue
        if fields[8] in ('reachable','not_reachable','uncertain','not_reachable (dev, excluded)'):
            b_rows.append(dict(Case=int(fields[0]),Project=fields[1],Package=fields[2],Version=fields[3],Advisory=fields[4],Category=fields[5],Final=fields[8]))
    br=pd.DataFrame(b_rows).drop_duplicates('Case'); assert len(br)==60
    reach=br[br.Final!='not_reachable (dev, excluded)'].Final.value_counts().reindex(['reachable','not_reachable','uncertain']).rename('Findings').to_frame();reach['Percentage']=100*reach.Findings/reach.Findings.sum()
    exports={'combined_accuracy':acc,'combined_os_accuracy':os,'combined_vulnerability':vul,'combined_repetitions':reps,'combined_repeatability':repstats,'combined_component_stability':stability,'combined_final_results':summ,'combined_source_vs_image':comp,'combined_generator_comparison':gen,'combined_missing_dependencies':missing,'ecosystem_accuracy':acc.groupby(['Ecosystem','Tool','Scan'])[cols].mean(),'ecosystem_recall':eco,'combined_os_summary':oss,'combined_vulnerability_summary':vs,'paired_vulnerability_comparison':ps,'combined_statistics':stats,'combined_recall_statistics':rs,'combined_recall_gap':gap,'t3b_reachability':reach,'t3b_reported_findings':br}
    sign_rows=[]
    for tool,d in acc.groupby('Tool'):
        pair=d.pivot(index='Application',columns='Scan',values='Recall'); delta=pair.image-pair.source
        pos=int((delta>1e-9).sum()); neg=int((delta<-1e-9).sum()); n=pos+neg
        pval=min(1,2*sum(math.comb(n,k) for k in range(min(pos,neg)+1))/2**n) if n else 1.0
        sign_rows.append(dict(Tool=tool,Improved=pos,Declined=neg,Tied=len(delta)-n,ExactTwoSidedP=pval))
    exports['exploratory_sign_test']=pd.DataFrame(sign_rows)
    overview=pd.DataFrame({'Measurement':['Applications','Standard original SBOMs','Repeated SBOMs in supplied archives','Application accuracy measurements','OS accuracy measurements','Available SBOM vulnerability measurements','Valid vulnerability ID recall measurements','Complete repeatability combinations','Stable complete combinations'],'Total':[acc.Application.nunique(),120,len(reps),len(acc),len(os),len(vul),vul.Recall.notna().sum(),len(stability),stability.IdenticalComponents.sum()]}); exports['dataset_overview']=overview
    for n,d in exports.items():d.to_csv(tables/(n+'.csv'),index=not isinstance(d.index,pd.RangeIndex))
    def chart(df,name,ylabel='Mean score (%)',maxy=115,yerr=None,legend=True):
        fig,ax=plt.subplots(figsize=(8,4.6));df.plot.bar(ax=ax,rot=0,width=.7,yerr=yerr,capsize=4 if yerr is not None else 0,legend=legend);ax.set_xlabel('');ax.set_ylabel(ylabel)
        if maxy:ax.set_ylim(0,maxy)
        if yerr is None:
            for c in ax.containers:ax.bar_label(c,fmt='%.1f' if maxy else '%d',padding=2,fontsize=8)
        if legend:ax.legend(fontsize=8)
        fig.tight_layout();fig.savefig(figs/(name+'.png'),dpi=300);plt.close(fig)
    chart(comp,'combined_source_vs_image'); chart(gen.Recall.unstack().reindex(TOOLS)[SCOPES],'combined_generator_comparison'); chart(missing,'combined_missing_dependencies','Missing reference occurrences',None);chart(eco,'ecosystem_comparison');chart(oss,'combined_os_accuracy');chart(vs['mean'].unstack().reindex(TOOLS)[SCOPES],'combined_vulnerability_recall');chart(ps[SCOPES],'paired_vulnerability_recall');chart(rs['mean'].unstack().reindex(TOOLS)[SCOPES],'combined_statistical_analysis',maxy=130,yerr=rs['std'].unstack().reindex(TOOLS)[SCOPES]);chart(gap.iloc[:,:2],'combined_dependency_vs_vulnerability')
    rr=pd.read_csv(tables/'rq2_missing_packages_all.csv'); q=pd.crosstab([rr.Tool,rr.Scan],rr.Declaration).reindex(pd.MultiIndex.from_product([TOOLS,SCOPES]),fill_value=0);q.columns=[{'Declared in manifest':'Declared','Not directly declared (transitive candidate)':'Not directly declared','Not listed; directness unresolved':'Unresolved'}[c] for c in q.columns];q.index=[f'{x}\n{y}' for x,y in q.index];fig,ax=plt.subplots(figsize=(8,4.6));q.plot.bar(stacked=True,rot=0,ax=ax);ax.set(xlabel='',ylabel='Missing reference occurrences');ax.legend(fontsize=8);fig.tight_layout();fig.savefig(figs/'rq2_declaration_status.png',dpi=300);plt.close(fig)
    fig,ax=plt.subplots(figsize=(6,4));ax.pie(reach.Findings,labels=['Reachable','Not reachable','Uncertain'],autopct='%1.1f%%',startangle=90);fig.tight_layout();fig.savefig(figs/'t3b_reachability.png',dpi=300);plt.close(fig)
    print(overview.to_string(index=False)); print('OS reference:',os.assign(G=os.TP+os.FN).groupby('Application').G.first().sum());print(summ.round(2).to_string());print(oss.round(2).to_string())
if __name__=='__main__':main(*sys.argv[1:])
