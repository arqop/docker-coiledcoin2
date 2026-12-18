# ARQOP CoiledCoin II container

This repository packages the upstream CoiledCoin II Core **32.0.1** Linux x86-64 release. It verifies the upstream SHA-256 before copying the daemon and CLI into an Ubuntu 24.04 runtime image. Upstream release: <https://git.shears.co.uk/Shears-Mining/clc2/releases/tag/v32.0.1>.

The tag is pinned because CLC2's block-33,000 consensus change is active. Do not update the image tag without checking the current mandatory release and chain rules. The image contains no wallet secrets. ARQOP's pool uses a dedicated new node wallet for its CLC2 payout address.

The `compose.yaml` is the Elias fleet sample. It publishes only CLC2 P2P TCP 8370. RPC 8371 is reachable only on the private `coiledcoin2_rpc_backend` network. Both RPC credentials are supplied through Compose secrets backed by environment variables.

The wallet uses dynamic fee estimates when available. The daemon config also sets a low
`fallbackfee=0.00001` CLC2/kvB (about 1 sat/vB), used only when the estimator lacks
enough recent transaction data. This avoids treating an empty or quiet mempool as a zero-fee
transaction while keeping the fallback close to the observed CLC2 fee rate.

The CLC2 project is MIT licensed. This image includes the upstream license at `/usr/share/doc/coiledcoin2/COPYING`.
