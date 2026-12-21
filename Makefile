APP := .build/Keep Awake.app
CONTENTS := $(APP)/Contents
ARCH := $(shell uname -m)
ZIP := Keep-Awake-macOS-$(ARCH).zip
SWIFTC := xcrun --sdk macosx swiftc -target $(ARCH)-apple-macosx13.0 -module-cache-path .build/modules

.PHONY: build test package
build: .build/AppIcon.icns
	plutil -lint Info.plist
	@mkdir -p "$(CONTENTS)/MacOS" "$(CONTENTS)/Resources"
	$(SWIFTC) -O AppDelegate.swift KeepAwake.swift -o "$(CONTENTS)/MacOS/KeepAwake"
	cp Info.plist "$(CONTENTS)/Info.plist"
	cp .build/AppIcon.icns "$(CONTENTS)/Resources/"
	codesign --force --sign - "$(APP)"
	codesign --verify --strict "$(APP)"

.build/AppIcon.icns: AppIcon.svg RenderIcon.swift
	@mkdir -p .build/AppIcon.iconset
	xcrun --sdk macosx swift -module-cache-path .build/modules RenderIcon.swift
	iconutil -c icns .build/AppIcon.iconset -o $@

test:
	@mkdir -p .build
	$(SWIFTC) AppDelegate.swift Tests.swift -o .build/KeepAwakeTests
	@.build/KeepAwakeTests > .build/tests.log
	@cat .build/tests.log
	@grep -q '^PASS  Quitting' .build/tests.log || { echo "Run the tests from a macOS desktop session."; exit 1; }

package: build
	ditto -c -k --norsrc --keepParent "$(APP)" ".build/$(ZIP)"
	cd .build && shasum -a 256 "$(ZIP)" > "$(ZIP).sha256"
	@cat ".build/$(ZIP).sha256"
