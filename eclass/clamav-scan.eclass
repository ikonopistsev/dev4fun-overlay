# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# @ECLASS: clamav-scan.eclass
# @MAINTAINER:
# dev4fun overlay
# @SUPPORTED_EAPIS: 8
# @BLURB: scan unpacked upstream binaries with ClamAV before they are installed
# @DESCRIPTION:
# Overlay rule: every package that installs prebuilt upstream binaries
# (*-bin, vendor drivers) inherits this eclass.  It adds USE=clamav (on by
# default) and scans ${WORKDIR} in src_prepare.  A detection, a file that
# could not be scanned or a missing signature database aborts the merge.
#
# Inherit it LAST: xdg.eclass also exports src_prepare and the last one wins.
# An ebuild with its own src_prepare, or one that runs upstream code while
# unpacking, calls clamav-scan_scan itself.
#
# Only clamscan (one-shot) is used.  No ClamAV service has to run; refresh
# the signatures by hand with freshclam before merging.

case ${EAPI} in
	8) ;;
	*) die "${ECLASS}: EAPI ${EAPI:-0} not supported" ;;
esac

if [[ -z ${_CLAMAV_SCAN_ECLASS} ]]; then
_CLAMAV_SCAN_ECLASS=1

IUSE="+clamav"
BDEPEND="clamav? ( app-antivirus/clamav )"

# @ECLASS_VARIABLE: CLAMAV_DATABASE
# @USER_VARIABLE
# @DEFAULT_UNSET
# @DESCRIPTION:
# Directory with the ClamAV signatures.  Defaults to /var/lib/clamav.

# @ECLASS_VARIABLE: CLAMAV_MAX_DB_AGE
# @USER_VARIABLE
# @DESCRIPTION:
# Warn when the newest signature file is older than this many days.
: "${CLAMAV_MAX_DB_AGE:=7}"

# @FUNCTION: clamav-scan_scan
# @USAGE: <path>...
# @DESCRIPTION:
# Scan the given files or directories.  Does nothing with USE=-clamav.
clamav-scan_scan() {
	use clamav || return 0
	[[ $# -gt 0 ]] || die "${FUNCNAME}: no path given"

	local db=${CLAMAV_DATABASE:-"${BROOT}/var/lib/clamav"} f newest=0 mtime
	for f in "${db}"/*.c[vl]d; do
		[[ -e ${f} ]] || continue
		mtime=$(stat -c %Y "${f}") || die
		(( mtime > newest )) && newest=${mtime}
	done
	(( newest > 0 )) || die "no ClamAV signatures in ${db}: run freshclam (or set CLAMAV_DATABASE)"

	local age=$(( ( $(date +%s) - newest ) / 86400 ))
	if (( age > CLAMAV_MAX_DB_AGE )); then
		ewarn "ClamAV signatures in ${db} are ${age} days old, run freshclam"
	fi

	# clamscan silently skips what exceeds its size limits (default 100 MiB
	# per file), so raise them and treat anything still skipped as a failure.
	einfo "ClamAV scan: $*"
	clamscan --database="${db}" --recursive --infected --no-summary \
		--max-filesize=2000M --max-scansize=4000M \
		--alert-exceeds-max=yes -- "$@"
	case $? in
		0) einfo "ClamAV: nothing found" ;;
		1) die "ClamAV reported a detection, refusing to install" ;;
		*) die "ClamAV scan failed" ;;
	esac
}

# @FUNCTION: clamav-scan_src_prepare
# @DESCRIPTION:
# Apply user patches, then scan everything that was unpacked.
clamav-scan_src_prepare() {
	declare -F xdg_environment_reset >/dev/null && xdg_environment_reset
	default
	clamav-scan_scan "${WORKDIR}"
}

fi

EXPORT_FUNCTIONS src_prepare
