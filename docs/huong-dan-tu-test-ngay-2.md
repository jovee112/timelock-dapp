# Hướng dẫn tự chạy kiểm thử thủ công trên Remix VM (Ngày 2 – Phúc)

Tài liệu này hướng dẫn từng bước để bạn **tự tay biên dịch, deploy và kiểm thử thủ công** hợp đồng `contracts/TimeLock.sol` trên **Remix VM** (không cần đăng nhập Remix, không cần MetaMask hay Sepolia ETH).

---

## Bước 1: Mở `TimeLock.sol` trong Remix IDE

### Cách 1 (Khuyên dùng): Kết nối trực tiếp repo bằng `remixd`
1. Mở PowerShell/Terminal trên máy và chạy:
   ```powershell
   remixd -s "d:\Newfolder\BTL_BLockchain\timelock-dapp" --remix-ide https://app.remix.live
   ```
   *(Giữ nguyên cửa sổ terminal này khi đang làm việc; làm xong bấm `Ctrl + C` để tắt.)*
2. Mở trình duyệt vào https://app.remix.live.
3. Ở cột trái **File Explorer** → bấm ô chọn Workspace (mặc định là `default_workspace`) → chọn **Connect to Localhost** → bấm **Connect**.
4. Mở thư mục `contracts/` → chọn file **`TimeLock.sol`**.

### Cách 2 (Nhanh, không cần chạy `remixd`)
1. Mở https://app.remix.live.
2. Trong **File Explorer**, bấm biểu tượng **Upload files** (mũi tên đi lên) và chọn file `d:\Newfolder\BTL_BLockchain\timelock-dapp\contracts\TimeLock.sol`.

---

## Bước 2: Biên dịch (`Compile`) contract

1. Chọn biểu tượng **Solidity Compiler** (cột công cụ bên trái).
2. Ở mục **COMPILER**, chọn đúng phiên bản **`0.8.24+commit.e11b9ed9`** (khớp với `pragma solidity ^0.8.24;`).
3. Bấm **Compile TimeLock.sol**.
4. Khi thấy biểu tượng **dấu tích xanh** trên icon Compiler là biên dịch thành công, không có lỗi.

---

## Bước 3: Deploy `TimeLock` lên Remix VM

1. Chọn biểu tượng **Deploy & Run Transactions** (cột bên trái).
2. Kiểm tra mục **ENVIRONMENT**: để mặc định là **Remix VM** (ví dụ `Remix VM (Osaka)` hoặc `Remix VM (Cancun)`).
3. Xem mục **ACCOUNT** (Remix cấp sẵn nhiều tài khoản mẫu, mỗi tài khoản có `100 ETH` ảo):
   - **Account 1** (`0x5B38...eddC4`): đóng vai **`Owner`** (người tạo khóa và gửi ETH).
   - **Account 2** (`0xAb84...35cb2`): đóng vai **`Beneficiary`** (người thụ hưởng, được rút ETH khi hết hạn).
   - > **Mẹo:** Chuyển tạm sang **Account 2**, bấm nút **Copy** cạnh địa chỉ ví để lưu địa chỉ `Beneficiary` ra Notepad, rồi chuyển lại về **Account 1** (`Owner`).
4. Ở mục **CONTRACT**, đảm bảo đang chọn **`TimeLock - contracts/TimeLock.sol`**.
5. Bấm nút **Deploy** (màu cam).
6. Mở khung **Deployed Contracts** bên dưới (sẽ xuất hiện `TIMELOCK AT 0x...`), bấm mở rộng để thấy toàn bộ các nút gọi hàm:
   - Nút **màu đỏ**: hàm `payable` (gửi kèm ETH) → `createLock`
   - Nút **màu cam**: hàm thay đổi trạng thái (tốn gas) → `extendLock`, `withdraw`
   - Nút **màu xanh**: hàm đọc `view` (không tốn gas) → `getLock`, `getLocksOf`, `timeLeft`, `lockCount`, `MAX_LOCK_DURATION`

---

## Bước 4: Lấy mốc thời gian `unlockTime` (`hiện tại + 60 giây`)

