FINALPACKAGE=1

ifeq ($(SIMULATOR),1)
	ARCHS = arm64 x86_64
	TARGET = simulator:clang::15.0
else
	export THEOS_PACKAGE_SCHEME = rootless
	ARCHS = arm64 arm64e
	TARGET = iphone:clang:latest:15.0
endif

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = autoflex

# AutoFLEX expects the FLEX source tree to be available under ./src.
# The GitHub Actions workflow clones FLEXTool/FLEX there before building.
FLEX_SRC_DIR = src/Classes
FLEX_FILES := $(shell test -d $(FLEX_SRC_DIR) && find $(FLEX_SRC_DIR) -type f \( -name "*.m" -o -name "*.mm" -o -name "*.c" \))
FLEX_INCLUDE_DIRS := $(shell test -d $(FLEX_SRC_DIR) && find $(FLEX_SRC_DIR) -type d -print | sed 's#^#-I#')

autoflex_FILES = Tweak.x $(FLEX_FILES)
autoflex_CFLAGS = -Isrc -I$(FLEX_SRC_DIR) $(FLEX_INCLUDE_DIRS) -fobjc-arc -Wno-deprecated-declarations -Wno-strict-prototypes -Wno-unsupported-availability-guard -Wno-unused-but-set-variable
autoflex_FRAMEWORKS = UIKit CoreGraphics QuartzCore ImageIO WebKit Security SceneKit AVFoundation UserNotifications
autoflex_LDFLAGS += -lz -lsqlite3

include $(THEOS_MAKE_PATH)/tweak.mk
