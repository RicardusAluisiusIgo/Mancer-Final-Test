// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/MancerFinalTest.sol";

contract DeployMancerFinalTest is Script {
    function run() external {
        // Set default lock time (e.g., 30 days or as per Requirement)
        // Here setting to 1 hour for testing ease if needed, or keeping it short.
        uint256 lockTime = block.timestamp + 1 hours;

        vm.startBroadcast();

        MancerFinalTest vault = new MancerFinalTest(lockTime);
        console.log("MancerFinalTest deployed at:", address(vault));
        console.log("Lock timestamp:", lockTime);

        vm.stopBroadcast();
    }
}
