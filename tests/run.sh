#!/bin/sh
# CabMail's tests, against stand-ins for an email account's servers
# (tests/imap.cby and tests/smtp.cby, Cabby programs):
#
#  1. its parts: dates, folders, servers guessed, and an account's postman
#     fetching, opening, archiving, saving an attachment and sending
#     (tests/parts.cby);
#  2. its window, run by a script with no screen: the inbox, a message
#     opened, a search, narrow, with no accounts, and pictures of each.
#
#   tests/run.sh ./cabmail [where-to-put-the-pictures]
set -eu
# (the Cabby style's look, whatever this computer's is: tests/look)
export CABBY_LOOK="$(cd "$(dirname "$0")" && pwd)/look"

MAIL=${1:-./cabmail}
case $MAIL in /*) ;; *) MAIL=$PWD/$MAIL ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
FAILED=0
SERVERS=
finish() {
	for P in $SERVERS; do kill "$P" 2>/dev/null || true; done
	[ "$FAILED" = 0 ] || { [ -f "$WORK/log" ] && { echo "--- what CabMail said"; tail -n 60 "$WORK/log"; }; }
	rm -rf "$WORK" 2>/dev/null || true
}
trap finish EXIT
fail() { echo "FAIL: $*"; FAILED=1; exit 1; }
ok() { echo "ok   $*"; }

export HOME=$WORK/home LANG=C.UTF-8 XDG_CONFIG_HOME=$WORK/home/.config
mkdir -p "$HOME"

# the stand-ins, fresh: each prints its port
servers() {
	for P in $SERVERS; do kill "$P" 2>/dev/null || true; done
	SERVERS=
	rm -rf "$WORK/srv"; mkdir -p "$WORK/srv"
	(cd "$WORK/srv" && exec cabby "$HERE/imap.cby") >"$WORK/imap-port" 2>"$WORK/imap.err" &
	SERVERS="$!"
	(cd "$WORK/srv" && exec cabby "$HERE/smtp.cby") >"$WORK/smtp-port" 2>"$WORK/smtp.err" &
	SERVERS="$SERVERS $!"
	n=0
	until grep -qE '^[0-9]+$' "$WORK/imap-port" 2>/dev/null && grep -qE '^[0-9]+$' "$WORK/smtp-port" 2>/dev/null; do
		[ "$n" -lt 300 ] || fail "the stand-in servers didn't start: $(cat "$WORK/imap.err" "$WORK/smtp.err")"
		sleep 0.1
		n=$((n + 1))
	done
	IMAP=$(cat "$WORK/imap-port")
	SMTP=$(cat "$WORK/smtp-port")
}

# 1. the parts
servers
(cd "$WORK/srv" && CABMAIL_IMAP_PORT=$IMAP CABMAIL_SMTP_PORT=$SMTP cabby "$HERE/parts.cby") >"$WORK/log" 2>&1 || { cat "$WORK/log"; fail "its parts"; }
ok "its parts: $(grep -c '^ok' "$WORK/log") checks"

# 2. the window, with an account on the stand-ins
servers
export CABMAIL_CONFIG=$WORK/config CABMAIL_PASSWORD=secret
mkdir -p "$CABMAIL_CONFIG"
cat >"$CABMAIL_CONFIG/accounts.json" <<EOF
[{"name": "Lessons", "address": "tom@example.com", "login": "tom@example.com", "imap": "127.0.0.1", "imap_port": $IMAP, "smtp": "127.0.0.1", "smtp_port": $SMTP, "plain": true, "signature": "Thomas"}]
EOF
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
# (a pause lets the account's thread fetch; a wait runs the window's
# timers, which take what it fetched)
fetched="pause 1500; wait 300; pause 1000; wait 300;"
run() { CABBY_GUI_SCRIPT="wait 100; $fetched $1 close" "$MAIL" >"$WORK/log" 2>&1 || fail "the window: $1"; }
run "$(shot inbox) press 1 420 110; wait 50; $fetched $(shot opened)"
ok "the window: every inbox, and a message opened"
run "key s; key c; key a; key l; wait 50; $(shot search) key down; key enter; wait 50; $fetched key escape; wait 50;"
ok "the window: a search, and a message opened with the keys"
run "press 1 70 230; wait 50; $fetched $(shot sent) press 1 70 262; wait 50; $fetched"
ok "the window: other folders"
CABMAIL_SIZE=760x700 CABBY_GUI_SCRIPT="wait 100; $fetched $(shot narrow) press 1 420 110; wait 50; $fetched $(shot narrow-opened) key escape; wait 50; close" "$MAIL" >"$WORK/log" 2>&1 || fail "the window, narrow"
ok "the window, narrow: the list, or the message"
CABBY_GUI_PHONE=412x860 CABBY_GUI_SCRIPT="wait 100; $fetched $(shot phone) press 1 28 26; wait 50; $(shot phone-folders) press 1 400 500; wait 50; press 1 200 100; wait 50; $fetched $(shot phone-opened) press 1 28 26; wait 50; press 1 376 26; wait 50; $(shot phone-accounts) press-key Escape; wait 50; $(shot phone-back) press 1 360 800; wait 50; $(shot phone-writing) press-key Escape; wait 50; close" "$MAIL" >"$WORK/log" 2>&1 || fail "the window, on a phone"
ok "on a phone"

# kept on this computer: the list, shown with the server gone, and a
# message read before, opened without it
ls "$HOME/.cache/cabmail/tom@example.com/lists/"*.json >/dev/null 2>&1 || fail "the lists kept: $(ls -R "$HOME/.cache" 2>&1)"
ls "$HOME/.cache/cabmail/tom@example.com/messages/"*.json >/dev/null 2>&1 || fail "the messages read, kept: $(ls -R "$HOME/.cache" 2>&1)"
for P in $SERVERS; do kill "$P" 2>/dev/null || true; done
SERVERS=
CABMAIL_TELL=1 CABBY_GUI_SCRIPT="wait 100; pause 300; wait 100; press 1 420 110; wait 50; $(shot kept) close" "$MAIL" >"$WORK/log" 2>&1 || fail "the window, with the server gone"
grep -q "^listed: [1-9]" "$WORK/log" || fail "the list kept, shown with the server gone: $(cat "$WORK/log")"
grep -q "^opened, as it was kept: " "$WORK/log" || fail "a message read before, opened as it was kept: $(cat "$WORK/log")"
ok "kept on this computer: the list, and a message read before, with the server gone"

# 3. with no accounts: the welcome, and the accounts' window
rm "$CABMAIL_CONFIG/accounts.json"
CABBY_GUI_SCRIPT="wait 100; $(shot welcome) close" "$MAIL" >"$WORK/log" 2>&1 || fail "the window, with no accounts"
ok "the window, with no accounts"
