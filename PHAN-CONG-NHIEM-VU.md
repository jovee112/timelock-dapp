# Lịch trình phân công nhiệm vụ – Đề T: TimeLock Contract

Bài tập lớn CSE465 – Chuỗi khối và Công nghệ sổ cái phân tán

- **Thời gian:** 5 ngày, Thứ 6 27/11/2026 → Thứ 3 01/12/2026
- **Công cụ:** chỉ dùng Remix IDE (kết nối thư mục repo qua remixd), MetaMask, mạng Sepolia
- **Phạm vi:** smart contract + kiểm thử + deploy Sepolia. **Không làm giao diện web** (theo thông báo của giảng viên)
- **Sản phẩm nộp:** source code (GitHub), demo trên Remix / Etherscan, quyển báo cáo ≤ 40 trang (bản cứng)
- **Slide:** tùy chọn, chỉ làm khi giảng viên yêu cầu

## 1. Thành viên và vai trò

| Thành viên | Vai trò chính | Thư mục phụ trách | Phần báo cáo |
|---|---|---|---|
| Phong – _(họ tên đầy đủ, MSSV)_ | Viết smart contract | `contracts/` | Chương 3: thiết kế và cài đặt contract |
| Phúc – _(họ tên đầy đủ, MSSV)_ | Môi trường Remix, deploy Sepolia, verify, demo | `docs/` (ảnh, kịch bản demo) | Chương 2: công cụ; Chương 3: triển khai, demo, phân tích gas |
| Ngân – _(họ tên đầy đủ, MSSV)_ | Kiểm thử, tổng hợp báo cáo | `tests/`, `docs/` | Chương 1, Chương 2: lý thuyết, Chương 3: kiểm thử, Chương 4 |

> Điểm cuối kỳ tính riêng từng người: **mọi thành viên phải hiểu và giải thích được toàn bộ contract.**

## 2. Interface contract đã thống nhất

Chốt trong Ngày 1, sau đó mọi người làm song song dựa trên interface này. Muốn thay đổi phải báo cả nhóm.

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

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

- `createLock`: bắt buộc `msg.value > 0`, `unlockTime > block.timestamp`, `unlockTime <= block.timestamp + MAX_LOCK_DURATION` (10 năm), `beneficiary != address(0)`.
- `withdraw`: chỉ `beneficiary` gọi được, chỉ khi `block.timestamp >= unlockTime`, chỉ rút một lần. Đặt `withdrawn = true` **trước** khi chuyển ETH (chống reentrancy).
- `extendLock`: chỉ `owner` gọi được, khóa chưa được rút, khóa **chưa hết hạn** (`block.timestamp < unlockTime`), `newUnlockTime` phải lớn hơn `unlockTime` hiện tại và không quá `block.timestamp + MAX_LOCK_DURATION`.
- Id khóa bắt đầu từ 1. `getLocksOf(user)` trả các khóa mà `user` là owner **hoặc** beneficiary. Struct trong code là `TimeLock.Lock`.

> Bổ sung ngày 28/11 (cả nhóm đã thống nhất): giới hạn 10 năm để chặn lỗi nhập nhầm timestamp mili-giây làm ETH bị khóa vĩnh viễn; không cho gia hạn khóa đã hết hạn để owner không giữ tiền của beneficiary mãi.

## 3. Lịch trình chi tiết theo ngày

### Ngày 1 – Thứ 6, 27/11: Khởi động

