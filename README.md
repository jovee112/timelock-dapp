# TimeLock Contract

Bài tập lớn môn **CSE465 – Chuỗi khối và Công nghệ sổ cái phân tán**

**Đề T:** Viết hợp đồng thông minh "time-lock contract" cho phép mở khóa sau thời gian định trước.

## Thành viên

| Thành viên | Phụ trách | Thư mục |
|---|---|---|
| Phong – _(họ tên đầy đủ, MSSV)_ | Viết smart contract | `contracts/` |
| Phúc – _(họ tên đầy đủ, MSSV)_ | Deploy Sepolia, verify, demo | `docs/` (ảnh, kịch bản demo) |
| Ngân – _(họ tên đầy đủ, MSSV)_ | Kiểm thử, tổng hợp báo cáo | `tests/`, `docs/` |

## Công nghệ

- Solidity 0.8.24
- Remix IDE (https://remix.ethereum.org): viết, biên dịch, test, deploy
- remixd: kết nối Remix với thư mục trên máy để code nằm trong repo Git
- Ví MetaMask, mạng thử nghiệm Ethereum Sepolia, Etherscan

## Cấu trúc thư mục

```
timelock-dapp/
├── contracts/          # Smart contract (TimeLock.sol)
├── tests/              # Unit test cho plugin Solidity Unit Testing (TimeLock_test.sol)
├── docs/               # Báo cáo, sơ đồ, ảnh chụp kết quả
├── PHAN-CONG-NHIEM-VU.md
└── README.md
```

## Kết nối Remix với thư mục dự án (remixd)

Cần cài Node.js trước. Làm một lần trên mỗi máy:

```bash
npm install -g @remix-project/remixd
```

Mỗi lần làm việc:

1. Mở terminal, chạy (thay đường dẫn bằng thư mục repo trên máy mình):
   ```bash
   remixd -s "E:\duong-dan\timelock-dapp" --remix-ide https://remix.ethereum.org
   ```
2. Mở https://remix.ethereum.org, ở khung **File Explorer** chọn workspace **localhost** (Connect to Localhost) và xác nhận kết nối.
3. Sửa file trong Remix là file trên máy được cập nhật ngay, sau đó commit và push bằng Git như bình thường.
4. Làm xong thì tắt remixd bằng `Ctrl + C`.

> Không dùng được remixd thì làm trong workspace mặc định của Remix, xong việc chép file về thư mục repo rồi commit.

## Quy trình trên Remix

| Bước | Plugin trong Remix | Việc cần làm |
|---|---|---|
| Biên dịch | Solidity Compiler | Chọn compiler `0.8.24`, bấm Compile `TimeLock.sol` |
| Chạy thử | Deploy & Run Transactions | Môi trường **Remix VM**, deploy rồi gọi hàm ở khung Deployed Contracts |
| Unit test | Solidity Unit Testing | Chọn thư mục `tests/`, bấm Run |
| Deploy Sepolia | Deploy & Run Transactions | Môi trường **Injected Provider - MetaMask**, ví đang ở mạng Sepolia |
| Verify | Contract Verification | Chọn mạng Sepolia, nhập địa chỉ contract đã deploy |

**Lưu ý khi thử chức năng mở khóa:**

- `unlockTime` là Unix timestamp (giây). Lấy giá trị hiện tại tại https://www.epochconverter.com rồi cộng thêm 60–120 giây để thử nhanh.
- Ô **Value** ở Deploy & Run là số ETH gửi kèm khi gọi `createLock`. Nhớ chọn đúng đơn vị (wei / gwei / ether).
- Đổi tài khoản ở ô **Account** để thử vai trò người tạo khóa và người thụ hưởng.

## Kết quả triển khai

- Địa chỉ contract trên Sepolia: `0xDD8d00369a335487FFbffA418d023Ee2F60ce872`
- Link Etherscan: https://sepolia.etherscan.io/address/0xDD8d00369a335487FFbffA418d023Ee2F60ce872#code
- Giao dịch deploy: https://sepolia.etherscan.io/tx/0xbb586f9cb37c1894a9c986fd2b4238383d03d6b633779ad3ab4f9f31734203b0

## Quy trình Git

- **`main`**: bản ổn định, chỉ cập nhật khi merge từ `dev`.
- **`dev`**: nhánh làm việc hằng ngày.

```bash
git checkout dev
git pull                 # lấy code mới nhất trước khi làm
git add .
git commit -m "mô tả ngắn việc đã làm"
git pull                 # lấy lại trước khi đẩy để tránh xung đột
git push
```

- Mỗi người làm trong thư mục mình phụ trách, báo trước khi sửa file của người khác.
- Không commit thư mục `artifacts/`, `.deps/`, `.states/` do Remix tự sinh.

## Lưu ý bảo mật

- Chỉ dùng ví MetaMask riêng cho testnet, không dùng ví có tiền thật.
- Không chia sẻ private key hay cụm từ khôi phục (seed phrase) qua chat hoặc đưa lên GitHub.
