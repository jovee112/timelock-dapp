// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title TimeLock - khóa ETH đến một thời điểm định trước
/// @notice Người tạo khóa (owner) gửi ETH vào contract kèm thời điểm mở khóa.
///         Chỉ người thụ hưởng (beneficiary) rút được, và chỉ sau thời điểm đó.
///         Owner có thể gia hạn (kéo dài) thời điểm mở khóa khi chưa rút.
///         Mỗi địa chỉ tạo được nhiều khóa, mỗi khóa có một id riêng.
contract TimeLock {
    // ------------------------------------------------------------------
    // Kiểu dữ liệu
    // ------------------------------------------------------------------

    struct Lock {
        address owner;        // người tạo khóa (người gửi ETH)
        address beneficiary;  // người được rút khi hết hạn
        uint256 amount;       // số ETH bị khóa (wei)
        uint256 unlockTime;   // thời điểm mở khóa (Unix timestamp, giây)
        bool withdrawn;       // đã rút hay chưa
    }

    // ------------------------------------------------------------------
    // Hằng số
    // ------------------------------------------------------------------

    /// @notice Thời gian khóa tối đa tính từ lúc tạo hoặc gia hạn (10 năm).
    /// @dev Chặn trường hợp nhập nhầm timestamp mili-giây (lớn gấp 1000 lần)
    ///      khiến ETH bị khóa gần như vĩnh viễn.
    uint256 public constant MAX_LOCK_DURATION = 3650 days;

    // ------------------------------------------------------------------
    // Trạng thái
    // ------------------------------------------------------------------

    /// @notice Tổng số khóa đã tạo. Id của khóa bắt đầu từ 1,
    ///         nên id = 0 luôn là "khóa không tồn tại".
    uint256 public lockCount;

    /// @dev id => thông tin khóa
    mapping(uint256 => Lock) private _locks;

    /// @dev địa chỉ => danh sách id khóa liên quan (là owner hoặc beneficiary)
    mapping(address => uint256[]) private _locksOf;

    // ------------------------------------------------------------------
    // Event
    // ------------------------------------------------------------------

    /// @notice Phát ra khi một khóa mới được tạo.
    /// @param id Id của khóa
    /// @param owner Người tạo khóa (người gửi ETH)
    /// @param beneficiary Người được rút khi hết hạn
    /// @param amount Số ETH bị khóa (wei)
    /// @param unlockTime Thời điểm mở khóa (Unix timestamp, giây)
    event LockCreated(
        uint256 indexed id,
        address indexed owner,
        address indexed beneficiary,
        uint256 amount,
        uint256 unlockTime
    );

    /// @notice Phát ra khi beneficiary rút ETH thành công.
    /// @param id Id của khóa
    /// @param to Địa chỉ nhận ETH (beneficiary)
    /// @param amount Số ETH đã rút (wei)
    event Withdrawn(uint256 indexed id, address to, uint256 amount);

    /// @notice Phát ra khi owner gia hạn khóa.
    /// @param id Id của khóa
    /// @param newUnlockTime Thời điểm mở khóa mới (Unix timestamp, giây)
    event LockExtended(uint256 indexed id, uint256 newUnlockTime);

    // ------------------------------------------------------------------
    // Modifier
    // ------------------------------------------------------------------

    /// @dev Khóa tồn tại khi đã có owner (khóa chưa tạo có owner = address(0))
    modifier lockExists(uint256 id) {
        require(_locks[id].owner != address(0), "TimeLock: lock does not exist");
        _;
    }

    // ------------------------------------------------------------------
    // Hàm ghi
    // ------------------------------------------------------------------

    /// @notice Tạo một khóa mới, ETH gửi kèm (msg.value) bị khóa đến unlockTime.
    /// @param beneficiary Người được rút ETH khi hết hạn
    /// @param unlockTime Thời điểm mở khóa (Unix timestamp, giây), phải ở tương lai
    ///        và không quá MAX_LOCK_DURATION kể từ bây giờ
    /// @return id Id của khóa vừa tạo
    function createLock(address beneficiary, uint256 unlockTime)
        external
        payable
        returns (uint256 id)
    {
        // Checks: kiểm tra đầu vào
        require(msg.value > 0, "TimeLock: amount must be > 0");
        require(unlockTime > block.timestamp, "TimeLock: unlock time must be in the future");
        require(
            unlockTime <= block.timestamp + MAX_LOCK_DURATION,
            "TimeLock: unlock time too far"
        );
        require(beneficiary != address(0), "TimeLock: beneficiary is zero address");

        // Effects: ghi trạng thái
        id = ++lockCount; // id đầu tiên là 1

        _locks[id] = Lock({
            owner: msg.sender,
            beneficiary: beneficiary,
            amount: msg.value,
            unlockTime: unlockTime,
            withdrawn: false
        });

        _locksOf[msg.sender].push(id);
        if (beneficiary != msg.sender) {
            // tránh ghi trùng id khi tự khóa cho chính mình
            _locksOf[beneficiary].push(id);
        }

        emit LockCreated(id, msg.sender, beneficiary, msg.value, unlockTime);
    }

    /// @notice Beneficiary rút toàn bộ ETH của khóa sau khi hết hạn.
    /// @param id Id của khóa
    function withdraw(uint256 id) external lockExists(id) {
        Lock storage lock = _locks[id];

        // Checks
        require(msg.sender == lock.beneficiary, "TimeLock: caller is not beneficiary");
        require(block.timestamp >= lock.unlockTime, "TimeLock: still locked");
        require(!lock.withdrawn, "TimeLock: already withdrawn");

        // Effects: đánh dấu đã rút TRƯỚC khi chuyển ETH (chống reentrancy)
        lock.withdrawn = true;
        uint256 amount = lock.amount;

        // Interactions: chuyển ETH, dùng call thay cho transfer
        // (transfer giới hạn 2300 gas, có thể lỗi nếu beneficiary là contract)
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "TimeLock: transfer failed");

        emit Withdrawn(id, msg.sender, amount);
    }

    /// @notice Owner kéo dài thời điểm mở khóa (chỉ được tăng, không được giảm).
    ///         Chỉ gia hạn được khi khóa CHƯA hết hạn, để owner không thể giữ
    ///         tiền của beneficiary mãi bằng cách gia hạn liên tục sau khi hết hạn.
    /// @param id Id của khóa
    /// @param newUnlockTime Thời điểm mở khóa mới, phải muộn hơn unlockTime hiện tại
    ///        và không quá MAX_LOCK_DURATION kể từ bây giờ
    function extendLock(uint256 id, uint256 newUnlockTime) external lockExists(id) {
        Lock storage lock = _locks[id];

        require(msg.sender == lock.owner, "TimeLock: caller is not owner");
        require(!lock.withdrawn, "TimeLock: already withdrawn");
        require(block.timestamp < lock.unlockTime, "TimeLock: lock already expired");
        require(newUnlockTime > lock.unlockTime, "TimeLock: new unlock time must be later");
        require(
            newUnlockTime <= block.timestamp + MAX_LOCK_DURATION,
            "TimeLock: unlock time too far"
        );

        lock.unlockTime = newUnlockTime;

        emit LockExtended(id, newUnlockTime);
    }

    // ------------------------------------------------------------------
    // Hàm đọc (view): gọi từ bên ngoài (Remix, Etherscan) không tốn gas;
    // nếu contract khác gọi bên trong một giao dịch thì vẫn tính gas.
    // ------------------------------------------------------------------

    /// @notice Lấy toàn bộ thông tin của một khóa.
    /// @param id Id của khóa
    /// @return Struct Lock gồm owner, beneficiary, amount, unlockTime, withdrawn
    function getLock(uint256 id) external view lockExists(id) returns (Lock memory) {
        return _locks[id];
    }

    /// @notice Danh sách id các khóa mà user là owner hoặc beneficiary.
    /// @param user Địa chỉ cần tra cứu
    /// @return Mảng id theo thứ tự tạo; mảng rỗng nếu user chưa có khóa nào
    function getLocksOf(address user) external view returns (uint256[] memory) {
        return _locksOf[user];
    }

    /// @notice Số giây còn lại đến khi mở khóa, bằng 0 nếu đã hết hạn.
    /// @param id Id của khóa
    /// @return Số giây còn lại (unlockTime - block.timestamp), hoặc 0 nếu đã hết hạn
    function timeLeft(uint256 id) external view lockExists(id) returns (uint256) {
        uint256 unlockTime = _locks[id].unlockTime;
        if (block.timestamp >= unlockTime) {
            return 0;
        }
        return unlockTime - block.timestamp;
    }
}
