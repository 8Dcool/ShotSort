ARCHS = arm64 arm64e
TARGET = iphone:clang:15.6:15.0
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard ScreenshotServicesService

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ShotSort
ShotSort_FILES = Tweak.x
ShotSort_CFLAGS = -fobjc-arc
ShotSort_FRAMEWORKS = Foundation UIKit Photos
ShotSort_PRIVATE_FRAMEWORKS = ScreenshotServices SpringBoardServices

include $(THEOS_MAKE_PATH)/tweak.mk
