// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "remix_tests.sol";
import "remix_accounts.sol";
import "../contracts/TimeLock.sol";
import "./helpers/TimeLockActor.sol";

/// @title Unit tests for TimeLock
/// @notice Chạy bằng Remix Solidity Unit Testing plugin.
/// @dev Các test cần blockchain đi qua thời điểm unlock (rút sau hạn,
///      rút lần hai, xác nhận quyền beneficiary sau hạn, gia hạn sau hạn)
///      được ghi trong checklist thử thủ công. Plugin chỉ tùy chỉnh sender/value,
///      không cung cấp cấu hình timestamp cho test.
contract TimeLockTest {
    TimeLock private timeLock;
    TimeLockActor private actor;

    /// Mỗi test bắt đầu với trạng thái contract mới.
    function beforeEach() public {
        timeLock = new TimeLock();
        actor = new TimeLockActor();
    }

    /// #value: 1000000000000000000
    function testCreateLockStoresData() public payable {
        address beneficiary = TestsAccounts.getAccount(1);
        uint256 unlockTime = block.timestamp + 1 days;

        uint256 id = timeLock.createLock{value: msg.value}(beneficiary, unlockTime);
        TimeLock.Lock memory lockData = timeLock.getLock(id);

        Assert.equal(id, 1, "first lock id should be 1");
        Assert.equal(lockData.owner, address(this), "owner should be the caller");
        Assert.equal(lockData.beneficiary, beneficiary, "beneficiary should be stored");
        Assert.equal(lockData.amount, msg.value, "amount should be stored in wei");
        Assert.equal(lockData.unlockTime, unlockTime, "unlockTime should be stored");
        Assert.equal(lockData.withdrawn, false, "new lock should not be withdrawn");
        Assert.equal(address(timeLock).balance, msg.value, "contract should hold the ETH");
    }

    function testCreateLockRejectsZeroValue() public {
        (bool success, ) = address(timeLock).call(
            abi.encodeWithSignature(
                "createLock(address,uint256)",
                TestsAccounts.getAccount(1),
                block.timestamp + 1 days
            )
        );

        Assert.equal(success, false, "zero-value lock should revert");
    }

    /// #value: 1000000000000000000
    function testCreateLockRejectsPastUnlockTime() public payable {
        uint256 pastTime = block.timestamp == 0 ? 0 : block.timestamp - 1;
        (bool success, ) = address(timeLock).call{value: msg.value}(
            abi.encodeWithSignature(
                "createLock(address,uint256)",
                TestsAccounts.getAccount(1),
                pastTime
            )
        );

        Assert.equal(success, false, "past unlockTime should revert");
    }

    /// #value: 1000000000000000000
    function testCreateLockRejectsZeroBeneficiary() public payable {
        (bool success, ) = address(timeLock).call{value: msg.value}(
            abi.encodeWithSignature(
                "createLock(address,uint256)",
                address(0),
                block.timestamp + 1 days
            )
        );

        Assert.equal(success, false, "zero beneficiary should revert");
    }

    /// #value: 1000000000000000000
    function testCreateLockRejectsUnlockTimeBeyondMaximum() public payable {
        uint256 tooFar = block.timestamp + timeLock.MAX_LOCK_DURATION() + 1;
        (bool success, ) = address(timeLock).call{value: msg.value}(
            abi.encodeWithSignature(
                "createLock(address,uint256)",
                TestsAccounts.getAccount(1),
                tooFar
            )
        );

        Assert.equal(success, false, "unlock time beyond maximum should revert");
    }

    /// #value: 1000000000000000000
    function testWithdrawBeforeUnlockTimeReverts() public payable {
        uint256 id = timeLock.createLock{value: msg.value}(
            address(this),
            block.timestamp + 1 days
        );
        (bool success, ) = address(timeLock).call(
            abi.encodeWithSignature("withdraw(uint256)", id)
        );

        Assert.equal(success, false, "withdraw before unlockTime should revert");
    }

    /// #value: 1000000000000000000
    /// #value: 1000000000000000000
    function testOwnerCanExtendLock() public payable {
        uint256 oldUnlockTime = block.timestamp + 1 days;
        uint256 newUnlockTime = oldUnlockTime + 1 days;
        uint256 id = timeLock.createLock{value: msg.value}(
            TestsAccounts.getAccount(1),
            oldUnlockTime
        );

        timeLock.extendLock(id, newUnlockTime);
        TimeLock.Lock memory lockData = timeLock.getLock(id);

        Assert.equal(lockData.unlockTime, newUnlockTime, "unlockTime should be extended");
    }

    /// #value: 1000000000000000000
    function testExtensionBeyondMaximumReverts() public payable {
        uint256 oldUnlockTime = block.timestamp + 1 days;
        uint256 id = timeLock.createLock{value: msg.value}(
            TestsAccounts.getAccount(1),
            oldUnlockTime
        );
        uint256 tooFar = block.timestamp + timeLock.MAX_LOCK_DURATION() + 1;
        (bool success, ) = address(timeLock).call(
            abi.encodeWithSignature("extendLock(uint256,uint256)", id, tooFar)
        );

        Assert.equal(success, false, "extension beyond maximum should revert");
    }

    /// #value: 1000000000000000000
    function testInvalidOrUnauthorizedExtensionReverts() public payable {
        uint256 oldUnlockTime = block.timestamp + 1 days;
        uint256 id = actor.createLock{value: msg.value}(
            timeLock,
            TestsAccounts.getAccount(1),
            oldUnlockTime
        );

        // Rút ngắn hạn phải thất bại.
        (bool shorterSuccess, ) = address(timeLock).call(
            abi.encodeWithSignature("extendLock(uint256,uint256)", id, oldUnlockTime - 1)
        );
        // Hạn mới hợp lệ nhưng người gọi không phải owner (actor).
        (bool unauthorizedSuccess, ) = address(timeLock).call(
            abi.encodeWithSignature("extendLock(uint256,uint256)", id, oldUnlockTime + 1 days)
        );

        Assert.equal(shorterSuccess, false, "shorter extension should revert");
        Assert.equal(unauthorizedSuccess, false, "non-owner extension should revert");
    }

    /// #value: 2000000000000000000
    function testGetLocksOfReturnsOwnerAndBeneficiaryLocks() public payable {
        uint256 amountPerLock = msg.value / 2;
        address beneficiary = TestsAccounts.getAccount(1);

        uint256 firstId = timeLock.createLock{value: amountPerLock}(
            beneficiary,
            block.timestamp + 1 days
        );
        uint256 secondId = timeLock.createLock{value: amountPerLock}(
            beneficiary,
            block.timestamp + 2 days
        );
        uint256[] memory ids = timeLock.getLocksOf(address(this));
        uint256[] memory beneficiaryIds = timeLock.getLocksOf(beneficiary);

        Assert.equal(ids.length, 2, "owner should have two locks");
        Assert.equal(ids[0], firstId, "first lock id should be returned");
        Assert.equal(ids[1], secondId, "second lock id should be returned");
        Assert.equal(beneficiaryIds.length, 2, "beneficiary should have two locks");
        Assert.equal(beneficiaryIds[0], firstId, "beneficiary should see first lock");
        Assert.equal(beneficiaryIds[1], secondId, "beneficiary should see second lock");
    }
}
