# CabMail

An email program for [Cabpatch](https://github.com/cabby-lang/cabpatch),
written in [Cabby](https://github.com/cabby-lang/cabby). It's cards on a
see-through window, like the rest of the suite: a bar along the top, your
accounts and their folders down the left, a folder's messages, and the
message you're reading.

Your mail stays with your provider (IMAP). Nothing is downloaded and
kept, so it opens straight away, and every computer sees the same
folders. What you send is put in your Sent folder there too, so you can
find it from anywhere.

## Using it

* **Write** (Ctrl+N) writes a new message. **Reply** (Ctrl+R), **Reply all**
  (Ctrl+Shift+R) and **Forward** (Ctrl+L) quote the message you're reading.
  In the writing window, Ctrl+Enter sends.
* **Archive** and **Bin** (Delete) move the message there.
* Typing searches the messages listed, by who they're from or the subject;
  Escape clears it. Up and Down move through them, and Enter opens one.
* Click an attachment to save it in Downloads and open it.
* **Check now** (F5) looks for new mail. CabMail also checks every three
  minutes by itself.
* **Accounts** adds, changes or removes an account. Type the address and
  the password; the servers are found from the address. Most big
  providers want an **app password** made for CabMail in your account's
  security settings, rather than your usual one. The Accounts window says
  so for Gmail, iCloud, Fastmail and Yahoo.

Narrower than 980 pixels, the list and the message take turns: Back (or
Escape) goes from the message to the list.

What's been fetched is kept on this computer, so it shows at once when
CabMail opens, and when you open a folder or a message you've read before,
even with no connection. Each folder is still fetched again. The copy can
be deleted whenever you like; it's fetched again.

## Your accounts on your other computers

If Cabweb syncs on this computer (its Sync page), CabMail syncs your
accounts with the same server, so there's nothing more to set up. What's
synced is your accounts, their passwords and signatures. Everything is
locked with your sync key before it leaves the computer, so the server
keeps only what it can't read. An account removed on one computer is
removed on the others.

The sync server needs to know about CabMail: update `cabweb-sync` on your
server to a Cabweb from 22 December 2026 or newer.

## Where things are kept

| What | Where |
|---|---|
| Your accounts (no passwords) | `~/.config/cabmail/accounts.json` |
| Accounts you've removed, for syncing | `~/.config/cabmail/removed.json` |
| Passwords | your desktop's keyring (`cabmail`, `password ADDRESS`) |
| What's been fetched (folders' lists, messages read) | `~/.cache/cabmail` |

## Building

```
make            # cabmail
make check      # its types, ownership and style
make test       # its tests, against stand-in mail servers
sudo make install
```

It needs Cabby 1.105.0 or newer. For Cabpatch to show it as cards with no
title bar of its own, the Cabby style's config has
`cabpatch.rule "cabmail", "borderless headerless"`.

### On an Android phone

```
make apk        # cabmail.apk
```

This needs Cabby 1.110.0 or newer, with Cabby's runtime built for Android
(`make android` in the cabby folder). Cabby's `android/README.md` says what
that needs, and how to put an app on a phone.

CI builds the app on every pull request and runs it in Android's emulator.
It keeps the app as `cabmail-android`, under the run's Artifacts, so it can
be downloaded straight onto a phone and opened there.

On a phone, the bar along the top has the folders (☰, which slides them
out from the left), the folder's name, **Check now** and **Accounts**. The
message list fills the screen, with **Write** at the bottom on the right.
Tap a message to read it, with Reply, Reply all, Forward, Archive and Bin
along its top. Drag a finger to scroll. The phone's Back goes back: from
the message, from the folders, from the Accounts or writing screen.

On the phone, CabMail keeps its accounts and the passwords for them in the
app's own folder, where no other app can reach them.

## Not yet

* Signing in with Microsoft's or Google's own page (OAuth): Outlook.com
  can't be used yet, and Gmail needs an app password.
* Drafts kept on the server as you write, and new mail coming the moment
  it arrives (IMAP IDLE).
* Searching the server, rather than the messages listed.
* HTML messages are shown as their text.
* Threads (a conversation's messages together).

## The tests

`tests/run.sh` starts stand-ins for an account's servers (`tests/imap.cby`
and `tests/smtp.cby`, from Cabby's own tests), checks the parts against
them (`tests/parts.cby`: fetching, opening, archiving, saving an
attachment, sending), and runs the window by a script with no screen,
taking pictures of it: `tests/run.sh ./cabmail shots`.

MIT License. Copyright (c) 2026 Thomas Paul Whalan.
