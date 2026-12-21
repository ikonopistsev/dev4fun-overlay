# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg clamav-scan

DESCRIPTION="Official ChatGPT desktop app for Linux (OpenAI rpm repackaged)"
HOMEPAGE="https://learn.chatgpt.com/docs/linux/linux-app"
SRC_URI="https://persistent.oaistatic.com/codex-app-prod/linux/rpm/x86_64/chatgpt-${PV}-1.x86_64.rpm"
S="${WORKDIR}"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="bindist mirror strip"

BDEPEND+=" app-arch/libarchive"
RDEPEND="
	app-accessibility/at-spi2-core:2
	dev-libs/dbus-glib
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/libusb:1
	dev-libs/nspr
	dev-libs/nss
	dev-libs/openssl:0/3
	media-libs/alsa-lib
	media-libs/mesa[gbm(+)]
	media-libs/vulkan-loader
	net-print/cups
	app-crypt/tpm2-tss
	sys-apps/dbus
	virtual/udev
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libnotify
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
"

QA_PREBUILT="usr/lib/chatgpt/*"

src_unpack() {
	# rpm2cpio fails on this payload; bsdtar reads it fine
	bsdtar -x -f "${DISTDIR}/${A}" -C "${WORKDIR}" usr || die
}

src_install() {
	# move instead of copy: the tree is ~1.8 GB
	dodir /usr/lib
	mv usr/lib/chatgpt "${ED}"/usr/lib/ || die

	dosym ../lib/chatgpt/codex-launcher /usr/bin/chatgpt

	domenu usr/share/applications/chatgpt.desktop
	doicon usr/share/pixmaps/chatgpt.png
	insinto /usr/share/metainfo
	doins usr/share/metainfo/com.openai.chatgpt.metainfo.xml
}
