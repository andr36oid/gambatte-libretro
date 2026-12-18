LOCAL_PATH := $(call my-dir)

ROOT_DIR     := $(LOCAL_PATH)/../../..
CORE_DIR     := $(ROOT_DIR)/libgambatte/src
LIBRETRO_DIR := $(ROOT_DIR)/libgambatte/libretro

HAVE_NETWORK := 1

include $(ROOT_DIR)/Makefile.common

COREFLAGS := -DINLINE=inline -DHAVE_STDINT_H -DHAVE_INTTYPES_H -D__LIBRETRO__ -DVIDEO_RGB565 -DCC_RESAMPLER_NO_HIGHPASS -Wno-c++11-narrowing

ifeq ($(HAVE_NETWORK),1)
  COREFLAGS += -DHAVE_NETWORK
endif

GIT_VERSION := " $(shell git rev-parse --short HEAD || echo unknown)"
ifneq ($(GIT_VERSION)," unknown")
  COREFLAGS += -DGIT_VERSION=\"$(GIT_VERSION)\"
endif

include $(CLEAR_VARS)
LOCAL_MODULE    := retro
LOCAL_SRC_FILES := $(SOURCES_CXX) $(SOURCES_C)
LOCAL_CXXFLAGS  := $(COREFLAGS) $(INCFLAGS)
LOCAL_CFLAGS    := $(INCFLAGS)
LOCAL_LDFLAGS   := -Wl,-version-script=$(LIBRETRO_DIR)/link.T,-z,max-page-size=16384

ifeq ($(A35),1)
  ifeq ($(TARGET_ARCH_ABI),arm64-v8a)
    # Keep local paths out of the debug info, and so out of the build ID.
    LOCAL_CFLAGS += -ffile-prefix-map=$(abspath $(ROOT_DIR))=.
    # NDK r27c IR profile from held-out gameplay after the six timed fixtures.
    LOCAL_CFLAGS += -fprofile-use=$(LOCAL_PATH)/a35.profdata -mllvm -static-func-full-module-prefix=false
    LOCAL_CFLAGS += -flto=thin
    LOCAL_LDFLAGS += -flto=thin
    # Strip at link time so the build ID does not depend on object paths.
    LOCAL_LDFLAGS += -Wl,--strip-all
  endif
endif

include $(BUILD_SHARED_LIBRARY)
