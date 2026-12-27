# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module systemd

DESCRIPTION="HTTP-based pub-sub notification server and client"
HOMEPAGE="https://ntfy.sh https://github.com/binwiederhier/ntfy"
SRC_URI="https://github.com/binwiederhier/ntfy/archive/v${PV}.tar.gz -> ${P}.tar.gz"
SRC_URI+=" https://linuxmonk.ch/packages/distfiles/${P}-vendor.tar.xz"

LICENSE="|| ( Apache-2.0 GPL-2 )"
# Go modules in the vendor archive
LICENSE+=" Apache-2.0 BSD BSD-2 ISC MIT"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	acct-group/ntfy
	acct-user/ntfy
"
RDEPEND="${DEPEND}"
BDEPEND=">=dev-lang/go-1.26.0"

# upstream's build tags
NTFY_TAGS="sqlite_omit_load_extension,osusergo,netgo"

src_prepare() {
	default

	# The web app and the docs need npm; embed upstream's empty placeholder pages
	# instead (Makefile target cli-deps-static-sites).
	mkdir -p server/docs server/site || die
	touch server/docs/index.html server/site/app.html || die

	# Without a config, ntfy lets anyone read and publish.
	sed -i '/^\[Unit\]/a ConditionPathExists=/etc/ntfy/server.yml' server/ntfy.service || die
}

src_compile() {
	local -x CGO_ENABLED=1
	ego build -tags "${NTFY_TAGS}" -ldflags "-X main.version=${PV}" -o bin/ntfy .
}

src_test() {
	local -x CGO_ENABLED=1
	# upstream's Makefile target cli-test
	local packages
	packages=$(ego list -tags "${NTFY_TAGS}" \
		-f '{{if or .TestGoFiles .XTestGoFiles}}{{.ImportPath}}{{end}}' ./... |
		grep -vE 'ntfy/v2/(test|examples|tools)') || die
	# StaticSites and WebEnabled expect the web app, which is not built.
	# ExperimentalListenAdminUnix creates a socket below TMPDIR, and Portage's
	# TMPDIR makes that path longer than a socket path may be.
	# The PostgreSQL tests skip themselves without NTFY_TEST_DATABASE_URL.
	ego test -tags "${NTFY_TAGS}" \
		-skip '^(TestCLI_Serve_ExperimentalListenAdminUnix|TestServer_(StaticSites|WebEnabled))$' \
		${packages}
}

src_install() {
	dobin bin/ntfy
	systemd_dounit server/ntfy.service

	dodoc README.md server/server.yml
	docompress -x /usr/share/doc/${PF}/server.yml

	keepdir /etc/ntfy /var/lib/ntfy
	fowners ntfy:ntfy /var/lib/ntfy
	fperms 0750 /var/lib/ntfy
}

pkg_postinst() {
	[[ -f "${EROOT}"/etc/ntfy/server.yml ]] && return
	elog "Please create ${EROOT}/etc/ntfy/server.yml before starting the service,"
	elog "which is skipped without it. An example is in"
	elog "${EROOT}/usr/share/doc/${PF}/server.yml"
}
