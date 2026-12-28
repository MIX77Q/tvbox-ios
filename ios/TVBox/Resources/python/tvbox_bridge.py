# -*- coding: utf-8 -*-
"""Swift ⇄ Python 桥接入口（由 PySpiderEngine 通过 C API 调用）。

对外只暴露少数几个函数，参数与返回值都用 JSON 字符串，避免跨语言对象管理：

    tvbox_init(runtime_dir)                     -> "ok"           初始化（超时、补丁、缓存目录）
    tvbox_run(key, api, source, ext, action, params_json) -> JSON
        action: home / category / detail / search / play / destroy
    tvbox_reset()                               -> "ok"           清空所有蜘蛛实例与模块

返回值统一为 {"ok": true, "data": ...} 或 {"ok": false, "error": "...", "trace": "..."}。
"""
import io
import json
import os
import re
import sys
import traceback
import types

_INSTANCES = {}
_MODULES = {}
_LOAD_ERRORS = {}
_READY = False


class _CappedIO(io.StringIO):
    LIMIT = 32 * 1024

    def write(self, s):
        if self.tell() < self.LIMIT:
            return io.StringIO.write(self, s)
        return len(s)


def _install_patches():
    """运行环境补丁：bs4 没有 lxml 解析器时回退到 html.parser；屏蔽 urllib3 警告。"""
    try:
        import urllib3
        urllib3.disable_warnings()
    except Exception:
        pass
    try:
        import warnings
        warnings.filterwarnings("ignore")
    except Exception:
        pass
    try:
        import socket
        socket.setdefaulttimeout(20)
    except Exception:
        pass
    try:
        import bs4
        _orig_init = bs4.BeautifulSoup.__init__

        def _patched_init(self, markup="", features=None, *args, **kwargs):
            if isinstance(features, str) and features.lower() in ("lxml", "lxml-xml", "xml"):
                features = "html.parser"
            elif isinstance(features, (list, tuple)):
                features = [f for f in features if str(f).lower() not in ("lxml", "lxml-xml", "xml")] or ["html.parser"]
            return _orig_init(self, markup, features, *args, **kwargs)

        bs4.BeautifulSoup.__init__ = _patched_init
    except Exception:
        pass


def tvbox_init(runtime_dir=""):
    global _READY
    if runtime_dir:
        try:
            os.environ["TVBOX_DATA_DIR"] = runtime_dir
        except Exception:
            pass
    # 让 requests 的 ca 包（certifi）能找到证书；打包时证书位于 certifi/cacert.pem
    if not _READY:
        _install_patches()
        _READY = True
    return "ok"


# ---------------------------------------------------------------------------
# 模块加载与实例化
# ---------------------------------------------------------------------------

def _safe_ident(text):
    return re.sub(r"[^0-9A-Za-z_]", "_", str(text))[:60]


def _load_spider(key, api, source, ext):
    """首次访问某个站点时：编译源码 → 找 Spider 类 → 实例化 → init(ext)。"""
    if key in _INSTANCES:
        return _INSTANCES[key]
    if key in _LOAD_ERRORS:
        raise RuntimeError(_LOAD_ERRORS[key])

    mod_name = "tvspider_%s" % _safe_ident(key)
    filename = api or (mod_name + ".py")
    try:
        module = types.ModuleType(mod_name)
        module.__file__ = filename
        module.__dict__["__builtins__"] = __builtins__
        code = compile(source, filename, "exec")
        exec(code, module.__dict__)
        sys.modules[mod_name] = module
        _MODULES[key] = module

        cls = module.__dict__.get("Spider")
        if not isinstance(cls, type):
            raise RuntimeError("源码中没有找到 class Spider")
        try:
            instance = cls()
        except TypeError:
            instance = cls(None)
        if hasattr(instance, "init"):
            try:
                instance.init(ext if ext is not None else "")
            except TypeError:
                instance.init()
        _INSTANCES[key] = instance
        return instance
    except BaseException as exc:  # noqa: BLE001 - 包括 SystemExit
        msg = "%s: %s" % (type(exc).__name__, exc)
        _LOAD_ERRORS[key] = msg
        raise RuntimeError(msg)


def _dumps(obj):
    try:
        return json.dumps(obj, ensure_ascii=False, default=str)
    except Exception:
        return json.dumps({"ok": False, "error": "result not serializable"})


def tvbox_run(key, api, source, ext, action, params_json):
    old_stdout, old_stderr = sys.stdout, sys.stderr
    out = _CappedIO()
    sys.stdout = out
    sys.stderr = out
    try:
        params = json.loads(params_json) if params_json else {}

        if action == "reset":
            _INSTANCES.clear()
            _MODULES.clear()
            _LOAD_ERRORS.clear()
            return _dumps({"ok": True, "data": None})

        if action == "destroy":
            inst = _INSTANCES.pop(key, None)
            if inst is not None:
                try:
                    if hasattr(inst, "destroy"):
                        inst.destroy()
                except Exception:
                    pass
            _MODULES.pop(key, None)
            return _dumps({"ok": True, "data": None})

        inst = _load_spider(key, api, source, ext)

        if action == "load":
            return _dumps({"ok": True, "data": getattr(inst, "getName", lambda: "")()})
        if action == "home":
            result = inst.homeContent(bool(params.get("filter", False)))
        elif action == "category":
            result = inst.categoryContent(params.get("tid", ""), params.get("pg", 1),
                                          bool(params.get("filter", False)), params.get("extend") or {})
        elif action == "detail":
            ids = params.get("ids")
            if ids is None:
                ids = [params.get("id", "")]
            if not isinstance(ids, (list, tuple)):
                ids = [ids]
            result = inst.detailContent(list(ids))
        elif action == "search":
            result = inst.searchContent(params.get("key", ""), bool(params.get("quick", False)),
                                        str(params.get("pg", "1")))
        elif action == "play":
            flags = params.get("vip_flags")
            if flags is None:
                flags = []
            try:
                result = inst.playerContent(params.get("flag", ""), params.get("id", ""), flags)
            except TypeError:
                result = inst.playerContent(params.get("flag", ""), params.get("id", ""))
        elif action == "homeVideo":
            result = inst.homeVideoContent()
        else:
            return _dumps({"ok": False, "error": "unknown action: %s" % action})

        # 一些蜘蛛返回 JSON 字符串而不是 dict，这里统一解析成对象
        if isinstance(result, (bytes, bytearray)):
            result = result.decode("utf-8", "replace")
        if isinstance(result, str):
            text = result.strip()
            if text[:1] in ("{", "["):
                try:
                    result = json.loads(text)
                except Exception:
                    pass
        return _dumps({"ok": True, "data": result})
    except BaseException as exc:  # noqa: BLE001
        tb = traceback.format_exc()
        return _dumps({"ok": False, "error": "%s: %s" % (type(exc).__name__, exc), "trace": tb[-1800:]})
    finally:
        sys.stdout, sys.stderr = old_stdout, old_stderr
