#define LOG_TAG "libgpsshim"

#include <dlfcn.h>
#include <stdint.h>
#include <stdlib.h>
#include <gui/SensorManager.h>
#include <gui/SensorEventQueue.h>
#include <utils/String8.h>
#include <utils/String16.h>
#include <openssl/ssl.h>
#include <openssl/crypto.h>

typedef android::Sensor const* (*getDefaultSensor_fn)(android::SensorManager*, int);
typedef ssize_t (*getSensorList_fn)(const android::SensorManager*, android::Sensor const* const**);

static android::SensorManager& get_gps_sensor_mgr() {
    return android::SensorManager::getInstanceForPackage(android::String16("gpsd"));
}

// Lollipop 0-arg createEventQueue() -> Nougat 2-arg createEventQueue(String8, int)
// Uses C++ linkage with asm symbol alias so sp<SensorEventQueue> follows exact ARM C++ ABI without C-linkage error.
__attribute__((visibility("default")))
android::sp<android::SensorEventQueue> reqo_shim_createEventQueue(void* /*thiz*/)
    asm("_ZN7android13SensorManager16createEventQueueEv");

__attribute__((visibility("default")))
android::sp<android::SensorEventQueue> reqo_shim_createEventQueue(void* /*thiz*/) {
    return get_gps_sensor_mgr().createEventQueue(android::String8("gpsd"), 0);
}

#undef CRYPTO_malloc
#undef SSL_CTX_ctrl

extern "C" {

// Lollipop Singleton<SensorManager> static members referenced by stock SM-J320H gpsd
__attribute__((visibility("default"), aligned(8)))
unsigned char _ZN7android9SingletonINS_13SensorManagerEE5sLockE[64] = {0};

__attribute__((visibility("default")))
void* _ZN7android9SingletonINS_13SensorManagerEE9sInstanceE = nullptr;

// No-op Lollipop SensorManager constructors (avoids heap overflow on Lollipop-sized alloc)
__attribute__((visibility("default")))
void* _ZN7android13SensorManagerC1Ev(void* thiz) {
    return thiz;
}

__attribute__((visibility("default")))
void* _ZN7android13SensorManagerC2Ev(void* thiz) {
    return thiz;
}

// Forward getDefaultSensor() onto the real Nougat SensorManager singleton
__attribute__((visibility("default")))
android::Sensor const* _ZN7android13SensorManager16getDefaultSensorEi(void* /*thiz*/, int type) {
    static getDefaultSensor_fn real_fn =
        reinterpret_cast<getDefaultSensor_fn>(
            dlsym(RTLD_NEXT, "_ZN7android13SensorManager16getDefaultSensorEi"));
    if (!real_fn) return nullptr;
    return real_fn(&get_gps_sensor_mgr(), type);
}

// Forward getSensorList() onto the real Nougat SensorManager singleton
__attribute__((visibility("default")))
ssize_t _ZNK7android13SensorManager13getSensorListEPPKPKNS_6SensorE(void* /*thiz*/, android::Sensor const* const** list) {
    static getSensorList_fn real_fn =
        reinterpret_cast<getSensorList_fn>(
            dlsym(RTLD_NEXT, "_ZNK7android13SensorManager13getSensorListEPPKPKNS_6SensorE"));
    if (!real_fn) return 0;
    return real_fn(&get_gps_sensor_mgr(), list);
}

#ifdef NEED_CRYPTO_MALLOC_SHIM
__attribute__((visibility("default")))
void* CRYPTO_malloc(size_t num, const char* /*file*/, int /*line*/) {
    return malloc(num);
}
#endif

#ifdef NEED_SSL_CTX_CTRL_SHIM
// OpenSSL 1.0.1 SSL_CTX_ctrl compatibility shim over Nougat BoringSSL
__attribute__((visibility("default")))
long SSL_CTX_ctrl(SSL_CTX* ctx, int cmd, long larg, void* /*parg*/) {
    if (!ctx) return 0;
    switch (cmd) {
        case 32: // SSL_CTRL_OPTIONS
            return (long)SSL_CTX_set_options(ctx, (uint32_t)larg);
        case 33: // SSL_CTRL_MODE
            return (long)SSL_CTX_set_mode(ctx, (uint32_t)larg);
        case 40: // SSL_CTRL_GET_READ_AHEAD
            return (long)SSL_CTX_get_read_ahead(ctx);
        case 41: // SSL_CTRL_SET_READ_AHEAD
            SSL_CTX_set_read_ahead(ctx, (int)larg);
            return 1;
        case 77: // SSL_CTRL_CLEAR_OPTIONS
            return (long)SSL_CTX_clear_options(ctx, (uint32_t)larg);
        case 78: // SSL_CTRL_CLEAR_MODE
            return (long)SSL_CTX_clear_mode(ctx, (uint32_t)larg);
        default:
            return 0;
    }
}
#endif

} // extern "C"
