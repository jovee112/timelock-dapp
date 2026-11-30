# Báo cáo đồ án: TimeLock Contract

> **Bản nháp làm việc.** Cập nhật tên giảng viên, MSSV, kết quả kiểm thử, địa chỉ contract và hình minh họa sau khi nhóm hoàn thành. Không ghi kết quả giả định như kết quả đã đo được.

## Thông tin bìa cần điền

- Trường/Khoa: _(điền theo mẫu của môn học)_
- Môn học: CSE465 – Chuỗi khối và Công nghệ sổ cái phân tán
- Đề tài: Hợp đồng thông minh khóa ETH theo thời gian (TimeLock Contract)
- Thành viên: Phong, Phúc, Ngân _(bổ sung họ tên đầy đủ, MSSV)_
- Giảng viên: _(điền)_
- Ngày nộp: _(điền)_

## Dàn ý báo cáo

1. **Chương 1 – Giới thiệu:** bối cảnh ứng dụng blockchain; bài toán khóa ETH theo thời gian; mục tiêu tổng quát và cụ thể; phạm vi, giới hạn, phương pháp thực hiện và bố cục báo cáo.
2. **Chương 2 – Cơ sở lý thuyết và công cụ:** blockchain và sổ cái phân tán; Ethereum, tài khoản, giao dịch, EVM và smart contract; Solidity và thời gian trong block; nguyên lý time-lock và ứng dụng; Remix IDE, MetaMask, Remix VM, Sepolia và Etherscan. Ngân phụ trách lý thuyết; Phúc phụ trách công cụ.
3. **Chương 3 – Phân tích, thiết kế, triển khai và kiểm thử:** yêu cầu chức năng/nghiệp vụ; kiến trúc và luồng xử lý; struct `Lock`, mapping, event và các hàm; cài đặt và biện pháp an toàn; thiết kế test case, môi trường và kết quả unit/manual test; triển khai, xác minh trên Sepolia, demo và phân tích gas. Phong phụ trách contract; Phúc phụ trách triển khai/demo/gas; Ngân phụ trách kiểm thử.
4. **Chương 4 – Kết luận và hướng phát triển:** đối chiếu kết quả thực tế với mục tiêu; hạn chế của phiên bản hiện tại; hướng mở rộng và cải tiến.
5. **Tài liệu tham khảo:** trình bày theo IEEE; mọi nguồn được trích trong nội dung phải có mục tương ứng ở cuối báo cáo.

---

# Chương 1. Giới thiệu

## 1.1. Bối cảnh

Blockchain cho phép lưu trữ trạng thái và thực thi chương trình theo các giao dịch được mạng lưới xác nhận. Trên Ethereum, smart contract là chương trình cùng dữ liệu được triển khai tại một địa chỉ; người dùng tương tác với chương trình bằng cách gửi giao dịch, còn các quy tắc trong mã quyết định trạng thái thay đổi như thế nào [1], [2], [4]. Vì vậy, một hợp đồng có thể giữ tài sản và tự áp dụng điều kiện chuyển tài sản mà không cần một bên trung gian thực hiện thao tác giải ngân.

Một nhu cầu thường gặp là chỉ cho phép người thụ hưởng nhận tài sản sau một thời điểm đã định. Ví dụ, tài sản có thể được dành cho một khoản tiết kiệm có kỳ hạn, lịch phân bổ tài sản hoặc một thỏa thuận chuyển giao trong tương lai. Nếu việc mở khóa dựa vào thao tác của một người quản lý, người dùng phải tin rằng người đó sẽ thực hiện đúng hạn và đúng người nhận. Time-lock chuyển điều kiện về thời gian thành quy tắc được thực thi bởi contract.

Đồ án này xây dựng một contract Solidity giữ ETH trên Ethereum. Người tạo khóa gửi ETH, chỉ định địa chỉ người thụ hưởng và thời điểm mở khóa. Contract lưu khoản khóa và chỉ cho phép người thụ hưởng rút sau thời điểm đó. Ethereum hỗ trợ contract quản lý số dư Ether và thực thi mã khi nhận giao dịch gọi hàm [1].

## 1.2. Phát biểu bài toán

Bài toán là thiết kế một hợp đồng thông minh có thể giữ nhiều khoản ETH độc lập và áp dụng đúng các điều kiện sau:

- Mỗi khoản khóa phải có người tạo, người thụ hưởng, số tiền và thời điểm mở khóa.
- Không chấp nhận khoản khóa có số tiền bằng 0, người thụ hưởng là địa chỉ 0 hoặc thời điểm mở khóa không nằm trong tương lai.
- Chỉ người thụ hưởng được rút, chỉ khi thời gian của block hiện tại đạt hoặc vượt thời điểm mở khóa, và mỗi khoản chỉ được rút một lần.
- Người tạo có thể gia hạn khoản khóa bằng một thời điểm muộn hơn thời điểm hiện tại của khoản đó; không được rút ngắn thời hạn.
- Người dùng có thể truy vấn thông tin khoản khóa, danh sách mã khóa và thời gian còn lại.

> Thời gian trong contract được so sánh bằng `block.timestamp`, tính bằng giây Unix của block đang thực thi [5]. Do đó, điều kiện được kiểm tra theo timestamp của block, không phải đồng hồ chính xác đến từng mili giây.

## 1.3. Mục tiêu

### 1.3.1. Mục tiêu tổng quát

Phân tích, xây dựng và kiểm thử một smart contract TimeLock bằng Solidity, sau đó triển khai phiên bản thử nghiệm lên mạng Sepolia để minh họa việc khóa ETH và mở khóa theo thời gian.

### 1.3.2. Mục tiêu cụ thể

1. Lưu trữ nhiều khoản khóa và các thông tin cần thiết cho mỗi khoản.
2. Thực thi các kiểm tra đầu vào, phân quyền người tạo/người nhận và điều kiện thời gian.
3. Ngăn rút lặp lại bằng cách đánh dấu trạng thái đã rút trước khi chuyển ETH.
4. Cung cấp các hàm đọc dữ liệu và gia hạn khóa theo interface nhóm đã thống nhất.
5. Viết unit test cho các trường hợp hợp lệ và không hợp lệ; kiểm tra thủ công các trường hợp cần chờ đến hạn.
6. Triển khai trên Sepolia, quan sát giao dịch và ghi nhận kết quả thực tế.

## 1.4. Phạm vi và giới hạn

Đồ án tập trung vào contract giữ **ETH gốc** trên mạng tương thích Ethereum, không xử lý token ERC-20. Nhóm dùng Solidity 0.8.24, Remix IDE và Remix VM cho quá trình biên dịch/thử nghiệm; Sepolia được dùng cho bản demo trên testnet. MetaMask ký giao dịch, còn Etherscan được dùng để tra cứu giao dịch và xem mã nguồn đã xác minh.

Contract cung cấp các thao tác tạo khóa, rút, gia hạn, xem một khoản khóa, xem danh sách khóa và xem thời gian còn lại. Phạm vi không bao gồm giao diện web, ứng dụng production, tích hợp oracle, tự động chuyển tiền đúng giây khi hết hạn hoặc đảm bảo kết quả cho các ứng dụng tài chính thực tế. Người thụ hưởng cần chủ động gửi giao dịch rút sau khi đến hạn. ETH trên Sepolia chỉ phục vụ thử nghiệm.

Kết quả của đồ án phụ thuộc vào việc cài đặt chính xác các quy tắc trong contract và kết quả kiểm thử. Bản demo Sepolia không thay thế cho kiểm toán bảo mật độc lập; trước khi sử dụng tài sản thật cần có rà soát bảo mật và đánh giá rủi ro bổ sung.

## 1.5. Phương pháp thực hiện

Nhóm thực hiện theo các bước: thống nhất interface và quy tắc nghiệp vụ; viết contract; biên dịch bằng Solidity 0.8.24; kiểm thử các điều kiện đầu vào, quyền và trạng thái; thử thủ công các trường hợp phụ thuộc vào thời gian; triển khai lên Sepolia; cuối cùng ghi nhận giao dịch, kết quả, ảnh minh họa và giới hạn của mô hình. Remix hỗ trợ viết, biên dịch và chạy unit test Solidity trong một môi trường riêng [3].

