//
//  TVBox-Bridging-Header.h
//  暴露给 Swift 的 C 接口（嵌入式 CPython 调用层）
//
#include "PythonBridge/tvbox_py.h"

/// 崩溃信号处理器（Sources/Core/tvbox_crash.c）
void tvbox_install_crash_handler(const char *log_dir);
void tvbox_crash_set_stage(const char *stage);
