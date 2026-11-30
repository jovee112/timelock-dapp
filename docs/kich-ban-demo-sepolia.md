# Kịch bản demo 2 ví trên mạng Sepolia (Ngày 4 – Phúc)

Tài liệu này hướng dẫn từng bước chạy kịch bản demo toàn vòng đời của `TimeLock` bằng **2 ví MetaMask** trên mạng thử nghiệm **Sepolia**, sử dụng trực tiếp hợp đồng đã triển khai và xác minh ở Ngày 3 (không deploy lại contract mới), đồng thời ghi nhận **Tx Hash, Gas Used, Event Logs** và **ảnh chụp màn hình** để hoàn thiện mục `3.6.2` và `3.6.3` trong `docs/BAO-CAO.md`.

---

## 1. Thông tin cố định & kiểm tra trước khi chạy

| Hạng mục | Giá trị |
|---|---|
| Mạng | Ethereum Testnet Sepolia (`Chain ID: 11155111`) |
| Địa chỉ contract `TimeLock` đã deploy | `0xDD8d00369a335487FFbffA418d023Ee2F60ce872` |
| Link Etherscan (đã verify) | https://sepolia.etherscan.io/address/0xDD8d00369a335487FFbffA418d023Ee2F60ce872#code |
| Ví 1 (`Owner` – người tạo khóa / gia hạn) | `0x1AaD4e18ED229096d352258B7aA48f8b2e91881c` |
| Ví 2 (`Beneficiary` – người thụ hưởng) | `0x2d80354D374aE1da75d634a428e4158B6979E7B6` |
| Số ETH thử nghiệm khóa | `0.001 ETH` (`1000000000000000 wei`) |

**Checklist trước khi bắt đầu:**
- [ ] Cả **Ví 1 (`Owner`)** và **Ví 2 (`Beneficiary`)** trên MetaMask đều đang ở mạng **Sepolia**.
- [ ] **Ví 1** còn tối thiểu `~0.01 SepoliaETH` (để khóa `0.001 ETH` + phí gas cho `createLock` và `extendLock`).
- [ ] **Ví 2** có tối thiểu `~0.005 SepoliaETH` (để trả phí gas cho `withdraw`).
- [ ] Đã mở sẵn thư mục `docs/images/ngay-4/` để lưu ảnh chụp minh chứng.

---

## 2. Bước 0: Nạp contract đã deploy vào Remix IDE (`+ Add Contract`)

> **Quan trọng:** **Không bấm nút `Deploy`**. Phải kết nối vào đúng contract `0xDD8d00369a335487FFbffA418d023Ee2F60ce872` đã verify ở Ngày 3.

1. Chạy `remixd` để mở đúng mã nguồn trong repo:
   ```powershell
   remixd -s "d:\Newfolder\BTL_BLockchain\timelock-dapp" --remix-ide https://app.remix.live/
   ```
2. Mở https://app.remix.live/ → chọn workspace **`- connect to localhost -`** → mở **`contracts/TimeLock.sol`**.
3. Vào tab **Compile** (Solidity Compiler) → chọn **`0.8.24+commit.e11b9ed9`** (Optimization: tắt) → bấm **Compile TimeLock.sol** (để Remix có ABI của `TimeLock`).
4. Vào tab **Deploy** (`DEPLOY & RUN TRANSACTIONS`):
   - **Environment:** chọn **`WalletConnect`** → **`MetaMask`**, xác nhận bên dưới hiển thị nhãn **`Sepolia (11155111)`** và tài khoản đang chọn là **Ví 1 (`Owner` – `0x1aa...1881c`)**.
   - Ở tab con **`Deploy`**, xác nhận đã chọn **`TimeLock`** và hiện trạng thái **`✓ Compiled`**.
   - Bấm chuyển sang tab con **`Deployed Contracts`** (ngay bên cạnh tab **`Deploy`**).
   - Bấm nút màu xanh **`+ Add Contract`**, dán địa chỉ **`0xDD8d00369a335487FFbffA418d023Ee2F60ce872`** rồi xác nhận để nạp hợp đồng đã triển khai.
5. Trong thẻ **`TimeLock`** vừa xuất hiện ở tab **`Deployed Contracts`**, bấm **`lockCount`** (nút xanh) để kiểm tra số lượng khóa hiện có (mặc định là `0` → khóa sắp tạo sẽ có **`id = 1`**; nếu đang là `n` thì khóa mới là `n + 1`).

---

## 3. Thực hiện kịch bản demo 4 bước trên Sepolia

### Bước 1: Ví 1 (`Owner`) tạo khóa (`createLock`)
1. Lấy mốc thời gian **`T = hiện tại + 180 giây`** (3 phút — đủ dư thời gian xác nhận block Sepolia, đổi sang Ví 2 thử rút sớm và quay lại Ví 1 gia hạn trước khi hết hạn). Chạy nhanh trong PowerShell:
   ```powershell
   [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() + 180
   ```
   Ghi lại giá trị **`T`** này (ví dụ `179603...`).
