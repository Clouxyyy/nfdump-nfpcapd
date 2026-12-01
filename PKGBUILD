# Maintainer: CIF26 probset
pkgname=nfdump-nfpcapd
pkgver=1.7.10
pkgrel=1
pkgdesc="Netflow tools (nfdump/nfcapd) built with nfpcapd, the pcap-to-netflow collector"
arch=('x86_64')
url="https://github.com/phaag/nfdump"
license=('BSD')
depends=('libpcap' 'zlib' 'bzip2' 'lz4' 'zstd')
makedepends=('autoconf' 'automake' 'libtool' 'bison' 'flex')
provides=('nfdump')
conflicts=('nfdump')
source=("$pkgname-$pkgver.tar.gz::https://github.com/phaag/nfdump/archive/v$pkgver.tar.gz")
sha256sums=('SKIP')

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

package() {
  cd "nfdump-$pkgver"
  make DESTDIR="$pkgdir" install
}
