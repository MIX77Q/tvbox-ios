#include <execinfo.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

// 崩溃现场记录：安装常见致命信号的处理器，把信号号 + 当时的播放阶段 + 调用栈写入预先打开的 fd
// （写到 Documents/TVBoxLogs/crash-pending.txt，下次启动由 Diagnostics.swift 归档为 crash-<时间>.txt）。

static int tb_crash_fd = -1;
static volatile char tb_crash_stage[256] = "app-start";

static void tb_write_str(int fd, const char *text) {
    if (fd < 0 || text == NULL) { return; }
    size_t len = strlen(text);
    while (len > 0) {
        ssize_t written = write(fd, text, len);
        if (written <= 0) { break; }
        text += written;
        len -= (size_t)written;
    }
}

static void tb_crash_handler(int sig) {
    if (tb_crash_fd >= 0) {
        char line[512];
        int n = snprintf(line, sizeof(line), "\n=== CRASH signal=%d stage=%s ===\n", sig, tb_crash_stage);
        if (n > 0) { tb_write_str(tb_crash_fd, line); }
        void *frames[64];
        int count = backtrace(frames, 64);
        backtrace_symbols_fd(frames, count, tb_crash_fd);
        fsync(tb_crash_fd);
    }
    signal(sig, SIG_DFL);
    raise(sig);
}

/// 安装崩溃信号处理器，log_dir 为可写目录（Documents/TVBoxLogs）。
void tvbox_install_crash_handler(const char *log_dir) {
    if (log_dir == NULL || log_dir[0] == '\0') { return; }
    char path[1024];
    snprintf(path, sizeof(path), "%s/crash-pending.txt", log_dir);
    tb_crash_fd = open(path, O_WRONLY | O_CREAT | O_APPEND, 0644);

    struct sigaction sa;
    memset(&sa, 0, sizeof(sa));
    sa.sa_handler = tb_crash_handler;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = SA_RESETHAND;
    int sigs[] = { SIGSEGV, SIGBUS, SIGABRT, SIGILL, SIGFPE, SIGSYS, SIGTRAP };
    for (size_t i = 0; i < sizeof(sigs) / sizeof(sigs[0]); i++) {
        sigaction(sigs[i], &sa, NULL);
    }
}

/// 记录当前所处阶段（播放/探测等），崩溃时一并写入现场，便于对照 playback.log 最后几行。
void tvbox_crash_set_stage(const char *stage) {
    if (stage == NULL) { return; }
    snprintf((char *)tb_crash_stage, sizeof(tb_crash_stage), "%s", stage);
}
