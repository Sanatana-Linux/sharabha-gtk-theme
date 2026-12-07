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

clean:
	-make -C src clean

.PHONY: all build install uninstall _get_version _get_tag clean visual-test visual-baseline
