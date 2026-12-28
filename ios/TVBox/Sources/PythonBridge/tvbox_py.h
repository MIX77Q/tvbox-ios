#ifndef TVBOX_PY_H
#define TVBOX_PY_H

#ifdef __cplusplus
extern "C" {
#endif

/// 启动嵌入式 CPython：home_dir 为 App 内置的 python 目录（其下有 lib/python3.X），
/// app_dir 为纯 Python 应用代码目录（site-packages）。成功返回 0；失败返回非 0 并写入 errbuf。
int tvbox_py_start(const char *home_dir, const char *app_dir, char *errbuf, int errbuf_len);

/// 调用 tvbox_bridge.tvbox_init(runtime_dir)，返回的字符串需用 tvbox_py_free 释放。
char *tvbox_py_init(const char *runtime_dir);

/// 调用 tvbox_bridge.tvbox_run(key, api, source, ext, action, params_json)，
/// 返回的 JSON 字符串需用 tvbox_py_free 释放。
char *tvbox_py_run(const char *key, const char *api, const char *source, const char *ext,
                   const char *action, const char *params_json);

void tvbox_py_free(char *ptr);

/// 已启动时返回 Python 版本串（如 "3.13.x"），未启动返回 ""。
const char *tvbox_py_version(void);

#ifdef __cplusplus
}
#endif

#endif
