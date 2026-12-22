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

install: cabmail
	install -Dm755 cabmail $(DESTDIR)$(PREFIX)/bin/cabmail
	install -Dm644 cabmail.desktop $(DESTDIR)$(PREFIX)/share/applications/cabmail.desktop

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabmail $(DESTDIR)$(PREFIX)/share/applications/cabmail.desktop

clean:
	rm -f cabmail

.PHONY: all check test install uninstall clean
