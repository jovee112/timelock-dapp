# Kết quả kiểm thử thủ công trên Remix VM (Ngày 2 – Phúc)

Tài liệu ghi nhận kết quả chạy thử thủ công hợp đồng `contracts/TimeLock.sol` trên **Remix VM** theo danh sách test case mục 4 trong `PHAN-CONG-NHIEM-VU.md` (các trường hợp phụ thuộc thời gian không tua được trong plugin Solidity Unit Testing) và checklist kiểm thử thủ công của Ngân.

---

## 1. Môi trường & dữ liệu thiết lập

| Hạng mục | Giá trị thực tế |
|---|---|
| Công cụ | Remix IDE `2.6.17` (`https://app.remix.live`) |
| Môi trường thực thi | `Remix VM (Osaka)` |
| Trình biên dịch | Solidity `0.8.24+commit.e11b9ed9` (0 lỗi, 0 cảnh báo) |
| Ngày thực hiện | 28/11/2026 |
| Địa chỉ contract `TimeLock` | `0xd9145CCE52D386f254917e481eB44e9943F39138` |
| Tài khoản `Owner` (`Account 1` trên Remix) | `0x5B38Da6a701c568545dCfcB03FcB875f56beddC4` (số dư ban đầu: `100.000 ETH`) |
| Tài khoản `Beneficiary` (`Account 2` trên Remix) | `0xAb8483F64d9C6d1EcF9b849Ae677dD3315835cb2` (số dư ban đầu: `100.000 ETH`) |
| Mốc thời gian khởi tạo (`now`) | `1795878861` (Unix timestamp, giây) |
| Thời điểm mở khóa (`unlockTime = now + 60`) | `1795878921` |

---

## 2. Bảng tổng hợp kết quả kiểm thử thủ công

| TC | Trường hợp kiểm thử | Đầu vào / Người gọi | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|---|---|---|---|---|---|
| Chuẩn bị | Deploy `TimeLock` và tạo 2 khóa (`Lock #1`: `1 ETH`, `Lock #2`: `0.5 ETH`) với `unlockTime = now + 60` | `Owner` gọi `createLock(Beneficiary, 1795878921)` | Deploy thành công; tạo `id = 1`, `id = 2`; phát event `LockCreated`; số dư contract = `1.5 ETH`; `getLocksOf(Owner)` trả `[1, 2]` | Deploy thành công (Block 1). `Lock #1` (`id = 1`, `1000000000000000000 wei`), `Lock #2` (`id = 2`, `500000000000000000 wei`) phát đúng event `LockCreated`. Số dư contract = `1.5 ETH`, `getLocksOf(Owner)` trả `[1, 2]` | **PASS** |
| **#12** | `timeLeft(1)` trước và sau khi hết hạn | Gọi `timeLeft(1)` tại nhiều thời điểm trước và sau `1795878921` | Giảm dần theo thời gian, bằng `0` khi hết hạn | Trước hạn: `55` (tại `t = 1795878867`) → `29` (tại `t = 1795878894`) → `8` (tại `t = 1795878913`). Sau hạn (`t >= 1795878936`): trả về `0` | **PASS** |
| **#14** | Owner gia hạn khóa đã hết hạn nhưng chưa rút | `Owner` gọi `extendLock(2, 1795879221)` sau `unlockTime` (`t = 1795878936`) | Revert với thông báo `TimeLock: lock already expired` | Giao dịch revert (Block 5): `Reason provided by the contract: "TimeLock: lock already expired".` | **PASS** |
| **#6 (sau hạn)** | Rút sau `unlockTime` bởi người không phải `beneficiary` *(bổ sung theo checklist Ngân)* | `Owner` (không phải `Beneficiary`) gọi `withdraw(1)` sau `unlockTime` | Revert với thông báo `TimeLock: caller is not beneficiary` | Giao dịch revert (Block 6): `Reason provided by the contract: "TimeLock: caller is not beneficiary".` | **PASS** |
| **#10** | Rút sau `unlockTime` bởi `beneficiary` | `Beneficiary` gọi `withdraw(1)` sau `unlockTime` | Nhận đủ `1 ETH`, phát event `Withdrawn`, `withdrawn = true`, số dư contract giảm `1 ETH` | Thành công (Block 7). `Beneficiary`: `100.000 ETH` → `100.999 ETH` (+1 ETH trừ gas). Contract: `1.5 ETH` → `0.5 ETH`. Event `Withdrawn(1, 0xAb84...35cb2, 1000000000000000000)`. `getLock(1).withdrawn == true` | **PASS** |
| **#11** | Rút lần thứ hai | `Beneficiary` gọi lại `withdraw(1)` sau khi đã rút | Revert với thông báo `TimeLock: already withdrawn` | Giao dịch revert (Block 8): `Reason provided by the contract: "TimeLock: already withdrawn".` | **PASS** |

