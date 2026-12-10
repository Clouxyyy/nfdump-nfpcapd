# nfdump-nfpcapd

[![build](https://github.com/Clouxyyy/nfdump-nfpcapd/actions/workflows/build.yml/badge.svg)](https://github.com/Clouxyyy/nfdump-nfpcapd/actions/workflows/build.yml)
[![AUR](https://img.shields.io/aur/version/nfdump-nfpcapd?label=AUR)](https://aur.archlinux.org/packages/nfdump-nfpcapd)

`nfdump` built with **`nfpcapd`**, the pcap-to-NetFlow collector that Arch's
`nfdump` package does not ship.

## Why this exists

`nfpcapd` reads a pcap file (or live interface) and writes `nfcapd.*` flow files,
exactly like a live collector. It is the standard way to turn a capture into
NetFlow statistics offline. Upstream only builds it when `configure` is given
`--enable-nfpcapd` (default: `no`), and neither the official Arch package nor the
AUR `nfdump` PKGBUILD passes that flag.

Verified on Arch/EndeavourOS with `nfdump 1.7.10-1`:

```console
$ pacman -Ql nfdump | grep -c nfpcapd
0
$ nfdump -V
nfdump: Version: 1.7.10-release options: LZ4 ZSTD BZIP2
```

So after a normal install you get `nfdump`, `nfcapd`, `sfcapd`, ... but no
`nfpcapd`. This package is the same upstream release, same version, built with
the collector enabled. Nothing else changes.

## Install

### Pacman repository (no AUR account needed)

A self-hosted `pacman` repository is published to GitHub Pages by CI:

```bash
sudo tee /etc/pacman.d/nfdump-nfpcapd.conf >/dev/null <<'EOF'
[nfdump-nfpcapd]
SigLevel = Optional TrustAll
Server = https://clouxyyy.github.io/nfdump-nfpcapd/$arch
EOF

sudo sed -i '/nfdump-nfpcapd.conf/d' /etc/pacman.conf
echo 'Include = /etc/pacman.d/nfdump-nfpcapd.conf' | sudo tee -a /etc/pacman.conf >/dev/null

sudo pacman -Sy nfdump-nfpcapd
```

> This package replaces `nfdump` (see below). Remove the stock package first if
> pacman complains: `sudo pacman -Rdd nfdump && sudo pacman -Sy nfdump-nfpcapd`.

### AUR

Available once AUR registration reopens (it is currently paused upstream):

```bash
yay -S nfdump-nfpcapd      # or: paru -S nfdump-nfpcapd
```

### Prebuilt package (GitHub Releases)

Every tagged release ships an `x86_64` package built in CI:

```bash
# grab the latest .pkg.tar.zst from the Releases page, then:
sudo pacman -U nfdump-nfpcapd-<version>-x86_64.pkg.tar.zst
```

### Build from source

```bash
git clone https://github.com/Clouxyyy/nfdump-nfpcapd
cd nfdump-nfpcapd
makepkg -si
```

### Rootless, no package manager changes

If you do not want to replace the distro `nfdump`, build into a private prefix:

```bash
./install.sh                 # -> ./prefix/nfdump/bin/nfpcapd
./prefix/nfdump/bin/nfpcapd -V
```

`install.sh` needs no root and touches nothing outside this folder. Point your
tooling at `prefix/nfdump/bin` (or add it to `PATH`).

## What the package replaces

The package installs the full `nfdump` toolset (`nfdump`, `nfcapd`, `sfcapd`,
`nfpcapd`, `nfprofile`, `nftrack`, `nfanon`, `nfexpire`, `nfreplay`,
`geolookup`, `torlookup`) plus `libnfdump`/`libnffile`, and declares
`provides=('nfdump')` and `conflicts=('nfdump')`.

That is deliberate: `nfpcapd` links `libnffile-<version>.so`, which is owned by
the `nfdump` package. Installing the collector on its own would either collide
on that library or need a private copy and a wrapper. Replacing `nfdump` with
the same upstream version keeps one coherent set of binaries and libraries.

If you need stock `nfdump` untouched, use the rootless `install.sh` path above
instead.

## Usage

Offline: pcap to NetFlow, one file per hour

```bash
nfpcapd -r capture.pcap -w flows/ -t 3600
nfdump -r flows/nfcapd.202603140600 -o "fmt:%ts %pr %sa:%sp -> %da:%dp %pkt %byt"
```

Live capture on an interface

```bash
sudo nfpcapd -i eth0 -w /var/flows -t 300
```

`nfpcapd -h` lists the rest (`-e` flow expiry, `-s` snaplen, `-z` compression,
`-S` sub-directory layout, ...).

## Requirements

Runtime: `libpcap`, `zlib`, `bzip2`, `lz4`, `zstd`, `rrdtool`
(`nfprofile`/`nftrack` link `librrd`).

Build: `base-devel`, `autoconf`, `automake`, `libtool`, `pkgconf`.

## Update / uninstall

```bash
yay -Syu                       # or makepkg -si after bumping pkgver
sudo pacman -R nfdump-nfpcapd
sudo pacman -S nfdump          # optional: restore the stock package
```

## Repository layout

```
.
├── PKGBUILD          # AUR-compatible, builds with --enable-nfpcapd
├── .SRCINFO          # generated: makepkg --printsrcinfo
├── install.sh        # rootless local-prefix build
├── LICENSE           # BSD-3-Clause (upstream)
└── .github/workflows/build.yml
```

## CI

On every push and pull request the workflow builds the package inside
`archlinux:base-devel`, runs the `check()` smoke test and installs the result.
On a `v*` tag it also publishes the `.pkg.tar.zst` and `.SRCINFO` to GitHub
Releases.

Optional AUR publishing: set the repository variable `PUBLISH_AUR=true` and the
secrets `AUR_USERNAME`, `AUR_EMAIL`, `AUR_SSH_PRIVATE_KEY`. The `aur` job then
pushes `PKGBUILD` and `.SRCINFO` to the AUR on each tag.

## License

nfdump is BSD-3-Clause (Copyright (c) 2016, Peter Haag). See [LICENSE](LICENSE).