Các kiểm thử được chia làm hai nhóm. Unit test bao gồm tạo khóa, kiểm tra dữ liệu đầu vào, rút trước hạn, gia hạn và truy vấn danh sách. Các tình huống rút sau hạn, rút lần hai, xác nhận người gọi không phải beneficiary sau khi khóa đã hết hạn, gia hạn sau hạn và thay đổi `timeLeft` qua thời gian cần được kiểm tra thủ công trên Remix VM. Remix Unit Testing cho phép tùy chỉnh `sender` và `value`, nhưng không có cấu hình timestamp trong ngữ cảnh test được mô tả [3]; vì vậy, một lần gọi `withdraw` khi khóa còn hạn không đủ để khẳng định riêng rằng kiểm tra quyền beneficiary hoạt động. Event cần được đối chiếu trong transaction logs của Remix. Kết quả chỉ được điền vào báo cáo sau khi thực sự chạy test hoặc demo.

## 1.6. Bố cục báo cáo

Ngoài phần tài liệu tham khảo, báo cáo gồm bốn chương. Chương 1 trình bày bối cảnh, bài toán, mục tiêu, phạm vi và phương pháp. Chương 2 giới thiệu cơ sở lý thuyết cùng các công cụ sử dụng. Chương 3 mô tả thiết kế, cài đặt, kiểm thử và triển khai trên Sepolia. Chương 4 tổng kết kết quả đã đạt được, hạn chế và hướng phát triển.

# Chương 2. Cơ sở lý thuyết và công cụ

## 2.1. Blockchain và sổ cái phân tán

Sổ cái phân tán là dữ liệu được sao chép và duy trì bởi nhiều nút trong mạng. Các nút áp dụng cùng quy tắc để thống nhất thứ tự giao dịch và trạng thái hiện hành. Blockchain là một dạng sổ cái phân tán: giao dịch được nhóm thành các block, mỗi block liên kết mật mã với block trước. Khi block được mạng chấp nhận, các giao dịch trong đó được xử lý theo thứ tự và làm thay đổi trạng thái của mạng [6], [7].

Liên kết giữa các block giúp phát hiện việc sửa lịch sử; để một lịch sử đã xác nhận bị thay thế, mạng cần chấp nhận chuỗi block thay thế theo quy tắc đồng thuận. Tuy nhiên, tính phân tán không bảo đảm dữ liệu đầu vào luôn đúng và cũng không loại bỏ lỗi trong phần mềm. Vì vậy, ứng dụng blockchain vẫn cần thiết kế và kiểm thử cẩn thận.

## 2.2. Ethereum, tài khoản và giao dịch

Ethereum duy trì trạng thái tài khoản và thực thi chương trình smart contract bên cạnh việc ghi nhận giao dịch ETH. Mạng có hai loại tài khoản: tài khoản do khóa riêng điều khiển (externally owned account, EOA) và tài khoản contract, có mã lệnh cùng vùng lưu trữ. EOA ký giao dịch; giao dịch có thể chuyển ETH, gọi hàm contract hoặc tạo contract mới [6].

Giao dịch được đưa vào block và thực thi theo thứ tự. Kết quả có thể làm thay đổi số dư hoặc dữ liệu lưu trong contract. Ethereum sử dụng proof-of-stake: validator đề xuất và xác thực block theo quy tắc giao thức [6], [7]. Người gửi giao dịch trả phí bằng ETH; mức phí phụ thuộc vào tài nguyên thực thi mà giao dịch sử dụng [6].

## 2.3. Smart contract và EVM

Smart contract là chương trình và dữ liệu được triển khai tại một địa chỉ trên Ethereum. Khi nhận giao dịch gọi hàm, contract thực hiện các quy tắc đã lập trình và có thể cập nhật trạng thái, phát event hoặc chuyển tài sản [1], [2]. Contract không tự chạy khi thời gian trôi qua; cần có giao dịch gọi hàm để kích hoạt xử lý.

Ethereum Virtual Machine (EVM) thực thi bytecode của contract. Các nút xử lý cùng giao dịch theo cùng quy tắc để đạt cùng kết quả trạng thái. Dữ liệu lưu trữ được giữ lại giữa các giao dịch, còn bộ nhớ tạm chỉ tồn tại trong một lần thực thi. Gas đo lượng tài nguyên tính toán và thao tác cần cho giao dịch, qua đó giới hạn và định giá việc thực thi [8].

Trong đồ án, `TimeLock.sol` được biên dịch sang bytecode để EVM thực thi. Tạo, gia hạn và rút khóa đều làm thay đổi trạng thái nên được gửi dưới dạng giao dịch. Hàm `view` có thể được gọi ngoài chuỗi để đọc dữ liệu mà không gửi giao dịch; nếu được gọi trong một giao dịch khác, việc đọc vẫn diễn ra trong lần thực thi đó.

## 2.4. Solidity và thời gian trong contract

Solidity là ngôn ngữ bậc cao dùng để viết contract chạy trên EVM; ngôn ngữ hỗ trợ kiểu dữ liệu, biến trạng thái, hàm, event và các điều kiện như `require` [2]. Trong dự án, struct `Lock` lưu owner, beneficiary, số ETH, thời điểm mở khóa và trạng thái đã rút. Các `mapping` liên kết ID với thông tin khóa và địa chỉ với danh sách ID có liên quan.

ETH được biểu diễn ở đơn vị nhỏ nhất là wei (`1 ether = 10^18 wei`). Timestamp Unix và `block.timestamp` được tính bằng giây [5]. Contract dùng timestamp của block đang thực thi làm mốc so sánh; đây không phải đồng hồ chạy từng mili giây. Vì contract chỉ xử lý khi có giao dịch, beneficiary phải chủ động gửi giao dịch rút sau khi thời điểm mở khóa đã đến [5], [7].

## 2.5. Cơ chế time-lock

Time-lock giữ tài sản hoặc trì hoãn một hành động cho đến mốc thời gian đã định. Contract cần lưu tài sản, người có quyền nhận, thời điểm mở khóa và trạng thái giải ngân. Khi có giao dịch rút, contract kiểm tra thời gian và quyền của người gọi trước khi chuyển tài sản.

Trong đồ án, owner gửi ETH, chỉ định beneficiary và `unlockTime`; mỗi khóa có một ID riêng. Khi tạo khóa, contract yêu cầu số tiền lớn hơn 0, beneficiary khác địa chỉ 0, thời điểm mở khóa ở tương lai và không vượt quá 10 năm kể từ thời điểm tạo. Sau khi đến hạn, chỉ beneficiary được rút và mỗi khóa chỉ rút một lần. Owner có thể gia hạn khi khóa chưa hết hạn; thời hạn mới phải muộn hơn hạn hiện tại và không quá 10 năm tính từ lúc gia hạn. Khi rút thành công, trạng thái được cập nhật trước khi ETH được chuyển. Các điều kiện này được thực thi khi có giao dịch; contract không tự giải ngân khi đồng hồ đạt đến hạn.

## 2.6. Ứng dụng và giới hạn của mô hình

- **Vesting tài sản:** tài sản có thể được giải ngân theo lịch. Khác với ví vesting thường mở dần theo thời gian, contract của đồ án trả toàn bộ ETH của một khóa tại một mốc duy nhất [9].
- **Tiết kiệm có kỳ hạn:** người gửi có thể khóa ETH đến ngày đáo hạn rồi tự gửi giao dịch rút. Contract không tính lãi, không nhận tiền định kỳ và không bảo đảm giá trị tương lai.
- **Chuyển giao tài sản trong tương lai:** người tạo khóa có thể chỉ định beneficiary và thời điểm được rút. Cơ chế này không thay thế di chúc hoặc quy trình pháp lý; contract hiện không thể khôi phục tài sản nếu beneficiary mất quyền truy cập vào khóa riêng.
- **Trì hoãn thao tác quản trị:** time-lock có thể tạo khoảng chờ trước khi một thay đổi được thực hiện. Đây là ví dụ ứng dụng chung; đồ án hiện tại không triển khai quy trình quản trị mà chỉ khóa ETH cho beneficiary.

