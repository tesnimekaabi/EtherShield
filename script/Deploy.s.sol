// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {VulnerableVault} from "../src/VulnerableVault.sol";
import {SecureVault} from "../src/SecureVault.sol";

contract Deploy is Script {
    function run() external {
        vm.startBroadcast();
        new VulnerableVault();
        new SecureVault();
        vm.stopBroadcast();
    }
}
