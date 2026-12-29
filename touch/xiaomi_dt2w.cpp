// Universal DT2W helper for Redmi 14C 4G / POCO C75 4G / Redmi A3 Pro (lake / pond)
// Writes "1"/"0" to /proc/tp_gesture (lct_tp.ko) and also sends Touch_Doubletap_Mode (14)
// ioctl to /dev/xiaomi-touch whenever persist.vendor.lake.dt2w changes.

#define LOG_TAG "xiaomi_dt2w"

#include <errno.h>
#include <fcntl.h>
#include <sys/ioctl.h>
#include <unistd.h>

#include <android-base/properties.h>
#include <log/log.h>

namespace {

constexpr const char* kTpGestureProc = "/proc/tp_gesture";
constexpr const char* kTouchDevice = "/dev/xiaomi-touch";
constexpr const char* kDt2wProp = "persist.vendor.lake.dt2w";

// Xiaomi touch driver ioctl ABI (SET_CUR_VALUE = 0, Touch_Doubletap_Mode = 14)
constexpr int kTouchModeSetCurValue = 0;
constexpr int kTouchDoubletapMode = 14;
constexpr unsigned long kTouchIocSetMode = _IO('t', 0);

bool WriteTpGestureProc(bool enable) {
    int fd = open(kTpGestureProc, O_WRONLY);
    if (fd < 0) {
        ALOGE("Failed to open %s: %s", kTpGestureProc, strerror(errno));
        return false;
    }
    const char* val = enable ? "1\n" : "0\n";
    ssize_t n = write(fd, val, 2);
    int err = errno;
    close(fd);
    if (n < 0) {
        ALOGE("Failed to write %s: %s", kTpGestureProc, strerror(err));
        return false;
    }
    ALOGI("Set %s to %d", kTpGestureProc, enable ? 1 : 0);
    return true;
}

bool SendTouchIoctl(bool enable) {
    int fd = open(kTouchDevice, O_RDWR);
    if (fd < 0) {
        ALOGW("Failed to open %s: %s", kTouchDevice, strerror(errno));
        return false;
    }
    int buf[3] = {kTouchModeSetCurValue, kTouchDoubletapMode, enable ? 1 : 0};
    int ret = ioctl(fd, kTouchIocSetMode, buf);
    if (ret < 0) {
        ALOGW("ioctl SET_CUR_VALUE(doubletap=%d) failed: %s", enable ? 1 : 0, strerror(errno));
    } else {
        ALOGI("Touch ioctl doubletap set to %d", enable ? 1 : 0);
    }
    close(fd);
    return ret >= 0;
}

bool SetDoubleTapMode(bool enable) {
    bool ok_proc = WriteTpGestureProc(enable);
    bool ok_ioctl = SendTouchIoctl(enable);
    return ok_proc || ok_ioctl;
}

}  // namespace

int main() {
    std::string last_val = "";
    while (true) {
        bool enabled = android::base::GetBoolProperty(kDt2wProp, false);
        std::string cur = enabled ? "1" : "0";
        if (cur != last_val) {
            if (SetDoubleTapMode(enabled)) {
                last_val = cur;
            }
        }
        android::base::WaitForProperty(kDt2wProp, enabled ? "0" : "1",
                                       std::chrono::seconds(30));
    }
    return 0;
}