**Tổng kết:** **6/6** bước/test case thủ công (bao gồm toàn bộ **TC #10, #11, #12, #14** và **TC #6 sau hạn**) đều **PASS**. Không phát hiện lỗi logic nào trong `contracts/TimeLock.sol`.

---

## 3. Chi tiết giao dịch, log và ảnh minh họa

### 3.1. Deploy `TimeLock` trên Remix VM
- **Block:** `1`
- **Tx Hash:** `0xc5281d04ca4d43c6813a10f3fa50d9a58894930d6db4168597ae5706c616819b`
- **Gas:** `transaction cost: 1,445,851 gas` | `execution cost: 1,296,547 gas`

![Deploy TimeLock trên Remix VM](images/ngay-2/01-deploy-remix-vm.png)

---

### 3.2. Tạo khóa (`Lock #1`, `Lock #2`) & TC #12 (`timeLeft` trước khi hết hạn)
- **Lock #1 (`1 ETH`):**
  - **Block:** `2` | **Tx Hash:** `0x029152724ce8b74bdff19c4915091c1124166cc2ace752013376153120cf4ba3`
  - **Gas:** `transaction cost: 227,598 gas` | `execution cost: 205,990 gas`
  - **Event `LockCreated`:** `id = 1`, `owner = 0x5B38Da6a701c568545dCfcB03FcB875f56beddC4`, `beneficiary = 0xAb8483F64d9C6d1EcF9b849Ae677dD3315835cb2`, `amount = 1000000000000000000`, `unlockTime = 1795878921`
- **Lock #2 (`0.5 ETH` / `500000000000000000 wei`):**
  - **Block:** `4` | **Tx Hash:** `0xa810d2457f6842d86dfc71a8ad1a1911f4f61d13a414aa7fd54793b322677076`
  - **Gas:** `transaction cost: 176,298 gas` | `execution cost: 154,690 gas`
  - **Event `LockCreated`:** `id = 2`, `amount = 500000000000000000`, `unlockTime = 1795878921`
- **Kết quả `timeLeft(1)` trước hạn:**
  - `t = 1795878867` → `55` giây
  - `t = 1795878894` → `29` giây
  - `t = 1795878913` → `8` giây (giảm dần đúng theo thời gian thực ngay cả khi không có giao dịch mới ở giữa)

![Tạo khóa và kiểm tra timeLeft trước khi hết hạn](images/ngay-2/02-create-lock-va-timeleft-truoc-han.png)

---

### 3.3. TC #14 – Owner gia hạn khóa đã hết hạn (`extendLock` revert)
- **Thời điểm gọi:** `t = 1795878936` (sau `unlockTime = 1795878921` được 15 giây)
- **Block:** `5` | **Tx Hash:** `0xfe127206abfbd0c3210fea2e0ee6ef36e78023d6dedf9a58a7d4b884e3e2b06a`
- **Gas:** `transaction cost: 29,035 gas` | `execution cost: 7,655 gas`
- **Lỗi revert:** `"TimeLock: lock already expired"`

![TC 14 - Owner gia hạn khóa đã hết hạn bị revert](images/ngay-2/03-tc14-gia-han-sau-han-revert.png)

---

### 3.4. TC #6 (sau hạn) – Người không phải `beneficiary` gọi `withdraw` bị revert
- **Người gọi:** `Owner` (`0x5B38Da6a701c568545dCfcB03FcB875f56beddC4`) gọi `withdraw(1)` sau khi `Lock #1` đã hết hạn
- **Block:** `6` | **Tx Hash:** `0x987a7456148be1d1dbae00e14c71f7ced8432b7f57f21130fe74eb6765496edf`
- **Gas:** `transaction cost: 26,442 gas` | `execution cost: 5,238 gas`
- **Lỗi revert:** `"TimeLock: caller is not beneficiary"`
- Kiểm tra `timeLeft(1)` sau hạn trả về **`0`**, `getLock(1)` vẫn có `withdrawn = false`.

![TC 6 sau hạn - Người không phải beneficiary gọi withdraw bị revert](images/ngay-2/04-tc6-khong-phai-beneficiary-rut-sau-han-revert.png)

---

### 3.5. TC #10 – `Beneficiary` rút tiền thành công sau `unlockTime`
- **Số dư trước rút:** `Beneficiary` = `100.000 ETH` | Contract `TimeLock` = `1.5 ETH`
- **Block:** `7` | **Tx Hash:** `0x1101440d2432b126ee4c21e5810608b624e419c8718c60cd8b91f78eb724911d`
- **Gas:** `transaction cost: 61,802 gas` | `execution cost: 40,598 gas`
- **Decoded Event `Withdrawn`:**
  - `id`: `1`
  - `to`: `0xAb8483F64d9C6d1EcF9b849Ae677dD3315835cb2`
  - `amount`: `1000000000000000000` (`1 ETH`)
- **Số dư sau rút:** `Beneficiary` = `100.999 ETH` | Contract `TimeLock` = `0.5 ETH`
- **Trạng thái sau rút:** `getLock(1).withdrawn == true`, `timeLeft(1) == 0`.

![TC 10 - Beneficiary rút tiền thành công sau unlockTime](images/ngay-2/05-tc10-beneficiary-rut-thanh-cong.png)

---

### 3.6. TC #11 – `Beneficiary` rút lần thứ hai bị revert
- **Block:** `8` | **Tx Hash:** `0x27b530ed3454eea6a2fde7ce0f1ff7e664896e925abdfd897463cce611b0e687`
- **Gas:** `transaction cost: 30,716 gas` | `execution cost: 9,512 gas`
- **Lỗi revert:** `"TimeLock: already withdrawn"`

![TC 11 - Beneficiary rút lần 2 bị revert](images/ngay-2/06-tc11-rut-lan-2-revert.png)

---

## 4. Ghi chú cho bước tổng hợp cuối Ngày 2 (Phong + Ngân)

1. **`contracts/TimeLock.sol`:** Hoạt động đúng với toàn bộ đặc tả ở mục 2 và mục 4; chưa phát hiện lỗi logic nào qua kiểm thử thủ công trên Remix VM.
2. **Lưu ý thao tác trên Remix IDE 2.6.17 (phục vụ demo Ngày 4):**
   - Ô nhập `VALUE` trong Remix 2.6.17 là `<input type="number">` không chấp nhận số thập phân tốt khi chọn đơn vị `Ether` (vd nhập `0.5 Ether` có thể bị xóa về rỗng = `0 wei`). Khi khóa số lẻ ETH (như `0.5 ETH` hoặc `0.01 ETH`), nên chuyển đơn vị sang **Gwei** hoặc **Wei** (vd `500000000000000000 wei` hoặc `10000000 gwei`).
   - Trên `Remix VM (Osaka)`, hàm `view` như `timeLeft(id)` phản ánh thời gian thực ngay cả khi chưa có giao dịch mới ở giữa.
3. **Lưu ý nhỏ cho `tests/TimeLock_test.sol` (Ngân):** Dòng 108–109 hiện đang có hai dòng chú thích `/// #value: 1000000000000000000` lặp lại liên tiếp trước hàm `testOwnerCanExtendLock()`; Ngân kiểm tra và xóa bớt 1 dòng nếu không cần thiết. _(Đã xử lý: dòng lặp đã được xóa ở commit `a7b5129`.)_
