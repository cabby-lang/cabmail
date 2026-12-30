# CabMail: an email program for Cabpatch, in Cabby.
#
#   make            cabmail, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its parts against stand-in
#                   mail servers, and its window run by a script with no screen
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#   make apk        CabMail as an Android app, cabmail.apk (Cabby's
#                   android/README.md says what that needs)
#
# Needs Cabby 1.105.0 or newer (emails.mailbox.latest_headers, and workers
# that run while a gui window waits).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabmail

cabmail: $(SOURCES)
	$(CABBY) -c src/cabmail.cby -o $@

# (its icon: src/cabmail.png, beside it, from data/cabmail-icon.svg)
apk: $(SOURCES)
	$(CABBY) -c src/cabmail.cby --android --app-name CabMail --app-id org.cabby.cabmail -o cabmail.apk

check:
	$(CABBY) --check src/cabmail.cby
	$(CABBY) --style src/cabmail.cby
	$(CABBY) --check tests/parts.cby

test: cabmail
	tests/run.sh ./cabmail

# CabMail as a Mac app (CabMail.app: its icon in Launchpad, the Dock and
# Spotlight), made by Cabby's cabby-mac-app; make install on a Mac puts it
# in /Applications (APPLICATIONS=~/Applications: your own alone)
APPLICATIONS ?= /Applications
# (beside the cabby it's built with, if that's Cabby's own folder; else installed)
CABBY_MAC_APP ?= $(if $(wildcard $(dir $(CABBY))tools/cabby-mac-app),$(dir $(CABBY))tools/cabby-mac-app,cabby-mac-app)
CabMail.app: cabmail data/cabmail-icon.svg
	$(CABBY_MAC_APP) CabMail ./cabmail data/cabmail-icon.svg --camera "To scan a sync code's QR code."

install: cabmail
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/bin/cabmail)
	install -m755 cabmail $(DESTDIR)$(PREFIX)/bin/cabmail
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/share/applications/cabmail.desktop)
	install -m644 cabmail.desktop $(DESTDIR)$(PREFIX)/share/applications/cabmail.desktop
ifeq ($(shell uname -s),Darwin)
	@# (on a Mac: CabMail.app in Applications, opened from Launchpad and the Dock)
	@# (with a Cabby that has cabby-mac-app, 1.114 or newer: else said, and left)
	@if command -v $(CABBY_MAC_APP) > /dev/null 2>&1; then \
		$(MAKE) CabMail.app && mkdir -p $(DESTDIR)$(APPLICATIONS) && rm -rf $(DESTDIR)$(APPLICATIONS)/CabMail.app && \
		cp -R CabMail.app $(DESTDIR)$(APPLICATIONS)/CabMail.app && \
		echo "CabMail is in $(APPLICATIONS): open it from Launchpad or Spotlight (and keep it in the Dock)"; \
	else echo "No CabMail.app: this Cabby hasn't cabby-mac-app (it's in 1.114 and newer)"; fi
endif

uninstall:
	rm -rf $(DESTDIR)$(APPLICATIONS)/CabMail.app
	rm -f $(DESTDIR)$(PREFIX)/bin/cabmail $(DESTDIR)$(PREFIX)/share/applications/cabmail.desktop

clean:
	rm -f cabmail
	rm -rf CabMail.app

.PHONY: all check test install uninstall clean

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabmail apk: $(CABBY_BUILT)