2. Đảm bảo MetaMask đang ở **Ví 1 (`Owner`)**.
3. Tại ô **`Value`** (trong tab con **`Deploy`** hoặc ngay trong khung hàm `createLock` nếu Remix hiển thị trực tiếp): chọn đơn vị **`wei`** và nhập **`1000000000000000`** *(tương đương `0.001 ETH`; tránh nhập số thập phân ở đơn vị `ether` để không bị lỗi ô input của Remix 2.6.x)*.
4. Quay lại tab con **`Deployed Contracts`**, mở rộng hàm **`createLock`**:
   - `beneficiary`: dán địa chỉ **Ví 2 (`Beneficiary`)**
   - `unlockTime`: nhập số **`T`**
5. Bấm **Transact** → xác nhận trên popup **MetaMask** → chờ ~12–20 giây để giao dịch xác nhận trên Sepolia.
6. **Đặt lại ô `Value` về `0`** ngay sau khi gửi xong.
7. Kiểm tra trên Remix:
   - Gọi `getLock(1)` xác nhận đúng `owner`, `beneficiary`, `amount = 1000000000000000`, `unlockTime = T`, `withdrawn = false`.
   - Gọi `timeLeft(1)` xác nhận trả về giá trị dương (khoảng `150–170` giây).
8. **Chụp ảnh & ghi lại:**
   - Mở link giao dịch `https://sepolia.etherscan.io/tx/<TX_HASH_1>`: bấm **Click to show more** để thấy **Gas Used**, **Gas Price**, **Transaction Fee**, và mở tab **Logs** xem event **`LockCreated`**.
   - Lưu ảnh vào:
     - `docs/images/ngay-4/03-sepolia-create-lock-remix.png` (màn hình Remix có log thành công & `getLock(1)` / `timeLeft(1)`)
     - `docs/images/ngay-4/04-sepolia-create-lock-etherscan.png` (trang giao dịch + Gas Used / event `LockCreated` trên Sepolia Etherscan)

---

### Bước 2: Ví 2 (`Beneficiary`) thử rút sớm — phải bị chặn
*(Làm ngay trong khi `timeLeft(1)` vẫn > 60 giây.)*

1. Mở **MetaMask**, chuyển sang **Ví 2 (`Beneficiary`)** (nếu Remix chưa tự cập nhật tài khoản, bấm kết nối tài khoản Ví 2 trong MetaMask cho trang Remix).
2. Xác nhận mục **ACCOUNT** trên Remix đã hiển thị đúng địa chỉ **Ví 2** và `VALUE = 0`.
3. Ở hàm **`withdraw`**, nhập **`1`** và bấm **transact**.
4. **Kỳ vọng:** Remix sẽ hiện cảnh báo **Gas estimation errored** kèm lý do revert từ contract:
   ```text
   execution reverted: TimeLock: still locked
   ```
5. **Chụp ảnh & hủy giao dịch:**
   - Chụp ảnh thông báo lỗi `"TimeLock: still locked"` trên Remix → lưu vào `docs/images/ngay-4/05-sepolia-withdraw-som-bi-chan.png`.
   - Bấm **Cancel** (không cần ép gửi lên chuỗi để tránh tốn phí gas thừa; ghi chú rõ giao dịch bị chặn ngay từ bước ước lượng gas của EVM/Remix).

---

### Bước 3: Ví 1 (`Owner`) gia hạn khóa (`extendLock`) khi khóa còn hạn
*(Làm trước khi `timeLeft(1)` về `0`.)*

1. Mở **MetaMask**, chuyển lại về **Ví 1 (`Owner`)**. Xác nhận Remix đã hiển thị Ví 1 và `VALUE = 0`.
2. Tính **`T_moi = T + 60`** (cộng thêm 60 giây vào mốc `T` ban đầu).
3. Mở rộng hàm **`extendLock`**:
   - `id`: **`1`**
   - `newUnlockTime`: nhập **`T_moi`**
4. Bấm **transact** → xác nhận trên **MetaMask** → chờ ~12–20 giây.
5. Kiểm tra trên Remix: gọi **`getLock(1)`** xác nhận `unlockTime` đã cập nhật sang **`T_moi`**, và gọi **`timeLeft(1)`** thấy thời gian còn lại tăng thêm.
6. **Chụp ảnh & ghi lại:**
   - Mở `https://sepolia.etherscan.io/tx/<TX_HASH_2>` (bấm **Click to show more** xem **Gas Used**, **Gas Price**, **Transaction Fee**, mở tab **Logs** xem event **`LockExtended`**).
   - Lưu ảnh vào `docs/images/ngay-4/06-sepolia-extend-lock-etherscan.png`.