| Thành viên | Nhiệm vụ | Kết quả cần có |
|---|---|---|
| Cả nhóm | Họp 30 phút: đọc đề, thống nhất interface (mục 2), phân công. Mỗi người clone repo, cài remixd, kết nối Remix với thư mục repo (xem README) | Ai cũng mở được repo trong Remix |
| Phong | Viết `contracts/TimeLock.sol` bản đầu: struct, `createLock`, `withdraw`, các event | Compile không lỗi ở Solidity Compiler (0.8.24) |
| Phúc | Hướng dẫn cả nhóm kết nối remixd; cài MetaMask, tạo ví testnet riêng (2 ví để demo); xin Sepolia ETH từ faucet; tạo tài khoản Etherscan | 2 ví có Sepolia ETH |
| Ngân | Lập dàn ý báo cáo (4 chương), tìm tài liệu tham khảo (Ethereum whitepaper, Solidity docs, Remix docs…) theo chuẩn IEEE; viết Chương 1 | Dàn ý chi tiết + bản nháp Chương 1 |

### Ngày 2 – Thứ 7, 28/11: Hoàn thiện contract, bắt đầu kiểm thử

| Thành viên | Nhiệm vụ | Kết quả cần có |
|---|---|---|
| Phong | Bổ sung `getLock`, `getLocksOf`, `timeLeft`, `extendLock`; nhiều khóa mỗi người; `require` có thông báo lỗi rõ ràng | Contract đủ chức năng theo interface |
| Ngân | Viết `tests/TimeLock_test.sol` cho plugin Solidity Unit Testing (các test case tự động ở mục 4) | Test chạy được trong Remix |
| Phúc | Chạy thử thủ công trên **Remix VM** theo các test case thủ công ở mục 4 (đặt `unlockTime` = hiện tại + 60 giây rồi chờ); ghi lại kết quả và chụp ảnh | Bảng kết quả thử thủ công |
| Phong + Ngân | Cuối ngày: tổng hợp lỗi từ unit test và thử thủ công | Danh sách lỗi cần sửa |

### Ngày 3 – Chủ nhật, 29/11: Deploy Sepolia

| Thành viên | Nhiệm vụ | Kết quả cần có |
|---|---|---|
| Phong | Sửa lỗi theo kết quả kiểm thử; thêm comment NatSpec cho các hàm; chốt bản cuối của contract | Contract qua toàn bộ test |
| Phúc | Deploy lên Sepolia (Injected Provider - MetaMask); verify bằng plugin Contract Verification; cập nhật địa chỉ contract + link Etherscan vào README | Link contract đã verify trên Sepolia Etherscan |
| Ngân | Viết Chương 2: blockchain, Ethereum, smart contract, EVM, cơ chế time-lock và ứng dụng (vesting, tiết kiệm có kỳ hạn, thừa kế), Solidity | Bản nháp Chương 2 (phần lý thuyết) |
| Cả nhóm | Merge `dev` vào `main` sau khi deploy thành công | `main` có bản contract ổn định |

### Ngày 4 – Thứ 2, 30/11: Demo trên Sepolia và viết Chương 3

| Thành viên | Nhiệm vụ | Kết quả cần có |
|---|---|---|
| Phúc | Chạy toàn bộ kịch bản demo trên Sepolia bằng 2 ví (tạo khóa → rút sớm bị chặn → gia hạn → rút sau khi hết hạn); chụp ảnh Remix + giao dịch trên Etherscan; ghi lại gas của từng hàm; viết Chương 2 phần công cụ (Remix, MetaMask, Sepolia, Etherscan) và Chương 3 phần triển khai, demo, phân tích gas | Ảnh kết quả + bản nháp các phần được giao |
| Phong | Viết Chương 3 phần kiến trúc, sơ đồ luồng, giải thích mã contract, các biện pháp bảo mật (checks-effects-interactions, kiểm tra quyền) | Bản nháp Chương 3 phần contract |
| Ngân | Chụp ảnh kết quả unit test; viết Chương 3 phần kiểm thử (bảng test case + kết quả) | Bản nháp Chương 3 phần kiểm thử |
| _(Tùy chọn)_ Cả nhóm | Làm slide 8–10 trang nếu giảng viên yêu cầu | Slide |

### Ngày 5 – Thứ 3, 01/12: Hoàn thiện và nộp

