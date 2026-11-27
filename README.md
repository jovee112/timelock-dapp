# TimeLock DApp

Bài tập lớn môn **CSE465 – Chuỗi khối và Công nghệ sổ cái phân tán**

**Đề T:** Viết hợp đồng thông minh "time-lock contract" cho phép mở khóa sau thời gian định trước.

## Thành viên

| Thành viên | Phụ trách | Thư mục |
|---|---|---|
| TV1 – _(họ tên, MSSV)_ | Smart contract, deploy | `contracts/`, `scripts/` |
| TV2 – _(họ tên, MSSV)_ | Giao diện web DApp | `frontend/` |
| TV3 – _(họ tên, MSSV)_ | Kiểm thử, báo cáo | `test/`, `docs/` |

## Công nghệ

- Solidity 0.8.24
- Hardhat 2 (biên dịch, test, deploy)
- React + Vite + ethers.js v6 (frontend)
- Mạng thử nghiệm Ethereum Sepolia, ví MetaMask

## Cấu trúc thư mục

```
timelock-dapp/
├── contracts/          # Smart contract (TimeLock.sol)
├── scripts/            # Script deploy (deploy.js)
├── test/               # Unit test Hardhat
├── docs/               # Báo cáo, sơ đồ, ảnh chụp kết quả
├── frontend/           # Web DApp (TV2 tự khởi tạo, xem bên dưới)
├── hardhat.config.js
├── package.json
├── .env.example
└── README.md
```

## Cài đặt

Yêu cầu: Node.js 18 trở lên, Git.

```bash
git clone <URL_REPO>
cd timelock-dapp
npm install
cp .env.example .env    # Windows: copy .env.example .env
```

Điền giá trị thật vào file `.env` (chỉ cần khi deploy Sepolia).

## Các lệnh

| Lệnh | Mô tả |
|---|---|
| `npm run compile` | Biên dịch contract |
| `npm test` | Chạy unit test |
| `npm run coverage` | Đo độ phủ test |
| `npm run node` | Chạy blockchain local tại `http://127.0.0.1:8545` |
| `npm run deploy:local` | Deploy lên blockchain local (cần chạy `npm run node` ở terminal khác) |
| `npm run deploy:sepolia` | Deploy lên Sepolia |
| `npx hardhat verify --network sepolia <ĐỊA_CHỈ_CONTRACT>` | Verify contract trên Etherscan |

## Khởi tạo frontend (TV2)

```bash
npm create vite@latest frontend -- --template react
cd frontend
npm install
npm install ethers
npm run dev
```

## Quy trình Git

```bash
git pull                 # lấy code mới nhất trước khi làm
git add .
git commit -m "mô tả ngắn việc đã làm"
git pull                 # lấy lại trước khi đẩy để tránh xung đột
git push
```

- Mỗi người làm trong thư mục mình phụ trách, báo trước khi sửa file của người khác.
- Không commit file `.env` và thư mục `node_modules/`.

## Lưu ý bảo mật

- Chỉ dùng ví MetaMask riêng cho testnet, không dùng ví có tiền thật.
- Không chia sẻ private key qua chat hay đưa lên GitHub.
