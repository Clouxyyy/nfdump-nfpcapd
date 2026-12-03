# Maintainer: Clouxy <888ixy888@gmail.com>
pkgname=nfdump-nfpcapd
pkgver=1.7.10
pkgrel=1
pkgdesc="nfdump built with nfpcapd, the pcap-to-NetFlow collector the Arch package omits"
arch=('x86_64')
url="https://github.com/Clouxyyy/nfdump-nfpcapd"
license=('BSD-3-Clause')
depends=('libpcap' 'zlib' 'bzip2' 'lz4' 'zstd' 'rrdtool')
makedepends=('autoconf' 'automake' 'libtool' 'pkgconf')
provides=('nfdump')
conflicts=('nfdump')
source=("$pkgname-$pkgver.tar.gz::https://github.com/phaag/nfdump/archive/v$pkgver.tar.gz")
sha256sums=('9a1bc84eb484c7383eea3b48ad2abe5b9ffe7e90aab3fda7055aa3f64be0cc29')

build() {
  cd "nfdump-$pkgver"
  ./autogen.sh
  ./configure \
    --prefix=/usr \
    --enable-nfpcapd \
    --enable-nfprofile \
    --enable-nftrack \
    --enable-sflow
  make
}

check() {
  cd "nfdump-$pkgver"
  # the whole point of this package: the collector must exist and run
  ./src/nfpcapd/nfpcapd -V
  ./src/nfdump/nfdump -V
}

package() {
  cd "nfdump-$pkgver"
  make DESTDIR="$pkgdir" install
}
