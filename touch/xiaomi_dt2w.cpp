// Universal DT2W helper for Redmi 14C 4G / POCO C75 4G / Redmi A3 Pro (lake / pond)
// Disables /proc/tp_proximity_switch when enabling DT2W, then writes "1"/"0" to
// /proc/tp_gesture (lct_tp.ko) and sends Touch_Doubletap_Mode (14) ioctl to
// /dev/xiaomi-touch whenever persist.vendor.lake.dt2w changes.

#define LOG_TAG "xiaomi_dt2w"

#include <errno.h>
#include <fcntl.h>
#include <sys/ioctl.h>
#include <unistd.h>

#include <android-base/properties.h>
#include <log/log.h>

namespace {

constexpr const char* kTpProximityProc = "/proc/tp_proximity_switch";
constexpr const char* kTpGestureProc = "/proc/tp_gesture";
constexpr const char* kTouchDevice = "/dev/xiaomi-touch";
constexpr const char* kDt2wProp = "persist.vendor.lake.dt2w";

// Xiaomi touch driver ioctl ABI (SET_CUR_VALUE = 0, Touch_Doubletap_Mode = 14)
constexpr int kTouchModeSetCurValue = 0;
constexpr int kTouchDoubletapMode = 14;
constexpr unsigned long kTouchIocSetMode = _IO('t', 0);

bool WriteProcNode(const char* path, const char* val) {
    int fd = open(path, O_WRONLY);
    if (fd < 0) {
        ALOGE("Failed to open %s: %s", path, strerror(errno));
        return false;
    }
    ssize_t n = write(fd, val, 2);
    int err = errno;
    close(fd);
    if (n < 0) {
        ALOGE("Failed to write %s: %s", path, strerror(err));
        return false;
    }
    ALOGI("Wrote %c to %s", val[0], path);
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
    if (enable) {
        // Clear tp_proximity_switch first; otherwise nt36528_spi skips enabling gesture mode
        WriteProcNode(kTpProximityProc, "0\n");
    }
    bool ok_proc = WriteProcNode(kTpGestureProc, enable ? "1\n" : "0\n");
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
