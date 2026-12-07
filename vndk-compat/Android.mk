LOCAL_PATH := $(call my-dir)

# Copies of system libraries for the stock vendor blobs, installed in
# /vendor/lib{,64}. The Adreno EGL driver (eglsubAndroid.so) needs libui,
# which is not a VNDK-SP library: in a GSI the driver is loaded into the
# isolated "sphal" namespace, which only sees VNDK-SP, LLNDK and /vendor.
# libui and the libraries it needs beyond VNDK-SP come from our own build.
# libbfqio (for hwcomposer) is a LineageOS library that GSIs do not have.
# They are installed as plain files: as SHARED_LIBRARIES prebuilts they
# would also land in the build's link directories.

NX513J_VNDK_COMPAT_LIBS := \
    libui \
    android.hardware.graphics.allocator@2.0 \
    android.hardware.configstore@1.0 \
    android.hardware.configstore-utils \
    libbfqio

define nx513j-vndk-compat
include $$(CLEAR_VARS)
LOCAL_MODULE := $(1).vendorcopy$(2)
LOCAL_MODULE_STEM := $(1).so
LOCAL_MODULE_CLASS := ETC
LOCAL_MODULE_PATH := $(TARGET_OUT_VENDOR)/$(if $(filter 64,$(2)),lib64,lib)
LOCAL_MODULE_TAGS := optional
LOCAL_PREBUILT_MODULE_FILE := $(TARGET_OUT)/$(if $(filter 64,$(2)),lib64,lib)/$(1).so
include $$(BUILD_PREBUILT)
endef

$(foreach l,$(NX513J_VNDK_COMPAT_LIBS),\
  $(eval $(call nx513j-vndk-compat,$(l),32))\
  $(eval $(call nx513j-vndk-compat,$(l),64)))

NX513J_VNDK_COMPAT_LIBS :=
