# Third-party software

## RigStarPi OS image

The image is built from Debian 13 ("Trixie", arm64) and the Raspberry Pi archive. Each release lists every
installed package and its exact version in `rigstar-pi-<version>-release.packages.txt`, next to the image.

- **Package licences** are inside the image, in `/usr/share/doc/<package>/copyright`.
- **GPL and LGPL software** in the image includes the Linux kernel (GPL-2.0), BlueZ (GPL-2.0-or-later),
  systemd and udev (LGPL-2.1-or-later, parts GPL-2.0), the GNU C library (LGPL-2.1-or-later), GNU coreutils,
  bash, tar, sed, grep and findutils (GPL-3.0-or-later), util-linux (GPL-2.0 and others), e2fsprogs, kmod,
  rsync and i2c-tools. The packages list is the complete record.
- **Firmware blobs**: `raspi-firmware` (the Raspberry Pi boot firmware) and `bluez-firmware` (the Bluetooth
  controller firmware) are redistributable binary firmware under their vendors' licences, in their `copyright`
  files.
- **D-Bus**: `rigstard` uses `libdbus-1` as a shared library, under the Academic Free License 2.1 (D-Bus is
  dual-licensed AFL-2.1 or GPL-2.0-or-later).
- **The bridge daemon `rigstard`** is RigStar's own software (see [LICENSE.md](LICENSE.md)). It includes
  open-source Rust libraries under the MIT, Apache-2.0, Unlicense and Unicode-3.0 licences; their notices are
  in each release's `rigstar-pi-<version>-rust-notices.txt`.

Source code for the GPL and LGPL packages: see [SOURCE-OFFER.md](SOURCE-OFFER.md).

## RigStarESP firmware

The firmware is built with Espressif's ESP-IDF (Apache-2.0) and its components, and open-source Rust libraries
(MIT, Apache-2.0 and compatible licences). Each release's `rigstar-esp-<version>-notices.txt` holds the full
list and licence texts.
