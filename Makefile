APP_NAME = Alive
BUNDLE_ID = com.kam.alive
BUILD_DIR = .build/release
APP_BUNDLE = $(BUILD_DIR)/$(APP_NAME).app
CONTENTS = $(APP_BUNDLE)/Contents
MACOS_DIR = $(CONTENTS)/MacOS
RESOURCES_DIR = $(CONTENTS)/Resources

.PHONY: build bundle run install dmg clean test

build:
	swift build -c release 2>&1

bundle: build
	rm -rf "$(APP_BUNDLE)"
	mkdir -p "$(MACOS_DIR)" "$(RESOURCES_DIR)"
	cp "$(BUILD_DIR)/$(APP_NAME)" "$(MACOS_DIR)/$(APP_NAME)"
	cp Resources/Info.plist "$(CONTENTS)/Info.plist"
	cp Resources/AppIcon.icns "$(RESOURCES_DIR)/AppIcon.icns"
	@echo "Bundle created at $(APP_BUNDLE)"

run: bundle
	open "$(APP_BUNDLE)"

install: bundle
	rm -rf /Applications/$(APP_NAME).app
	cp -r "$(APP_BUNDLE)" /Applications/$(APP_NAME).app
	@echo "Installed to /Applications/$(APP_NAME).app"

dmg: bundle
	hdiutil create -volname "$(APP_NAME)" \
		-srcfolder "$(APP_BUNDLE)" \
		-ov -format UDZO \
		"$(BUILD_DIR)/$(APP_NAME).dmg"
	@echo "DMG created at $(BUILD_DIR)/$(APP_NAME).dmg"

test:
	swift test 2>&1

clean:
	rm -rf .build
