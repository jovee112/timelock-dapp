# Hướng dẫn thiết lập môi trường (Ngày 1 – Phúc)

Tài liệu này hướng dẫn cả nhóm kết nối thư mục repo với **Remix IDE** qua `remixd`, đồng thời hướng dẫn thiết lập **MetaMask**, **Sepolia ETH** và **tài khoản Etherscan** phục vụ quá trình phát triển, kiểm thử và demo đề tài **TimeLock Contract**.

---

## 1. Kết nối thư mục repo với Remix IDE (`remixd`)

### Bước 1: Cài đặt Node.js và `remixd` (chỉ làm 1 lần trên mỗi máy)
1. Kiểm tra đã có Node.js chưa:
   ```bash
   node -v
   npm -v
   ```
   Nếu chưa có, tải và cài đặt bản LTS tại: https://nodejs.org
2. Cài đặt `remixd` toàn cục:
   ```bash
   npm install -g @remix-project/remixd
   ```
3. Kiểm tra cài đặt thành công:
   ```bash
   remixd --version
   ```

### Bước 2: Chạy `remixd` và kết nối vào Remix IDE
1. Mở terminal tại máy (hoặc Git Bash / PowerShell) và chạy lệnh (thay đúng đường dẫn tới thư mục `timelock-dapp` trên máy bạn):
   ```bash
   remixd -s "<ổ chứa thư mục>:\<tên thư mục>\<tên thư mục 2 nếu có>\timelock-dapp" --remix-ide https://app.remix.live
   ```
   > **Lưu ý:** Giữ nguyên cửa sổ terminal này đang chạy trong suốt thời gian làm việc trên Remix. Khi làm xong, nhấn `Ctrl + C` trong terminal đang chạy lệnh trên để tắt.

2. Mở trình duyệt, truy cập https://app.remix.live.
3. Ở thanh có file, search,... bên trái tìm plugin rồi tìm **remixd** và bật nó lên
4. Trên popup xác nhận hiện ra, bấm **Connect**.
5. Khi kết nối thành công, bạn sẽ thấy các thư mục `contracts/`, `tests/`, `docs/` của repo ngay trong Remix. Mọi chỉnh sửa trên Remix sẽ lưu trực tiếp xuống máy để bạn `git add / commit / push` lên nhánh `dev`.

---

## 2. Cài đặt MetaMask và tạo 2 ví testnet riêng

> **Cảnh báo bảo mật:** Tuyệt đối **không dùng ví có tiền thật** cho bài tập lớn. Không chia sẻ Secret Recovery Phrase (seed phrase) hoặc Private Key lên GitHub hay nhóm chat.

1. Cài tiện ích mở rộng **MetaMask** cho trình duyệt (Chrome / Edge / Firefox) từ trang chính thức: https://metamask.io
2. Tạo một ví mới dành riêng cho môn học/testnet.
3. Tạo thêm **Account thứ 2** trong cùng MetaMask (bấm vào tên Account ở trên cùng → **Add account or hardware wallet** → **Add a new Ethereum account**) để có đủ 2 ví demo:
   - **Ví 1 (rename thành `Owner` / Người tạo khóa):** dùng để deploy contract, gọi `createLock` (gửi ETH vào khóa) và `extendLock`.
   - **Ví 2 (rename thành `Beneficiary` / Người thụ hưởng):** dùng để kiểm tra rút sớm bị chặn và gọi `withdraw` sau khi hết hạn.
4. Bật hiển thị mạng thử nghiệm (Testnets) trong MetaMask:
   - Bấm vào biểu tượng menu 3 gạch ngang (☰) ở góc trên bên phải màn hình, chọn Networks (hoặc vào Settings → Advanced). Tìm mục Show test networks và gạt công tắc sang bật (màu xanh).
Verification: Công tắc Show test networks chuyển sang trạng thái bật và danh sách mạng thử nghiệm xuất hiện.
   - Quay lại giao diện chính, tìm Tokens và nhìn xuống dưới thấy All default network, ấn vào rồi kéo xuống tìm chọn Sepolia. Verification: Màn hình chính của MetaMask hiển thị đơn vị tiền tệ là SepoliaETH

---

## Mục 3: Xin Sepolia ETH từ Faucet cho cả 2 ví

Các trang Faucet thường giới hạn số lần nhận mỗi 24 giờ theo tài khoản hoặc địa chỉ IP. Để tránh bị chặn giới hạn khi xin cho 2 ví liên tiếp, bạn nên áp dụng cách **xin tập trung vào Ví 1 (`Owner`) rồi chuyển chia sang Ví 2 (`Beneficiary`)**.

### Bước 1: Sao chép địa chỉ Ví 1 (`Account 1`)
1. Mở tiện ích **MetaMask** trên trình duyệt và đảm bảo mạng đang chọn ở góc trên là **Sepolia**.
2. Đảm bảo bạn đang đứng ở **Account 1** (Ví Owner).
3. Bấm trực tiếp vào dãy địa chỉ ví (`0x...`) ngay bên dưới tên tài khoản để sao chép vào bộ nhớ tạm.

