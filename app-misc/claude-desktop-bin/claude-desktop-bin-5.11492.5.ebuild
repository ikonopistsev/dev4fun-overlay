# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop unpacker xdg clamav-scan

MY_PN="claude-desktop"

DESCRIPTION="Official Claude desktop app (Anthropic apt .deb repackaged)"
HOMEPAGE="https://claude.ai/download https://code.claude.com/docs/en/desktop-linux"
SRC_URI="https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/${MY_PN}/${MY_PN}_${PV}_amd64.deb"
S="${WORKDIR}"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="bindist mirror strip"

RDEPEND="
	app-accessibility/at-spi2-core:2
	dev-libs/glib:2
	dev-libs/libayatana-appindicator
	dev-libs/nss
	media-video/pipewire:=
	sys-apps/util-linux
	sys-apps/xdg-desktop-portal
	virtual/secret-service
	x11-libs/gtk+:3
	x11-libs/libdrm
	x11-libs/libnotify
	x11-libs/libxcb
	x11-libs/libXtst
	x11-misc/xdg-utils
	media-libs/mesa[gbm(+)]
	cowork? (
		app-emulation/qemu[kvm(+)]
		sys-firmware/edk2-bin
		sys-apps/bubblewrap
		net-misc/socat
		net-misc/openssh
	)
"
IUSE+=" cowork"

QA_PREBUILT="usr/lib/${MY_PN}/*"

src_install() {
	# move instead of copy: the tree is ~640 MB
	dodir /usr/lib
	mv usr/lib/${MY_PN} "${ED}"/usr/lib/ || die
	fperms 4711 /usr/lib/${MY_PN}/chrome-sandbox

	dosym ../lib/${MY_PN}/${MY_PN} /usr/bin/${MY_PN}

	domenu usr/share/applications/com.anthropic.Claude.desktop
	insinto /usr/share/icons
	doins -r usr/share/icons/hicolor

	insinto /usr/share/mime/packages
	doins "${ED}"/usr/lib/${MY_PN}/resources/linux-mime/com.anthropic.Claude.xml

	dodoc usr/share/doc/${MY_PN}/copyright
}