| Thành viên | Nhiệm vụ | Kết quả cần có |
|---|---|---|
| Phong | Rà soát lần cuối code và comment; kiểm tra README đầy đủ | Repo sạch |
| Phúc | Quay video demo 3–5 phút trên Remix + Etherscan làm dự phòng | File video demo |
| Ngân | Viết Chương 4 Kết luận; ghép báo cáo, định dạng, mục lục, đánh số hình/bảng, kiểm tra ≤ 40 trang; in bản cứng | Báo cáo hoàn chỉnh |
| Cả nhóm | Merge `dev` vào `main`; tập demo; mỗi người tự giải thích lại toàn bộ contract | Sẵn sàng nộp và bảo vệ |

## 4. Danh sách test case

Plugin Solidity Unit Testing không tua được thời gian, nên các trường hợp cần chờ hết hạn được thử **thủ công** trên Remix VM (đặt `unlockTime` ngắn rồi chờ) và trên Sepolia.

| # | Trường hợp | Kết quả mong đợi | Cách thử |
|---|---|---|---|
| 1 | Tạo khóa hợp lệ | Lưu đúng thông tin, phát event `LockCreated`, số dư contract tăng | Unit test (Ngân) |
| 2 | Tạo khóa với `msg.value = 0` | Revert | Unit test (Ngân) |
| 3 | Tạo khóa với `unlockTime` trong quá khứ | Revert | Unit test (Ngân) |
| 4 | Tạo khóa với beneficiary là địa chỉ 0 | Revert | Unit test (Ngân) |
| 5 | Rút trước `unlockTime` | Revert | Unit test (Ngân) |
| 6 | Rút bởi người không phải beneficiary | Revert | Unit test (Ngân) |
| 7 | Gia hạn bởi owner với thời gian lớn hơn | Cập nhật `unlockTime`, phát event `LockExtended` | Unit test (Ngân) |
| 8 | Gia hạn với thời gian nhỏ hơn, hoặc bởi người khác | Revert | Unit test (Ngân) |
| 9 | `getLocksOf` sau khi tạo nhiều khóa | Trả đúng danh sách id | Unit test (Ngân) |
| 10 | Rút sau `unlockTime` bởi beneficiary | Nhận đủ ETH, phát event `Withdrawn` | Thủ công trên Remix VM (Phúc) |
| 11 | Rút lần thứ hai | Revert | Thủ công trên Remix VM (Phúc) |
| 12 | `timeLeft` trước và sau khi hết hạn | Giảm dần, bằng 0 khi hết hạn | Thủ công trên Remix VM (Phúc) |
| 13 | Tạo khóa hoặc gia hạn với `unlockTime` quá 10 năm (vd nhập timestamp mili-giây) | Revert `unlock time too far` | Unit test (Ngân) |
| 14 | Owner gia hạn khóa đã hết hạn nhưng chưa rút | Revert `lock already expired` | Thủ công trên Remix VM (Phúc) |

## 5. Phân bổ báo cáo (≤ 40 trang)

| Phần | Nội dung | Người viết | Số trang dự kiến |
|---|---|---|---|
| Đầu | Bìa, lời cảm ơn, mục lục, danh mục hình/bảng | Ngân | 4 |
| Chương 1 | Đặt vấn đề: bối cảnh, bài toán khóa tài sản theo thời gian, mục tiêu, phạm vi | Ngân | 4–5 |
| Chương 2 | Cơ sở lý thuyết (Ngân) và công cụ sử dụng (Phúc) | Ngân, Phúc | 10–12 |
| Chương 3 | Triển khai: kiến trúc và mã contract (Phong), kiểm thử (Ngân), deploy, demo, phân tích gas (Phúc) | Phong, Phúc, Ngân | 14–16 |
| Chương 4 | Kết luận: kết quả đạt được, hạn chế, hướng mở rộng | Ngân | 2 |
| Cuối | Tài liệu tham khảo (IEEE) | Ngân | 1 |