Bạn cần một mốc Unix timestamp (đơn vị **giây**, gồm **10 chữ số**, không phải mili-giây 13 chữ số). Chọn 1 trong 2 cách:

- **Cách 1 (PowerShell – nhanh nhất):** Chạy lệnh sau để lấy ngay giá trị `hiện tại + 60 giây`:
  ```powershell
  [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() + 60
  ```
- **Cách 2 (Web):** Mở https://www.epochconverter.com → lấy số **Current Unix epoch time** rồi tự cộng thêm `60` (hoặc `90` nếu bạn muốn có thêm thời gian thao tác chậm rãi hơn).

Ghi lại số này ra nháp, gọi là **`T`**.

---

## Bước 5: Tạo 2 khóa thử nghiệm (`Lock #1` và `Lock #2`)

Đảm bảo mục **ACCOUNT** đang chọn **Account 1 (`Owner`)**.

### Tạo Lock #1 (`1 ETH`) — dùng cho TC #12, #6, #10, #11
1. Tại ô **VALUE**, nhập **`1`** và chọn đơn vị là **`Ether`**.
2. Mở rộng hàm **`createLock`** (nút đỏ):
   - `beneficiary`: dán địa chỉ **Account 2** (`0xAb84...35cb2`)
   - `unlockTime`: nhập số **`T`** đã tính ở Bước 4
3. Bấm **transact**.
4. Nhìn xuống **Terminal** (góc dưới bên phải): thấy dấu tích xanh → bấm mũi tên mở rộng giao dịch để kiểm tra mục **`logs`** có event **`LockCreated`** với `id = 1`, `amount = 1000000000000000000`.

### Tạo Lock #2 (`0.5 ETH`) — dùng cho TC #14 (gia hạn khóa đã hết hạn)
1. Tại ô **VALUE**, chọn đơn vị là **`Wei`** và nhập **`500000000000000000`** *(tương đương `0.5 ETH`)*.
   > **Lưu ý quan trọng:** Trên Remix bản mới (`2.6.x`), ô `VALUE` đôi khi không nhận số thập phân `0.5` khi chọn đơn vị `Ether` (sẽ tự xóa thành `0` và báo lỗi `amount must be > 0`). Vì vậy với số lẻ ETH, hãy đổi sang đơn vị **`Wei`** hoặc **`Gwei`** (`500000000 gwei`).
2. Gọi lại **`createLock`** với cùng `beneficiary` (Account 2) và `unlockTime` = **`T`**, bấm **transact**.
3. Kiểm tra Terminal thấy event `LockCreated` với `id = 2`, số dư contract lúc này là **`1.5 ETH`**.
4. **Đặt lại ô `VALUE` về `0`** ngay sau khi tạo khóa xong để tránh gửi nhầm ETH ở các bước sau.
5. *(Tùy chọn)* Gọi `getLocksOf` với địa chỉ **Account 1** → sẽ trả về `1, 2`.

---

## Bước 6: Thực hiện lần lượt các Test Case thủ công

### 1. TC #12 (Phần 1) – Kiểm tra `timeLeft` trước khi hết hạn
1. Ở hàm **`timeLeft`** (nút xanh), nhập **`1`** rồi bấm **call**.
   - **Kỳ vọng:** Trả về số giây dương (ví dụ `55`, `48`...).
2. Đợi khoảng **15–20 giây**, bấm **call** lại `timeLeft(1)`.
   - **Kỳ vọng:** Giá trị **giảm dần** (ví dụ xuống còn `35`, `15`...).
3. *(Chụp ảnh màn hình nếu bạn muốn lưu minh chứng của riêng mình.)*

---

### ⏳ Chờ khóa hết hạn
- Tiếp tục bấm `timeLeft(1)` cho đến khi kết quả trả về **`0`** (tức là đã qua đủ 60 giây so với lúc tạo khóa). Khi `timeLeft(1) == 0`, chuyển sang các bước bên dưới.

---

### 2. TC #14 – `Owner` gia hạn khóa đã hết hạn (phải bị chặn)
1. Đảm bảo đang chọn **Account 1 (`Owner`)** và `VALUE = 0`.
2. Mở rộng hàm **`extendLock`** (nút cam):
   - `id`: **`2`**
   - `newUnlockTime`: nhập **`T + 300`** (cộng thêm 300 giây vào số `T`)
