# Hướng dẫn triển khai và xác minh trên Sepolia (Ngày 3 – Phúc)

Tài liệu này hướng dẫn từng bước thực hiện nhiệm vụ **Ngày 3 (29/11/2026)** của **Phúc**: deploy bản cuối `contracts/TimeLock.sol` lên mạng **Sepolia**, verify mã nguồn trên **Sepolia Etherscan**, và cập nhật kết quả vào `README.md`.

---

## 1. Kiểm tra trước khi bắt đầu

- [x] Đang ở nhánh `dev` và đã kéo bản code mới nhất (`git checkout dev && git pull`). **Không chỉnh sửa `contracts/TimeLock.sol`** (bản cuối đã được Phong chốt và pass 12/12 unit test + 6/6 test thủ công).
- [x] Ví **MetaMask** đã chuyển sang mạng **Sepolia** và đang chọn **Ví 1 (`Owner`)**.
- [x] Ví 1 có sẵn **Sepolia ETH** (cần khoảng `0.02 – 0.05 SepoliaETH` để thoải mái trả phí gas deploy và dùng cho demo Ngày 4).
- [x] Đã có tài khoản **Etherscan** và **Etherscan API Key** (tạo tại https://etherscan.io/myapikey).

---

## 2. Bước 1: Mở `contracts/TimeLock.sol` trong Remix IDE

1. Chạy `remixd` để mở đúng bản contract cuối trong repo:
   ```powershell
   remixd -s "d:\Newfolder\BTL_BLockchain\timelock-dapp" --remix-ide https://app.remix.live/
   ```
2. Mở https://app.remix.live/ → **File Explorer** → chọn Workspace **Connect to Localhost** → **Connect**.
3. Mở file **`contracts/TimeLock.sol`**.

---

## 3. Bước 2: Biên dịch (`Compile`) đúng cấu hình

> **Lưu ý quan trọng:** Các thông số biên dịch dưới đây phải **giữ nguyên và ghi nhớ** để bước Verify khớp 100% bytecode.

1. Mở tab **Solidity Compiler** (cột trái).
2. Thiết lập:
   - **COMPILER:** `0.8.24+commit.e11b9ed9`
   - **LANGUAGE:** `Solidity`
   - **EVM VERSION:** để mặc định (`default`)
   - **Enable optimization:** để mặc định (**không tích**; nếu có tích thì ghi nhớ `runs = 200`)
3. Bấm **Compile TimeLock.sol** → xác nhận hiện **dấu tích xanh** (0 lỗi).

---

## 4. Bước 3: Deploy lên Sepolia bằng MetaMask

1. Mở tab **Deploy & Run Transactions** (cột trái).
2. Ở mục **ENVIRONMENT**, bấm ô đang hiện **`Remix VM`** → chọn **`WalletConnect`** → chọn **`MetaMask`**.
   - Nếu MetaMask hiện popup yêu cầu kết nối → chọn **Ví 1 (`Owner`)** và bấm **Connect**.
   - Kiểm tra ngay bên dưới mục Deploy phải hiển thị **`Sepolia (11155111) network`**.
   - Kiểm tra mục **ACCOUNT** khớp với địa chỉ **Ví 1** và hiển thị đúng số dư Sepolia ETH.
3. Đảm bảo ô **VALUE** đang là **`0`**.
4. Ở mục **CONTRACT**, chọn **`TimeLock - contracts/TimeLock.sol`**.
5. Bấm **Deploy** (nút xanh) → popup **MetaMask** hiện ra → kiểm tra mạng **Sepolia**, bấm **Confirm**.
6. Chờ khoảng **12–20 giây** để giao dịch được xác nhận trên blockchain Sepolia.
7. Khi Terminal của Remix hiện dấu tích xanh, **lưu lại ngay các thông tin sau**:
   - **Địa chỉ contract (`contract address`)**: `0x...`
   - **Transaction Hash (`transaction hash`)**: `0x...`
   - Mở `https://sepolia.etherscan.io/tx/<TX_HASH>` để ghi nhận **Block**, **Gas Used**, **Transaction Fee** và chụp ảnh làm minh chứng cho Chương 3.

---

## 5. Bước 4: Verify contract trên Sepolia Etherscan

`TimeLock` là hợp đồng single-file, không có tham số `constructor`, license `MIT` nên verify rất nhanh.

### Cách 1 (Ưu tiên theo phân công): Dùng plugin `Contract Verification` trên Remix
1. Bấm biểu tượng **Plugin Manager** (hình phích cắm ở góc dưới bên trái Remix).
2. Tìm **`Contract Verification`** và bấm **Activate**.
3. Mở tab **Contract Verification** vừa xuất hiện ở cột trái (nếu chưa thấy thì cuộn cột trái xuống dưới, nó nằm phía dưới biểu tượng **Plugins**):
   - Vào tab **Settings** → ở ô **Chain**, chọn **`Ethereum Testnet Sepolia (11155111)`** → cuộn xuống mục **Etherscan** bên dưới → dán **Etherscan API Key** của bạn → bấm **Save**.
   - Quay lại tab **Verify**:
     - **Chain:** **`Ethereum Testnet Sepolia (11155111)`**
     - **Contract Address:** dán địa chỉ contract vừa deploy ở Bước 3
     - **Contract Name:** `TimeLock` (trong `contracts/TimeLock.sol`)
     - **Constructor Arguments:** để trống *(vì `TimeLock` không có constructor)*
   - Tích chọn **Etherscan** ở danh sách verifier bên dưới (có thể chọn kèm Sourcify nếu muốn) rồi bấm **Verify**.
4. Chờ vài giây đến khi hiện thông báo verify thành công.

### Cách 2 (Dự phòng): Verify trực tiếp trên Sepolia Etherscan
*(Dùng cách này nếu plugin Remix báo lỗi API hoặc không kết nối được Etherscan.)*
1. Mở `https://sepolia.etherscan.io/address/<DIA_CHI_CONTRACT>#code`.
2. Bấm **Verify and Publish**.
3. Chọn các thông số khớp Bước 2:
   - **Compiler Type:** `Solidity (Single file)`
   - **Compiler Version:** `v0.8.24+commit.e11b9ed9`
   - **Open Source License Type:** `3) MIT License (MIT)`
4. Bấm **Continue**, sau đó:
   - **Optimization:** chọn `No` (hoặc `Yes` với `200` nếu Bước 2 có bật)
   - Dán toàn bộ nội dung file `contracts/TimeLock.sol` vào ô mã nguồn
   - Để trống phần **Constructor Arguments**
   - Hoàn thành xác thực và bấm **Verify and Publish**.

### Kiểm tra kết quả Verify và chụp ảnh minh chứng
Mở `https://sepolia.etherscan.io/address/<DIA_CHI_CONTRACT>#code` và xác nhận:
- Tab **Contract** có **dấu tích xanh** và dòng **`Source Code Verified (Exact Match)`**.
- Hiển thị đầy đủ 3 tab con **Code**, **Read Contract** và **Write Contract** với các hàm của `TimeLock`.
- Để mở trang **Transaction Deploy** từ trang Contract: ở ô **More Info** → dòng **CONTRACT CREATOR**, bấm vào mốc thời gian màu xanh cạnh địa chỉ ví (hoặc vào tab **Transactions** của ví deploy, chọn dòng có cột **To** là **`Create: TimeLock`**), sau đó bấm **Click to show more** để xem đầy đủ **Gas Used**.
- Chụp ảnh trang **Contract (Verified)**, **Read/Write Contract** và **Transaction Deploy** lưu vào `docs/images/ngay-3/`.

---

## 6. Bước 5: Cập nhật repo và chuẩn bị merge `main`

1. Cập nhật mục **Kết quả triển khai** trong `README.md`:
   - Địa chỉ contract trên Sepolia: `<DIA_CHI_CONTRACT>`
   - Link Etherscan: `https://sepolia.etherscan.io/address/<DIA_CHI_CONTRACT>#code`
2. Đánh dấu `[x]` mục của **Phúc** trong **Mục 7 (Ngày 3)** của `PHAN-CONG-NHIEM-VU.md`.
3. Đẩy lên nhánh `dev`:
   ```bash
   git add README.md PHAN-CONG-NHIEM-VU.md docs/
   git commit -m "docs: deploy va verify TimeLock len Sepolia, cap nhat README"
   git pull
   git push
   ```
4. Báo lại cả nhóm để thực hiện **merge `dev` vào `main`** (chốt mốc ổn định cuối Ngày 3).

---

## 7. Kết quả Deploy & Verify thực tế (Ngày 3 – 29/11/2026)

| Thông tin | Giá trị thực tế |
|---|---|
| Mạng | Ethereum Testnet Sepolia (`Chain ID: 11155111`) |
| Ví deploy (`Owner`) | `0x1AaD4e18ED229096d352258B7aA48f8b2e91881c` |
| Địa chỉ contract `TimeLock` | `0xDD8d00369a335487FFbffA418d023Ee2F60ce872` |
| Deploy Tx Hash | `0xbb586f9cb37c1894a9c986fd2b4238383d03d6b633779ad3ab4f9f31734203b0` |
| Block Number | `12237487` (`Nov-29-2026 02:59:48 PM +UTC`) |
| Gas Limit / Gas Used (Deploy) | `10,296,986` / `10,214,749` (`99.2%`) |
| Gas Price / Transaction Fee | `1.500000015 Gwei` / `0.015322123653221235 ETH` |
| Trạng thái Verify | `Source Code Verified (Exact Match)` – Solidity `v0.8.24+commit.e11b9ed9`, Optimization: `No` |
| Link Sepolia Etherscan (đã verify) | https://sepolia.etherscan.io/address/0xDD8d00369a335487FFbffA418d023Ee2F60ce872#code |
| Link Transaction Deploy | https://sepolia.etherscan.io/tx/0xbb586f9cb37c1894a9c986fd2b4238383d03d6b633779ad3ab4f9f31734203b0 |
| Ảnh minh chứng | `docs/images/ngay-3/` (`verify-contract.png`, `tx-details-1.png`, `tx-details-2.png`, `cac-ham-cua-read-contract.png`, `cac-ham-cua-write-contract.png`) |
