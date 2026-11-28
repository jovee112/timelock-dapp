// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "../../contracts/TimeLock.sol";

/// @dev Actor phụ để tạo khóa với owner khác test suite, phục vụ test phân quyền.
contract TimeLockActor {
    function createLock(
        TimeLock target,
        address beneficiary,
        uint256 unlockTime
    ) external payable returns (uint256) {
        return target.createLock{value: msg.value}(beneficiary, unlockTime);
    }
}
