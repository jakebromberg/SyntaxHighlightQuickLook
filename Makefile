# SyntaxHighlightQuickLook build system
#
# Required:
#   .env with DEVELOPMENT_TEAM set to your Apple Developer Team ID
#
# Targets:
#   make           - build release and create distributable zip
#   make build     - build debug configuration
#   make test      - run unit tests
#   make package   - build release, sign, and zip
#   make release   - create a GitHub release with the zip
#   make clean     - remove build artifacts
#
# Optional environment variables:
#   CODE_SIGN_IDENTITY - signing identity (auto-detected)
#   NOTARIZE_PROFILE   - stored keychain profile for notarytool

include .env
export

APP_NAME  := SyntaxHighlightQuickLook
VERSION   := $(shell grep 'MARKETING_VERSION' project.yml | head -1 | sed 's/.*: *"\(.*\)"/\1/')
BUILD_DIR := build
APP_PATH  := $(BUILD_DIR)/Build/Products/Release/$(APP_NAME).app
DIST_APP  := $(BUILD_DIR)/$(APP_NAME).app
ZIP_NAME  := $(APP_NAME)-$(VERSION).zip
ZIP_PATH  := $(BUILD_DIR)/$(ZIP_NAME)
SCHEME    := $(APP_NAME)

# Auto-detect signing identity: prefer Developer ID, fall back to ad-hoc
DEVELOPER_ID := $(shell security find-identity -v -p codesigning 2>/dev/null | grep "Developer ID Application" | head -1 | sed 's/.*"\(.*\)"/\1/')
CODE_SIGN_IDENTITY ?= $(or $(DEVELOPER_ID),-)

.PHONY: all build test package release notarize clean

all: package

generate:
	@xcodegen generate

build: generate
	xcodebuild build \
		-scheme $(SCHEME) \
		-configuration Debug \
		-derivedDataPath DerivedData \
		DEVELOPMENT_TEAM=$(DEVELOPMENT_TEAM)

test: generate
	xcodebuild test \
		-scheme $(SCHEME) \
		-configuration Debug \
		-derivedDataPath DerivedData \
		DEVELOPMENT_TEAM=$(DEVELOPMENT_TEAM)

package: generate
	@mkdir -p $(BUILD_DIR)
	xcodebuild build \
		-scheme $(SCHEME) \
		-configuration Release \
		-derivedDataPath $(BUILD_DIR) \
		DEVELOPMENT_TEAM=$(DEVELOPMENT_TEAM)
	@# Copy app bundle to build root for distribution signing
	@rm -rf "$(DIST_APP)"
	cp -R "$(APP_PATH)" "$(DIST_APP)"
ifeq ($(CODE_SIGN_IDENTITY),-)
	@echo ""
	@echo "Note: No Developer ID certificate found. App is ad-hoc signed."
	@echo "Users will need to right-click > Open to bypass Gatekeeper."
else
	@# Re-sign the extension first, then the app (inside-out)
	codesign --force --options runtime \
		--sign "$(CODE_SIGN_IDENTITY)" \
		"$(DIST_APP)/Contents/PlugIns/SyntaxHighlightPreview.appex"
	codesign --force --options runtime \
		--sign "$(CODE_SIGN_IDENTITY)" \
		"$(DIST_APP)"
endif
	cd $(BUILD_DIR) && ditto -c -k --keepParent "$(APP_NAME).app" "$(ZIP_NAME)"
	@echo ""
	@echo "Package: $(ZIP_PATH)"
	@shasum -a 256 "$(ZIP_PATH)"

notarize: package
ifndef NOTARIZE_PROFILE
	$(error NOTARIZE_PROFILE not set. Create one with: xcrun notarytool store-credentials <name>)
endif
	xcrun notarytool submit "$(ZIP_PATH)" \
		--keychain-profile "$(NOTARIZE_PROFILE)" \
		--wait
	@# Staple the ticket to the app, then re-zip
	xcrun stapler staple "$(DIST_APP)"
	cd $(BUILD_DIR) && rm -f "$(ZIP_NAME)" && ditto -c -k --keepParent "$(APP_NAME).app" "$(ZIP_NAME)"
	@echo ""
	@echo "Notarized package: $(ZIP_PATH)"
	@shasum -a 256 "$(ZIP_PATH)"

release: package
	gh release create "v$(VERSION)" "$(ZIP_PATH)" \
		--title "$(APP_NAME) v$(VERSION)" \
		--generate-notes

clean:
	rm -rf $(BUILD_DIR) DerivedData
