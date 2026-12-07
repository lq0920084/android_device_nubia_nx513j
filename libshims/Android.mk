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
