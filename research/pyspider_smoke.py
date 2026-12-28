# -*- coding: utf-8 -*-
"""小范围顺序验证：对 4 个不同类型的蜘蛛依次调用 home / category，检查桥接层与各 shim 是否工作。
用法：python pyspider_smoke.py   （只跑 4 个站点，每步限时，顺序执行）"""
import sys, os, json, time, warnings, socket, threading
warnings.filterwarnings("ignore")
socket.setdefaulttimeout(15)

HERE = os.path.dirname(os.path.abspath(__file__))
BASE = os.path.abspath(os.path.join(HERE, "..", "ios", "TVBox", "Resources", "python"))
sys.path.insert(0, BASE)
import tvbox_bridge
tvbox_bridge.tvbox_init("")

picks = [p.strip() for p in open(os.path.join(HERE, "tvbox-py", "_pick.txt"), encoding="utf-8").read().splitlines() if p.strip()]


def call_with_timeout(fn, timeout):
    box = {}

    def runner():
        try:
            box["value"] = fn()
        except BaseException as exc:  # noqa
            box["value"] = {"ok": False, "error": "%s: %s" % (type(exc).__name__, exc)}

    th = threading.Thread(target=runner, daemon=True)
    th.start()
    th.join(timeout)
    if th.is_alive():
        return {"ok": False, "error": "TIMEOUT after %ss" % timeout}
    return box.get("value", {"ok": False, "error": "no result"})


for i, rel in enumerate(picks):
    path = os.path.join(HERE, "tvbox-py", rel)
    src = open(path, encoding="utf-8", errors="replace").read()
    key = "smoke%d" % i
    api = "https://example.invalid/" + os.path.basename(path)
    t0 = time.time()
    r = call_with_timeout(lambda: json.loads(tvbox_bridge.tvbox_run(key, api, src, "", "home", "{}")), 40)
    if r.get("ok"):
        data = r.get("data") or {}
        cls = data.get("class") or []
        lst = data.get("list") or []
        print("[%d] %s | HOME ok in %.1fs | class=%d list=%d | first=%s" % (
            i, os.path.basename(path), time.time() - t0, len(cls), len(lst),
            (lst[0].get("vod_name") if lst and isinstance(lst[0], dict) else (cls[0].get("type_name") if cls else ""))))
        if cls:
            tid = cls[0].get("type_id")
            r2 = call_with_timeout(lambda: json.loads(tvbox_bridge.tvbox_run(key, api, src, "", "category",
                                  json.dumps({"tid": tid, "pg": 1, "filter": False, "extend": {}}))), 40)
            if r2.get("ok"):
                d2 = r2.get("data") or {}
                print("      CATEGORY ok | list=%d | first=%s" % (len(d2.get("list") or []), (d2.get("list") or [{}])[0].get("vod_name", "")))
            else:
                print("      CATEGORY fail |", str(r2.get("error"))[:160])
    else:
        print("[%d] %s | HOME fail | %s" % (i, os.path.basename(path), str(r.get("error"))[:200]))
