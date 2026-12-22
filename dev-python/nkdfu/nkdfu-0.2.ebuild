# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=flit
PYTHON_COMPAT=( python3_{13..14} )
inherit distutils-r1 pypi

DESCRIPTION="DFU tool for updating Nitrokeys' firmware"
HOMEPAGE="https://github.com/Nitrokey/nkdfu https://pypi.org/project/nkdfu/"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"

PATCHES=(
	# flit_core 4 dropped the legacy [tool.flit.metadata] table
	"${FILESDIR}"/${P}-flit-project-table.patch
)

RDEPEND="
	dev-python/fire[${PYTHON_USEDEP}]
	dev-python/intelhex[${PYTHON_USEDEP}]
	dev-python/libusb1[${PYTHON_USEDEP}]
	dev-python/tqdm[${PYTHON_USEDEP}]
"
