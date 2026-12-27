/*
 * Linear AIDL ILights HAL for Xiaomi lake/pond (MT6768).
 *
 * Replaces stock android.hardware.lights-service.mediatek which masks
 * state.color with 0x0FFF, causing 16x sawtooth wrap on AOSP/LineageOS
 * LightsService (which sends 0xFF000000 | (b << 16) | (b << 8) | b).
 */
#define LOG_TAG "android.hardware.lights-service.lake"

#include <aidl/android/hardware/light/BnLights.h>
#include <android-base/file.h>
#include <android-base/logging.h>
#include <android-base/parseint.h>
#include <android-base/strings.h>
#include <android/binder_manager.h>
#include <android/binder_process.h>

#include <algorithm>
#include <mutex>
#include <string>
#include <vector>

using aidl::android::hardware::light::BnLights;
using aidl::android::hardware::light::HwLight;
using aidl::android::hardware::light::HwLightState;
using aidl::android::hardware::light::LightType;

namespace {

constexpr const char* kBacklightPath = "/sys/class/leds/lcd-backlight/brightness";
constexpr const char* kMaxBacklightPath = "/sys/class/leds/lcd-backlight/max_brightness";
constexpr int kDefaultMaxBrightness = 4095;

int readMaxBrightness() {
    std::string raw;
    if (!android::base::ReadFileToString(kMaxBacklightPath, &raw)) {
        return kDefaultMaxBrightness;
    }
    int val = kDefaultMaxBrightness;
    if (!android::base::ParseInt(android::base::Trim(raw), &val) || val <= 0) {
        return kDefaultMaxBrightness;
    }
    return val;
}

int colorToLinearBrightness(int32_t color, int maxBrightness) {
    const int r = (color >> 16) & 0xFF;
    const int g = (color >> 8) & 0xFF;
    const int b = color & 0xFF;
    // Standard luminance extraction (0..255) scaled linearly to 0..maxBrightness.
    const int level = ((77 * r) + (150 * g) + (29 * b)) >> 8;
    const int clamped = std::clamp(level, 0, 255);
    return (clamped * maxBrightness + 127) / 255;
}

class Lights : public BnLights {
  public:
    Lights() : max_brightness_(readMaxBrightness()) {
        LOG(INFO) << "Initialized linear backlight HAL, max_brightness=" << max_brightness_;
    }

    ndk::ScopedAStatus setLightState(int32_t id, const HwLightState& state) override {
        if (id != static_cast<int32_t>(LightType::BACKLIGHT)) {
            return ndk::ScopedAStatus::fromExceptionCode(EX_UNSUPPORTED_OPERATION);
        }
        std::lock_guard<std::mutex> lock(mutex_);
        const int hw = colorToLinearBrightness(state.color, max_brightness_);
        if (!android::base::WriteStringToFile(std::to_string(hw), kBacklightPath)) {
            LOG(ERROR) << "Failed to write brightness " << hw << " to " << kBacklightPath;
            return ndk::ScopedAStatus::fromExceptionCode(EX_ILLEGAL_STATE);
        }
        return ndk::ScopedAStatus::ok();
    }

    ndk::ScopedAStatus getLights(std::vector<HwLight>* lights) override {
        HwLight backlight{};
        backlight.id = static_cast<int32_t>(LightType::BACKLIGHT);
        backlight.ordinal = 0;
        backlight.type = LightType::BACKLIGHT;
        lights->push_back(backlight);
        return ndk::ScopedAStatus::ok();
    }

  private:
    std::mutex mutex_;
    int max_brightness_;
};

}  // namespace

int main() {
    ABinderProcess_setThreadPoolMaxThreadCount(0);
    std::shared_ptr<Lights> lights = ndk::SharedRefBase::make<Lights>();
    const std::string instance = std::string(Lights::descriptor) + "/default";
    binder_status_t status = AServiceManager_addService(lights->asBinder().get(), instance.c_str());
    CHECK_EQ(status, STATUS_OK);
    ABinderProcess_joinThreadPool();
    return EXIT_FAILURE;  // Should not reach.
}