Những ví dụ này cần các quy tắc riêng phù hợp với từng ứng dụng. Contract của đồ án chỉ xử lý ETH gốc, mở khóa toàn bộ tại một thời điểm và chưa có cơ chế khôi phục quyền truy cập. Kết quả thử nghiệm của đồ án không thay thế cho đánh giá bảo mật độc lập trước khi sử dụng tài sản thật.

## 2.7. Công cụ sử dụng

Nhóm triển khai và kiểm thử hoàn toàn trên chuỗi công cụ chuẩn của hệ sinh thái Ethereum mà không xây dựng giao diện web riêng, gồm năm thành phần chính sau.

### 2.7.1. Remix IDE và remixd

**Remix IDE** là môi trường phát triển hợp đồng thông minh chạy trên trình duyệt, tích hợp trình soạn thảo Solidity, trình biên dịch (`Solidity Compiler`), công cụ triển khai và gọi hàm (`Deploy & Run Transactions`), plugin kiểm thử đơn vị (`Solidity Unit Testing`) và plugin xác minh mã nguồn (`Contract Verification`) [3], [12]. Trong đồ án, nhóm sử dụng Remix IDE phiên bản `2.6.17` cùng trình biên dịch Solidity `0.8.24+commit.e11b9ed9`.

Vì Remix IDE chạy trong trình duyệt nên dữ liệu mặc định được lưu ở bộ nhớ cục bộ của trình duyệt. Để đồng bộ mã nguồn với kho Git của nhóm, các thành viên cài đặt **`@remix-project/remixd`** qua Node.js và kết nối thư mục dự án vào workspace `localhost` của Remix [12]. Khi chỉnh sửa hoặc chạy kiểm thử trên Remix, thay đổi được ghi trực tiếp xuống máy để quản lý phiên bản bằng Git trên nhánh `dev`.

### 2.7.2. Remix VM

**Remix VM** là máy ảo EVM giả lập chạy cục bộ ngay trong trình duyệt, đi kèm sẵn 15 tài khoản thử nghiệm (mỗi tài khoản có sẵn `100 ETH` ảo) [12]. Giao dịch trên Remix VM được xác nhận tức thì và không tốn ETH thật hay ETH testnet. Nhóm dùng Remix VM (môi trường `Remix VM (Osaka)`) để kiểm tra nhanh logic của `TimeLock.sol` và thực hiện các test case thủ công phụ thuộc thời gian trước khi đưa hợp đồng lên mạng thử nghiệm Sepolia.

### 2.7.3. MetaMask

**MetaMask** là ví không lưu ký (non-custodial wallet) hoạt động dưới dạng tiện ích mở rộng trình duyệt, cho phép quản lý khóa riêng của các tài khoản EOA, kết nối với ứng dụng web và ký giao dịch trước khi phát lên mạng Ethereum [13]. Trong đồ án, nhóm tạo hai tài khoản testnet tách biệt hoàn toàn với ví có tài sản thật:

- **Ví 1 (`Owner`):** dùng để triển khai contract, gửi ETH khi gọi `createLock` và thực hiện `extendLock`.
- **Ví 2 (`Beneficiary`):** dùng để minh họa trường hợp rút sớm bị chặn và gọi `withdraw` sau khi đến hạn.

Khi chuyển môi trường trên Remix từ Remix VM sang `Injected Provider - MetaMask` (hoặc kết nối qua `WalletConnect - MetaMask`), mọi hàm ghi trạng thái đều yêu cầu người dùng xem trước ước lượng gas và xác nhận ký giao dịch trên MetaMask.

### 2.7.4. Mạng thử nghiệm Sepolia

**Sepolia** (`Chain ID: 11155111`) là mạng thử nghiệm proof-of-stake chính thức được Ethereum khuyến nghị cho việc phát triển và thử nghiệm ứng dụng [14]. Sepolia mô phỏng sát cơ chế đồng thuận, thời gian tạo khối (~12 giây/block), cơ chế tính phí EIP-1559 và trạng thái công khai của Ethereum mainnet, nhưng sử dụng **Sepolia ETH** không có giá trị kinh tế, được cấp miễn phí qua các vòi cấp phát (faucet). Triển khai trên Sepolia cho phép kiểm chứng hợp đồng trong điều kiện mạng phân tán thực tế thay vì chỉ dừng ở môi trường giả lập cục bộ.

### 2.7.5. Etherscan và quy trình xác minh mã nguồn

**Sepolia Etherscan** (`https://sepolia.etherscan.io`) là trình duyệt khối (block explorer) cho phép tra cứu công khai địa chỉ hợp đồng, lịch sử giao dịch, số dư ETH, giao dịch nội bộ (*Internal Transactions*), nhật ký sự kiện (*Logs/Events*) và chi phí gas thực tế của từng giao dịch [15].

Sau khi triển khai, trên blockchain chỉ lưu bytecode đã biên dịch; người dùng bên ngoài không đọc trực tiếp được mã Solidity gốc. **Xác minh mã nguồn (Contract Verification)** là quá trình gửi mã nguồn `contracts/TimeLock.sol` cùng đúng cấu hình biên dịch (`v0.8.24+commit.e11b9ed9`, tắt tối ưu hóa, `default evmVersion`) lên Etherscan (thông qua plugin `Contract Verification` của Remix hoặc giao diện web của Etherscan) [15]. Etherscan biên dịch lại mã nguồn này và đối chiếu với bytecode trên chuỗi; khi trùng khớp hoàn toàn (*Exact Match*), Etherscan công khai mã nguồn, hiển thị dấu tích xanh xác thực và tự động sinh hai giao diện **Read Contract** và **Write Contract** giúp bất kỳ ai cũng có thể đọc trạng thái và tương tác trực tiếp với hợp đồng.



# Chương 3. Phân tích, thiết kế, triển khai và kiểm thử

## 3.1. Phân tích yêu cầu

### 3.1.1. Các tác nhân

Contract có ba loại người dùng. Một địa chỉ có thể đóng nhiều vai trò ở các khoản khóa khác nhau, thậm chí vừa là owner vừa là beneficiary của cùng một khoản khóa.

| Tác nhân | Mô tả | Thao tác được phép |
|---|---|---|
| Owner (người tạo khóa) | Địa chỉ gửi ETH vào contract khi gọi `createLock` | Tạo khóa, gia hạn khóa của mình khi khóa còn hạn |
| Beneficiary (người thụ hưởng) | Địa chỉ được owner chỉ định khi tạo khóa | Rút ETH của khoản khóa sau khi đến hạn |
| Người dùng bất kỳ | Mọi địa chỉ khác | Chỉ đọc dữ liệu: xem khóa, danh sách khóa, thời gian còn lại |

### 3.1.2. Yêu cầu chức năng

| Mã | Chức năng | Hàm | Người gọi |
|---|---|---|---|
| F1 | Tạo khoản khóa mới, gửi kèm ETH | `createLock(beneficiary, unlockTime)` | Bất kỳ ai (trở thành owner) |
| F2 | Rút toàn bộ ETH của khoản khóa khi đến hạn | `withdraw(id)` | Beneficiary |
| F3 | Kéo dài thời điểm mở khóa | `extendLock(id, newUnlockTime)` | Owner |
| F4 | Xem đầy đủ thông tin một khoản khóa | `getLock(id)` | Bất kỳ ai |
| F5 | Liệt kê id các khoản khóa liên quan tới một địa chỉ | `getLocksOf(user)` | Bất kỳ ai |
| F6 | Xem số giây còn lại đến khi mở khóa | `timeLeft(id)` | Bất kỳ ai |

### 3.1.3. Quy tắc nghiệp vụ

Mỗi quy tắc được cài đặt bằng một câu lệnh `require` có thông báo lỗi riêng. Khi điều kiện không thỏa, giao dịch bị hoàn tác (revert) và người dùng thấy thông báo tương ứng trên Remix hoặc Etherscan.

