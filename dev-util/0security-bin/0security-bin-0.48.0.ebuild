# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit readme.gentoo-r1

DESCRIPTION="Open-source AI security agents for code review and vulnerability remediation"
HOMEPAGE="https://0.security https://github.com/0sec-labs/0security"
BASE_URI="https://github.com/0sec-labs/0security/releases/download/v${PV}"
SRC_URI="
	amd64? ( ${BASE_URI}/0security-linux-x64 -> ${P}-linux-x64 )
	arm64? ( ${BASE_URI}/0security-linux-arm64 -> ${P}-linux-arm64 )
"
S="${WORKDIR}"

# Bun runtime is MIT, enterprise/ code is under the 0security Enterprise License
LICENSE="|| ( Apache-2.0 MIT )"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
# Stripping breaks the Bun standalone executable
RESTRICT="splitdebug strip"

RDEPEND="dev-util/foxguard"

QA_PREBUILT="usr/libexec/0security/0security"

DISABLE_AUTOFORMATTING=1
DOC_CONTENTS="\
Quick start
-----------
0security needs credentials for a model provider. Export an API key,
e.g. ANTHROPIC_API_KEY or OPENAI_API_KEY, or connect a provider in the
web console under Settings -> Models. Check what was found with:

	0security config doctor

Scan a repository (stops at a \$5 model budget by default):

	0security scan ./your-repo

Run '0security' without arguments to start the local web console.
'0' is a short alias for '0security'. Only scan code you own or are
authorized to test.

Telemetry and updates
---------------------
The /usr/bin/0security wrapper sets DO_NOT_TRACK=1 unless it is already
set. This turns off upstream's anonymous usage metrics, crash reports
and the auto-updates.

To re-enable telemetry, export DO_NOT_TRACK=0. Then also disable the
self-updater, as it is tied to the same switch:

	0security config set updatePolicy off

Documentation
-------------
	https://docs.0.security/
	https://docs.0.security/models/
	https://docs.0.security/commands/
	https://docs.0.security/configuration/
"

src_install() {
	local arch
	use amd64 && arch=x64
	use arm64 && arch=arm64

	exeinto /usr/libexec/0security
	newexe "${DISTDIR}/${P}-linux-${arch}" 0security
	# Sets DO_NOT_TRACK=1 by default
	newbin "${FILESDIR}"/0security.sh 0security
	dosym 0security /usr/bin/0

	readme.gentoo_create_doc
}

pkg_postinst() {
	readme.gentoo_print_elog
}
