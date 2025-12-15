// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {cStake} from "../src/cStake.sol";

contract DeploycStake is Script {
    function run() external returns (cStake) {
        // For local/test deployments, use a mock cKES address or hardcoded test token
        // In production, replace with actual cKES token address on Celo
        address cKES = 0x1234567890123456789012345678901234567890; // Placeholder - replace with real cKES address
        uint256 rewardRate = 1e18; // 1 cKES per second for the pool (adjust as needed)

        vm.startBroadcast();
        cStake stake = new cStake(cKES, rewardRate);
        vm.stopBroadcast();

        return stake;
    }
}