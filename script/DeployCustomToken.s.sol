// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {ChainWatchCustomERC20} from "../src/ChainWatchCustomERC20.sol";

// Contract address that will be controlled by your NestJS BE
address constant SERVICE_WALLET = 0x047012d0BEed73E5efA757274d327915cD1522f8;

contract DeployCustomTokenScript is Script {
    
    function run() public returns (ChainWatchCustomERC20 myToken) {
        // Start broadcasting transactions using the deployer's private key
        vm.startBroadcast();

        // Deploy the contract, setting the SERVICE_WALLET as the owner with mint rights
        myToken = new ChainWatchCustomERC20(SERVICE_WALLET);
        vm.stopBroadcast();
    }
}
