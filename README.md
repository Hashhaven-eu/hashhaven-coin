# HashHaven Coin (HHV)

**100% Fair-Launch, Non-Custodial GPU Proof-of-Work Cryptocurrency (KawPoW)**

Launched on **20 December 2026** with **0% premine, 0% ICO, and 0% dev tax**.

## Coin Specifications

| Parameter | Value |
|---|---|
| **Name** | HashHaven Coin |
| **Ticker** | `HHV` |
| **Algorithm** | **KawPoW** (GPU-only, ASIC-resistant — active from Block 1) |
| **Max Supply** | `210,000,000 HHV` |
| **Block Reward** | `100 HHV` (halving every `1,050,000` blocks ≈ 2 years) |
| **Premine / Dev Fee** | **0%** (100% Fair Launch) |
| **Block Time** | `60 seconds` |
| **Difficulty Adjustment** | **DarkGravityWave v3 (DGWv3)** every block (from Block 1) |
| **Address Prefix** | `H...` (`PUBKEY_ADDRESS = 40`) |
| **P2P Port / RPC Port** | `18767` / `18766` |
| **Network Magic** | `0x48 0x48 0x56 0x4E` (`HHVN`) |
| **Genesis Hash** | `0000001fe2da24ca3e662ca4ba63daf6d74fa261496ee1b7ad5136ab4af33c21` |
| **Genesis Merkle Root** | `eda0f8e71770d4eb39f8d6d4ce55fc2a96e6b1b1d8bd9a084fee652cb2fea086` |
| **Genesis Nonce** | `7481612` (`nTime = 1797745200`) |

## Official Seed Nodes & Mining Pool

- **Live Block Explorer:** [https://hashhaven.eu/explorer/hhv](https://hashhaven.eu/explorer/hhv) (JSON API: `https://hashhaven.eu/explorer/hhv/api/summary`)
- **Public P2P Seed:** `addnode=hashhaven.eu:18767`
- **Official 100% Non-Custodial Pool:** [https://hashhaven.eu](https://hashhaven.eu)
  - **SOLO (99/1 direct coinbase split):** `stratum+tcp://hashhaven.eu:6602`
  - **cbPPLNS (99/1 direct coinbase split):** `stratum+tcp://hashhaven.eu:6604`
  - **Compatible GPU Miners:** Rigel, lolMiner, WildRig-Multi, SRBMiner-MULTI, T-Rex, TeamRedMiner, HashHaven OS, HiveOS

## Download

Official full-node builds are published on [GitHub Releases](https://github.com/Hashhaven-eu/hashhaven-coin/releases).

| Platform | Archive | Contents |
|---|---|---|
| Linux x86_64 | `hashhaven-<version>-linux-x86_64.tar.gz` | `hashhavend`, `hashhaven-cli`, `hashhaven-qt` (when the GUI build succeeds), `hashhaven-tx` |
| Windows x64 | `hashhaven-<version>-win64.zip` | `hashhavend.exe`, `hashhaven-cli.exe`, `hashhaven-qt.exe` (when the GUI build succeeds), `hashhaven-tx.exe` |

Each release also includes `SHA256SUMS`. Verify a download before running it:

```bash
sha256sum -c SHA256SUMS
```

The v1.0.0 Linux tarball was dynamically linked against Boost 1.71, OpenSSL 1.1, and Berkeley DB 5.3, so it does not start on current distributions without those libraries. Current release builds are produced with the in-tree `depends` system and static third-party libraries.

### Linux

```bash
tar -xzf hashhaven-<version>-linux-x86_64.tar.gz
./hashhavend --version
./hashhavend -daemon
./hashhaven-cli getblockchaininfo
./hashhaven-qt   # optional GUI wallet
```

The Linux GUI wallet uses the system X11/XCB libraries. On Debian/Ubuntu install `libxcb1`, `libxkbcommon0`, `libxkbcommon-x11-0`, `libfontconfig1`, and `libfreetype6` if they are not already present.

### Windows

Extract `hashhaven-<version>-win64.zip`, then run:

```bat
hashhavend.exe --version
hashhaven-qt.exe
```

To join the network if DNS seeding is unavailable:

```
addnode=hashhaven.eu:18767
```

## Build from source

Release binaries are produced with the `depends` cross-compile system (the same approach used for Windows). GCC 11 is recommended on Ubuntu 24.04 so the pinned Boost/Qt/OpenSSL versions still compile.

### Linux x86_64

```bash
sudo apt-get update
sudo apt-get install -y build-essential libtool autotools-dev automake pkg-config \
  bsdmainutils curl git python3 python-is-python3 bison gcc-11 g++-11

./contrib/release/build-release.sh linux
./contrib/release/package-release.sh linux
```

Artifacts are written to `release/`.

A quicker developer build against system libraries is also possible; see [doc/build-ubuntu.md](doc/build-ubuntu.md). That path needs matching Boost, OpenSSL 1.1, and Berkeley DB development packages.

### Windows x64 (cross-compile from Ubuntu)

```bash
sudo apt-get update
sudo apt-get install -y build-essential libtool autotools-dev automake pkg-config \
  bsdmainutils curl git python3 python-is-python3 bison zip \
  g++-mingw-w64-x86-64 mingw-w64-x86-64-dev
sudo update-alternatives --set x86_64-w64-mingw32-gcc /usr/bin/x86_64-w64-mingw32-gcc-posix
sudo update-alternatives --set x86_64-w64-mingw32-g++ /usr/bin/x86_64-w64-mingw32-g++-posix

./contrib/release/build-release.sh windows
./contrib/release/package-release.sh windows
```

Set `WITH_GUI=0` to build only the daemon, CLI, and transaction utility.

GitHub Actions builds both targets on pull requests and on `v*` tags. Tag builds upload the archives and `SHA256SUMS` to the GitHub Release.
