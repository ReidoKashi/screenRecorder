APP_NAME := KeyRecorder
BUILD_DIR := .build/debug
MODULE_CACHE := .build/ModuleCache
DIST_DIR := dist
APP_BUNDLE := $(DIST_DIR)/$(APP_NAME).app
SOURCES := $(wildcard Sources/KeyRecorder/*.swift)

.PHONY: build run typecheck app clean

build:
	mkdir -p $(BUILD_DIR) $(MODULE_CACHE)
	swiftc -module-cache-path $(MODULE_CACHE) -o $(BUILD_DIR)/$(APP_NAME) $(SOURCES)

app: build
	mkdir -p $(APP_BUNDLE)/Contents/MacOS $(APP_BUNDLE)/Contents/Resources
	cp $(BUILD_DIR)/$(APP_NAME) $(APP_BUNDLE)/Contents/MacOS/$(APP_NAME)
	cp AppBundle/Info.plist $(APP_BUNDLE)/Contents/Info.plist

run: build
	$(BUILD_DIR)/$(APP_NAME)

typecheck:
	mkdir -p $(MODULE_CACHE)
	swiftc -typecheck -module-cache-path $(MODULE_CACHE) $(SOURCES)

clean:
	rm -f $(BUILD_DIR)/$(APP_NAME)
	rm -rf $(APP_BUNDLE)
