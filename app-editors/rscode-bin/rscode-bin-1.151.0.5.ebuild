# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg clamav-scan

DESCRIPTION="Visual Studio Code rebuilt in Rust (upstream binary release)"
HOMEPAGE="https://rscode.app https://github.com/rokartur/rscode"
SRC_URI="https://github.com/rokartur/rscode/releases/download/v${PV}/RSCode-${PV}-linux-x64.tar.gz"
S="${WORKDIR}/RSCode-linux-x64"

LICENSE="Apache-2.0 MIT"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="bindist mirror strip"

RDEPEND="
	dev-db/sqlite:3
	dev-libs/glib:2
	dev-libs/openssl:0/3
	dev-libs/wayland
	media-libs/mesa[egl(+)]
	net-libs/webkit-gtk:4.1
	sys-libs/glibc
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libxcb
	x11-libs/libxkbcommon[X]
"

QA_PREBUILT="opt/rscode/*"

src_install() {
	domenu com.rokartur.rscode.desktop
	newicon -s 512 rscode.png rscode.png
	rm com.rokartur.rscode.desktop || die

	# move instead of copy: ~450 MiB, 10k files
	dodir /opt
	mv "${S}" "${ED}"/opt/rscode || die
	mkdir "${S}" || die

	# bin/rscode resolves its own symlink to find the install dir
	dosym ../../opt/rscode/bin/rscode /usr/bin/rscode
}
