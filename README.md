# MyNFT — ERC-721 NFT Collection

A fixed-collection ERC-721 smart contract built with Solidity, Foundry, and OpenZeppelin Contracts.

## Features

- Collection name: `MyNFT`
- Collection symbol: `MNFT`
- Sequential token IDs starting at `0`
- Owner-only `safeMint(address,string)` with safe receiver checks
- Per-token metadata URI returned by `tokenURI(tokenId)`
- Standard ERC-721 ownership, transfers, per-token approvals, and operator approvals from OpenZeppelin

Each mint requires a non-empty metadata URI. The contract stores the URI string; metadata JSON and image files must be hosted separately, for example on IPFS. The URI cannot be changed after minting. The collection owner is the deployer and controls minting.

## Dependencies

OpenZeppelin Contracts v5.4.0 and `forge-std` v1.18.0 are pinned as Git submodules. After cloning, initialize them with:

```sh
git submodule update --init --recursive
```

## Build and test

```sh
forge fmt --check
forge build
forge test
forge lint
```

## Deploy locally

Start a local chain in one terminal:

```sh
anvil
```

Deploy in another terminal using an Anvil development account key (never use a real wallet key for local testing):

```sh
forge script script/DeployMyNFT.s.sol:DeployMyNFT --rpc-url http://127.0.0.1:8545 --private-key <ANVIL_PRIVATE_KEY> --broadcast
```

The script output includes the deployed contract address. To mint an NFT with an IPFS metadata URI:

```sh
cast send <NFT_ADDRESS> "safeMint(address,string)" <RECIPIENT_ADDRESS> "ipfs://<METADATA_CID>/metadata.json" --rpc-url http://127.0.0.1:8545 --private-key <ANVIL_PRIVATE_KEY>
```

To inspect ownership and metadata:

```sh
cast call <NFT_ADDRESS> "ownerOf(uint256)(address)" 0 --rpc-url http://127.0.0.1:8545
cast call <NFT_ADDRESS> "tokenURI(uint256)(string)" 0 --rpc-url http://127.0.0.1:8545
```

## CI

GitHub Actions checks formatting, compilation, and the Foundry test suite on pushes and pull requests.
