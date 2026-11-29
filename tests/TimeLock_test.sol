// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "remix_tests.sol";
import "remix_accounts.sol";
import "../contracts/TimeLock.sol";
import "./helpers/TimeLockActor.sol";

/// @title Unit tests for TimeLock
/// @notice Chạy bằng Remix Solidity Unit Testing plugin.
/// @dev Các test cần blockchain đi qua thời điểm unlock (rút sau hạn,
///      rút lần hai, gia hạn sau hạn, timeLeft về 0) được thử thủ công
///      trên Remix VM. Plugin chỉ tùy chỉnh sender/value, không tua được thời gian.
///
///      Các test revert kiểm tra ĐÚNG thông báo lỗi của require (qua _expectRevert),
///      không chỉ kiểm tra success == false. Nếu chỉ kiểm tra "có revert" thì test
///      có thể pass nhầm khi giao dịch revert vì một lý do khác.
contract TimeLockTest {
    TimeLock private timeLock;
    TimeLockActor private actor;

    /// Mỗi test bắt đầu với trạng thái contract mới.
    function beforeEach() public {
        timeLock = new TimeLock();
        actor = new TimeLockActor();
    }

    // ------------------------------------------------------------------
    // Helper
    // ------------------------------------------------------------------

    /// @dev Gọi timeLock với callData (kèm value wei), yêu cầu giao dịch revert
    ///      và thông báo lỗi trùng với expectedReason.
    function _expectRevert(bytes memory callData, uint256 value, string memory expectedReason) internal {
        (bool success, bytes memory returnData) = address(timeLock).call{value: value}(callData);
        Assert.equal(success, false, string.concat("should revert: ", expectedReason));
        Assert.equal(_revertReason(returnData), expectedReason, "wrong revert reason");
    }

    /// @dev Dữ liệu revert của require("...") có dạng: selector Error(string) (4 byte)
    ///      + chuỗi đã ABI-encode. Bỏ 4 byte đầu rồi decode ra chuỗi thông báo.
    function _revertReason(bytes memory returnData) internal pure returns (string memory) {
        if (returnData.length < 68) {
            return ""; // revert không kèm thông báo
        }
        bytes memory encoded = new bytes(returnData.length - 4);
        for (uint256 i = 0; i < encoded.length; i++) {
            encoded[i] = returnData[i + 4];
        }
        return abi.decode(encoded, (string));
    }

    // ------------------------------------------------------------------
    // createLock
    // ------------------------------------------------------------------

    /// TC #1: tạo khóa hợp lệ lưu đúng dữ liệu.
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

    /// TC #2: msg.value = 0 phải revert.
    function testCreateLockRejectsZeroValue() public {
        _expectRevert(
            abi.encodeWithSignature("createLock(address,uint256)", TestsAccounts.getAccount(1), block.timestamp + 1 days),
            0,
            "TimeLock: amount must be > 0"
        );
    }

    /// TC #3: unlockTime không ở tương lai (bằng thời điểm hiện tại) phải revert.
    /// #value: 1000000000000000000
    function testCreateLockRejectsPastUnlockTime() public payable {
        _expectRevert(
            abi.encodeWithSignature("createLock(address,uint256)", TestsAccounts.getAccount(1), block.timestamp),
            msg.value,
            "TimeLock: unlock time must be in the future"
        );
    }

    /// TC #4: beneficiary là địa chỉ 0 phải revert.
    /// #value: 1000000000000000000
    function testCreateLockRejectsZeroBeneficiary() public payable {
        _expectRevert(
            abi.encodeWithSignature("createLock(address,uint256)", address(0), block.timestamp + 1 days),
            msg.value,
            "TimeLock: beneficiary is zero address"
        );
    }

    /// TC #13: unlockTime quá 10 năm phải revert (vd nhập nhầm mili-giây).
    /// #value: 1000000000000000000
    function testCreateLockRejectsUnlockTimeBeyondMaximum() public payable {
        uint256 tooFar = block.timestamp + timeLock.MAX_LOCK_DURATION() + 1;
        _expectRevert(
            abi.encodeWithSignature("createLock(address,uint256)", TestsAccounts.getAccount(1), tooFar),
            msg.value,
            "TimeLock: unlock time too far"
        );
    }

    // ------------------------------------------------------------------
    // withdraw
    // ------------------------------------------------------------------

    /// TC #5: beneficiary rút trước unlockTime phải revert "still locked".
    /// #value: 1000000000000000000
    /// @dev Beneficiary là chính contract test, nên lỗi đúng phải là do thời gian.
    function testWithdrawBeforeUnlockTimeReverts() public payable {
        uint256 id = timeLock.createLock{value: msg.value}(address(this), block.timestamp + 1 days);
        _expectRevert(abi.encodeWithSignature("withdraw(uint256)", id), 0, "TimeLock: still locked");
    }

    /// TC #6: người không phải beneficiary gọi withdraw phải revert.
    /// #value: 1000000000000000000
    /// @dev Contract kiểm tra quyền beneficiary TRƯỚC điều kiện thời gian,
    ///      nên test được ngay khi khóa còn hạn.
    function testWithdrawByNonBeneficiaryReverts() public payable {
        uint256 id = timeLock.createLock{value: msg.value}(TestsAccounts.getAccount(1), block.timestamp + 1 days);
        _expectRevert(abi.encodeWithSignature("withdraw(uint256)", id), 0, "TimeLock: caller is not beneficiary");
    }

    // ------------------------------------------------------------------
    // extendLock
    // ------------------------------------------------------------------

    /// TC #7: owner gia hạn với thời gian lớn hơn.
    /// #value: 1000000000000000000
    function testOwnerCanExtendLock() public payable {
        uint256 oldUnlockTime = block.timestamp + 1 days;
        uint256 newUnlockTime = oldUnlockTime + 1 days;
        uint256 id = timeLock.createLock{value: msg.value}(TestsAccounts.getAccount(1), oldUnlockTime);

        timeLock.extendLock(id, newUnlockTime);
        TimeLock.Lock memory lockData = timeLock.getLock(id);

        Assert.equal(lockData.unlockTime, newUnlockTime, "unlockTime should be extended");
    }

    /// TC #8a: owner gia hạn với thời gian nhỏ hơn hoặc bằng hạn cũ phải revert.
    /// #value: 1000000000000000000
    /// @dev Khóa do chính contract test tạo, nên người gọi LÀ owner:
    ///      lỗi đúng phải là do thời gian mới không muộn hơn.
    function testOwnerShorterOrEqualExtensionReverts() public payable {
        uint256 oldUnlockTime = block.timestamp + 1 days;
        uint256 id = timeLock.createLock{value: msg.value}(TestsAccounts.getAccount(1), oldUnlockTime);

        _expectRevert(
            abi.encodeWithSignature("extendLock(uint256,uint256)", id, oldUnlockTime - 1),
            0,
            "TimeLock: new unlock time must be later"
        );
        _expectRevert(
            abi.encodeWithSignature("extendLock(uint256,uint256)", id, oldUnlockTime),
            0,
            "TimeLock: new unlock time must be later"
        );
    }

    /// TC #8b: người không phải owner gia hạn phải revert.
    /// #value: 1000000000000000000
    /// @dev Khóa do actor tạo (actor là owner), contract test gọi extendLock.
    ///      Lưu ý: dòng "#value" phải đứng TRƯỚC tag dev, nếu không nó bị gộp
    ///      vào nội dung tag dev và plugin gửi value = 0.
    function testNonOwnerExtensionReverts() public payable {
        uint256 oldUnlockTime = block.timestamp + 1 days;
        uint256 id = actor.createLock{value: msg.value}(timeLock, TestsAccounts.getAccount(1), oldUnlockTime);

        _expectRevert(
            abi.encodeWithSignature("extendLock(uint256,uint256)", id, oldUnlockTime + 1 days),
            0,
            "TimeLock: caller is not owner"
        );
    }

    /// TC #13: gia hạn quá 10 năm phải revert.
    /// #value: 1000000000000000000
    function testExtensionBeyondMaximumReverts() public payable {
        uint256 id = timeLock.createLock{value: msg.value}(TestsAccounts.getAccount(1), block.timestamp + 1 days);
        uint256 tooFar = block.timestamp + timeLock.MAX_LOCK_DURATION() + 1;

        _expectRevert(
            abi.encodeWithSignature("extendLock(uint256,uint256)", id, tooFar),
            0,
            "TimeLock: unlock time too far"
        );
    }

    // ------------------------------------------------------------------
    // getLocksOf
    // ------------------------------------------------------------------

    /// TC #9: getLocksOf trả đúng danh sách id cho cả owner và beneficiary.
    /// #value: 2000000000000000000
    function testGetLocksOfReturnsOwnerAndBeneficiaryLocks() public payable {
        uint256 amountPerLock = msg.value / 2;
        address beneficiary = TestsAccounts.getAccount(1);

        uint256 firstId = timeLock.createLock{value: amountPerLock}(beneficiary, block.timestamp + 1 days);
        uint256 secondId = timeLock.createLock{value: amountPerLock}(beneficiary, block.timestamp + 2 days);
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
