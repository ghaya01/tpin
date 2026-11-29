# verify_results.py: reproduces the paper's results and checks for duplicated data / leakage.
# Run in Google Colab (one cell) or locally:  python verify_results.py [path/to/smoke_detection_iot.csv]
import os, sys, io, zipfile, urllib.request
CSV = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1].endswith(".csv") else "smoke_detection_iot.csv"
if not os.path.exists(CSV):  # public Kaggle download, no account needed
    url = "https://www.kaggle.com/api/v1/datasets/download/deepcontractor/smoke-detection-dataset"
    zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(url).read())).extractall(".")
    CSV = "smoke_detection_iot.csv"
sys.argv = [sys.argv[0], CSV]

import sys, numpy as np, pandas as pd, sklearn, xgboost
from sklearn.model_selection import train_test_split, GroupShuffleSplit
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn import metrics
from xgboost import XGBClassifier
pd.set_option("display.width", 200)
print("versions: python", sys.version.split()[0], "pandas", pd.__version__, "sklearn", sklearn.__version__, "xgboost", xgboost.__version__)

df = pd.read_csv(sys.argv[1])
df = df.sort_values("Unnamed: 0").reset_index(drop=True)
df["session"] = (df["CNT"] == 0).cumsum()                 # 5 sessions (CNT resets)
df["recording"] = df["session"].map({1: "A", 2: "A", 3: "B", 4: "C", 5: "C"})  # 2 = copy of 1, 5 = copy of 4
df["twin"] = df["recording"] + "_" + df["CNT"].astype(str)  # a row and its copy share the same id

feat = [c for c in df.columns if c not in ["Unnamed: 0", "UTC", "CNT", "Fire Alarm", "session", "recording", "twin"]]
X = df[feat].fillna(df[feat].median())
X.columns = [c.replace("[", "_").replace("]", "").replace("%", "pct") for c in X.columns]
y = df["Fire Alarm"]

def run(tr, te, tag, show=True):
    Xtr, Xte, ytr, yte = X.iloc[tr], X.iloc[te], y.iloc[tr], y.iloc[te]
    sc = StandardScaler().fit(Xtr)
    lr = LogisticRegression(max_iter=1000, random_state=42).fit(sc.transform(Xtr), ytr)
    xg = XGBClassifier(random_state=42).fit(Xtr, ytr)
    out = {}
    for name, pred in [("LR", lr.predict(sc.transform(Xte))), ("XGB", xg.predict(Xte))]:
        tn, fp, fn, tp = metrics.confusion_matrix(yte, pred, labels=[0, 1]).ravel()
        out[name] = dict(acc=metrics.accuracy_score(yte, pred), prec=metrics.precision_score(yte, pred, zero_division=0),
                         rec=metrics.recall_score(yte, pred, zero_division=0), f1=metrics.f1_score(yte, pred, zero_division=0),
                         TN=tn, FP=fp, FN=fn, TP=tp)
    if show:
        print(f"\n=== {tag}  (train {len(tr)}, test {len(te)}; test fire {int(yte.sum())} / normal {int((yte==0).sum())})")
        print(pd.DataFrame(out).T.round(4).to_string())
    return lr, xg, out

idx = np.arange(len(df))

# A. paper setup
tr, te = train_test_split(idx, test_size=0.2, stratify=y, random_state=42)
twin_leak = df["twin"].iloc[te].isin(set(df["twin"].iloc[tr])).mean()
print(f"\nA: share of test rows whose duplicated twin is in the training set: {twin_leak:.4f}")
lr, xg, _ = run(tr, te, "A. random stratified 80/20 split (paper setup)")
imp = pd.Series(xg.get_booster().get_score(importance_type="gain")); imp = (imp / imp.sum()).sort_values(ascending=False)
print("\nXGB gain importance:\n", imp.round(3).to_string())

# A2. same but after removing the duplicated sessions (2 and 5)
keep = df["session"].isin([1, 3, 4]).values
sub = idx[keep]
tr2, te2 = train_test_split(sub, test_size=0.2, stratify=y.iloc[sub], random_state=42)
run(tr2, te2, "A2. random stratified 80/20 split after removing duplicated sessions 2 and 5")

# B. random split by twin group (a row and its copy always on the same side)
tr3, te3 = next(GroupShuffleSplit(n_splits=1, test_size=0.2, random_state=42).split(X, y, df["twin"]))
run(tr3, te3, "B. 80/20 split with duplicated twins kept together")

# C. chronological split inside each recording: first 80% of each recording -> train, last 20% -> test
tr4, te4 = [], []
for rec, g in df[keep].groupby("recording"):
    g = g.sort_values("CNT"); cut = int(0.8 * len(g))
    tr4 += list(g.index[:cut]); te4 += list(g.index[cut:])
run(np.array(tr4), np.array(te4), "C. chronological 80/20 within each recording (duplicates removed)")

# D. leave-one-recording-out (duplicates removed)
for rec in ["A", "B", "C"]:
    te5 = idx[keep & (df["recording"] == rec).values]; tr5 = idx[keep & (df["recording"] != rec).values]
    run(tr5, te5, f"D. leave-one-recording-out: test on recording {rec}")