| Hàm | Quy tắc | Thông báo lỗi khi vi phạm |
|---|---|---|
| `createLock` | Số ETH gửi kèm phải lớn hơn 0 | `TimeLock: amount must be > 0` |
| `createLock` | Thời điểm mở khóa phải ở tương lai | `TimeLock: unlock time must be in the future` |
| `createLock`, `extendLock` | Thời điểm mở khóa không quá 10 năm kể từ hiện tại | `TimeLock: unlock time too far` |
| `createLock` | Beneficiary không được là địa chỉ 0 | `TimeLock: beneficiary is zero address` |
| `withdraw`, `extendLock`, các hàm đọc theo id | Khoản khóa phải tồn tại | `TimeLock: lock does not exist` |
| `withdraw` | Chỉ beneficiary được rút | `TimeLock: caller is not beneficiary` |
| `withdraw` | Chỉ rút khi `block.timestamp >= unlockTime` | `TimeLock: still locked` |
| `withdraw`, `extendLock` | Khoản khóa chưa được rút | `TimeLock: already withdrawn` |
| `extendLock` | Chỉ owner được gia hạn | `TimeLock: caller is not owner` |
| `extendLock` | Chỉ gia hạn khi khóa còn hạn | `TimeLock: lock already expired` |
| `extendLock` | Thời điểm mới phải muộn hơn thời điểm hiện tại của khóa | `TimeLock: new unlock time must be later` |

Hai quy tắc giới hạn 10 năm và không gia hạn khóa đã hết hạn được nhóm bổ sung trong quá trình thiết kế. Giới hạn 10 năm chặn lỗi nhập nhầm: người dùng có thể dán timestamp tính bằng mili-giây (lớn gấp 1000 lần timestamp tính bằng giây), khiến ETH bị khóa hàng chục nghìn năm. Quy tắc thứ hai ngăn owner gia hạn liên tục một khoản khóa đã đến hạn để beneficiary không bao giờ rút được.

## 3.2. Thiết kế

### 3.2.1. Kiến trúc tổng thể

Hệ thống chỉ gồm một contract `TimeLock` triển khai trên Ethereum, không có máy chủ hay giao diện web riêng. Người dùng tương tác qua Remix IDE, MetaMask ký giao dịch, còn Etherscan dùng để tra cứu giao dịch và mã nguồn đã xác minh. Tất cả khoản khóa của mọi người dùng nằm chung trong một contract, phân biệt bằng id. Số dư ETH của contract bằng tổng `amount` của các khoản khóa chưa rút.

```mermaid
flowchart LR
    U1["Owner"] -->|"createLock / extendLock"| MM["MetaMask<br/>(ký giao dịch)"]
    U2["Beneficiary"] -->|"withdraw"| MM
    R["Remix IDE"] --- MM
    MM -->|"giao dịch"| C
    subgraph ETH["Mạng Ethereum (Sepolia)"]
        C["Contract TimeLock<br/>giữ ETH của mọi khoản khóa"]
        S[("Storage:<br/>lockCount, _locks, _locksOf")]
        C --- S
    end
    C -->|"event, trạng thái"| E["Etherscan"]
```

_Hình 3.1. Kiến trúc tổng thể của hệ thống._

### 3.2.2. Cấu trúc dữ liệu

Mỗi khoản khóa được mô tả bằng struct `Lock`:

| Trường | Kiểu | Ý nghĩa |
|---|---|---|
| `owner` | `address` | Người tạo khóa, cũng là người gửi ETH |
| `beneficiary` | `address` | Người được rút ETH khi đến hạn |
| `amount` | `uint256` | Số ETH bị khóa, tính bằng wei |
| `unlockTime` | `uint256` | Thời điểm mở khóa, Unix timestamp (giây) |
| `withdrawn` | `bool` | Khoản khóa đã được rút hay chưa |

Contract lưu các biến trạng thái sau:

| Biến | Kiểu | Vai trò |
|---|---|---|
| `MAX_LOCK_DURATION` | `uint256 constant` = `3650 days` | Thời gian khóa tối đa tính từ lúc tạo hoặc gia hạn |
| `lockCount` | `uint256 public` | Tổng số khoản khóa đã tạo, cũng là id của khoản khóa mới nhất |
| `_locks` | `mapping(uint256 => Lock)` | Tra cứu thông tin khoản khóa theo id |
| `_locksOf` | `mapping(address => uint256[])` | Danh sách id khoản khóa mà một địa chỉ là owner hoặc beneficiary |

Id bắt đầu từ 1. Trong Solidity, đọc một khóa chưa có trong mapping sẽ trả về struct có mọi trường bằng giá trị mặc định, nên `owner == address(0)` được dùng làm dấu hiệu "khoản khóa không tồn tại", và id 0 luôn không hợp lệ. Mapping `_locksOf` giúp `getLocksOf` trả kết quả ngay mà không phải duyệt toàn bộ các khoản khóa.

### 3.2.3. Event

Event được ghi vào log của giao dịch. Etherscan và Remix hiển thị các log này, nên người dùng có thể theo dõi lịch sử khoản khóa mà không cần gọi hàm đọc. Tham số có `indexed` dùng để lọc log.

| Event | Phát ra khi | Tham số |
|---|---|---|
| `LockCreated` | Tạo khóa thành công | `id` (indexed), `owner` (indexed), `beneficiary` (indexed), `amount`, `unlockTime` |
| `Withdrawn` | Beneficiary rút thành công | `id` (indexed), `to`, `amount` |
| `LockExtended` | Owner gia hạn thành công | `id` (indexed), `newUnlockTime` |

### 3.2.4. Vòng đời của một khoản khóa

```mermaid
stateDiagram-v2
    [*] --> DangKhoa: createLock (owner gửi ETH)
    DangKhoa --> DangKhoa: extendLock (owner, trước hạn)
    DangKhoa --> DenHan: block.timestamp >= unlockTime
    DenHan --> DaRut: withdraw (beneficiary)
    DaRut --> [*]
    DangKhoa: Đang khóa
    DenHan: Đã đến hạn, chưa rút
    DaRut: Đã rút (withdrawn = true)
```

_Hình 3.2. Các trạng thái của một khoản khóa._

Trạng thái "Đã đến hạn" không cần giao dịch nào để chuyển sang: nó chỉ phụ thuộc vào timestamp của block đang thực thi. Ở trạng thái này owner không thể gia hạn nữa, và khoản khóa chỉ kết thúc khi beneficiary chủ động gọi `withdraw`.

### 3.2.5. Luồng xử lý các hàm ghi

Mỗi hàm ghi đều theo cùng một trình tự: kiểm tra điều kiện, cập nhật trạng thái, rồi mới tương tác với bên ngoài (nếu có) và phát event. Nếu một kiểm tra thất bại, giao dịch revert và mọi thay đổi trước đó trong giao dịch bị hủy.

```mermaid
flowchart TD
    A["createLock(beneficiary, unlockTime)<br/>kèm msg.value"] --> B{"msg.value > 0?"}
    B -- Không --> X["Revert"]
    B -- Có --> C{"unlockTime > now?"}
    C -- Không --> X
    C -- Có --> D{"unlockTime <= now + 10 năm?"}
    D -- Không --> X
    D -- Có --> E{"beneficiary != 0?"}
    E -- Không --> X
    E -- Có --> F["id = ++lockCount<br/>lưu Lock vào _locks[id]"]
    F --> G["thêm id vào _locksOf[owner]<br/>và _locksOf[beneficiary] nếu khác owner"]
    G --> H["emit LockCreated, trả về id"]
```

_Hình 3.3. Luồng xử lý của `createLock`._

```mermaid
flowchart TD
    A["withdraw(id)"] --> B{"Khóa tồn tại?"}
    B -- Không --> X["Revert"]
    B -- Có --> C{"msg.sender == beneficiary?"}
    C -- Không --> X
    C -- Có --> D{"now >= unlockTime?"}
    D -- Không --> X
    D -- Có --> E{"withdrawn == false?"}
    E -- Không --> X
    E -- Có --> F["withdrawn = true"]
    F --> G["Chuyển amount cho beneficiary bằng call"]
    G --> H{"Chuyển thành công?"}
    H -- Không --> X
    H -- Có --> I["emit Withdrawn"]
```

_Hình 3.4. Luồng xử lý của `withdraw`._

