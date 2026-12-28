# -*- coding: utf-8 -*-
"""用真实站点对 lxml/pyquery 兼容层做功能验证（顺序、单站点子进程、限时）。

用法：
    python pyspider_lxml_smoke.py            # 跑全部 9 个主流站点（home）
    python pyspider_lxml_smoke.py 3          # 只跑第 3 个
    python pyspider_lxml_smoke.py 3 cat      # 额外验证 categoryContent

每个站点在独立子进程里运行，超时 70 秒即终止，避免个别站点卡死拖住整批。
"""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PY_LIB = os.path.abspath(os.path.join(HERE, "..", "ios", "TVBox", "Resources", "python"))

TARGETS = [
    "sources/影视/[影视]37电影网.py",
    "sources/影视/[影视]vip影院.py",
    "sources/影视/[影视]初见影视.py",
    "sources/影视/[影视]剧踪影院.py",
    "sources/影视/[影视]厂长影视.py",
    "sources/影视/[影视]咕噜影视.py",
    "sources/影视/[影视]视觉影院.py",
    "sources/影视/[影视]飞快影视.py",
    "sources/影视/[影视]影视大集合.py",
]


def worker(index, mode):
    sys.path.insert(0, PY_LIB)
    import tvbox_bridge
    tvbox_bridge.tvbox_init("")
    path = TARGETS[index]
    full = os.path.join(HERE, "tvbox-py", path)
    source = open(full, encoding="utf-8", errors="replace").read()
    api = "https://example.invalid/" + os.path.basename(path)
    out = {"target": os.path.basename(path)}

    r = json.loads(tvbox_bridge.tvbox_run("k%d" % index, api, source, "", "load", "{}"))
    if not r.get("ok"):
        out["load"] = "ERR " + (r.get("error") or "")[:160]
        print(json.dumps(out, ensure_ascii=False))
        return
    out["name"] = r.get("data") or ""

    r = json.loads(tvbox_bridge.tvbox_run("k%d" % index, api, source, "", "home", "{}"))
    if r.get("ok"):
        data = r.get("data") or {}
        classes = data.get("class") or []
        out["classes"] = ["%s:%s" % (c.get("type_name"), c.get("type_id")) for c in classes[:6]]
        out["home_list"] = len(data.get("list") or [])
        out["home_err"] = ""
    else:
        out["home_err"] = (r.get("error") or "")[:200]

    if mode == "cat" and r.get("ok"):
        classes = (r.get("data") or {}).get("class") or []
        if classes:
            tid = classes[0].get("type_id")
            params = {"tid": str(tid), "pg": 1}
            r2 = json.loads(tvbox_bridge.tvbox_run("k%d" % index, api, source, "", "category",
                                                    json.dumps(params)))
            if r2.get("ok"):
                d2 = r2.get("data") or {}
                items = d2.get("list") or []
                out["cat_tid"] = tid
                out["cat_count"] = len(items)
                out["cat_first"] = {k: str(items[0].get(k, ""))[:40] for k in
                                    ("vod_name", "vod_pic", "vod_remarks")} if items else {}
            else:
                out["cat_err"] = (r2.get("error") or "")[:200]
    print(json.dumps(out, ensure_ascii=False))


def main():
    mode = "home"
    index = None
    for arg in sys.argv[1:]:
        if arg in ("home", "cat"):
            mode = arg
        else:
            index = int(arg)
    if index is not None:
        worker(index, mode)
        return
    for i in range(len(TARGETS)):
        cmd = [sys.executable, os.path.abspath(__file__), str(i), mode]
        try:
            proc = subprocess.run(cmd, capture_output=True, timeout=75,
                                  encoding="utf-8", errors="replace")
            line = (proc.stdout or "").strip().splitlines()
            print(line[-1] if line else "NO OUTPUT " + (proc.stderr or "")[-200:])
        except subprocess.TimeoutExpired:
            print(json.dumps({"target": os.path.basename(TARGETS[i]), "error": "TIMEOUT 75s"},
                             ensure_ascii=False))


if __name__ == "__main__":
    main()
