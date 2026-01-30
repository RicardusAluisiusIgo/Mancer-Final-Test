// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MancerFinalTest.sol";

contract MancerFinalTestTest is Test {
    MancerFinalTest public vault;
    address public owner;
    address public user;
    uint256 public constant LOCK_DURATION = 1 days;

    event Deposit(address indexed from, uint256 amount);
    event Withdrawal(address indexed to, uint256 amount, uint256 timestamp);
    event LockExtended(uint256 newLockTime);

    function setUp() public {
        owner = address(this);
        user = address(0xDEF);
        vault = new MancerFinalTest(block.timestamp + LOCK_DURATION);
    }

    function test_InitialState() public {
        assertEq(vault.owner(), owner);
        assertEq(vault.lockTime(), block.timestamp + LOCK_DURATION);
    }

    function test_Deposit() public {
        vm.deal(user, 5 ether);
        vm.prank(user);

        vm.expectEmit(true, false, false, true);
        emit Deposit(user, 3 ether);

        vault.deposit{value: 3 ether}();
        assertEq(address(vault).balance, 3 ether);
    }

    function test_Withdraw_Locked() public {
        vault.deposit{value: 1 ether}();

        vm.expectRevert(
            abi.encodeWithSelector(
                MancerFinalTest.FundsLocked.selector,
                vault.lockTime(),
                block.timestamp
            )
        );
        vault.withdraw();
    }

    function test_Withdraw_NotOwner() public {
        vault.deposit{value: 1 ether}();
        vm.warp(vault.lockTime() + 1);

        vm.prank(user);
        vm.expectRevert(); // OwnableUnauthorizedAccount
        vault.withdraw();
    }

    function test_Withdraw_Success() public {
        vault.deposit{value: 1 ether}();
        vm.warp(vault.lockTime() + 1);

        uint256 preBalance = address(this).balance;

        vm.expectEmit(true, false, false, true);
        emit Withdrawal(address(this), 1 ether, block.timestamp);

        vault.withdraw();

        assertEq(address(vault).balance, 0);
        assertEq(address(this).balance, preBalance + 1 ether);
    }

    function test_ExtendLock() public {
        uint256 newTime = vault.lockTime() + 2 days;

        vm.expectEmit(false, false, false, true);
        emit LockExtended(newTime);

        vault.extendLock(newTime);
        assertEq(vault.lockTime(), newTime);
    }

    function test_ExtendLock_Invalid() public {
        uint256 invalidTime = vault.lockTime() - 1;

        vm.expectRevert(
            abi.encodeWithSelector(
                MancerFinalTest.InvalidTime.selector,
                invalidTime,
                vault.lockTime()
            )
        );
        vault.extendLock(invalidTime);
    }
}
