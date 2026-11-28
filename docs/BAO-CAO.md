# Báo cáo đồ án: TimeLock Contract

> **Bản nháp làm việc.** Cập nhật tên giảng viên, MSSV, kết quả kiểm thử, địa chỉ contract và hình minh họa sau khi nhóm hoàn thành. Không ghi kết quả giả định như kết quả đã đo được.

## Thông tin bìa cần điền

- Trường/Khoa: _(điền theo mẫu của môn học)_
- Môn học: CSE465 – Chuỗi khối và Công nghệ sổ cái phân tán
- Đề tài: Hợp đồng thông minh khóa ETH theo thời gian (TimeLock Contract)
- Thành viên: Phong – TV1; Phúc – TV2; Ngân – TV3 _(bổ sung MSSV)_
- Giảng viên: _(điền)_
- Ngày nộp: _(điền)_

## Dàn ý báo cáo

1. **Chương 1 – Giới thiệu:** bối cảnh ứng dụng blockchain; bài toán khóa ETH theo thời gian; mục tiêu tổng quát và cụ thể; phạm vi, giới hạn, phương pháp thực hiện và bố cục báo cáo.
2. **Chương 2 – Cơ sở lý thuyết và công cụ:** blockchain và sổ cái phân tán; Ethereum, tài khoản, giao dịch, EVM và smart contract; Solidity và thời gian trong block; nguyên lý time-lock và ứng dụng; Remix IDE, MetaMask, Remix VM, Sepolia và Etherscan. TV3 phụ trách lý thuyết; TV2 phụ trách công cụ.
3. **Chương 3 – Phân tích, thiết kế, triển khai và kiểm thử:** yêu cầu chức năng/nghiệp vụ; kiến trúc và luồng xử lý; struct `Lock`, mapping, event và các hàm; cài đặt và biện pháp an toàn; thiết kế test case, môi trường và kết quả unit/manual test; triển khai, xác minh trên Sepolia, demo và phân tích gas. TV1 phụ trách contract; TV2 phụ trách triển khai/demo/gas; TV3 phụ trách kiểm thử.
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

## Tài liệu tham khảo

[1] Ethereum, “Introduction to smart contracts.” [Online]. Available: https://ethereum.org/developers/docs/smart-contracts/. [Accessed: Nov. 28, 2026].

[2] Solidity Team, “Introduction to Smart Contracts,” *Solidity Documentation*. [Online]. Available: https://docs.soliditylang.org/en/latest/introduction-to-smart-contracts.html. [Accessed: Nov. 28, 2026].

[3] Remix Project, “Solidity Unit Testing plugin,” *Remix IDE Documentation*. [Online]. Available: https://remix-ide.readthedocs.io/en/latest/unittesting.html. [Accessed: Nov. 28, 2026].

[4] V. Buterin, “Ethereum: A Next-Generation Smart Contract and Decentralized Application Platform,” 2014. [Online]. Available: https://ethereum.org/whitepaper/. [Accessed: Nov. 28, 2026].

[5] Solidity Team, “Units and Globally Available Variables,” *Solidity Documentation*. [Online]. Available: https://docs.soliditylang.org/en/latest/units-and-global-variables.html. [Accessed: Nov. 28, 2026].

> Đây là bản nháp Chương 1 và danh mục nguồn đã được trích trong chương. Khi ghép các chương còn lại, rà soát lại số thứ tự trích dẫn và chỉ giữ tài liệu thực sự được viện dẫn trong nội dung.

Link docs báo cáo: 
https://docs.google.com/document/d/1ZiR-6wNgx5q5ApIjt74AHa3Ulqd6l9hGVSFaepiGg1A/edit?usp=sharing