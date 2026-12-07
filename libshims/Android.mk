LOCAL_PATH := $(call my-dir)

#Include the ZTE camera Symbols
include $(CLEAR_VARS)
LOCAL_SRC_FILES := \
    atomic/atomic.cpp
LOCAL_MODULE := libshim_atomic
LOCAL_VENDOR_MODULE := true
LOCAL_MODULE_CLASS := SHARED_LIBRARIES
include $(BUILD_SHARED_LIBRARY)

include $(CLEAR_VARS)
LOCAL_SRC_FILES := \
    skia/skia_stub.c
LOCAL_MODULE := libskia
LOCAL_MODULE_CLASS := SHARED_LIBRARIES
LOCAL_VENDOR_MODULE := true
LOCAL_32_BIT_ONLY := true
LOCAL_MODULE_TAGS := optional
include $(BUILD_SHARED_LIBRARY)

# libcryptv: EVP_Seal*/EVP_Open* (from external/sony/boringssl-compat) for
# the stock libmmqjpeg_codec.so. Its DT_NEEDED "libcrypto.so" is renamed to
# the same-length "libcryptv.so" (see vendor tree), and libcryptv pulls in
# the real libcrypto, so no linker shim (LD_SHIM_LIBS) is needed. This also
# works with GSIs, whose linker has no shim support.
include $(CLEAR_VARS)
LOCAL_SRC_FILES := \
    cryptv/p_dec.c \
    cryptv/p_enc.c \
    cryptv/p_open.c \
    cryptv/p_seal.c
LOCAL_SHARED_LIBRARIES := liblog libcrypto
LOCAL_MODULE := libcryptv
LOCAL_VENDOR_MODULE := true
LOCAL_32_BIT_ONLY := true
LOCAL_MODULE_TAGS := optional
include $(BUILD_SHARED_LIBRARY)

# libsensndk: the Treble sensor NDK bridge (libsensorndkbridge), for the
# stock libmmcamera2_stats_modules.so. It uses ASensorManager/ALooper from
# libandroid.so, a system-only library that a GSI's vendor processes cannot
# load; its DT_NEEDED is renamed to the same-length "libsensndk.so" (see
# vendor tree), which talks to android.frameworks.sensorservice@1.0.
# ASensorManager.cpp is a copy that does not wait for the sensor service.
include $(CLEAR_VARS)
SENSOR_BRIDGE := ../../../../frameworks/hardware/interfaces/sensorservice/libsensorndkbridge
LOCAL_SRC_FILES := \
    $(SENSOR_BRIDGE)/ALooper.cpp \
    $(SENSOR_BRIDGE)/ASensorEventQueue.cpp \
    sensndk/ASensorManager.cpp
LOCAL_C_INCLUDES := $(LOCAL_PATH)/$(SENSOR_BRIDGE)
LOCAL_SHARED_LIBRARIES := \
    libbase libhidlbase libhidltransport libutils \
    android.frameworks.sensorservice@1.0 android.hardware.sensors@1.0
LOCAL_STATIC_LIBRARIES := android.hardware.sensors@1.0-convert
LOCAL_HEADER_LIBRARIES := libandroid_sensor_headers
LOCAL_CFLAGS := -Wall -Werror
LOCAL_MODULE := libsensndk
LOCAL_VENDOR_MODULE := true
LOCAL_32_BIT_ONLY := true
LOCAL_MODULE_TAGS := optional
include $(BUILD_SHARED_LIBRARY)

# librilsh: AudioSystem for the stock libril-qc-qmi-1.so, whose DT_NEEDED
# "libmedia.so" is renamed to the same-length "librilsh.so" (see vendor
# tree and rilaudio/rilaudio.cpp).
include $(CLEAR_VARS)
LOCAL_SRC_FILES := rilaudio/rilaudio.cpp
LOCAL_SHARED_LIBRARIES := liblog libutils libdl
LOCAL_MODULE := librilsh
LOCAL_VENDOR_MODULE := true
LOCAL_MULTILIB := 64
LOCAL_MODULE_TAGS := optional
include $(BUILD_SHARED_LIBRARY)

# libcamera_client for /vendor: CameraParameters only, which is all the
# stock camera HAL (camera.msm8916.so) uses from it. The real
# libcamera_client is a system library that pulls in libgui and the full
# libbinder; a GSI's vendor processes (the camera provider) cannot load it.
include $(CLEAR_VARS)
LOCAL_SRC_FILES := ../../../../frameworks/av/camera/CameraParameters.cpp
LOCAL_C_INCLUDES := \
    frameworks/av/camera/include \
    frameworks/av/camera/include/camera
LOCAL_SHARED_LIBRARIES := libutils libcutils liblog
LOCAL_LDFLAGS := -Wl,-soname,libcamera_client.so
LOCAL_MODULE := libcamparams
LOCAL_VENDOR_MODULE := true
LOCAL_32_BIT_ONLY := true
LOCAL_MODULE_TAGS := optional
include $(BUILD_SHARED_LIBRARY)

# ...installed as /vendor/lib/libcamera_client.so (a library module cannot
# set its own stem).
include $(CLEAR_VARS)
# Installed as a plain file: as a SHARED_LIBRARIES prebuilt it would also
# replace the real libcamera_client in the build's link directory.
LOCAL_MODULE := libcamera_client_vendor
LOCAL_MODULE_STEM := libcamera_client.so
LOCAL_MODULE_CLASS := ETC
LOCAL_MODULE_PATH := $(TARGET_OUT_VENDOR)/lib
LOCAL_MODULE_TAGS := optional
LOCAL_PREBUILT_MODULE_FILE := $(call intermediates-dir-for,SHARED_LIBRARIES,libcamparams,,,$(TARGET_2ND_ARCH_VAR_PREFIX))/libcamparams.so
include $(BUILD_PREBUILT)