```mermaid
flowchart TD
    A["extendLock(id, newUnlockTime)"] --> B{"Khóa tồn tại?"}
    B -- Không --> X["Revert"]
    B -- Có --> C{"msg.sender == owner?"}
    C -- Không --> X
    C -- Có --> D{"withdrawn == false?"}
    D -- Không --> X
    D -- Có --> E{"now < unlockTime?"}
    E -- Không --> X
    E -- Có --> F{"newUnlockTime > unlockTime?"}
    F -- Không --> X
    F -- Có --> G{"newUnlockTime <= now + 10 năm?"}
    G -- Không --> X
    G -- Có --> H["unlockTime = newUnlockTime"]
    H --> I["emit LockExtended"]
```

_Hình 3.5. Luồng xử lý của `extendLock`._

## 3.3. Cài đặt contract

Contract viết bằng Solidity, khai báo `pragma solidity ^0.8.24` và được biên dịch bằng compiler 0.8.24 trên Remix. Toàn bộ mã nguồn nằm trong `contracts/TimeLock.sol`, có chú thích NatSpec (`@notice`, `@param`, `@return`) cho mọi hàm và event để Etherscan hiển thị tài liệu sau khi xác minh. Phần dưới đây trích các đoạn chính.

### 3.3.1. Hàm `createLock`

```solidity
function createLock(address beneficiary, uint256 unlockTime)
    external payable returns (uint256 id)
{
    require(msg.value > 0, "TimeLock: amount must be > 0");
    require(unlockTime > block.timestamp, "TimeLock: unlock time must be in the future");
    require(unlockTime <= block.timestamp + MAX_LOCK_DURATION, "TimeLock: unlock time too far");
    require(beneficiary != address(0), "TimeLock: beneficiary is zero address");

    id = ++lockCount; // id đầu tiên là 1
    _locks[id] = Lock({
        owner: msg.sender, beneficiary: beneficiary, amount: msg.value,
        unlockTime: unlockTime, withdrawn: false
    });

    _locksOf[msg.sender].push(id);
    if (beneficiary != msg.sender) {
        _locksOf[beneficiary].push(id);
    }
    emit LockCreated(id, msg.sender, beneficiary, msg.value, unlockTime);
}
```

Từ khóa `payable` cho phép hàm nhận ETH; số ETH gửi kèm đọc qua `msg.value`. Bốn câu `require` đầu tiên kiểm tra toàn bộ đầu vào trước khi ghi bất kỳ dữ liệu nào. Biểu thức `++lockCount` tăng bộ đếm rồi mới lấy giá trị, nên khoản khóa đầu tiên có id 1. Điều kiện `beneficiary != msg.sender` tránh ghi trùng id khi một người tự khóa ETH cho chính mình, ví dụ một khoản tiết kiệm có kỳ hạn.

### 3.3.2. Hàm `withdraw`

```solidity
function withdraw(uint256 id) external lockExists(id) {
    Lock storage lock = _locks[id];

    require(msg.sender == lock.beneficiary, "TimeLock: caller is not beneficiary");
    require(block.timestamp >= lock.unlockTime, "TimeLock: still locked");
    require(!lock.withdrawn, "TimeLock: already withdrawn");

    lock.withdrawn = true;
    uint256 amount = lock.amount;

    (bool success, ) = payable(msg.sender).call{value: amount}("");
    require(success, "TimeLock: transfer failed");

    emit Withdrawn(id, msg.sender, amount);
}
```

Biến `lock` khai báo với `storage` là tham chiếu tới dữ liệu thật trong storage, nên phép gán `lock.withdrawn = true` ghi thẳng vào trạng thái của contract. Nếu khai báo `memory`, Solidity sẽ tạo một bản sao và thay đổi bị mất khi hàm kết thúc. Thứ tự các bước (đánh dấu đã rút trước, chuyển ETH sau) là biện pháp chống tấn công reentrancy, phân tích ở mục 3.4.

Kiểm tra quyền beneficiary đặt trước kiểm tra thời gian, nên người không có quyền luôn nhận đúng thông báo `caller is not beneficiary` bất kể khóa đã đến hạn hay chưa. Khi việc chuyển ETH thất bại, `require(success, ...)` làm giao dịch revert, kể cả phép gán `withdrawn = true` trước đó, nên khoản khóa vẫn giữ nguyên và có thể rút lại.

### 3.3.3. Hàm `extendLock`

```solidity
function extendLock(uint256 id, uint256 newUnlockTime) external lockExists(id) {
    Lock storage lock = _locks[id];

    require(msg.sender == lock.owner, "TimeLock: caller is not owner");
    require(!lock.withdrawn, "TimeLock: already withdrawn");
    require(block.timestamp < lock.unlockTime, "TimeLock: lock already expired");
    require(newUnlockTime > lock.unlockTime, "TimeLock: new unlock time must be later");
    require(newUnlockTime <= block.timestamp + MAX_LOCK_DURATION, "TimeLock: unlock time too far");

    lock.unlockTime = newUnlockTime;
    emit LockExtended(id, newUnlockTime);
}
```

Hàm chỉ cho phép kéo dài thời hạn, không cho rút ngắn. Nếu owner được đặt `unlockTime` nhỏ hơn, cam kết "ETH bị khóa ít nhất đến thời điểm T" với beneficiary không còn ý nghĩa. Giới hạn 10 năm tính từ thời điểm gia hạn, không tính từ lúc tạo khóa, nên owner vẫn có thể gia hạn nhiều lần khi khóa còn hạn, mỗi lần tối đa 10 năm kể từ hiện tại.

### 3.3.4. Modifier và các hàm đọc

```solidity
modifier lockExists(uint256 id) {
    require(_locks[id].owner != address(0), "TimeLock: lock does not exist");
    _;
}

function timeLeft(uint256 id) external view lockExists(id) returns (uint256) {
    uint256 unlockTime = _locks[id].unlockTime;
    if (block.timestamp >= unlockTime) {
        return 0;
    }
    return unlockTime - block.timestamp;
}
```

Modifier `lockExists` gom phần kiểm tra id hợp lệ vào một chỗ và được dùng cho `withdraw`, `extendLock`, `getLock` và `timeLeft`. Ký hiệu `_;` đánh dấu vị trí thân hàm được chèn vào sau phần kiểm tra.

Ba hàm `getLock`, `getLocksOf`, `timeLeft` khai báo `view`, tức chỉ đọc trạng thái. Khi gọi trực tiếp từ Remix hay Etherscan, chúng chạy trên node mà không tạo giao dịch nên không tốn gas; nếu một contract khác gọi chúng trong một giao dịch thì vẫn tính gas. Trong `timeLeft`, nhánh `if` trả 0 khi đã đến hạn để phép trừ `unlockTime - block.timestamp` không bị âm. Từ Solidity 0.8, phép trừ âm trên kiểu `uint256` làm giao dịch revert thay vì quay vòng về số rất lớn [10].

## 3.4. Các biện pháp an toàn

**Chống reentrancy theo mẫu Checks-Effects-Interactions.** Khi contract chuyển ETH bằng `call`, nếu địa chỉ nhận là một contract thì mã của contract đó được thực thi. Mã này có thể gọi ngược lại `withdraw` trước khi lần gọi đầu kết thúc. Nếu `withdrawn` chỉ được đặt sau khi chuyển ETH, lần gọi lại vẫn vượt qua kiểm tra `!lock.withdrawn` và rút thêm lần nữa. Hàm `withdraw` vì vậy kiểm tra mọi điều kiện trước (Checks), đặt `withdrawn = true` (Effects), rồi mới chuyển ETH (Interactions). Lần gọi lại lúc đó gặp `withdrawn == true` và bị revert. Đây là mẫu được khuyến nghị trong tài liệu bảo mật của Solidity [11].

**Dùng `call` thay cho `transfer`.** Hàm `transfer` chỉ chuyển kèm 2300 gas cho bên nhận [11]. Nếu beneficiary là một contract (ví dụ ví đa chữ ký) cần nhiều gas hơn để xử lý khi nhận ETH, `transfer` sẽ thất bại và ETH bị kẹt. `call` chuyển toàn bộ gas còn lại, còn rủi ro reentrancy đi kèm đã được xử lý bằng mẫu Checks-Effects-Interactions ở trên. Kết quả của `call` luôn được kiểm tra bằng `require(success, ...)`.