3. Bấm **transact**.
4. **Kỳ vọng:** Terminal hiện dấu **X đỏ** (revert) với thông báo chính xác:
   ```text
   Reason provided by the contract: "TimeLock: lock already expired".
   ```

---

### 3. TC #6 (sau hạn) – Người không phải `Beneficiary` gọi `withdraw` (phải bị chặn)
1. Vẫn đang ở **Account 1 (`Owner`)** (không phải người thụ hưởng của Lock #1).
2. Ở hàm **`withdraw`** (nút cam), nhập **`1`** và bấm **transact**.
3. **Kỳ vọng:** Terminal hiện dấu **X đỏ** (revert) với thông báo chính xác:
   ```text
   Reason provided by the contract: "TimeLock: caller is not beneficiary".
   ```

---

### 4. TC #12 (Phần 2) – Xác nhận `timeLeft` sau hạn
1. Bấm **call** `timeLeft(1)` → **Kỳ vọng:** `0`.
2. Bấm **call** `getLock(1)` → **Kỳ vọng:** `withdrawn` vẫn là `false`, `amount` là `1000000000000000000`.

---

### 5. TC #10 – `Beneficiary` rút tiền thành công sau `unlockTime`
1. Đổi mục **ACCOUNT** sang **Account 2 (`Beneficiary`)** (`0xAb84...35cb2`).
2. Quan sát số dư trước khi rút:
   - **Account 2:** `100.000 ETH`
   - **Contract `TimeLock`:** `1.5 ETH`
3. Ở hàm **`withdraw`**, nhập **`1`** và bấm **transact**.
4. **Kỳ vọng:**
   - Terminal hiện **dấu tích xanh**.
   - Số dư **Account 2** tăng lên **`~100.999 ETH`** (nhận đủ `1 ETH`, chỉ trừ phí gas nhỏ).
   - Số dư **Contract** giảm từ `1.5 ETH` xuống **`0.5 ETH`** (còn lại tiền của Lock #2).
   - Mở rộng giao dịch trong Terminal → mục **`logs`** có event **`Withdrawn`** với `id = 1`, `to = 0xAb84...35cb2`, `amount = 1000000000000000000`.
   - Gọi lại **`getLock(1)`** → trường cuối cùng **`withdrawn`** đã đổi thành **`true`**.

---

### 6. TC #11 – `Beneficiary` rút lần thứ hai (phải bị chặn)
1. Vẫn giữ **Account 2 (`Beneficiary`)**.
2. Gọi lại **`withdraw`** với `id = 1`, bấm **transact**.
3. **Kỳ vọng:** Terminal hiện dấu **X đỏ** (revert) với thông báo chính xác:
   ```text
   Reason provided by the contract: "TimeLock: already withdrawn".
   ```

---

## Các lỗi thường gặp khi tự thao tác

| Hiện tượng / Lỗi | Nguyên nhân | Cách khắc phục |
|---|---|---|
| `TimeLock: amount must be > 0` dù đã gõ `0.5` | Ô `VALUE` trong Remix không nhận số thập phân ở đơn vị `Ether` | Đổi đơn vị sang `Wei` (`500000000000000000`) hoặc `Gwei` (`500000000`) |
| `TimeLock: unlock time too far` | Nhập nhầm timestamp mili-giây (13 chữ số) thay vì giây (10 chữ số) | Bỏ 3 chữ số cuối hoặc dùng lệnh PowerShell ở Bước 4 |
| `TimeLock: unlock time must be in the future` | Số `T` đã trôi qua trước khi bấm `createLock` | Lấy lại `T = hiện tại + 90` giây |
| Giao dịch `withdraw` báo `caller is not beneficiary` ở TC #10 | Quên chuyển Account từ `Account 1` sang `Account 2` | Chọn lại **Account 2** ở mục **ACCOUNT** |
| Chạy xong bị dính thư mục `artifacts/`, `.deps/` trong Git | Remix tự sinh khi biên dịch | `.gitignore` của repo đã chặn sẵn; kiểm tra `git status` trước khi commit |
