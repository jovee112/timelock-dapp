# Lịch trình phân công nhiệm vụ – Đề T: TimeLock DApp

Bài tập lớn CSE465 – Chuỗi khối và Công nghệ sổ cái phân tán

- **Thời gian:** 5 ngày, Thứ 6 27/11/2026 → Thứ 3 01/12/2026
- **Sản phẩm nộp:** source code (GitHub), demo, quyển báo cáo ≤ 40 trang (bản cứng)
- **Slide:** tùy chọn, chỉ làm khi giảng viên yêu cầu

## 1. Thành viên và vai trò

| Thành viên | Vai trò chính | Thư mục phụ trách | Phần báo cáo |
|---|---|---|---|
| TV1 – _(họ tên, MSSV)_ | Smart contract, deploy Sepolia | `contracts/`, `scripts/` | Chương 3: thiết kế & cài đặt contract, deploy |
| TV2 – _(họ tên, MSSV)_ | Web DApp (React + ethers.js) | `frontend/` | Chương 3: giao diện, tích hợp, demo |
| TV3 – _(họ tên, MSSV)_ | Kiểm thử, tổng hợp báo cáo | `test/`, `docs/` | Chương 1, Chương 2, Chương 3: kiểm thử, Chương 4 |

> Điểm cuối kỳ tính riêng từng người: **mọi thành viên phải hiểu và giải thích được toàn bộ contract.**

## 2. Interface contract đã thống nhất

Chốt trong Ngày 1, sau đó mọi người làm song song dựa trên interface này. Muốn thay đổi phải báo cả nhóm.

```solidity
struct Lock {
    address owner;        // người tạo khóa (người gửi ETH)
    address beneficiary;  // người được rút khi hết hạn
    uint256 amount;       // số ETH bị khóa (wei)
    uint256 unlockTime;   // thời điểm mở khóa (Unix timestamp, giây)
    bool withdrawn;       // đã rút hay chưa
}

function createLock(address beneficiary, uint256 unlockTime) external payable returns (uint256 id);
function withdraw(uint256 id) external;
function extendLock(uint256 id, uint256 newUnlockTime) external;
function getLock(uint256 id) external view returns (Lock memory);
function getLocksOf(address user) external view returns (uint256[] memory);
function timeLeft(uint256 id) external view returns (uint256);

event LockCreated(uint256 indexed id, address indexed owner, address indexed beneficiary, uint256 amount, uint256 unlockTime);
event Withdrawn(uint256 indexed id, address to, uint256 amount);
event LockExtended(uint256 indexed id, uint256 newUnlockTime);
```

Quy tắc nghiệp vụ:

- `createLock`: bắt buộc `msg.value > 0`, `unlockTime > block.timestamp`, `beneficiary != address(0)`.
- `withdraw`: chỉ `beneficiary` gọi được, chỉ khi `block.timestamp >= unlockTime`, chỉ rút một lần. Đặt `withdrawn = true` **trước** khi chuyển ETH (chống reentrancy).
- `extendLock`: chỉ `owner` gọi được, `newUnlockTime` phải lớn hơn `unlockTime` hiện tại, khóa chưa được rút.

## 3. Lịch trình chi tiết theo ngày

### Ngày 1 – Thứ 6, 27/11: Khởi động

| Thành viên | Nhiệm vụ | Kết quả cần có |
|---|---|---|
| Cả nhóm | Họp 30 phút: đọc đề, thống nhất interface (mục 2), phân công | Interface chốt, ai cũng clone được repo |
| TV1 | `npm install`, viết `contracts/TimeLock.sol` bản đầu: struct, `createLock`, `withdraw`, các event | `npm run compile` chạy không lỗi |
| TV2 | Khởi tạo `frontend/` bằng Vite + React, cài `ethers`; cài MetaMask, tạo ví testnet riêng; xin Sepolia ETH từ faucet; tạo tài khoản Alchemy lấy RPC URL | Trang React chạy được bằng `npm run dev`, ví có Sepolia ETH |
| TV3 | Lập dàn ý báo cáo (4 chương), tìm tài liệu tham khảo (Ethereum whitepaper, Solidity docs, Hardhat docs…) theo chuẩn IEEE; viết Chương 1 | Dàn ý chi tiết + bản nháp Chương 1 |

