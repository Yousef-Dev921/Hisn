export THEOS_PACKAGE_SCHEME = rootless
export TARGET := iphone:clang:16.5:15.0
export ARCHS = arm64 arm64e
export THEOS ?= $(HOME)/theos

ifneq ($(MAKECMDGOALS),test)   # the tests need no Theos
include $(THEOS)/makefiles/common.mk
SUBPROJECTS = web media fixes tool prefs
include $(THEOS_MAKE_PATH)/aggregate.mk

after-stage::
	$(ECHO_NOTHING)mkdir -p "$(THEOS_STAGING_DIR)/usr/share/hisn" "$(THEOS_STAGING_DIR)/Library/LaunchDaemons" "$(THEOS_STAGING_DIR)/etc/hisn"$(ECHO_END)
	$(ECHO_NOTHING)cp db/hisn-db.json db/ioc.json db/devices.json "$(THEOS_STAGING_DIR)/usr/share/hisn/"$(ECHO_END)
	$(ECHO_NOTHING)cp tool/com.yousef.hisn.apply.plist tool/com.yousef.hisn.guard.plist tool/com.yousef.hisn.respond.plist "$(THEOS_STAGING_DIR)/Library/LaunchDaemons/"$(ECHO_END)
	@# an old build folder keeps languages that the project no longer has
	$(ECHO_NOTHING)for d in "$(THEOS_STAGING_DIR)/Library/PreferenceBundles/HisnPrefs.bundle/"*.lproj; do test -d "prefs/Resources/$$(basename "$$d")" || { echo "$$(basename "$$d") is left from an earlier build. Run: make clean"; exit 1; }; done$(ECHO_END)
	$(ECHO_NOTHING)chmod 644 "$(THEOS_STAGING_DIR)/usr/share/hisn/"* "$(THEOS_STAGING_DIR)/Library/LaunchDaemons/"*$(ECHO_END)
endif

# Host (macOS) tests; nothing is installed or changed outside a temporary folder.
.PHONY: test
test:
	sh tool/test/run.sh
	$(MAKE) -C tests/fixes test
	$(MAKE) -C tests/libraries test
	$(MAKE) -C prefs hosttest
	$(MAKE) -C tests/verify test
	python3 db/tools/test_db.py
	python3 tests/compat/test_reports.py
	python3 tests/compat/test_firmware.py
	python3 db/tools/make_coverage.py --check