**Kiểm soát quyền truy cập.** Contract không có tài khoản quản trị và không có hàm nào cho phép một bên thứ ba di chuyển ETH. Quyền gắn với từng khoản khóa: chỉ beneficiary được rút, chỉ owner được gia hạn. Owner cũng không thể hủy khóa hay lấy lại ETH sau khi đã tạo.

**Kiểm tra đầu vào.** Chặn số tiền bằng 0 (khoản khóa rỗng vô nghĩa), chặn beneficiary là địa chỉ 0 (không ai có khóa riêng của địa chỉ này, ETH sẽ bị kẹt vĩnh viễn), chặn thời điểm mở khóa ở quá khứ và vượt quá 10 năm.

**Chặn gia hạn sau khi đến hạn.** Khi đã đến hạn, quyền rút thuộc về beneficiary. Nếu không có kiểm tra `block.timestamp < lock.unlockTime`, owner có thể theo dõi và gia hạn ngay khi đến hạn, giữ ETH của beneficiary vô thời hạn.

**An toàn số học.** Từ phiên bản 0.8, Solidity mặc định kiểm tra tràn số và giao dịch sẽ revert nếu kết quả vượt ngưỡng của kiểu dữ liệu [10]. Biểu thức `block.timestamp + MAX_LOCK_DURATION` không thể tràn trong thực tế vì cả hai giá trị đều rất nhỏ so với giới hạn của `uint256`.

**Không nhận ETH ngoài `createLock`.** Contract không khai báo `receive` hay `fallback`, nên giao dịch gửi ETH trực tiếp tới địa chỉ contract sẽ bị revert. ETH chỉ vào contract thông qua `createLock` và luôn gắn với một khoản khóa cụ thể.

**Về độ tin cậy của `block.timestamp`.** Timestamp của block do người tạo block đặt và có thể lệch một khoảng nhỏ so với thời gian thực [5]. Contract chỉ dùng timestamp để so sánh với các mốc thời gian tính theo ngày hoặc tháng, nên độ lệch vài giây không ảnh hưởng tới mục đích sử dụng. Contract không dùng timestamp làm nguồn ngẫu nhiên.

**Hạn chế còn lại của thiết kế.** Contract không cho đổi beneficiary và không cho owner hủy khóa, nên nếu owner nhập sai địa chỉ beneficiary thì không sửa được. Nếu beneficiary là một contract không nhận được ETH, `withdraw` luôn revert và ETH sẽ nằm lại trong contract. Mảng `_locksOf` chỉ tăng, không giảm, nên `getLocksOf` trả cả các khoản khóa đã rút. Các hạn chế này được tổng hợp ở Chương 4 cùng hướng cải tiến.

## 3.5. Kiểm thử

### 3.5.1. Mục tiêu và môi trường

Nhóm kiểm tra việc tạo khóa, phân quyền, thời hạn, gia hạn, rút ETH và truy vấn dữ liệu. Unit test được viết trong `tests/TimeLock_test.sol` và chạy bằng plugin Solidity Unit Testing của Remix. Mỗi test tạo một contract mới. Những trường hợp cần chờ đến hạn được kiểm tra riêng trên Remix VM vì unit test không tua thời gian.

Biên bản thử thủ công ghi nhận Remix IDE 2.6.17, Remix VM (Osaka) và Solidity 0.8.24. Chi tiết các bước và giao dịch xem tại [biên bản kiểm thử thủ công](ket-qua-thu-thu-cong-remix-vm.md).

### 3.5.2. Các trường hợp unit test

Remix ghi nhận **12 test đạt, 0 test lỗi** trong **1,36 giây**. Với các trường hợp revert, helper `_expectRevert` còn xác nhận đúng thông báo lỗi.

| Mã TC | Trường hợp | Kết quả | Trạng thái |
|---|---|---|---|
| #1 | Tạo khóa hợp lệ | Lưu đúng ID, owner, beneficiary, số tiền, thời hạn và trạng thái | PASS |
| #2 | Tạo khóa với 0 ETH | Revert `TimeLock: amount must be > 0` | PASS |
| #3 | Tạo khóa với thời điểm không ở tương lai | Revert `TimeLock: unlock time must be in the future` | PASS |
| #4 | Tạo khóa với beneficiary là địa chỉ 0 | Revert `TimeLock: beneficiary is zero address` | PASS |
| #13 | Tạo khóa quá 10 năm | Revert `TimeLock: unlock time too far` | PASS |
| #5 | Beneficiary rút trước hạn | Revert `TimeLock: still locked` | PASS |
| #6 | Người khác gọi rút | Revert `TimeLock: caller is not beneficiary` | PASS |
| #7 | Owner gia hạn khóa hợp lệ | Cập nhật `unlockTime` | PASS |
| #8a | Gia hạn bằng hạn cũ hoặc sớm hơn | Revert `TimeLock: new unlock time must be later` | PASS |
| #8b | Người không phải owner gia hạn | Revert `TimeLock: caller is not owner` | PASS |
| #13 | Gia hạn quá 10 năm | Revert `TimeLock: unlock time too far` | PASS |
| #9 | Xem danh sách khóa của owner và beneficiary | Trả đúng các ID theo thứ tự tạo | PASS |

![Kết quả unit test trên Remix, phần 1](images/ngay-4/01-unit-test-ket-qua-phan-1.png)

_Hình 3.6. Kết quả chạy unit test bằng plugin Solidity Unit Testing (phần 1)._

![Kết quả unit test trên Remix, phần 2](images/ngay-4/02-unit-test-ket-qua-phan-2.png)

_Hình 3.7. Kết quả chạy unit test (phần 2): 12 test đạt, 0 test lỗi, thời gian 1,36 giây._

### 3.5.3. Kết quả kiểm thử thủ công

Nhóm đã thử sáu tình huống trên Remix VM; cả sáu đều cho kết quả mong đợi. Ảnh minh họa được lưu trong repo.

| Trường hợp | Kết quả ghi nhận | Ảnh minh họa |
|---|---|---|
| Deploy contract, tạo hai khóa và kiểm tra dữ liệu/event | PASS | [Deploy](images/ngay-2/01-deploy-remix-vm.png), [tạo khóa và `timeLeft`](images/ngay-2/02-create-lock-va-timeleft-truoc-han.png) |
| `timeLeft` giảm trước hạn và bằng 0 sau hạn | PASS | [Kiểm tra `timeLeft`](images/ngay-2/02-create-lock-va-timeleft-truoc-han.png) |
| Owner gia hạn khóa sau khi đã hết hạn | PASS; giao dịch revert đúng `TimeLock: lock already expired` | [TC14](images/ngay-2/03-tc14-gia-han-sau-han-revert.png) |
| Người không phải beneficiary rút sau hạn | PASS; giao dịch revert đúng `TimeLock: caller is not beneficiary` | [TC6 sau hạn](images/ngay-2/04-tc6-khong-phai-beneficiary-rut-sau-han-revert.png) |
| Beneficiary rút ETH sau hạn | PASS; ETH được chuyển và khóa được đánh dấu đã rút | [TC10](images/ngay-2/05-tc10-beneficiary-rut-thanh-cong.png) |
| Rút lần thứ hai | PASS; giao dịch revert đúng `TimeLock: already withdrawn` | [TC11](images/ngay-2/06-tc11-rut-lan-2-revert.png) |

### 3.5.4. Nhận xét

Unit test đạt 12/12; kiểm thử thủ công đạt 6/6 trên Remix VM. Các trường hợp phụ thuộc vào thời gian được thử thủ công, không phải trên Sepolia.

## 3.6. Triển khai trên Sepolia, demo và phân tích gas

### 3.6.1. Triển khai và xác minh trên Sepolia

Sau khi `contracts/TimeLock.sol` vượt qua toàn bộ 12/12 unit test và 6/6 kịch bản kiểm thử thủ công trên Remix VM, nhóm chốt bản mã nguồn cuối (commit `4cb5734`) và tiến hành triển khai lên mạng thử nghiệm **Ethereum Sepolia** vào ngày 29/11/2026.