### Ngày 2 – Thứ 7, 28/11: Hoàn thiện contract và bắt đầu test, giao diện

| Thành viên | Nhiệm vụ | Kết quả cần có |
|---|---|---|
| TV1 | Bổ sung `getLock`, `getLocksOf`, `timeLeft`, `extendLock`; nhiều khóa mỗi người; dùng custom error / `require` có thông báo rõ | Contract đủ chức năng theo interface |
| TV2 | Component `ConnectWallet` (kết nối MetaMask, hiển thị địa chỉ, số dư, mạng); `CreateLockForm` (nhập người thụ hưởng, số ETH, ngày giờ mở khóa); chạy thử với `npm run node` + `npm run deploy:local` | Tạo được khóa từ giao diện trên mạng local |
| TV3 | Viết `test/TimeLock.test.js` (danh sách test ở mục 4), dùng `time.increaseTo` của Hardhat để tua thời gian | `npm test` chạy, báo lỗi nếu contract sai |
| TV1 + TV3 | Cuối ngày: chạy test, ghi lại lỗi phát hiện được | Danh sách lỗi cần sửa |

### Ngày 3 – Chủ nhật, 29/11: Deploy Sepolia, hoàn thiện giao diện

| Thành viên | Nhiệm vụ | Kết quả cần có |
|---|---|---|
| TV1 | Sửa lỗi theo kết quả test; viết `scripts/deploy.js`; tạo `.env`; deploy lên Sepolia; verify trên Etherscan; gửi địa chỉ contract + file ABI cho TV2 | Link contract đã verify trên Sepolia Etherscan |
| TV2 | `LockList` (danh sách khóa của ví đang kết nối), `Countdown` (đếm ngược tới `unlockTime`), nút Rút tiền (chỉ bật khi hết hạn), hiển thị trạng thái giao dịch (đang chờ / thành công / lỗi) | Đủ luồng tạo → xem → rút trên mạng local |
| TV3 | Viết Chương 2: blockchain, Ethereum, smart contract, cơ chế time-lock và ứng dụng (vesting, tiết kiệm, thừa kế), Solidity, Hardhat, ethers.js, MetaMask, mạng Sepolia | Bản nháp Chương 2 |

### Ngày 4 – Thứ 2, 30/11: Tích hợp và viết Chương 3

| Thành viên | Nhiệm vụ | Kết quả cần có |
|---|---|---|
| TV2 | Chuyển frontend sang contract trên Sepolia (`config.js`: địa chỉ contract, chainId 11155111); test toàn bộ luồng bằng 2 ví; xử lý sai mạng, từ chối giao dịch | Web chạy với Sepolia |
| TV1 | Hỗ trợ TV2 tích hợp; viết Chương 3 phần kiến trúc, sơ đồ luồng, giải thích mã contract, quy trình deploy | Bản nháp Chương 3 phần contract |
| TV2 | Viết Chương 3 phần giao diện, kèm ảnh chụp màn hình các bước | Bản nháp Chương 3 phần web |
| TV3 | Chạy `npm run coverage`; chụp ảnh kết quả test, giao dịch trên Etherscan; viết Chương 3 phần kiểm thử | Bản nháp Chương 3 phần kiểm thử |
| _(Tùy chọn)_ Cả nhóm | Làm slide 8–10 trang nếu giảng viên yêu cầu | Slide |

### Ngày 5 – Thứ 3, 01/12: Hoàn thiện và nộp

| Thành viên | Nhiệm vụ | Kết quả cần có |
|---|---|---|
| TV1 | Cập nhật `README.md` (địa chỉ contract, link Etherscan, hướng dẫn chạy); dọn code, comment | Repo sạch, README đầy đủ |
| TV2 | Quay video demo 3–5 phút (tạo khóa → rút sớm bị chặn → rút sau khi hết hạn) làm dự phòng | File video demo |
| TV3 | Viết Chương 4 Kết luận; ghép báo cáo, định dạng, mục lục, đánh số hình/bảng, kiểm tra ≤ 40 trang; in bản cứng | Báo cáo hoàn chỉnh |
| Cả nhóm | Merge `dev` vào `main`; tập demo; mỗi người tự giải thích lại toàn bộ contract | Sẵn sàng nộp và bảo vệ |

