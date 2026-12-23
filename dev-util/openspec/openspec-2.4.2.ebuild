# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit shell-completion

DESCRIPTION="Spec-driven development for AI coding assistants"
HOMEPAGE="https://openspec.dev https://github.com/Fission-AI/OpenSpec"

# The npm dependency tree as "path-below-node_modules version". Regenerate on a bump:
#   npm install --package-lock-only --ignore-scripts --omit=dev @fission-ai/openspec@<version>
#   jq -r '.packages | to_entries[]
#     | select(.key != "" and .key != "node_modules/@fission-ai/openspec")
#     | "\t\"\(.key | ltrimstr("node_modules/")) \(.value.version)\""' package-lock.json
NPM_DEPS=(
	"@inquirer/ansi 2.1.2"
	"@inquirer/checkbox 5.3.2"
	"@inquirer/confirm 6.4.2"
	"@inquirer/core 12.1.2"
	"@inquirer/editor 5.5.1"
	"@inquirer/expand 5.2.2"
	"@inquirer/external-editor 3.1.2"
	"@inquirer/figures 2.1.1"
	"@inquirer/input 5.2.2"
	"@inquirer/number 4.3.2"
	"@inquirer/password 5.3.2"
	"@inquirer/prompts 8.8.2"
	"@inquirer/rawlist 5.4.2"
	"@inquirer/search 4.4.2"
	"@inquirer/select 5.3.2"
	"@inquirer/type 4.3.2"
	"@isaacs/fs-minipass 4.0.1"
	"ansi-regex 6.6.0"
	"balanced-match 4.0.4"
	"brace-expansion 5.1.6"
	"chalk 6.0.1"
	"chardet 2.2.1"
	"chownr 3.0.0"
	"cli-cursor 5.0.0"
	"cli-spinners 3.4.0"
	"cli-width 4.1.0"
	"commander 14.0.3"
	"cross-spawn 7.1.2"
	"diff 9.0.0"
	"fast-string-truncated-width 3.0.3"
	"fast-string-width 3.0.2"
	"fast-wrap-ansi 0.2.4"
	"fdir 6.5.0"
	"get-east-asian-width 1.7.0"
	"iconv-lite 0.7.3"
	"is-interactive 2.0.0"
	"is-unicode-supported 2.1.0"
	"isexe 2.0.0"
	"log-symbols 7.0.1"
	"mimic-function 5.0.1"
	"minipass 7.1.3"
	"minizlib 3.1.0"
	"mute-stream 3.0.0"
	"nostics 1.4.0"
	"onetime 7.0.0"
	"ora 9.4.1"
	"ora/node_modules/chalk 5.6.2"
	"path-key 3.1.1"
	"picomatch 4.0.7"
	"restore-cursor 5.1.0"
	"safer-buffer 2.1.2"
	"shebang-command 2.0.0"
	"shebang-regex 3.0.0"
	"signal-exit 4.1.0"
	"skills 1.10.1"
	"stdin-discarder 0.3.2"
	"string-width 8.3.0"
	"strip-ansi 7.2.0"
	"tar 7.5.24"
	"tinyglobby 0.2.17"
	"which 2.0.2"
	"yallist 5.0.0"
	"yaml 2.9.1"
	"yoctocolors 2.2.0"
	"zod 4.6.7"
	"@fission-ai/openspec ${PV}"
)

_set_src_uri() {
	local dep path name version
	for dep in "${NPM_DEPS[@]}"; do
		path=${dep% *} version=${dep#* }
		name=${path##*node_modules/}
		SRC_URI+=" https://registry.npmjs.org/${name}/-/${name##*/}-${version}.tgz
			-> npm-${name//\//-}-${version}.tgz"
	done
}
_set_src_uri
unset -f _set_src_uri

S="${WORKDIR}"

LICENSE="MIT"
# Bundled dependencies
LICENSE+=" BlueOak-1.0.0 BSD ISC"
SLOT="0"
KEYWORDS="~amd64"

# git: "openspec store setup" and remote presets
RDEPEND="
	dev-vcs/git
	>=net-libs/nodejs-22.20.0[icu,ssl]
"
BDEPEND=">=net-libs/nodejs-22.20.0[icu,ssl]"

src_unpack() {
	local dep path name version
	for dep in "${NPM_DEPS[@]}"; do
		path=${dep% *} version=${dep#* }
		name=${path##*node_modules/}
		mkdir -p "node_modules/${path}" || die
		tar -xzf "${DISTDIR}/npm-${name//\//-}-${version}.tgz" \
			-C "node_modules/${path}" --strip-components=1 --no-same-owner || die
	done
}

src_compile() {
	local -x HOME="${T}" OPENSPEC_TELEMETRY=0 OPENSPEC_NO_UPDATE_CHECK=1
	local shell
	for shell in bash zsh fish; do
		node node_modules/@fission-ai/openspec/bin/openspec.js \
			completion generate "${shell}" > "${T}/openspec.${shell}" || die
	done
}

src_install() {
	insinto /usr/lib/openspec
	doins -r node_modules
	fperms +x /usr/lib/openspec/node_modules/@fission-ai/openspec/bin/openspec.js
	dosym ../lib/openspec/node_modules/@fission-ai/openspec/bin/openspec.js /usr/bin/openspec

	newbashcomp "${T}/openspec.bash" openspec
	newzshcomp "${T}/openspec.zsh" _openspec
	newfishcomp "${T}/openspec.fish" openspec.fish
}
