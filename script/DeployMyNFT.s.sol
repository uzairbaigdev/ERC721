// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {MyNFT} from "../src/MyNFT.sol";

contract DeployMyNFT is Script {
    function run() external returns (MyNFT nft) {
        vm.startBroadcast();
        nft = new MyNFT();
        vm.stopBroadcast();
    }
}
