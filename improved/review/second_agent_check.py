"""The second agent's own computation, written from the authors' do-files. Prints totals, never a row.

Usage: python3 -I second_agent_check.py <package folder> <person-level folder>/analysis_clean_time.csv
"""
import pandas as pd, numpy as np, re, sys, io
import statsmodels.api as sm
P,F=sys.argv[1:3]
raw=open(P+"/raw/fullsurvey.csv","rb").read()
print("CR only",raw.count(b"\r")-raw.count(b"\r\n"),"LF",raw.count(b"\n"),"NUL",raw.count(b"\0"),"tabs",raw.count(b"\t"))
d=pd.read_csv(io.BytesIO(raw),encoding="latin1",dtype=str,keep_default_na=False)
cols=["finished","consent","consent_exact","treatment","a_first"]+[f"time{i}_{j}" for i in(1,2) for j in(4,5,6,7)]
for c in cols: print(c,sorted(d[c].unique(),key=lambda x:(len(x),x))[:12],end="; ")
print()
for c in ["occupation","incentive_arm"]: print(c,d[c].value_counts().to_dict())
print("ids: whitespace",(d.prolific_pid!=d.prolific_pid.str.strip()).sum(),"len",d.prolific_pid.str.len().value_counts().to_dict(),"upper",(d.prolific_pid!=d.prolific_pid.str.lower()).sum())
for c in cols: d[c]=pd.to_numeric(d[c].replace("",np.nan))
d=d[~(d.finished==0)]; d=d[~((d.consent==2)|(d.consent_exact==2))]
print("both consents missing:",(d.consent.isna()&d.consent_exact.isna()).sum(),"blank treatment",d.treatment.isna().sum())
d=d.sort_values(["prolific_pid","startdate"],kind="stable"); n_multi=d.prolific_pid.duplicated().sum()
d=d.groupby("prolific_pid",as_index=False,sort=False).nth(0)
do=open(P+"/code/2 - clean.do",encoding="latin1").read().replace("\r\n","\n").replace("\r","\n").split("\n")
ids=[]
for l in do[83:89]: ids+=re.findall(r'"(\w{64})"',l)
print("typed ids",len(ids),"present",d.prolific_pid.isin(ids).sum()); d=d[~d.prolific_pid.isin(ids)]
qs=[]
for f in("grading","grading_retry"):
    q=pd.read_excel(P+f"/raw/{f}.xlsx",sheet_name=None); print(f,"sheets",list(q)); q=q[list(q)[0]]
    print("  cols",list(q.columns),"qcheck dtype",q.qcheck.dtype,q.qcheck.isna().sum(),"pid blank",q.prolific_pid.isna().sum())
    q["qcheck"]=q.qcheck.replace(3,1); q["prolific_pid"]=q.prolific_pid.fillna("").astype(str)
    g=q.groupby("prolific_pid").qcheck.agg(["min","max"]).reset_index(); g=g[~g.prolific_pid.isin(["","1","2","3","4"])]; qs.append(g)
q=pd.concat(qs).drop_duplicates("prolific_pid")
n0=len(d); d=d.merge(q,on="prolific_pid",how="left",validate="1:1"); assert len(d)==n0
print("no mark",d["min"].isna().sum(), "of which arm",d[d["min"].isna()].incentive_arm.value_counts().to_dict())
d=d[~((d["max"]>1)|(d["min"]<1))]
g=pd.read_csv(P+"/raw/grading_long_complete.csv",encoding="latin1",dtype=str,keep_default_na=False); g.columns=g.columns.str.lower()
g["dg"]=pd.to_datetime(g.startdate.str[:10],errors="coerce"); g=g.groupby("grader_id").dg.min()
d["dg"]=d.prolific_pid.map(g); d["dt"]=pd.to_datetime(d.startdate.str[:10]); print("graders among takers",d.dg.notna().sum()); d=d[~(d.dt>d.dg)]
for i in "12": d["t"+i]=d[[f"time{i}_{j}" for j in(4,5,6,7)]].sum(axis=1,skipna=False)
print("final",len(d),d.treatment.value_counts(dropna=False).to_dict(),"treat-arm",d.groupby(["incentive_arm","treatment"]).size().to_dict())
L=d[d.incentive_arm!="exact"]; print("linconv",len(L),"missing t1,t2",L.t1.isna().sum(),L.t2.isna().sum(),"partly blank t2",L[[f"time2_{j}" for j in(4,5,6,7)]].isna().sum(axis=1).value_counts().to_dict())
R=L.dropna(subset=["t1","t2","treatment","a_first"]); R=R[(R.occupation!="")&(R.incentive_arm!="")]
X=pd.get_dummies(R.occupation).astype(float); A=X.mul(R.a_first.values,axis=0).add_prefix("a_"); X=pd.concat([R.treatment.rename("T"),X,A,(R.incentive_arm=="linear").astype(float).rename("lin")],axis=1)
m=sm.OLS(R.t2-R.t1,X).fit(cov_type="HC1",use_t=True); s=L.t1.std()
print("b %.6f se %.6f p %.3g N %d k %d sd %.6f b/sd %.6f sdRegSample %.6f"%(m.params["T"],m.bse["T"],m.pvalues["T"],m.nobs,m.df_model+1,s,m.params["T"]/s,R.t1.std()))
print("means t2",L.groupby("treatment").t2.mean().to_dict())
o=pd.read_csv(F); z=o.merge(d[["prolific_pid","treatment","incentive_arm","occupation","a_first","t1","t2"]],on="prolific_pid",how="outer",indicator=True)
print(z._merge.value_counts().to_dict(),"value diffs",sum(((z[a]!=z[b])&~(z[a].isna()&z[b].isna())).sum() for a,b in[("time1","t1"),("time2","t2"),("treatment_x","treatment_y"),("occupation_x","occupation_y"),("a_first_x","a_first_y"),("incentive_arm_x","incentive_arm_y")]))
