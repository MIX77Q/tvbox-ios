#include "tvbox_py.h"

#include <Python/Python.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static PyObject *g_bridge = NULL;
static int g_started = 0;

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

    PyStatus status;
    PyConfig config;
    PyConfig_InitPythonConfig(&config);
    config.isolated = 1;
    config.parse_argv = 0;
    config.write_bytecode = 0;
    config.install_signal_handlers = 0;
    config.use_environment = 0;

    status = PyConfig_SetBytesString(&config, &config.home, home_dir);
    if (status_failed(status, errbuf, errlen)) {
        PyConfig_Clear(&config);
        return -1;
    }
    status = Py_InitializeFromConfig(&config);
    PyConfig_Clear(&config);
    if (status_failed(status, errbuf, errlen)) {
        return -1;
    }

    PyObject *sys_path = PySys_GetObject("path"); /* borrowed */
    if (sys_path != NULL && app_dir != NULL && app_dir[0] != '\0') {
        PyObject *dir = PyUnicode_DecodeFSDefault(app_dir);
        if (dir != NULL) {
            PyList_Insert(sys_path, 0, dir);
            Py_DecRef(dir);
        }
    }

    PyRun_SimpleString(
        "import sys\n"
        "if sys.getrecursionlimit() < 6000:\n"
        "    sys.setrecursionlimit(6000)\n");

    g_bridge = PyImport_ImportModule("tvbox_bridge");
    if (g_bridge == NULL) {
        PyErr_Print();
        set_err(errbuf, errlen, "import tvbox_bridge failed");
        return -2;
    }
    g_started = 1;

    /* 释放初始化线程持有的 GIL，后续调用统一通过 PyGILState_Ensure 进入 */
    PyEval_SaveThread();
    return 0;
}

/// 把 n 个 UTF-8 C 字符串打包成 Python tuple（NULL 视为空串）。
static PyObject *pack_args(int count, const char **values) {
    PyObject *tuple = PyTuple_New(count);
    if (tuple == NULL) {
        return NULL;
    }
    for (int i = 0; i < count; i++) {
        const char *text = values[i] != NULL ? values[i] : "";
        PyObject *value = PyUnicode_DecodeUTF8(text, (Py_ssize_t)strlen(text), "replace");
        if (value == NULL) {
            Py_DecRef(tuple);
            return NULL;
        }
        PyTuple_SetItem(tuple, i, value); /* steals reference */
    }
    return tuple;
}

static char *call_bridge(const char *func_name, PyObject *args) {
    if (args == NULL) {
        return strdup("{\"ok\": false, \"error\": \"failed to build python arguments\"}");
    }
    if (!g_started || g_bridge == NULL) {
        Py_DecRef(args);
        return strdup("{\"ok\": false, \"error\": \"python runtime not started\"}");
    }

    PyGILState_STATE gil = PyGILState_Ensure();
    char *output = NULL;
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
    return call_bridge("tvbox_init", pack_args(1, values));
}

char *tvbox_py_run(const char *key, const char *api, const char *source, const char *ext,
                   const char *action, const char *params_json) {
    const char *values[6] = { key, api, source, ext, action, params_json };
    return call_bridge("tvbox_run", pack_args(6, values));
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