**Cấu hình biên dịch và triển khai:**

- **Môi trường:** Remix IDE `2.6.17` kết nối ví MetaMask trên mạng `Sepolia (Chain ID: 11155111)`.
- **Trình biên dịch:** `Solidity v0.8.24+commit.e11b9ed9`, `Optimization: No`, `evmVersion: default`.
- **Tham số constructor:** không có.

**Kết quả triển khai và xác minh thực tế:**

| Hạng mục | Giá trị ghi nhận trên Sepolia |
|---|---|
| Địa chỉ ví triển khai (`Owner`) | `0x1AaD4e18ED229096d352258B7aA48f8b2e91881c` |
| Địa chỉ contract `TimeLock` | `0xDD8d00369a335487FFbffA418d023Ee2F60ce872` |
| Transaction Hash triển khai | `0xbb586f9cb37c1894a9c986fd2b4238383d03d6b633779ad3ab4f9f31734203b0` |
| Block xác nhận | `12237487` (`Nov-29-2026 02:59:48 PM +UTC`) |
| Gas Limit / Gas Used | `10,296,986` / `10,214,749` (`99,2%`) |
| Gas Price / Phí giao dịch | `1.500000015 Gwei` / `0.015322123653221235 ETH` |
| Trạng thái xác minh | `Source Code Verified (Exact Match)` – định dạng `Standard Json-Input` |
| Liên kết Sepolia Etherscan | https://sepolia.etherscan.io/address/0xDD8d00369a335487FFbffA418d023Ee2F60ce872#code |

![Thông tin giao dịch triển khai TimeLock trên Sepolia Etherscan](images/ngay-3/tx-details-1.png)

_Hình 3.8. Thông tin giao dịch triển khai hợp đồng `TimeLock` trên Sepolia Etherscan (Block 12237487)._

![Chi tiết gas và phí giao dịch triển khai trên Sepolia Etherscan](images/ngay-3/tx-details-2.png)

_Hình 3.9. Chi tiết Gas Limit, Gas Used (10.214.749 gas) và cấu trúc phí EIP-1559 của giao dịch triển khai._

Tiếp theo, nhóm sử dụng plugin **Contract Verification** trên Remix kết hợp API Key của Etherscan để xác minh mã nguồn. Kết quả đạt **`Source Code Verified (Exact Match)`**, xác nhận bytecode đang chạy tại `0xDD8d00369a335487FFbffA418d023Ee2F60ce872` khớp hoàn toàn với tệp `contracts/TimeLock.sol` ở commit `4cb5734`.

![Trạng thái xác minh mã nguồn Exact Match trên Sepolia Etherscan](images/ngay-3/verify-contract.png)

_Hình 3.10. Hợp đồng `TimeLock` sau khi xác minh thành công (`Source Code Verified – Exact Match`) trên Sepolia Etherscan._

Sau khi xác minh, Sepolia Etherscan hiển thị đầy đủ 5 hàm truy vấn ở tab **Read Contract** (`MAX_LOCK_DURATION`, `getLock`, `getLocksOf`, `lockCount`, `timeLeft`) và 3 hàm ghi ở tab **Write Contract** (`createLock`, `extendLock`, `withdraw`), giúp người dùng và giảng viên có thể tra cứu hoặc kiểm chứng trực tiếp trên trình duyệt.

![Danh sách hàm Read Contract trên Sepolia Etherscan](images/ngay-3/cac-ham-cua-read-contract.png)

_Hình 3.11. Các hàm đọc trạng thái (`Read Contract`) của `TimeLock` hiển thị trên Sepolia Etherscan._

![Danh sách hàm Write Contract trên Sepolia Etherscan](images/ngay-3/cac-ham-cua-write-contract.png)

_Hình 3.12. Các hàm ghi trạng thái (`Write Contract`) của `TimeLock` hiển thị trên Sepolia Etherscan._

### 3.6.2. Kịch bản và kết quả demo trên Sepolia

Ngày 30/11/2026, nhóm kết nối Remix IDE trực tiếp vào contract đã triển khai (`0xDD8d00369a335487FFbffA418d023Ee2F60ce872`) bằng tính năng **Add Contract** (không deploy lại) và thực hiện kịch bản demo 2 ví MetaMask trên mạng **Sepolia**:

- **Ví 1 (`Owner`):** `0x1AaD4e18ED229096d352258B7aA48f8b2e91881c`
- **Ví 2 (`Beneficiary`):** `0x2d80354D374aE1da75d634a428e4158B6979E7B6`

**Tổng hợp kết quả thực hiện kịch bản 4 bước:**

| Bước | Thao tác | Người gọi | Tx Hash / Trạng thái | Block | Kết quả xác minh |
|---|---|---|---|---|---|
| 1 | Tạo khóa (`createLock`, `id = 1`, `0.001 ETH`, `unlockTime = 1796038043`) | Ví 1 (`Owner`) | `0x1118dcad74d6ec6e875edf9cdf8a279a2b07c073e45117c1897adcd1dc5864bc` (`Success`) | `12243208` | Contract nhận `0.001 ETH`, phát event `LockCreated`; `getLock(1)` ghi đúng thông tin (`withdrawn = false`), `timeLeft(1) = 95` giây |
| 2 | Rút trước hạn (`withdraw(3)`) | Ví 2 (`Beneficiary`) | Bị chặn ở bước `estimateGas` trên Remix | — | EVM trả về `execution reverted: "TimeLock: still locked"`, ngăn rút tiền trước hạn mà không tốn phí giao dịch |
| 3 | Gia hạn khóa (`extendLock(3, 1796051536)`) | Ví 1 (`Owner`) | `0x0f51c867254d5da2f19bfc1e2fb1d3421d763c37fbcd1a45e97b57f8c4aea9b8` (`Success`) | `12244250` | Gia hạn thành công khi khóa còn hạn, cập nhật `unlockTime` mới (`1796051536`) |
| 4 | Rút sau hạn (`withdraw(3)`) | Ví 2 (`Beneficiary`) | `0x78c79e412497e491e5084dcdd85144ca7703e84ab5ff8bfad68cfd3f5fe2b8a4` (`Success`) | `12244271` | Contract chuyển `0.001 ETH` về Ví 2, phát event `Withdrawn(3, 0x2d80...E7B6, 1000000000000000)`; kiểm tra `getLock` sau khi rút xác nhận `withdrawn = true` |

**Minh chứng các bước trên Remix IDE và Sepolia Etherscan:**

![Giao dịch createLock trên Sepolia Etherscan](images/ngay-4/05-sepolia-create-lock-etherscan-overview.png)

_Hình 3.13. Giao dịch `createLock` (Block 12243208) chuyển `0.001 ETH` từ Ví 1 (`Owner`) vào contract `TimeLock`._

![Event LockCreated trong Transaction Receipt Event Logs](images/ngay-4/07-sepolia-create-lock-etherscan-logs.png)

_Hình 3.14. Event `LockCreated` được ghi nhận trong mục `Logs` trên Sepolia Etherscan (`id = 1`, `amount = 1000000000000000`, `unlockTime = 1796038043`)._

![Chặn rút sớm với thông báo TimeLock: still locked trên Remix](images/ngay-4/08-sepolia-withdraw-som-bi-chan-remix.png)

_Hình 3.15. Ví 2 (`Beneficiary`) thử gọi `withdraw(3)` trước hạn bị chặn ngay tại bước ước lượng gas với thông báo `"TimeLock: still locked"`._

![Giao dịch extendLock trên Sepolia Etherscan](images/ngay-4/09-sepolia-extend-lock-etherscan-overview.png)

_Hình 3.16. Giao dịch `extendLock(3, 1796051536)` của Ví 1 (`Owner`) xác nhận thành công tại Block 12244250 (`Gas Used: 34,784`)._

![Giao dịch withdraw sau hạn trên Sepolia Etherscan](images/ngay-4/11-sepolia-withdraw-etherscan-overview.png)

_Hình 3.17. Giao dịch `withdraw(3)` của Ví 2 (`Beneficiary`) sau khi hết hạn (Block 12244271), chuyển `0.001 ETH` từ contract về Ví 2._

