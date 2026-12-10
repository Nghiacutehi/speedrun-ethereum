# Hướng Dẫn Hoàn Thành Bài Tập Cá Nhân SpeedRunEthereum (Challenge 0 → 5)

Tài liệu này kết hợp quy trình làm bài cá nhân theo [de_bai.txt](file:///d:/BlockChain/project3-/de_bai.txt), phân chia rõ **phần Antigravity (AI) có thể chạy giúp** và **phần bạn phải tự thao tác thủ công**.

---

## 1. Kết quả kiểm tra công cụ trên máy

| Công cụ | Trạng thái | Ghi chú / Cách xử lý |
| :--- | :--- | :--- |
| **Node.js** | Đã cài (`v22.17.1`) | Đạt yêu cầu (v18/v20+). |
| **npm / npx** | Đã cài (`10.9.2`) | Đạt yêu cầu. |
| **Corepack** | Đã cài (`0.33.0`) | Dùng để bật `yarn`. |
| **Git** | Đã cài (`2.49.0.windows.1`) | Đã cấu hình sẵn `user.name` (`Nghiacutehi`) và `user.email` (`thnghia.cs@gmail.com`). |
| **VS Code (`code`)** | Đã cài (`1.140.0`) | Đạt yêu cầu. |
| **Yarn** | **CHƯA CÓ (MISSING)** | Cần chạy `corepack enable` (bằng Terminal quyền Administrator nếu cần) hoặc `npm install -g yarn`. |
| **Vercel CLI** | **CHƯA CÓ (MISSING - Tùy chọn)** | Có thể dùng qua `yarn vercel` trong dự án, hoặc cài sẵn `npm i -g vercel`. |
| **GitHub CLI (`gh`)** | **CHƯA CÓ (MISSING - Tùy chọn)** | Không bắt buộc nếu bạn tạo repo trên web GitHub rồi push bằng `git`. Nếu muốn AI tự tạo repo giúp, cần cài `gh` và chạy `gh auth login`. |

### Các tài khoản & tiện ích trình duyệt cần tự chuẩn bị:
- **MetaMask** (extension trên trình duyệt) + **Sepolia ETH** từ Faucet.
- Tài khoản **SpeedRunEthereum** (đăng nhập bằng cách Connect Wallet).
- Tài khoản **GitHub** cá nhân.
- Tài khoản **Vercel** (đăng nhập bằng GitHub).

---

## 2. Phân chia công việc: Antigravity làm được bao nhiêu bước?

Trong quy trình 3 giai đoạn (chuẩn bị → làm từng challenge 0–5 → tổng hợp PDF), **Antigravity có thể làm giúp bạn ~70% khối lượng kỹ thuật trên máy**, còn bạn giữ các bước **liên quan đến ví tiền, đăng nhập trình duyệt, xác nhận giao dịch và nộp bài**.

| Giai đoạn / Bước | Người thực hiện | Chi tiết việc làm |
| :--- | :--- | :--- |
| Cài `yarn` (`corepack enable`) | **AI** (hoặc Bạn nếu cần quyền Admin) | Chạy lệnh kích hoạt Yarn trên máy. |
| Tạo ví MetaMask, xin Faucet Sepolia ETH | **Bạn (Thủ công)** | Tạo ví test, bật Testnet Sepolia, vượt Captcha/đăng nhập xin ETH tại Faucet. |
| Kết nối ví vào `speedrunethereum.com` | **Bạn (Thủ công)** | Bấm Connect Wallet và ký xác nhận trên MetaMask. |
| **Bước 1:** Clone/tải khung Challenge (`npx create-eth@latest ...`) | **AI** | Chạy lệnh tải đúng challenge vào thư mục làm việc. |
| **Bước 2:** Chạy local (`yarn chain`, `yarn deploy`, `yarn start`) | **AI** | Chạy nền hoặc kiểm tra server local cho bạn mở `localhost:3000`. |
| **Bước 3:** Viết Smart Contract (`.sol`) & chạy `yarn test` | **AI** | Viết/sửa code Solidity trong `packages/hardhat/contracts/` (và frontend nếu cần), chạy `yarn test` đến khi pass 100%. |
| **Bước 4a:** Sửa `scaffold.config.ts` sang Sepolia & chạy `yarn generate` | **AI** | Đổi `targetNetworks` sang `chains.sepolia`, tạo ví deployer (`packages/hardhat/.env`) hoặc copy `.env` từ Challenge 0. |
| **Bước 4b:** Chuyển Sepolia ETH từ MetaMask sang ví Deployer | **Bạn (Thủ công)** | Xem địa chỉ ví deployer (AI in ra từ `yarn account`), mở MetaMask gửi ~0.03–0.05 Sepolia ETH vào đó. |
| **Bước 5:** Deploy & Verify lên Sepolia | **AI** | Chạy `yarn deploy --network sepolia` và `yarn verify --network sepolia`, lấy địa chỉ Contract `0x...` gửi cho bạn. |
| **Bước 6:** Deploy Frontend lên Vercel (`yarn vercel`) | **Bạn + AI** | Lần đầu bạn cần đăng nhập Vercel trên trình duyệt (hoặc chạy `vercel login`). Sau khi đăng nhập xong, AI chạy `yarn vercel` lấy link `.vercel.app`. |
| **Bước 7:** Nộp bài trên SpeedRunEthereum & chụp ảnh `Passed` | **Bạn (Thủ công)** | Dán Link Vercel + Contract Address lên web, bấm Submit, ký MetaMask nếu hỏi, chụp ảnh màn hình `Passed`. |
| **Bước 8:** Push code lên GitHub | **AI** (hoặc **Bạn + AI**) | Bạn tạo repo Public trên GitHub và đưa link `.git` (hoặc cài `gh` để AI tự tạo), AI sẽ kiểm tra `.gitignore`, `git init`, `commit`, `push`. |
| **Giai đoạn 3:** Tổng hợp file `MSSV.pdf` | **Bạn + AI** | Bạn cung cấp ảnh chụp + MSSV + link; AI có thể tạo bản nháp Markdown/HTML hoặc bạn tự chèn vào Word/Google Docs rồi xuất `MSSV.pdf`. |

---

## 3. Quy trình chi tiết từng bước (Kết hợp Bạn & Antigravity)

### Giai đoạn 1: Chuẩn bị môi trường & tài khoản (Làm 1 lần)

1. **[AI / Bạn] Kích hoạt Yarn:**
   Mở PowerShell (nếu báo lỗi quyền thì mở Run as Administrator) và chạy:
   ```powershell
   corepack enable
   yarn -v
   ```
   *(Nếu không dùng được Corepack, chạy `npm install -g yarn`).*

2. **[Bạn] Cài MetaMask & xin Sepolia ETH:**
   - Cài extension MetaMask, tạo **1 ví mới hoàn toàn** chỉ dùng test (lưu 12 từ khóa khôi phục cẩn thận).
   - Bật **Show test networks** trong MetaMask → chọn mạng **Sepolia**.
   - Copy địa chỉ ví `0x...` và xin khoảng `0.1 - 0.2 Sepolia ETH` tại:
     - Google Cloud Web3 Faucet: `https://cloud.google.com/application/web3/faucet/ethereum/sepolia`
     - Hoặc Alchemy Faucet / PoW Faucet (`https://sepolia-faucet.pk910.de`).

3. **[Bạn] Tạo tài khoản liên quan:**
   - Vào `https://speedrunethereum.com/` → **Connect Wallet** → ký MetaMask để tạo hồ sơ.
   - Đăng nhập sẵn **GitHub** và **Vercel** (`https://vercel.com`, chọn *Continue with GitHub*).

---

### Giai đoạn 2: Làm từng Challenge (Lặp lại từ Challenge 0 → Challenge 5)

#### Bước 1: Tải khung dự án Challenge [AI làm]
- Bạn vào trang Challenge trên `speedrunethereum.com`, copy dòng lệnh khởi tạo (ví dụ: `npx create-eth@latest -e scaffold-eth/se-2-challenges:challenge-0-simple-nft`) gửi cho Antigravity.
- Antigravity chạy lệnh tạo thư mục challenge trong `D:\BlockChain\project3-`.

#### Bước 2 & 3: Viết Smart Contract & chạy Test [AI làm]
- Antigravity chỉnh sửa code Smart Contract trong `packages/hardhat/contracts/` (và `packages/hardhat/deploy/` hoặc `packages/nextjs/` nếu challenge yêu cầu).
- Antigravity chạy:
  ```powershell
  yarn test
  ```
  và sửa đến khi toàn bộ test case đạt màu xanh (pass).
- *(Tùy chọn)* Nếu bạn muốn xem thử giao diện trên máy: Antigravity có thể chạy `yarn chain`, `yarn deploy`, `yarn start` để bạn mở `http://localhost:3000` kiểm tra.

#### Bước 4: Cấu hình mạng Sepolia & nạp phí Gas [AI + Bạn]
- **[AI]** Mở `packages/nextjs/scaffold.config.ts`, đổi `targetNetworks` thành `[chains.sepolia]`.
- **[AI]** Tại **Challenge 0**: chạy `yarn generate` để tạo ví Deployer (lưu vào `packages/hardhat/.env`) và chạy `yarn account` để lấy địa chỉ ví Deployer `0x...`.
  - *(Mẹo từ Challenge 1 → 5: AI chỉ cần copy file `packages/hardhat/.env` từ Challenge 0 sang là dùng chung 1 ví Deployer, không cần tạo ví mới).*
- **[Bạn]** Ở Challenge 0 (hoặc khi ví hết gas): mở MetaMask (mạng Sepolia), chuyển `0.03 - 0.05 Sepolia ETH` sang địa chỉ ví Deployer mà AI vừa cung cấp.

#### Bước 5: Deploy & Verify Contract lên Sepolia [AI làm]
- Antigravity chạy:
  ```powershell
  yarn deploy --network sepolia
  yarn verify --network sepolia
  ```
- Sau khi xong, Antigravity ghi lại **Contract Address (`0x...`)** gửi cho bạn.

#### Bước 6: Deploy Frontend lên Vercel [Bạn đăng nhập + AI chạy]
- **[Bạn]** Nếu là lần đầu, chạy `npx vercel login` (hoặc `yarn vercel` ở lần đầu) và xác nhận đăng nhập trên trình duyệt.
- **[AI]** Chạy `yarn vercel` (hoặc `npx vercel --prod`) để build và lấy link web công khai dạng `https://ten-du-an.vercel.app`.
- **[Bạn]** Mở link Vercel vừa nhận, thử kết nối MetaMask (mạng Sepolia) xem web hoạt động bình thường chưa.

#### Bước 7: Nộp bài & Chụp ảnh minh chứng [Bạn làm]
- Vào trang Challenge tương ứng trên `speedrunethereum.com` → kéo xuống **Submit Challenge**.
- Dán **Deployed URL** (link Vercel) và **Contract Address** (`0x...`) → bấm **Submit**.
- Khi hệ thống báo **Passed**: chụp ảnh màn hình (`Win + Shift + S`) thấy rõ:
  - Tên Challenge
  - Trạng thái **Passed**
  - Địa chỉ ví ở góc trên phải
  - Lưu ảnh rõ ràng (ví dụ: `screenshots/challenge-0.png`).

#### Bước 8: Đẩy mã nguồn lên GitHub [Bạn tạo repo + AI push]
- **[Bạn]** Tạo Repository mới trên GitHub chế độ **Public** (ví dụ `speedrun-challenge-0`) và gửi link `.git` cho Antigravity.
- **[AI]** Kiểm tra chắc chắn `.env` đã nằm trong `.gitignore`, sau đó chạy:
  ```powershell
  git init
  git add .
  git commit -m "Complete Challenge X"
  git branch -M main
  git remote add origin https://github.com/<username>/speedrun-challenge-X.git
  git push -u origin main
  ```

---

### Giai đoạn 3: Tổng hợp file nộp bài cá nhân `MSSV.pdf`

Sau khi hoàn thành đủ 6 bài (Challenge 0 → 5):
- **Nội dung cần có trong `MSSV.pdf`:**
  1. Thông tin cá nhân: Họ tên, MSSV, Link Portfolio trên SpeedRunEthereum.
  2. Từng mục **Challenge 0 → Challenge 5**, mỗi mục gồm:
     - Tên Challenge
     - Link GitHub Repository (Public)
     - Link Vercel & Địa chỉ Contract trên Sepolia
     - Ảnh chụp màn hình minh chứng **Passed**
- Bạn có thể tự trình bày bằng Word / Google Docs rồi xuất thành `MSSV.pdf`, hoặc đưa thông tin + ảnh cho Antigravity dựng file báo cáo rồi xuất PDF.
- Cuối cùng (khi làm xong cả phần nhóm), nén chung vào file `MSSV1_MSSV2....zip` theo đúng yêu cầu của [de_bai.txt](file:///d:/BlockChain/project3-/de_bai.txt).