## 6. Quy tắc làm việc với Git

- **`main`**: bản ổn định, chỉ cập nhật khi merge từ `dev` (cuối Ngày 3 và Ngày 5).
- **`dev`**: nhánh làm việc hằng ngày của cả nhóm.
- Làm việc trên Remix qua remixd để file nằm trong thư mục repo (xem README).

```bash
git checkout dev
git pull                 # lấy code mới nhất trước khi làm
# ... làm việc trên Remix ...
git add .
git commit -m "mô tả ngắn việc đã làm"
git pull                 # lấy lại trước khi đẩy để tránh xung đột
git push
```

- Mỗi người chỉ sửa trong thư mục mình phụ trách; cần sửa file người khác thì báo trước.
- Không commit `artifacts/`, `.deps/`, `.states/` (Remix tự sinh), private key hay seed phrase.
- Cuối mỗi ngày: push hết việc đã làm, họp nhanh 15 phút cập nhật tiến độ vào mục 7.

## 7. Theo dõi tiến độ

Đánh dấu `[x]` khi hoàn thành.

- [x] Ngày 1: Interface chốt, ai cũng kết nối được Remix với repo, contract compile, 2 ví có Sepolia ETH, dàn ý + Chương 1
- [x] Ngày 2: Contract đủ chức năng, unit test chạy, có kết quả thử thủ công trên Remix VM
- [x] Ngày 3: Contract qua toàn bộ test, đã deploy + verify trên Sepolia, Chương 2 lý thuyết
  - [x] Phong: chốt bản cuối contract (NatSpec đầy đủ, commit `4cb5734`, không sửa sau khi deploy)
  - [x] Phong: chạy 12 unit test (remix-tests, Solidity 0.8.24): **12/12 PASS**. Trước đó 4 test lỗi do dòng `#value` đặt sau `@dev` nên plugin gửi value = 0; đã sửa thứ tự trong `tests/TimeLock_test.sol`, contract không đổi
  - [x] Ngân: chạy lại trong plugin Solidity Unit Testing trên Remix và chụp ảnh kết quả cho báo cáo (12/12 PASS, ảnh trong `docs/images/ngay-4/`)
  - [x] Phúc: deploy Sepolia (`0xDD8d00369a335487FFbffA418d023Ee2F60ce872`), verify (`Exact Match`), cập nhật địa chỉ contract + link Etherscan vào README. Đã đối chiếu: bytecode trên Sepolia khớp hoàn toàn với `contracts/TimeLock.sol` ở commit `4cb5734`
  - [x] Ngân: bản nháp Chương 2 (phần lý thuyết, mục 2.1–2.6). Còn thiếu mục [6]–[9] trong danh mục tài liệu tham khảo
  - [x] Cả nhóm: merge `dev` vào `main` sau khi deploy thành công (29/11)
- [x] Ngày 4: Demo xong trên Sepolia, có ảnh kết quả, bản nháp Chương 2 công cụ + Chương 3
  - [x] Phong: bản nháp Chương 3 phần contract (mục 3.1–3.4 trong `docs/BAO-CAO.md`, làm sớm ngày 29/11)
  - [x] Ngân: chụp ảnh kết quả unit test, bản nháp Chương 3 phần kiểm thử (mục 3.5, làm sớm ngày 29/11)
  - [x] Phúc: chạy demo 2 ví trên Sepolia (`createLock`, rút sớm bị chặn, `extendLock`, `withdraw`), lưu ảnh minh chứng trong `docs/images/ngay-4/`, hoàn thiện mục 2.7 và mục 3.6 (triển khai, demo, phân tích gas) trong `docs/BAO-CAO.md`
- [ ] Ngày 5: Video demo, báo cáo in xong, merge vào `main`

**Phương án dự phòng:** nếu hết Ngày 3 vẫn chậm tiến độ, bỏ chức năng `extendLock` trước.