---

### Bước 4: Chờ hết hạn & Ví 2 (`Beneficiary`) rút ETH thành công (`withdraw`)
1. Chờ đến khi bấm **`timeLeft(1)`** trên Remix trả về **`0`** (nên chờ thêm 10–15 giây sau khi về `0` để block tiếp theo trên Sepolia chắc chắn có `block.timestamp >= T_moi`).
2. Chuyển **MetaMask** sang **Ví 2 (`Beneficiary`)**. Xác nhận Remix hiển thị đúng Ví 2 và `VALUE = 0`.
3. Ở hàm **`withdraw`**, nhập **`1`** và bấm **transact** → xác nhận trên **MetaMask** → chờ ~12–20 giây.
4. Kiểm tra kết quả sau khi giao dịch thành công:
   - Trên Remix: gọi **`getLock(1)`** xác nhận **`withdrawn = true`**.
   - Trên Sepolia Etherscan (`https://sepolia.etherscan.io/tx/<TX_HASH_3>`):
     - Tab **Overview** (bấm **Click to show more**): ghi nhận **Block**, **Gas Used**, **Gas Price**, **Transaction Fee**, và dòng **Internal Txns** chuyển `0.001 ETH` từ contract `0xDD8d...e872` về **Ví 2**.
     - Tab **Logs**: xác nhận event **`Withdrawn`** (`id = 1`, `to = Ví 2`, `amount = 1000000000000000`).
     - Kiểm tra trang contract `0xDD8d00369a335487FFbffA418d023Ee2F60ce872`: **ETH Balance** trở về `0 ETH`.
5. **Chụp ảnh & lưu vào:**
   - `docs/images/ngay-4/07-sepolia-withdraw-thanh-cong-remix.png` (màn hình Remix có log thành công + `getLock(1)` hiện `withdrawn: true`)
   - `docs/images/ngay-4/08-sepolia-withdraw-thanh-cong-etherscan.png` (trang giao dịch + Gas Used / Internal Txns / Logs trên Sepolia Etherscan)

---

## 4. Kết quả thực tế sau khi demo trên Sepolia (30/11/2026)

- **Địa chỉ Ví 1 (`Owner`):** `0x1AaD4e18ED229096d352258B7aA48f8b2e91881c`
- **Địa chỉ Ví 2 (`Beneficiary`):** `0x2d80354D374aE1da75d634a428e4158B6979E7B6`
- **Các khóa đã thử nghiệm:** `Lock #1` (`unlockTime = 1796038043`, tạo & rút sau hạn) và `Lock #3` (rút sớm bị chặn → gia hạn lên `newUnlockTime = 1796051536` → rút sau hạn).

| Bước | Hàm / Thao tác | Người gọi | Tx Hash | Block | Gas Used | Gas Price (Gwei) | Tx Fee (ETH) | Event / Kết quả |
|---|---|---|---|---|---|---|---|---|
| 0 | `Deploy TimeLock` (29/11) | Ví 1 (`Owner`) | `0xbb586f9cb37c1894a9c986fd2b4238383d03d6b633779ad3ab4f9f31734203b0` | `12237487` | `10,214,749` | `1.500000015` | `0.015322123653221235` | Contract created (`Exact Match`) |
| 1 | `createLock(Ví 2, 1796038043)` + `0.001 ETH` (`id = 1`) | Ví 1 (`Owner`) | `0x1118dcad74d6ec6e875edf9cdf8a279a2b07c073e45117c1897adcd1dc5864bc` | `12243208` | `1,019,378` | `1.500000008` | `0.001529067008155024` | `LockCreated(1, ...)` |
| 2 | `withdraw(3)` trước hạn | Ví 2 (`Beneficiary`) | _(chặn ở `estimateGas`)_ | — | — | — | — | Revert `TimeLock: still locked` |
| 3 | `extendLock(3, 1796051536)` | Ví 1 (`Owner`) | `0x0f51c867254d5da2f19bfc1e2fb1d3421d763c37fbcd1a45e97b57f8c4aea9b8` | `12244250` | `34,784` | `1.500000008` | `0.000052176000278272` | Gia hạn thành công (`LockExtended`) |
| 4 | `withdraw(3)` sau hạn | Ví 2 (`Beneficiary`) | `0x78c79e412497e491e5084dcdd85144ca7703e84ab5ff8bfad68cfd3f5fe2b8a4` | `12244271` | `149,177` | `1.500000008` | `0.000223765501193416` | `Withdrawn(3, ...)` + chuyển `0.001 ETH` về Ví 2 |

Ảnh minh chứng đầy đủ (12 ảnh) được lưu trong `docs/images/ngay-4/` (`03-...png` đến `14-...png`).
