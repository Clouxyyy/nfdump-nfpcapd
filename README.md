# nsm-toolchain

Helper to provide the NSM binaries the CIF26 `silent-sync` forensics challenge
needs on EndeavourOS/Arch, where the distro packages fall short.

## Why this exists

`nfpcapd` (the pcap -> NetFlow collector used to build `2_statistics/`) is not
built by the Arch `nfdump` package nor by the AUR PKGBUILD. Upstream only
compiles it when `configure` is passed `--enable-nfpcapd` (default: `no`).

Verified on this machine:

```
$ pacman -Q nfdump
nfdump 1.7.10-1
$ pacman -Ql nfdump | grep -c nfpcapd
0
```

## Quick start (no root)

```bash
./install.sh
```

Builds nfdump v1.7.10 with nfpcapd into `prefix/nfdump/`. The challenge
`build.sh` searches `../nsm-toolchain/prefix/nfdump/bin` automatically.

## System package (optional, needs root)

```bash
cd PKGBUILD-dir && makepkg -si     # PKGBUILD is in this folder
```

Provides `nfdump` + `nfpcapd` in `/usr/bin`; conflicts with stock `nfdump`.

## Other tools

| Tool | Source | Needed for |
|---|---|---|
| `suricata` | AUR (`yay -S suricata`) | `1_alerts/` |
| `zeek` | AUR (`yay -S zeek`, 30-60 min build) | `3_sessions/` |
| `nfpcapd` | this folder | `2_statistics/` |
| `editcap` | `wireshark-cli` (repo) | `4_packets/` |
| `mke2fs`/`debugfs` | `e2fsprogs` (repo) | `0_host_triage/` |
| `pycryptodome` | `python-pycryptodome` (repo) | payload encryption |

If `suricata`/`zeek` are absent the generator still writes deterministic
`eve.json` and `dns.log`/`conn.log` so the bundle keeps all four pillars, but a
real run is preferred before release.

## Verify

```bash
prefix/nfdump/bin/nfpcapd -V
prefix/nfdump/bin/nfpcapd -r master.pcap -w out -t 3600
prefix/nfdump/bin/nfdump -r out/nfcapd.<ts> -o "fmt:%ts %pr %sa:%sp -> %da:%dp %pkt %byt"
```

## Layout

```
nsm-toolchain/
├── PKGBUILD
├── install.sh
├── prefix/nfdump/     # built binaries (gitignored)
└── src/nfdump/        # cloned source (gitignored)
```
