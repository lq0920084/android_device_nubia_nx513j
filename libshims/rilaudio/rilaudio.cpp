/*
 * AudioSystem::{get,set}Parameters and setErrorCallback for the stock
 * libril-qc-qmi-1.so, which used to get them through libmedia.so.
 *
 * libmedia and libaudioclient are system-only libraries: in a GSI, rild
 * (a vendor process) gets the VNDK libbinder, which they cannot link
 * against. The blob's DT_NEEDED "libmedia.so" is renamed to the
 * same-length "librilsh.so" (see vendor tree). Calls are forwarded to
 * libaudioclient when it can be loaded (our own system) and otherwise
 * dropped.
 */

#define LOG_TAG "librilsh"

#include <dlfcn.h>
#include <log/log.h>
#include <utils/Errors.h>
#include <utils/String8.h>

namespace android {

typedef void (*audio_error_callback)(status_t err);

class AudioSystem {
  public:
    static status_t setParameters(int ioHandle, const String8& keyValuePairs);
    static String8 getParameters(int ioHandle, const String8& keys);
    static void setErrorCallback(audio_error_callback cb);
};

static void* audioclient() {
    static void* handle = [] {
        void* h = dlopen("libaudioclient.so", RTLD_NOW | RTLD_LOCAL);
        if (!h) ALOGW("libaudioclient unavailable, audio parameters are dropped: %s", dlerror());
        return h;
    }();
    return handle;
}

static void* sym(const char* name) {
    void* h = audioclient();
    return h ? dlsym(h, name) : nullptr;
}

status_t AudioSystem::setParameters(int ioHandle, const String8& keyValuePairs) {
    static auto fn = reinterpret_cast<status_t (*)(int, const String8&)>(
            sym("_ZN7android11AudioSystem13setParametersEiRKNS_7String8E"));
    if (fn) return fn(ioHandle, keyValuePairs);
    ALOGI("setParameters(%d, %s) dropped", ioHandle, keyValuePairs.string());
    return NO_ERROR;
}

String8 AudioSystem::getParameters(int ioHandle, const String8& keys) {
    static auto fn = reinterpret_cast<String8 (*)(int, const String8&)>(
            sym("_ZN7android11AudioSystem13getParametersEiRKNS_7String8E"));
    if (fn) return fn(ioHandle, keys);
    return String8();
}

void AudioSystem::setErrorCallback(audio_error_callback cb) {
    static auto fn = reinterpret_cast<void (*)(audio_error_callback)>(
            sym("_ZN7android11AudioSystem16setErrorCallbackEPFviE"));
    if (fn) fn(cb);
}

}  // namespace android
