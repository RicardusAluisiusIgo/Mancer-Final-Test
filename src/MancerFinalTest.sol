// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title MancerFinalTest
 * @notice Final test vault for Mancer assessment.
 */
contract MancerFinalTest is Ownable {
    uint256 public lockTime;

    event Deposit(address indexed from, uint256 amount);
    event Withdrawal(address indexed to, uint256 amount, uint256 timestamp);
    event LockExtended(uint256 newLockTime);

    error FundsLocked(uint256 lockTime, uint256 currentTime);
    error InvalidTime(uint256 providedTime, uint256 minTime);
    error EmptyVault();
    error TransferFailed();

    constructor(uint256 _lockTime) Ownable(msg.sender) {
        if (_lockTime <= block.timestamp) {
            revert InvalidTime(_lockTime, block.timestamp);
        }
        lockTime = _lockTime;
    }

    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    /**
     * @notice Deposit funds into the vault.
     */
    function deposit() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    /**
     * @notice Withdraw all funds after lock time.
     */
    function withdraw() external onlyOwner {
        if (block.timestamp < lockTime) {
            revert FundsLocked(lockTime, block.timestamp);
        }

        uint256 balance = address(this).balance;
        if (balance == 0) {
            revert EmptyVault();
        }

        emit Withdrawal(msg.sender, balance, block.timestamp);

        (bool success, ) = owner().call{value: balance}("");
        if (!success) {
            revert TransferFailed();
        }
    }

    /**
     * @notice Extend the lock time.
     */
    function extendLock(uint256 _newLockTime) external onlyOwner {
        if (_newLockTime <= lockTime) {
            revert InvalidTime(_newLockTime, lockTime);
        }
        lockTime = _newLockTime;
        emit LockExtended(_newLockTime);
    }
}
