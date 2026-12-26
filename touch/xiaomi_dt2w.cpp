// Minimal DT2W helper for Redmi 14C 4G / POCO C75 4G / Redmi A3 Pro (lake / pond)
// Sends Touch_Doubletap_Mode (14) ioctl to /dev/xiaomi-touch whenever
// persist.vendor.lake.dt2w or ro.vendor.lake.dt2w changes.
// Works on any LineageOS-based ROM regardless of touch HAL version.

#define LOG_TAG "xiaomi_dt2w"

#include <errno.h>
#include <fcntl.h>
#include <sys/ioctl.h>
#include <unistd.h>

#include <android-base/properties.h>
#include <log/log.h>

namespace {

constexpr const char* kTouchDevice = "/dev/xiaomi-touch";
constexpr const char* kDt2wProp = "persist.vendor.lake.dt2w";

// Xiaomi touch driver ioctl ABI (SET_CUR_VALUE = 0, Touch_Doubletap_Mode = 14)
constexpr int kTouchModeSetCurValue = 0;
constexpr int kTouchDoubletapMode = 14;
constexpr unsigned long kTouchIocSetMode = _IOW('t', 0, int[3]);

bool SetDoubleTapMode(bool enable) {
    int fd = open(kTouchDevice, O_RDWR);
    if (fd < 0) {
        ALOGE("Failed to open %s: %s", kTouchDevice, strerror(errno));
        return false;
    }

    int buf[3] = {kTouchDoubletapMode, kTouchModeSetCurValue, enable ? 1 : 0};
    int ret = ioctl(fd, kTouchIocSetMode, buf);
    if (ret < 0) {
        ALOGE("ioctl SET_CUR_VALUE(doubletap=%d) failed: %s", enable ? 1 : 0, strerror(errno));
    } else {
        ALOGI("Double tap to wake set to %d", enable ? 1 : 0);
    }
    close(fd);
    return ret >= 0;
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
