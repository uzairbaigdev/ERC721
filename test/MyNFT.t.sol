// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ERC721Holder} from "@openzeppelin/contracts/token/ERC721/utils/ERC721Holder.sol";
import {MyNFT} from "../src/MyNFT.sol";

contract MyNFTTest is Test {
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
    MyNFT private nft;
    address private alice;
    address private bob;
    address private spender;
    string private constant TOKEN_URI = "ipfs://bafybeigdyrzt/metadata.json";

    function setUp() public {
        nft = new MyNFT();
        alice = makeAddr("alice");
        bob = makeAddr("bob");
        spender = makeAddr("spender");
    }

    function test_MintEmitsTransferEvent() public {
        vm.expectEmit(true, true, true, true, address(nft));
        emit Transfer(address(0), alice, 0);

        nft.safeMint(alice, TOKEN_URI);
    }

    function test_ApproveEmitsApprovalEvent() public {
        uint256 tokenId = nft.safeMint(alice, TOKEN_URI);
        vm.expectEmit(true, true, true, true, address(nft));
        emit Approval(alice, spender, tokenId);

        vm.prank(alice);
        nft.approve(spender, tokenId);
    }

    function test_SetApprovalForAllEmitsEvent() public {
        vm.expectEmit(true, true, false, true, address(nft));
        emit ApprovalForAll(alice, spender, true);

        vm.prank(alice);
        nft.setApprovalForAll(spender, true);
    }

    function testFuzz_MintsSequentialUniqueTokenIds(uint8 count) public {
        count = uint8(bound(count, 1, 32));

        for (uint256 expectedId; expectedId < count; ++expectedId) {
            uint256 tokenId = nft.safeMint(alice, TOKEN_URI);
            assertEq(tokenId, expectedId);
            assertEq(nft.ownerOf(tokenId), alice);
        }

        assertEq(nft.nextTokenId(), count);
        assertEq(nft.balanceOf(alice), count);
    }

    function test_CollectionNameAndSymbol() public view {
        assertEq(nft.name(), "MyNFT");
        assertEq(nft.symbol(), "MNFT");
    }

    function test_ConstructorSetsDeployerAsOwner() public view {
        assertEq(nft.owner(), address(this));
    }

    function test_OwnerCanSafeMintAndAssignsOwnership() public {
        uint256 tokenId = nft.safeMint(alice, TOKEN_URI);
        assertEq(tokenId, 0);
        assertEq(nft.ownerOf(tokenId), alice);
        assertEq(nft.balanceOf(alice), 1);
    }

    function test_AssignsSequentialIdsAndUpdatesNextTokenId() public {
        uint256 firstTokenId = nft.safeMint(alice, TOKEN_URI);
        uint256 secondTokenId = nft.safeMint(bob, TOKEN_URI);

        assertEq(firstTokenId, 0);
        assertEq(secondTokenId, 1);
        assertEq(nft.nextTokenId(), 2);
        assertEq(nft.ownerOf(firstTokenId), alice);
        assertEq(nft.ownerOf(secondTokenId), bob);
    }

    function test_TransferUpdatesOwnershipAndBalances() public {
        uint256 tokenId = nft.safeMint(alice, TOKEN_URI);
        vm.prank(alice);
        nft.transferFrom(alice, bob, tokenId);

        assertEq(nft.ownerOf(tokenId), bob);
        assertEq(nft.balanceOf(alice), 0);
        assertEq(nft.balanceOf(bob), 1);
    }

    function test_ApprovedAddressCanTransferToken() public {
        uint256 tokenId = nft.safeMint(alice, TOKEN_URI);
        vm.prank(alice);
        nft.approve(spender, tokenId);

        assertEq(nft.getApproved(tokenId), spender);

        vm.prank(spender);
        nft.transferFrom(alice, bob, tokenId);

        assertEq(nft.ownerOf(tokenId), bob);
        assertEq(nft.getApproved(tokenId), address(0));
    }

    function test_OperatorCanTransferAfterApprovalForAll() public {
        uint256 tokenId = nft.safeMint(alice, TOKEN_URI);
        vm.prank(alice);
        nft.setApprovalForAll(spender, true);

        assertTrue(nft.isApprovedForAll(alice, spender));

        vm.prank(spender);
        nft.transferFrom(alice, bob, tokenId);
        assertEq(nft.ownerOf(tokenId), bob);
    }

    function test_SafeTransferAcceptsERC721Receiver() public {
        TestERC721Receiver receiver = new TestERC721Receiver();
        uint256 tokenId = nft.safeMint(alice, TOKEN_URI);

        vm.prank(alice);
        nft.safeTransferFrom(alice, address(receiver), tokenId);

        assertEq(nft.ownerOf(tokenId), address(receiver));
    }

    function test_SafeTransferRevertsForNonReceiverContract() public {
        NonERC721Receiver receiver = new NonERC721Receiver();
        uint256 tokenId = nft.safeMint(alice, TOKEN_URI);

        vm.expectRevert();
        vm.prank(alice);
        nft.safeTransferFrom(alice, address(receiver), tokenId);

        assertEq(nft.ownerOf(tokenId), alice);
    }

    function test_RevertWhenUnapprovedAddressTransfers() public {
        uint256 tokenId = nft.safeMint(alice, TOKEN_URI);

        vm.expectRevert();
        vm.prank(spender);
        nft.transferFrom(alice, bob, tokenId);

        assertEq(nft.ownerOf(tokenId), alice);
    }

    function test_TokenURIReturnsMintedMetadataURI() public {
        string memory metadataURI = "ipfs://bafybeigdyrzt/nft-0.json";
        uint256 tokenId = nft.safeMint(alice, metadataURI);

        assertEq(nft.tokenURI(tokenId), metadataURI);
    }

    function test_TokenURIRemainsAttachedAfterTransfer() public {
        uint256 tokenId = nft.safeMint(alice, TOKEN_URI);

        vm.prank(alice);
        nft.transferFrom(alice, bob, tokenId);

        assertEq(nft.tokenURI(tokenId), TOKEN_URI);
    }

    function test_RevertWhenMintingWithEmptyMetadataURI() public {
        vm.expectRevert(MyNFT.EmptyTokenURI.selector);
        nft.safeMint(alice, "");
    }

    function test_RevertWhenQueryingURIForNonexistentToken() public {
        vm.expectRevert();
        nft.tokenURI(999);
    }

    function test_RevertWhenNonOwnerMints() public {
        vm.expectRevert();
        vm.prank(alice);
        nft.safeMint(alice, TOKEN_URI);
    }

    function test_RevertWhenQueryingNonexistentToken() public {
        vm.expectRevert();
        nft.ownerOf(42);
    }

    function test_SafeMintAcceptsERC721Receiver() public {
        TestERC721Receiver receiver = new TestERC721Receiver();
        uint256 tokenId = nft.safeMint(address(receiver), TOKEN_URI);
        assertEq(nft.ownerOf(tokenId), address(receiver));
    }

    function test_RevertWhenSafeMintingToNonReceiverContract() public {
        NonERC721Receiver receiver = new NonERC721Receiver();
        vm.expectRevert();
        nft.safeMint(address(receiver), TOKEN_URI);
    }
}

contract NonERC721Receiver {}

contract TestERC721Receiver is ERC721Holder {}

