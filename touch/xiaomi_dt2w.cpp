// Universal DT2W helper for Redmi 14C 4G / POCO C75 4G / Redmi A3 Pro (lake / pond)
// On nt36528_spi.ko / lct_tp.ko:
//   1. /proc/tp_proximity_switch must be 0 or gesture mode is skipped on suspend.
//   2. On wakeup, the driver reloads FW/state and clears gesture mode in IC RAM.
// So we monitor both persist.vendor.lake.dt2w and lcd-backlight/brightness, and
// re-arm /proc/tp_gesture=1 (+ /dev/xiaomi-touch ioctl) whenever the screen wakes.

#define LOG_TAG "xiaomi_dt2w"

#include <errno.h>
#include <fcntl.h>
#include <stdlib.h>
#include <sys/ioctl.h>
#include <unistd.h>

#include <android-base/properties.h>
#include <log/log.h>

namespace {

constexpr const char* kTpProximityProc = "/proc/tp_proximity_switch";
constexpr const char* kTpGestureProc = "/proc/tp_gesture";
constexpr const char* kTouchDevice = "/dev/xiaomi-touch";
constexpr const char* kBacklightPath = "/sys/class/leds/lcd-backlight/brightness";
constexpr const char* kDt2wProp = "persist.vendor.lake.dt2w";

// Xiaomi touch driver ioctl ABI (SET_CUR_VALUE = 0, Touch_Doubletap_Mode = 14)
constexpr int kTouchModeSetCurValue = 0;
constexpr int kTouchDoubletapMode = 14;
constexpr unsigned long kTouchIocSetMode = _IO('t', 0);

int ReadIntNode(const char* path) {
    int fd = open(path, O_RDONLY);
    if (fd < 0) return -1;
    char buf[32] = {};
    ssize_t n = read(fd, buf, sizeof(buf) - 1);
    close(fd);
    if (n <= 0) return -1;
    return atoi(buf);
}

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
        return false;
    }
    int buf[3] = {kTouchModeSetCurValue, kTouchDoubletapMode, enable ? 1 : 0};
    int ret = ioctl(fd, kTouchIocSetMode, buf);
    close(fd);
    return ret >= 0;
}

void ApplyDt2w(bool enable) {
    if (enable) {
        if (ReadIntNode(kTpProximityProc) != 0) {
            WriteProcNode(kTpProximityProc, "0\n");
        }
        WriteProcNode(kTpGestureProc, "1\n");
        SendTouchIoctl(true);
    } else {
        WriteProcNode(kTpGestureProc, "0\n");
        SendTouchIoctl(false);
    }
}

}  // namespace

int main() {
    bool last_enabled = false;
    bool initialized = false;
    bool last_screen_on = false;

    while (true) {
        bool enabled = android::base::GetBoolProperty(kDt2wProp, false);
        int bl = ReadIntNode(kBacklightPath);
        bool screen_on = (bl > 0);

        // Re-apply when setting changes, on first start, or every time screen wakes up
        if (!initialized || enabled != last_enabled || (enabled && screen_on && !last_screen_on)) {
            if (screen_on || !enabled) {
                ApplyDt2w(enabled);
                initialized = true;
                last_enabled = enabled;
            }
        }
        last_screen_on = screen_on;
        usleep(500 * 1000);  // 500ms lightweight poll
    }
    return 0;
}