![Event Withdrawn trong Logs của giao dịch withdraw trên Sepolia Etherscan](images/ngay-4/13-sepolia-withdraw-etherscan-logs.png)

_Hình 3.18. Event `Withdrawn` phát ra khi rút thành công (`id = 3`, `to = 0x2d80...E7B6`, `amount = 1000000000000000`)._

Các ảnh phụ trợ chi tiết về `Gas Used`, `Input Data` và trạng thái `getLock`/`timeLeft` trên Remix được lưu đầy đủ trong thư mục `docs/images/ngay-4/` (`03-...png` đến `14-...png`).

### 3.6.3. Phân tích chi phí gas

Bảng dưới đây tổng hợp chi phí gas đo thực tế trên mạng **Sepolia** (và đối chiếu tương quan với **Remix VM (Osaka)** ở biên bản Ngày 2):

| Thao tác / Hàm | Loại giao dịch | Gas Limit | Gas Used (Sepolia) | Gas Price (Gwei) | Phí giao dịch (ETH) |
|---|---|---|---|---|---|
| `Deploy TimeLock` | Tạo contract (1 lần) | `10,296,986` | `10,214,749` (`99,2%`) | `1.500000015` | `0.015322123653221235` |
| `createLock(beneficiary, unlockTime)` | Ghi trạng thái (`payable`) | `1,028,636` | `1,019,378` (`99,1%`) | `1.500000008` | `0.001529067008155024` |
| `withdraw(id)` | Ghi trạng thái + chuyển ETH | `150,352` | `149,177` (`99,22%`) | `1.500000008` | `0.000223765501193416` |
| `extendLock(id, newUnlockTime)` | Ghi trạng thái | `35,144` | `34,784` (`98,98%`) | `1.500000008` | `0.000052176000278272` |
| `getLock`, `getLocksOf`, `timeLeft`, `lockCount` | Hàm đọc (`view`) | — | `0` (gọi ngoài chuỗi) | — | `0` |

**Nhận xét và phân tích nguyên nhân:**

1. **Triển khai (`Deploy`, `10,214,749 gas`)** là thao tác tốn nhiều gas nhất nhưng chỉ thực hiện một lần duy nhất. Nguyên nhân là EVM phải lưu toàn bộ runtime bytecode của hợp đồng vào trạng thái chuỗi, và trong phiên bản này nhóm biên dịch với `Optimization: No` để đơn giản hóa bước đối chiếu mã nguồn.
2. **Tạo khóa (`createLock`, `1,019,378 gas`)** tốn nhiều gas nhất trong các hàm nghiệp vụ vì khởi tạo nhiều ô lưu trữ mới từ trạng thái rỗng (`0` sang khác `0`): tăng `lockCount`, ghi toàn bộ 5 trường của struct `Lock` vào `_locks[id]`, đẩy `id` vào hai mảng động `_locksOf[owner]` và `_locksOf[beneficiary]` (khi `beneficiary != owner`), đồng thời phát event `LockCreated`.
3. **Rút tiền (`withdraw`, `149,177 gas`)** tiêu tốn ít hơn khoảng **6,8 lần** so với `createLock` vì không cấp phát mảng mới mà chỉ cập nhật cờ `withdrawn = true` trong struct có sẵn, thực hiện lệnh `call` chuyển ETH cho `beneficiary` và phát event `Withdrawn`.
4. **Gia hạn (`extendLock`, `34,784 gas`)** là hàm ghi rẻ nhất (chỉ bằng khoảng **3,4%** so với `createLock`) vì chỉ ghi đè duy nhất một ô storage đã có sẵn giá trị khác `0` (`lock.unlockTime = newUnlockTime`), không chuyển ETH và chỉ phát event `LockExtended`.
5. **Các hàm đọc (`view`)** không tạo giao dịch trên chuỗi khi người dùng truy vấn trực tiếp qua Remix hay Etherscan nên không phát sinh phí gas.
6. **Gợi ý tối ưu cho phiên bản sau:** Nếu triển khai thực tế, có thể bật `Optimization` (ví dụ `200 runs`) khi biên dịch và sắp xếp đóng gói trường `bool withdrawn` ngay sau trường `address beneficiary` trong struct `Lock` (gộp chung vào cùng một slot 256-bit `160 + 8 = 168 bit`), qua đó giảm bớt một thao tác ghi storage mỗi lần gọi `createLock`.

# Tài liệu tham khảo

[1] Ethereum, “Introduction to smart contracts.” [Online]. Available: https://ethereum.org/developers/docs/smart-contracts/. [Accessed: Nov. 28, 2026].

[2] Solidity Team, “Introduction to Smart Contracts,” *Solidity Documentation*. [Online]. Available: https://docs.soliditylang.org/en/latest/introduction-to-smart-contracts.html. [Accessed: Nov. 28, 2026].

[3] Remix Project, “Solidity Unit Testing plugin,” *Remix IDE Documentation*. [Online]. Available: https://remix-ide.readthedocs.io/en/latest/unittesting.html. [Accessed: Nov. 28, 2026].

[4] V. Buterin, “Ethereum: A Next-Generation Smart Contract and Decentralized Application Platform,” 2014. [Online]. Available: https://ethereum.org/whitepaper/. [Accessed: Nov. 28, 2026].

[5] Solidity Team, “Units and Globally Available Variables,” *Solidity Documentation*. [Online]. Available: https://docs.soliditylang.org/en/latest/units-and-global-variables.html. [Accessed: Nov. 28, 2026].

[6] Ethereum, “Technical intro to Ethereum.” [Online]. Available: https://ethereum.org/developers/docs/intro-to-ethereum/. [Accessed: Nov. 29, 2026].

[7] Ethereum, “Blocks.” [Online]. Available: https://ethereum.org/developers/docs/blocks/. [Accessed: Nov. 29, 2026].

[8] Ethereum, “Ethereum Virtual Machine (EVM).” [Online]. Available: https://ethereum.org/developers/docs/evm/. [Accessed: Nov. 29, 2026].

[9] OpenZeppelin, “VestingWallet,” *OpenZeppelin Contracts Documentation*. [Online]. Available: https://docs.openzeppelin.com/contracts/5.x/api/finance#VestingWallet. [Accessed: Nov. 29, 2026].

[10] Solidity Team, “Checked or Unchecked Arithmetic,” *Solidity Documentation*. [Online]. Available: https://docs.soliditylang.org/en/latest/control-structures.html#checked-or-unchecked-arithmetic. [Accessed: Nov. 29, 2026].

[11] Solidity Team, “Security Considerations,” *Solidity Documentation*. [Online]. Available: https://docs.soliditylang.org/en/latest/security-considerations.html. [Accessed: Nov. 29, 2026].

[12] Remix Project, “Remix IDE Documentation,” *Remix IDE*. [Online]. Available: https://remix-ide.readthedocs.io/en/latest/. [Accessed: Nov. 30, 2026].

[13] MetaMask, “MetaMask Documentation.” [Online]. Available: https://docs.metamask.io/. [Accessed: Nov. 30, 2026].

[14] Ethereum, “Networks,” *Ethereum Developer Documentation*. [Online]. Available: https://ethereum.org/developers/docs/networks/. [Accessed: Nov. 30, 2026].

[15] Etherscan, “Verifying Contracts,” *Etherscan Documentation*. [Online]. Available: https://docs.etherscan.io/tutorials/verifying-contracts. [Accessed: Nov. 30, 2026].

> Đây là bản nháp làm việc của các chương và danh mục nguồn tham khảo. Khi ghép báo cáo cuối cùng, rà soát lại số thứ tự trích dẫn theo thứ tự xuất hiện chuẩn IEEE (các nguồn `[12]–[15]` được dẫn ở mục 2.7 trước `[10]–[11]` ở Chương 3) và chỉ giữ tài liệu thực sự được viện dẫn trong nội dung.

Link docs báo cáo: 
https://docs.google.com/document/d/1ZiR-6wNgx5q5ApIjt74AHa3Ulqd6l9hGVSFaepiGg1A/edit?usp=sharing
