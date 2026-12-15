// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title MyNFT
/// @notice ERC-721 collection with owner-authorized minting and per-token metadata URIs.
contract MyNFT is ERC721, Ownable {
    /// @notice ID assigned to the next NFT; token IDs start at zero.
    uint256 public nextTokenId;

    mapping(uint256 tokenId => string uri) private _tokenURIs;

    error EmptyTokenURI();

    constructor() ERC721("MyNFT", "MNFT") Ownable(msg.sender) {}

    /// @notice Safely mints the next sequential token ID with its metadata URI.
    /// @dev Only the collection owner may mint. The URI is fixed when minted.
    function safeMint(address to, string calldata uri) external onlyOwner returns (uint256 tokenId) {
        if (bytes(uri).length == 0) revert EmptyTokenURI();

        tokenId = nextTokenId++;
        _tokenURIs[tokenId] = uri;
        _safeMint(to, tokenId);
    }

    /// @inheritdoc ERC721
    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        ownerOf(tokenId);
        return _tokenURIs[tokenId];
    }
}
