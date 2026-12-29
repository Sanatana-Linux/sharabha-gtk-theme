PKGNAME = sharabha-gtk-theme
MAINTAINER = Thomas Leon Highbaugh <me@thomasleonhighbaugh.me> 
PREFIX ?= /usr
THEMES ?= $(patsubst themes/%/,%,$(wildcard themes/*/))

all:

build:
	bash parse-sass.sh

install:
	mkdir -p $(DESTDIR)$(PREFIX)/share/themes
	cp -a $(foreach theme,$(THEMES),themes/$(theme)) $(DESTDIR)$(PREFIX)/share/themes

uninstall:
	-rm -rf $(foreach theme,$(THEMES),$(DESTDIR)$(PREFIX)/share/themes/$(theme))

_get_version:
	$(eval VERSION ?= $(shell git show -s --format=%cd --date=format:%Y%m%d HEAD))
	@echo $(VERSION)

_get_tag:
	$(eval TAG := $(shell git describe --abbrev=0 --tags))
	@echo $(TAG)

dist: _get_version
	count=1; \
	for color_variant in $(COLOR_VARIANTS); \
	do \
		count_pretty=$$(echo "0$${count}" | tail -c 3); \
		(cd themes && tar -c "Skeuos-$${color_variant}"*) | \
			xz -z - > "$${count_pretty}-Skeuos-$${color_variant}_$(VERSION).tar.xz"; \
		count=$$((count+1)); \
	done; \

release: _get_version
	$(MAKE) generate_changelog VERSION=$(VERSION)
	$(MAKE) aur_release VERSION=$(VERSION)
	git tag -f $(VERSION)
	git push origin --tags
	$(MAKE) dist

aur_release: _get_version
	cd aur; \
	sed "s/pkgver=.*/pkgver=$(VERSION)/" -i PKGBUILD; \
	sed "s/pkgver =.*/pkgver = $(VERSION)/" -i .SRCINFO; \
	git commit -a -m "$(VERSION)"; \
	git push origin master;

	git commit aur -m "Update aur version $(VERSION)"
	git push origin master

generate_changelog: _get_version _get_tag
	git checkout $(TAG) CHANGELOG
	mv CHANGELOG CHANGELOG.old
	echo [$(VERSION)] > CHANGELOG
	printf "%s\n\n" "$$(git log --pretty=format:' * %s' $(TAG)..HEAD)" >> CHANGELOG
	cat CHANGELOG.old >> CHANGELOG
	rm CHANGELOG.old
	$$EDITOR CHANGELOG
	git commit CHANGELOG -m "Update CHANGELOG version $(VERSION)"
	git push origin HEAD

# Visual confirmation: render the built theme in GTK3 and GTK4 under Xvfb,
# screenshot both, and diff against tests/visual/baseline/.
VISTEST_DEPS = command -v sassc >/dev/null 2>&1 && pkg-config --exists gtk4 2>/dev/null

visual-test:
	@if $(VISTEST_DEPS); then \
		bash tests/visual/run.sh; \
	elif command -v nix >/dev/null 2>&1; then \
		nix develop --impure path:./tests/visual/devshell -c bash tests/visual/run.sh; \
	else \
		echo "visual-test needs sassc, gtk3/gtk4 dev headers, Xvfb, xdotool, ImageMagick"; exit 2; \
	fi

visual-baseline:
	@if $(VISTEST_DEPS); then \
		bash tests/visual/run.sh --update; \
	elif command -v nix >/dev/null 2>&1; then \
		nix develop --impure path:./tests/visual/devshell -c bash tests/visual/run.sh --update; \
	else \
		echo "visual-baseline needs sassc, gtk3/gtk4 dev headers, Xvfb, xdotool, ImageMagick"; exit 2; \
	fi

surface-contract-test:
	@set -eu; \
	for version in 3.0 4.0; do \
		css="src/main/gtk-$$version/gtk-Dark.css"; \
		test -f "$$css" || { echo "missing compiled $$css; run make build first" >&2; exit 1; }; \
		for expected in '#2c2c2c' '#8b8b8b'; do \
			grep -Fq "$$expected" "$$css" || { echo "GTK$$version missing $$expected" >&2; exit 1; }; \
		done; \
		grep -Eq 'rgba\(12, 12, 12, 0\.667\)' "$$css" || { echo "GTK$$version missing #0c0c0caa window surface" >&2; exit 1; }; \
		grep -Eq 'rgba\(44, 44, 44, 0\.72\)' "$$css" || { echo "GTK$$version missing lighter translucent panel" >&2; exit 1; }; \
		grep -Eq 'rgba\(44, 44, 44, 0\.82\)' "$$css" || { echo "GTK$$version missing lighter translucent card" >&2; exit 1; }; \
		grep -Eq 'rgba\(44, 44, 44, 0\.94\)' "$$css" || { echo "GTK$$version missing lighter translucent modal/popover" >&2; exit 1; }; \
		grep -Eq 'rgba\(44, 44, 44, 0\.92\)' "$$css" || { echo "GTK$$version missing lighter translucent entry" >&2; exit 1; }; \
		grep -Eq 'background-color: rgba\(44, 44, 44, 0\.92\)' "$$css" || { echo "GTK$$version missing dark raised control face" >&2; exit 1; }; \
		grep -Eq 'background-color: rgba\(247, 241, 255, 0\.86\)' "$$css" || { echo "GTK$$version missing raised primary button face" >&2; exit 1; }; \
		grep -Eq 'background-color: rgba\(252, 97, 141, 0\.12\)' "$$css" || { echo "GTK$$version missing tinted destructive action" >&2; exit 1; }; \
		grep -Fq 'padding: 8px' "$$css" || { echo "GTK$$version title controls lost icon padding" >&2; exit 1; }; \
		grep -Fq 'border-radius: 11px' "$$css" || { echo "GTK$$version missing 11px controls" >&2; exit 1; }; \
		grep -Fq '#d9d5df' "$$css" || { echo "GTK$$version missing raised slider knob" >&2; exit 1; }; \
		grep -Eq 'rgba\(12, 12, 12, 0\.38\)' "$$css" || { echo "GTK$$version missing recessed slider well" >&2; exit 1; }; \
		if [ "$$version" = 3.0 ]; then \
			grep -Fq 'messagedialog' "$$css" || { echo "GTK3 missing modal styling" >&2; exit 1; }; \
			grep -Fq '.card' "$$css" || { echo "GTK3 missing card styling" >&2; exit 1; }; \
			grep -A12 -F 'messagedialog .dialog-action-area button {' "$$css" | grep -Fq 'background-color: rgba(44, 44, 44, 0.92)' || { echo "GTK3 modal actions are missing their raised control face" >&2; exit 1; }; \
		else \
			grep -Fq 'window.dialog.message' "$$css" || { echo "GTK4 missing modal styling" >&2; exit 1; }; \
			grep -Fq 'frame.card' "$$css" || { echo "GTK4 missing card styling" >&2; exit 1; }; \
			grep -A12 -F 'window.dialog.message .dialog-action-area > button {' "$$css" | grep -Fq 'background-color: rgba(44, 44, 44, 0.92)' || { echo "GTK4 modal actions are missing their raised control face" >&2; exit 1; }; \
		fi; \
		grep -Fq 'button.flat:not(.link)' "$$css" || { echo "GTK$$version missing raised flat-button state" >&2; exit 1; }; \
		if grep -Fq 'windows-assets/titlebutton-' "$$css"; then echo "GTK$$version references missing titlebutton PNG assets" >&2; exit 1; fi; \
	done; \
	grep -Fq '$base03: #555555;' src/sass/_colors-palette.scss || { echo "neutral palette base03 is not monochrome #555555" >&2; exit 1; }; \
	grep -Fq 'roundness          = 11' src/main/gtk-2.0/gtkrc; \
	grep -Fq 'bg[NORMAL]      = "#555555"' src/main/gtk-2.0/gtkrc; \
	grep -Fq 'bg[PRELIGHT]  = "#555555"' src/main/gtk-2.0/gtkrc; \
	grep -Fq 'bg[PRELIGHT]    = "#8b8b8b"' src/main/gtk-2.0/gtkrc; \
	grep -Fq 'bg[ACTIVE]    = "#8b8b8b"' src/main/gtk-2.0/gtkrc; \
	grep -Fq 'border_shades      = { 1.05, 0.82 }' src/main/gtk-2.0/gtkrc; \
	grep -Fq 'gradient_shades    = { 1.0, 1.0, 1.0, 1.0 }' src/main/gtk-2.0/gtkrc; \
	grep -Fq 'class "GtkDialog"           style "dialog"' src/main/gtk-2.0/gtkrc; \
	grep -Fq 'class "GtkFrame"            style "frame"' src/main/gtk-2.0/gtkrc; \
	for source in src/sass/gtk/_drawing-3.0.scss src/sass/gtk/_drawing-4.0.scss; do \
		sed -n '/@mixin button(/,/^}/p' "$$source" | grep -Fq 'background-image: none;' || { echo "$$source does not clear GTK button-face images" >&2; exit 1; }; \
		if sed -n '/@mixin button(/,/^}/p' "$$source" | grep -Eq 'linear-gradient|background-image:.*gradient'; then \
			echo "$$source has a gradient in the generic button recipe" >&2; exit 1; \
		fi; \
	done; \
	echo "GTK2/GTK3/GTK4 surface contracts pass."

clean:
	-make -C src clean

.PHONY: all build install uninstall _get_version _get_tag clean visual-test visual-baseline surface-contract-test
