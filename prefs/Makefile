export THEOS ?= $(HOME)/theos
export THEOS_PACKAGE_SCHEME = rootless
export TARGET = iphone:clang:16.5:15.0
export ARCHS = arm64 arm64e

ifneq ($(MAKECMDGOALS),hosttest)   # the host test needs no Theos
include $(THEOS)/makefiles/common.mk
endif

LOGIC = ../tool/HCore.m HisnLogic.m HisnStore.m HisnSetup.m HisnMonitor.m
BUNDLE_NAME = HisnPrefs
HisnPrefs_FILES = $(LOGIC) HisnIcons.m HisnUI.m HisnRootController.m HisnLevelController.m HisnSetupController.m HisnAdvancedController.m HisnAppsController.m HisnReportController.m HisnSafetyController.m HisnAboutController.m HisnCompatController.m HisnSupportController.m HisnProbe.m
HisnPrefs_RESOURCE_FILES = ../LICENSE
HisnPrefs_INSTALL_PATH = /Library/PreferenceBundles
HisnPrefs_FRAMEWORKS = UIKit Foundation
HisnPrefs_PRIVATE_FRAMEWORKS = Preferences
HisnPrefs_CFLAGS = -fobjc-arc -Wall -Wextra -Werror

ifneq ($(MAKECMDGOALS),hosttest)
include $(THEOS_MAKE_PATH)/bundle.mk
endif

# Host (macOS) test of everything except the views.
.PHONY: hosttest
hosttest:
	@mkdir -p .theos
	xcrun --sdk macosx clang -fobjc-arc -Wall -Wextra -Werror -framework Foundation -framework CoreGraphics -I. "-DHISN_SHARINGD=getenv(\"SHARINGD\")" $(LOGIC) HisnIcons.m tests/host_test.m -o .theos/host_test
	printf 'x\0DisableAutoAccept\0' >.theos/sharingd
	SHARINGD=.theos/sharingd ./.theos/host_test
	SHARINGD=/dev/null WITHOUT_AIRDROP=1 ./.theos/host_test
