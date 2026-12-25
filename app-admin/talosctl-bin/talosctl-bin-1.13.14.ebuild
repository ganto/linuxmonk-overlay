# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI="8"

inherit shell-completion

DESCRIPTION="Pre-compiled talosctl is an tool for interacting with the Talos API"
HOMEPAGE="https://www.talos.dev/"

MY_PV="${PV/_rc/-rc.}"
SRC_URI="
amd64? ( https://github.com/siderolabs/talos/releases/download/v${MY_PV}/talosctl-linux-amd64 ->
	talosctl-amd64-v${MY_PV} )
arm64? ( https://github.com/siderolabs/talos/releases/download/v${MY_PV}/talosctl-linux-arm64 ->
	talosctl-arm64-v${MY_PV} )
"

S="${WORKDIR}"

LICENSE="MPL-2.0"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"

QA_PREBUILT="usr/bin/talosctl"

src_install() {
	if use arm64; then
		newbin "${DISTDIR}"/talosctl-arm64-v${MY_PV} talosctl
	fi
	if use amd64; then
		newbin "${DISTDIR}"/talosctl-amd64-v${MY_PV} talosctl
	fi

	# the pre-built binary must be runnable on the build host
	"${ED}"/usr/bin/talosctl completion bash > talosctl || die
	dobashcomp talosctl

	"${ED}"/usr/bin/talosctl completion zsh > _talosctl || die
	dozshcomp _talosctl

	"${ED}"/usr/bin/talosctl completion fish > talosctl.fish || die
	dofishcomp talosctl.fish
}
