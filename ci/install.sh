#!/bin/sh
# What CabMail's tests need, on Arch: Cabby's build (with SDL 3 for gui,
# libcurl for email, OpenSSL and libsecret for secrets), a font, and Mesa's
# software OpenGL.
set -eu
pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf sdl3 \
	curl openssl libsecret ttf-dejavu mesa procps-ng
