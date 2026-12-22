# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=poetry
PYTHON_COMPAT=( python3_{13..14} )
inherit distutils-r1 linux-info pypi

DESCRIPTION="Command line tool to manage Nitrokey devices (nitropy)"
HOMEPAGE="https://github.com/Nitrokey/pynitrokey https://pypi.org/project/pynitrokey/"

LICENSE="|| ( Apache-2.0 MIT )"
SLOT="0"
KEYWORDS="~amd64"
IUSE="pcsc"

RDEPEND="
	>=dev-python/cffi-1.15[${PYTHON_USEDEP}]
	>=dev-python/click-8.2[${PYTHON_USEDEP}]
	<dev-python/click-9[${PYTHON_USEDEP}]
	>=dev-python/cryptography-43[${PYTHON_USEDEP}]
	<dev-python/cryptography-54[${PYTHON_USEDEP}]
	=dev-python/fido2-2*[${PYTHON_USEDEP}]
	>=dev-python/hidapi-0.14[${PYTHON_USEDEP}]
	>=dev-python/intelhex-2.3[${PYTHON_USEDEP}]
	<dev-python/intelhex-3[${PYTHON_USEDEP}]
	>=dev-python/libusb1-3[${PYTHON_USEDEP}]
	<dev-python/libusb1-4[${PYTHON_USEDEP}]
	=dev-python/nethsm-3*[${PYTHON_USEDEP}]
	=dev-python/nitrokey-0.5*[${PYTHON_USEDEP}]
	=dev-python/nkdfu-0.2*[${PYTHON_USEDEP}]
	>=dev-python/pyserial-3.5[${PYTHON_USEDEP}]
	<dev-python/pyserial-4[${PYTHON_USEDEP}]
	>=dev-python/pyusb-1.2[${PYTHON_USEDEP}]
	<dev-python/pyusb-2[${PYTHON_USEDEP}]
	>=dev-python/requests-2.16[${PYTHON_USEDEP}]
	<dev-python/requests-3[${PYTHON_USEDEP}]
	=dev-python/semver-3*[${PYTHON_USEDEP}]
	=dev-python/tlv8-0.10*[${PYTHON_USEDEP}]
	>=dev-python/tqdm-4.64[${PYTHON_USEDEP}]
	<dev-python/tqdm-5[${PYTHON_USEDEP}]
	pcsc? ( =dev-python/pyscard-2*[${PYTHON_USEDEP}] )
	app-crypt/nitrokey-udev-rules
"

# sdist ships no tests
RESTRICT="test"

CONFIG_CHECK="~HIDRAW ~USB_ACM"
