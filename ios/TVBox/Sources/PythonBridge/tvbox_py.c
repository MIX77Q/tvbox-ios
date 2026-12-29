#include "tvbox_py.h"

#include <Python/Python.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static PyObject *g_bridge = NULL;
static int g_started = 0;

static void tb_log(const char *msg) {
    fprintf(stderr, "[tvbox_py] %s\n", msg != NULL ? msg : "");
    fflush(stderr);
}

static void set_err(char *buf, int len, const char *msg) {
    if (buf != NULL && len > 0) {
        snprintf(buf, (size_t)len, "%s", msg != NULL ? msg : "");
    }
}

static int status_failed(PyStatus status, char *errbuf, int errlen) {
    if (status.exitcode != 0 || status.err_msg != NULL) {
        char tmp[600];
        snprintf(tmp, sizeof(tmp), "%s: %s",
                 status.func != NULL ? status.func : "PyConfig",
                 status.err_msg != NULL ? status.err_msg : "error");
        tb_log(tmp);
        set_err(errbuf, errlen, tmp);
        return 1;
    }
    return 0;
}

int tvbox_py_start(const char *home_dir, const char *app_dir, char *errbuf, int errlen) {
    if (g_started) {
        return 0;
    }
    if (home_dir == NULL || home_dir[0] == '\0') {
        set_err(errbuf, errlen, "python home is empty");
        return -1;
    }

    char marker[1024];
    snprintf(marker, sizeof(marker), "start: home=%s", home_dir);
    tb_log(marker);
    snprintf(marker, sizeof(marker), "start: site-packages=%s", app_dir != NULL ? app_dir : "");
    tb_log(marker);

    PyStatus status;
    PyConfig config;
    tb_log("start: PyConfig_InitPythonConfig");
    PyConfig_InitPythonConfig(&config);
    config.isolated = 1;
    config.parse_argv = 0;
    config.write_bytecode = 0;
    config.install_signal_handlers = 0;
    config.use_environment = 0;

    tb_log("start: PyConfig_SetBytesString(home)");
    status = PyConfig_SetBytesString(&config, &config.home, home_dir);
    if (status_failed(status, errbuf, errlen)) {
        PyConfig_Clear(&config);
        return -1;
    }
    tb_log("start: Py_InitializeFromConfig");
    status = Py_InitializeFromConfig(&config);
    PyConfig_Clear(&config);
    if (status_failed(status, errbuf, errlen)) {
        return -1;
    }
    tb_log("start: interpreter ready");

    PyObject *sys_path = PySys_GetObject("path"); /* borrowed */
    if (sys_path != NULL && app_dir != NULL && app_dir[0] != '\0') {
        PyObject *dir = PyUnicode_DecodeFSDefault(app_dir);
        if (dir != NULL) {
            PyList_Insert(sys_path, 0, dir);
            Py_DecRef(dir);
        }
    }
    tb_log("start: sys.path updated");

    PyRun_SimpleString(
        "import sys\n"
        "if sys.getrecursionlimit() < 6000:\n"
        "    sys.setrecursionlimit(6000)\n");
    tb_log("start: PyRun_SimpleString done");

    g_bridge = PyImport_ImportModule("tvbox_bridge");
    if (g_bridge == NULL) {
        tb_log("start: import tvbox_bridge FAILED");
        PyErr_Print();
        set_err(errbuf, errlen, "import tvbox_bridge failed");
        return -2;
    }
    g_started = 1;
    tb_log("start: tvbox_bridge imported");

    /* 释放初始化线程持有的 GIL，后续调用统一通过 PyGILState_Ensure 进入 */
    PyEval_SaveThread();
    tb_log("start: ok (GIL released)");
    return 0;
}

/// 把 n 个 UTF-8 C 字符串打包成 Python tuple（NULL 视为空串）。
/// 注意：调用方必须已经持有 GIL（本函数内部会调用 PyTuple_New / PyUnicode_DecodeUTF8）。
static PyObject *pack_args(int count, const char **values) {
    PyObject *tuple = PyTuple_New(count);
    if (tuple == NULL) {
        tb_log("pack_args: PyTuple_New failed");
        return NULL;
    }
    for (int i = 0; i < count; i++) {
        const char *text = values[i] != NULL ? values[i] : "";
        PyObject *value = PyUnicode_DecodeUTF8(text, (Py_ssize_t)strlen(text), "replace");
        if (value == NULL) {
            tb_log("pack_args: PyUnicode_DecodeUTF8 failed");
            Py_DecRef(tuple);
            return NULL;
        }
        PyTuple_SetItem(tuple, i, value); /* steals reference */
    }
    return tuple;
}

static char *call_bridge(const char *func_name, int count, const char **values) {
    if (!g_started || g_bridge == NULL) {
        return strdup("{\"ok\": false, \"error\": \"python runtime not started\"}");
    }

    /* 先拿 GIL，再碰任何 Python C API（包括构造参数元组）：
       初始化线程在 tvbox_py_start 末尾已经 PyEval_SaveThread 释放了 GIL，
       若在无 GIL / 无线程状态时调用 PyTuple_New 等函数会直接崩溃。 */
    PyGILState_STATE gil = PyGILState_Ensure();
    char *output = NULL;

    PyObject *args = pack_args(count, values);
    if (args == NULL) {
        PyGILState_Release(gil);
        return strdup("{\"ok\": false, \"error\": \"failed to build python arguments\"}");
    }

    PyObject *func = PyObject_GetAttrString(g_bridge, func_name);
    PyObject *result = NULL;
    if (func != NULL && PyCallable_Check(func)) {
        result = PyObject_CallObject(func, args);
    }
    if (result != NULL) {
        const char *text = PyUnicode_AsUTF8(result);
        if (text != NULL) {
            output = strdup(text);
        }
    } else if (PyErr_Occurred()) {
        PyErr_Print();
    }
    Py_XDECREF(result);
    Py_XDECREF(func);
    Py_DecRef(args);
    PyGILState_Release(gil);

    if (output == NULL) {
        output = strdup("{\"ok\": false, \"error\": \"python call failed\"}");
    }
    return output;
}

char *tvbox_py_init(const char *runtime_dir) {
    const char *values[1] = { runtime_dir };
    tb_log("call tvbox_init");
    return call_bridge("tvbox_init", 1, values);
}

char *tvbox_py_run(const char *key, const char *api, const char *source, const char *ext,
                   const char *action, const char *params_json) {
    const char *values[6] = { key, api, source, ext, action, params_json };
    char marker[128];
    snprintf(marker, sizeof(marker), "call tvbox_run action=%s", action != NULL ? action : "");
    tb_log(marker);
    return call_bridge("tvbox_run", 6, values);
}

void tvbox_py_free(char *ptr) {
    free(ptr);
}

const char *tvbox_py_version(void) {
    if (!g_started) {
        return "";
    }
    return Py_GetVersion();
}
