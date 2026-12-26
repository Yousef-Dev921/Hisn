export THEOS_PACKAGE_SCHEME = rootless
export TARGET = iphone:clang:16.5:15.0
export ARCHS = arm64
FINALPACKAGE ?= 1

include $(THEOS)/makefiles/common.mk

TOOL_NAME = hisnctl
hisnctl_FILES = main.m HCore.m HUtil.m HPolicy.m HLockScreen.m HAirDrop.m HAudit.m HScan.m HHarden.m HRemote.m HVerify.m HRestart.m HSymbols.m HCheck.m HGuard.m HRespond.m HDevice.m ../shared/hisn_verify.c ../shared/hisn_symcache.c
hisnctl_CFLAGS = -fobjc-arc -Wall -Wextra -Werror
hisnctl_FRAMEWORKS = Foundation CoreFoundation
hisnctl_LIBRARIES = sqlite3
hisnctl_CODESIGN_FLAGS = -Sentitlements.plist
hisnctl_INSTALL_PATH = /usr/bin

include $(THEOS_MAKE_PATH)/tool.mk
