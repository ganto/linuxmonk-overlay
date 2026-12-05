# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module shell-completion sysroot

GIT_COMMIT="71c7f0e"

DESCRIPTION="Cryptographic discovery scanner to assess quantum risk in codebases"
HOMEPAGE="https://qramm.org https://github.com/csnp/cryptoscan"

# generated with: cat go.sum | cut -d' ' -f1,2 | sed -e 's/^/\t"/g' -e 's/$/"/g'
EGO_SUM=(
	"github.com/cpuguy83/go-md2man/v2 v2.0.6/go.mod"
	"github.com/inconshreveable/mousetrap v1.1.0"
	"github.com/inconshreveable/mousetrap v1.1.0/go.mod"
	"github.com/russross/blackfriday/v2 v2.1.0/go.mod"
	"github.com/spf13/cobra v1.10.2"
	"github.com/spf13/cobra v1.10.2/go.mod"
	"github.com/spf13/pflag v1.0.9"
	"github.com/spf13/pflag v1.0.9/go.mod"
	"go.yaml.in/yaml/v3 v3.0.4/go.mod"
	"gopkg.in/check.v1 v0.0.0-20161208181325-20d25e280405"
	"gopkg.in/check.v1 v0.0.0-20161208181325-20d25e280405/go.mod"
	"gopkg.in/yaml.v3 v3.0.1"
	"gopkg.in/yaml.v3 v3.0.1/go.mod"
)
go-module_set_globals

SRC_URI="https://github.com/csnp/${PN}/archive/v${PV}.tar.gz -> ${P}.tar.gz
	${EGO_SUM_SRC_URI}"

LICENSE="Apache-2.0 BSD MIT"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="mirror strip"

BDEPEND=">=dev-lang/go-1.21:="

src_compile() {
	local -x CGO_ENABLED=0
	local ldflags=(
		-s
		-w
		-X main.version=${PV}
		-X main.commit=${GIT_COMMIT}
	)

	ego build -trimpath -ldflags "${ldflags[*]}" -o ${PN} ./cmd/${PN}

	einfo "generating shell completion files"
	sysroot_try_run_prefixed ./${PN} completion bash > ${PN}.bash || die
	sysroot_try_run_prefixed ./${PN} completion zsh > ${PN}.zsh || die
	sysroot_try_run_prefixed ./${PN} completion fish > ${PN}.fish || die
}

src_test() {
	ego test ./...
}

src_install() {
	dobin ${PN}
	dodoc CHANGELOG.md PATTERNS.md README.md

	newbashcomp ${PN}.bash ${PN}
	newzshcomp ${PN}.zsh _${PN}
	dofishcomp ${PN}.fish
}