## 4. Danh sách test case (TV3)

| # | Trường hợp | Kết quả mong đợi |
|---|---|---|
| 1 | Tạo khóa hợp lệ | Lưu đúng thông tin, phát event `LockCreated`, số dư contract tăng |
| 2 | Tạo khóa với `msg.value = 0` | Revert |
| 3 | Tạo khóa với `unlockTime` trong quá khứ | Revert |
| 4 | Tạo khóa với beneficiary là địa chỉ 0 | Revert |
| 5 | Rút trước `unlockTime` | Revert |
| 6 | Rút sau `unlockTime` bởi beneficiary | Nhận đủ ETH, phát event `Withdrawn` |
| 7 | Rút bởi người không phải beneficiary | Revert |
| 8 | Rút lần thứ hai | Revert |
| 9 | Gia hạn bởi owner với thời gian lớn hơn | Cập nhật `unlockTime`, phát event `LockExtended` |
| 10 | Gia hạn với thời gian nhỏ hơn, hoặc bởi người khác | Revert |
| 11 | `getLocksOf` sau khi tạo nhiều khóa | Trả đúng danh sách id |
| 12 | `timeLeft` trước và sau khi hết hạn | Giá trị giảm dần, bằng 0 khi hết hạn |

## 5. Phân bổ báo cáo (≤ 40 trang)

| Phần | Nội dung | Người viết | Số trang dự kiến |
|---|---|---|---|
| Đầu | Bìa, lời cảm ơn, mục lục, danh mục hình/bảng | TV3 | 4 |
| Chương 1 | Đặt vấn đề: bối cảnh, bài toán khóa tài sản theo thời gian, mục tiêu, phạm vi | TV3 | 4–5 |
| Chương 2 | Cơ sở lý thuyết và công nghệ sử dụng | TV3 (TV1 góp phần Solidity) | 10–12 |
| Chương 3 | Triển khai: kiến trúc, contract, deploy, giao diện, kiểm thử, kết quả | TV1, TV2, TV3 | 14–16 |
| Chương 4 | Kết luận: kết quả đạt được, hạn chế, hướng mở rộng | TV3 | 2 |
| Cuối | Tài liệu tham khảo (IEEE) | TV3 | 1 |

## 6. Quy tắc làm việc với Git

- **`main`**: bản ổn định, chỉ cập nhật khi merge từ `dev` (cuối Ngày 3 và Ngày 5).
- **`dev`**: nhánh làm việc hằng ngày của cả nhóm.

```bash
git checkout dev
git pull                 # lấy code mới nhất trước khi làm
# ... làm việc ...
git add .
git commit -m "mô tả ngắn việc đã làm"
git pull                 # lấy lại trước khi đẩy để tránh xung đột
git push
```

- Mỗi người chỉ sửa trong thư mục mình phụ trách; cần sửa file người khác thì báo trước.
- Không commit `.env`, `node_modules/`, private key.
- Cuối mỗi ngày: push hết việc đã làm, họp nhanh 15 phút cập nhật tiến độ vào bảng ở mục 7.

## 7. Theo dõi tiến độ

Đánh dấu `[x]` khi hoàn thành.

- [ ] Ngày 1: Interface chốt, contract compile, frontend chạy, dàn ý + Chương 1
- [ ] Ngày 2: Contract đủ chức năng, test chạy, tạo khóa được trên giao diện local
- [ ] Ngày 3: Contract trên Sepolia đã verify, giao diện đủ luồng, Chương 2
- [ ] Ngày 4: Web chạy với Sepolia, coverage, bản nháp Chương 3
- [ ] Ngày 5: README, video demo, báo cáo in xong, merge vào `main`

**Phương án dự phòng:** nếu hết Ngày 3 vẫn chậm tiến độ, bỏ chức năng `extendLock` trước.
