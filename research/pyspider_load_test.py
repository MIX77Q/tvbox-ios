import sys, os, glob, re, json, time, collections, warnings
warnings.filterwarnings("ignore")
BASE = os.path.join(os.path.dirname(__file__), "..", "ios", "TVBox", "Resources", "python")
sys.path.insert(0, os.path.abspath(BASE))
import tvbox_bridge
tvbox_bridge.tvbox_init("")
files = sorted(glob.glob("tvbox-py/sources/**/*.py", recursive=True))
res = collections.Counter(); errs = collections.defaultdict(list); details = {}
for i, f in enumerate(files):
    src = open(f, encoding="utf-8", errors="replace").read()
    if re.search(r'^\s*(import|from)\s+(java|javax|t4|android)\b', src, re.M):
        res["jython_t4"] += 1; continue
    api = "https://example.invalid/" + os.path.basename(f)
    t0 = time.time()
    r = json.loads(tvbox_bridge.tvbox_run("k%d" % i, api, src, "", "load", "{}"))
    if r.get("ok"):
        res["load_ok"] += 1
    else:
        e = r.get("error", "")
        key = e.split(":")[0]
        if "No module named" in e:
            key = "NoModule:" + re.search(r"No module named '?([\w\.]+)'?", e).group(1).split(".")[0]
        res[key] += 1; errs[key].append((os.path.basename(f), e[:110]))
print("=== load test over", len(files), "files")
for k, v in res.most_common(): print("  %-28s %d" % (k, v))
for k, v in errs.items():
    print("--", k)
    for n, e in v[:4]: print("     ", n, "|", e)
