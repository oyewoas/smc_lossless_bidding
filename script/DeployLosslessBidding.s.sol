// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {LosslessBidding} from "../src/LosslessBidding.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";

contract DeployLosslessBidding is Script {
    LosslessBidding public losslessBidding;

    function setUp() public {}

    function run() public returns (LosslessBidding) {
        vm.startBroadcast();
        address mostRecentlyDeployedToken = 0xF73eb8f0b938D9c17aB726FDda632EDD43Ef640E;
        uint256 auctionDuration = 100;
        uint256 auctionStartTime = block.timestamp + 100;
        uint256 auctionEndTime = block.timestamp + 200;
        uint256 bonusPercentage = 10;

        losslessBidding = new LosslessBidding(
            auctionDuration,
            auctionStartTime,
            auctionEndTime,
            bonusPercentage,
            mostRecentlyDeployedToken
        );

        vm.stopBroadcast();
        return losslessBidding;
    }
}
