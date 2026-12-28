# -*- coding: utf-8 -*-
"""TVBox Python 蜘蛛基类（tvbox-py / LookPro / FongMi py 蜘蛛契约的宿主侧实现）。

蜘蛛文件里写的是：

    from base.spider import Spider

    class Spider(Spider):
        def init(self, extend=""): ...
        def homeContent(self, filter): ...
        def categoryContent(self, tid, pg, filter, extend): ...
        def detailContent(self, ids): ...
        def searchContent(self, key, quick, pg="1"): ...
        def playerContent(self, flag, id, vipFlags): ...

宿主负责提供本模块，并实现 getProxyUrl / localProxy / 缓存 / fetch 等辅助方法。
"""
import json
import os
import sys
import threading
import time
import traceback

_CACHE = {}
_CACHE_LOCK = threading.RLock()


def _log(msg):
    try:
        sys.stderr.write("[py-spider] %s\n" % (msg,))
    except Exception:
        pass


class Spider(object):
    # 部分蜘蛛会直接读取类属性；子类可自行覆盖
    _cookie = None

    def __init__(self, *args, **kwargs):
        # 兼容 Spider.__init__(self, *args, **kwargs) 的各种写法
        self.extend = ""

    # ---- 生命周期 ----
    def init(self, extend=""):
        try:
            self.extend = extend if isinstance(extend, str) else json.dumps(extend, ensure_ascii=False)
        except Exception:
            self.extend = ""

    def destroy(self):
        pass

    def getName(self):
        return self.__class__.__name__

    # ---- 内容接口（默认空实现，子类覆盖） ----
    def homeContent(self, filter):
        try:
            return self.homeVideoContent()
        except Exception:
            return {}

    def homeVideoContent(self):
        return {}

    def categoryContent(self, tid, pg, filter, extend):
        return {}

    def detailContent(self, ids):
        return {}

    def searchContent(self, key, quick, pg="1"):
        return {}

    def playerContent(self, flag, id, vipFlags=None):
        return {}

    def liveContent(self):
        return {}

    # ---- 能力声明 ----
    def isVideoFormat(self, url):
        try:
            u = str(url or "").lower().split("?")[0]
            return u.endswith((".m3u8", ".mp4", ".flv", ".mkv", ".ts", ".mov", ".m4v", ".avi"))
        except Exception:
            return False

    def manualVideoCheck(self):
        return False

    def getDependence(self):
        return []

    def download(self, path, url):
        return ""

    def action(self, action):
        return None

    # ---- 宿主代理（本地代理 / 代理 URL） ----
    def getProxyUrl(self):
        """App 不启动本地 HTTP 代理；返回空串，蜘蛛会走直连分支。"""
        return ""

    def proxyUrl(self, params):
        return ""

    def localProxy(self, param):
        return None

    # ---- 日志 ----
    def log(self, msg):
        _log(msg)

    # ---- 缓存（进程内，可选用磁盘 JSON 持久化） ----
    def _cache_file(self):
        base = os.environ.get("TVBOX_DATA_DIR") or ""
        if not base:
            return None
        try:
            os.makedirs(base, exist_ok=True)
            return os.path.join(base, "py_spider_cache.json")
        except Exception:
            return None

    def _cache_persist(self):
        path = self._cache_file()
        if not path:
            return
        try:
            with _CACHE_LOCK:
                with open(path, "w", encoding="utf-8") as fh:
                    json.dump(_CACHE, fh, ensure_ascii=False, default=str)
        except Exception:
            pass

    def _cache_load(self):
        path = self._cache_file()
        if not path or not os.path.exists(path):
            return
        try:
            with open(path, "r", encoding="utf-8") as fh:
                data = json.load(fh)
            if isinstance(data, dict):
                for k, v in data.items():
                    _CACHE.setdefault(k, v)
        except Exception:
            pass

    def getCache(self, key):
        try:
            self._cache_load()
            with _CACHE_LOCK:
                item = _CACHE.get(str(key))
            if isinstance(item, dict) and "v" in item:
                exp = item.get("exp", 0)
                if exp and exp < time.time():
                    return None
                return item["v"]
            return item
        except Exception:
            return None

    def setCache(self, key, value, expire=0):
        try:
            exp = 0
            if isinstance(expire, (int, float)) and expire > 0:
                exp = time.time() + (expire * 3600 if expire < 100000 else expire)
            with _CACHE_LOCK:
                _CACHE[str(key)] = {"v": value, "exp": exp}
            self._cache_persist()
            return "ok"
        except Exception:
            return "fail"

    def delCache(self, key):
        try:
            with _CACHE_LOCK:
                _CACHE.pop(str(key), None)
            self._cache_persist()
            return "ok"
        except Exception:
            return "fail"

    # ---- 网络请求 ----
    def _session(self):
        sess = getattr(self, "_tvbox_session", None)
        if sess is None:
            import requests
            sess = requests.Session()
            sess.headers.update({"User-Agent": _DEFAULT_UA})
            ads = requests.adapters.HTTPAdapter(pool_connections=8, pool_maxsize=16, max_retries=1)
            sess.mount("http://", ads)
            sess.mount("https://", ads)
            self._tvbox_session = sess
        return sess

    def fetch(self, url, headers=None, timeout=None, **kwargs):
        """同步 GET/POST，返回 requests.Response（支持 .text / .content / .json()）。"""
        try:
            sess = self._session()
            hdrs = {"User-Agent": _DEFAULT_UA}
            if isinstance(headers, dict):
                hdrs.update({str(k): str(v) for k, v in headers.items()})
            method = str(kwargs.pop("method", "GET") or "GET").upper()
            params = kwargs.pop("params", None)
            data = kwargs.pop("data", None)
            json_body = kwargs.pop("json", None)
            allow_redirects = kwargs.pop("allow_redirects", True)
            # 过滤 requests 不支持的参数
            kwargs.pop("verify", None)
            kwargs.pop("proxies", None)
            to = timeout if timeout else 15
            if method == "POST":
                return sess.post(url, headers=hdrs, timeout=to, params=params, data=data, json=json_body,
                                 allow_redirects=allow_redirects, verify=False, **kwargs)
            return sess.get(url, headers=hdrs, timeout=to, params=params, allow_redirects=allow_redirects, verify=False, **kwargs)
        except Exception:
            raise


_DEFAULT_UA = ("Mozilla/5.0 (Linux; Android 12; Pixel 6) AppleWebKit/537.36 (KHTML, like Gecko) "
               "Chrome/120.0.0.0 Mobile Safari/537.36")
