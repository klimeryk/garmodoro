include properties.mk

appName = `grep entry manifest.xml | sed 's/.*entry="\([^"]*\).*/\1/'`
devices = `grep 'iq:product id' manifest.xml | sed 's/.*iq:product id="\([^"]*\).*/\1/'`

build:
	$(SDK_HOME)/bin/monkeyc \
	--jungles ./monkey.jungle \
	--device $(DEVICE) \
	--output bin/$(appName).prg \
	--private-key $(PRIVATE_KEY) \
	--warn

buildall:
	@for device in $(devices); do \
		echo "-----"; \
		echo "Building for" $$device; \
    $(SDK_HOME)/bin/monkeyc \
		--jungles ./monkey.jungle \
		--device $$device \
		--output bin/$(appName)-$$device.prg \
		--private-key $(PRIVATE_KEY) \
		--warn; \
	done

run: build
	@$(SDK_HOME)/bin/connectiq &&\
	sleep 5 &&\
	$(SDK_HOME)/bin/monkeydo bin/$(appName).prg $(DEVICE)

deploy: build
	@cp bin/$(appName).prg $(DEPLOY)

package:
	@$(SDK_HOME)/bin/monkeyc \
	--jungles ./monkey.jungle \
	--package-app \
	--release \
	--output bin/$(appName).iq \
	--private-key $(PRIVATE_KEY) \
	--warn

clean:
	@rm -rf bin/*

update-devices:
	@./scripts/update_devices.sh manifest.xml $(SDK_HOME)/../../Devices/
	@./scripts/update_launcher_icons.sh monkey.jungle manifest.xml $(SDK_HOME)/../../Devices/

launcher-icon:
	@test -n "$(SIZE)" || { echo "usage: make launcher-icon SIZE=WxH"; exit 1; }
	@test ! -e launcher-icons/$(SIZE) || { echo "launcher-icons/$(SIZE) already exists"; exit 1; }
	@mkdir -p launcher-icons/$(SIZE)
	@magick launcher-icons/logo.png -resize $(SIZE) -background none -gravity center -extent $(SIZE) -strip PNG32:launcher-icons/$(SIZE)/launcher_icon.png
	@cp resources/drawables/drawables.xml launcher-icons/$(SIZE)/
	@echo "Created launcher-icons/$(SIZE)"