### Bước 2: Nhận SepoliaETH miễn phí từ Faucet
Chọn một trong hai cách dưới đây (ưu tiên Cách 1 vì nhanh nhất):

* **Cách 1: Dùng Google Cloud Web3 Faucet (Nhanh, nhận ngay `0.05 ETH`)**
  1. Truy cập: https://cloud.google.com/application/web3/faucet/ethereum/sepolia
  2. Đăng nhập bằng tài khoản Google (Gmail) của bạn.
  3. Dán địa chỉ **Account 1** vào ô *Wallet Address* và bấm **Receive 0.05 Sepolia ETH**.

* **Cách 2: Dùng Sepolia PoW Faucet (Nếu Google Faucet hết hạn mức hoặc muốn nhận nhiều hơn)**
  1. Truy cập: https://sepolia-faucet.pk910.de
  2. Dán địa chỉ **Account 1**, xác nhận mã Captcha và bấm **Start Mining**.
  3. Giữ nguyên tab trình duyệt khoảng **3 – 5 phút** cho đến khi số ETH đào được đạt tối thiểu `0.05 SepoliaETH`.
  4. Bấm **Stop Mining & Claim Rewards** để rút ETH về ví.

> **Các nguồn Faucet dự phòng khác (nếu 2 nguồn trên bảo trì):**
> * Alchemy Sepolia Faucet: https://www.alchemy.com/faucets/ethereum-sepolia
> * QuickNode Sepolia Faucet: https://faucet.quicknode.com/ethereum/sepolia

### Bước 3: Chuyển một phần phí gas sang Ví 2 (`Account 2`)
1. Trên MetaMask, chuyển sang **Account 2** (Ví Beneficiary) và sao chép địa chỉ của ví này.
2. Chuyển ngược lại **Account 1** (đã có `0.05 SepoliaETH`).
3. Bấm nút **Send**, dán địa chỉ của **Account 2** vào ô người nhận.
4. Nhập số lượng là **`0.015`** SepoliaETH (đủ để Ví 2 trả phí gas thực hiện nhiều giao dịch `withdraw` khi demo) và bấm **Confirm**.

### Kiểm tra hoàn thành Mục 3:
* Kiểm tra số dư trên MetaMask ở mạng **Sepolia**:
  * **Account 1:** Còn khoảng `0.034 SepoliaETH` (dùng để deploy contract và tạo khóa `createLock`).
  * **Account 2:** Có `0.015 SepoliaETH` (dùng để test rút tiền `withdraw`).

---

## Mục 4: Tạo tài khoản Etherscan và lấy API Key

Etherscan API Key dùng để tích hợp vào plugin **Contract Verification** trên Remix IDE, giúp công khai mã nguồn Smart Contract lên mạng Sepolia Etherscan sau khi deploy.

### Bước 1: Đăng ký và kích hoạt tài khoản Etherscan
1. Truy cập trang đăng ký: https://etherscan.io/register
2. Điền đầy đủ thông tin (**Username**, **Email Address**, **Password**), tích chọn đồng ý điều khoản và hoàn tất đăng ký. *(Lưu ý: Tài khoản này dùng chung cho cả mạng chính và mạng thử nghiệm Sepolia Etherscan).*
3. Mở hộp thư email bạn vừa đăng ký, tìm email từ Etherscan và bấm vào liên kết kích hoạt tài khoản.

### Bước 2: Tạo API Key miễn phí
1. Đăng nhập vào Etherscan tại: https://etherscan.io/login
2. Truy cập trực tiếp trang quản lý API Key: https://etherscan.io/apidashboard
3. Bấm nút **`+ Add`** (màu xanh dương).
4. Trong hộp thoại hiện ra, nhập tên gợi nhớ bất kỳ (ví dụ: `TimeLock-dapp`) và bấm **Create New API Key**.

### Bước 3: Lưu trữ bảo mật API Key
1. Sau khi tạo xong, sao chép chuỗi ký tự ngẫu nhiên ở cột **API Key Token**.
2. Lưu chuỗi này vào một file ghi chú cá nhân (như Notepad) trên máy tính để sử dụng ở bước Verify Contract trên Remix IDE.

> **Cảnh báo bảo mật:** Tuyệt đối **không** dán trực tiếp API Key vào mã nguồn dự án và **không** đẩy (commit/push) lên kho lưu trữ GitHub công khai.

## Checklist hoàn thành Ngày 1 (Phúc)

- [x] Chuyển sang nhánh `dev` và đồng bộ code mới nhất.
- [x] Cài đặt thành công `remixd` trên máy.
- [x] Kết nối thử `remixd` với https://remix.ethereum.org thành công.
- [x] Gửi hướng dẫn kết nối `remixd` cho cả nhóm.
- [x] Cài MetaMask, tạo 2 ví testnet (Owner & Beneficiary) trên mạng Sepolia.
- [x] Xin được Sepolia ETH cho cả 2 ví.
- [x] Tạo xong tài khoản Etherscan và có API Key.
