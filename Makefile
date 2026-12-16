ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:14.0
INSTALL_TARGET_PROCESSES = FreeFire

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = cheatff

cheatff_FILES = Tweak.xm Memory.cpp Features.cpp Bridge.mm $(wildcard UI/*.swift)
cheatff_CFLAGS = -fobjc-arc -std=c++17 -I.
cheatff_SWIFT_BRIDGING_HEADER = cheatff-Bridging-Header.h
cheatff_SWIFTFLAGS = -Ounchecked -suppress-warnings
cheatff_FRAMEWORKS = UIKit SwiftUI Foundation QuartzCore
cheatff_LIBRARIES = substrate

include $(THEOS_MAKE_PATH)/tweak.mk

cd ~/cheatff
nano Build.sh

chmod +x Build.sh
./Build.sh

