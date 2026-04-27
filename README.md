# GMP Header OCR — Tách file & Đổi tên ĐMVT, QTSX, QTĐG, BCSPKPH

Ứng dụng OCR tự động phân loại và đổi tên tài liệu GMP dược phẩm sử dụng Gemini AI Vision.

## 🚀 Deploy lên Vercel (Hướng dẫn từng bước)

### Bước 1 — Chuẩn bị GitHub repo

```bash
git init
git add .
git commit -m "feat: initial commit from Google AI Studio"
git remote add origin https://github.com/<your-username>/<repo-name>.git
git branch -M main
git push -u origin main
```

### Bước 2 — Deploy lên Vercel

1. Vào [vercel.com](https://vercel.com) → Đăng nhập bằng GitHub
2. Nhấn **"Add New Project"** → Import repo vừa tạo
3. Vercel tự nhận diện là **Vite** project
4. Vào phần **Environment Variables**, thêm:
   - `GEMINI_API_KEY` = `<api_key_của_bạn>`
   > 🔑 Lấy API key tại: https://aistudio.google.com/apikey
5. Nhấn **Deploy** → Chờ ~1 phút ✅

### Bước 3 — Cập nhật sau này

Mỗi lần push code lên GitHub, Vercel sẽ **tự động redeploy**:

```bash
git add .
git commit -m "cập nhật XYZ"
git push
```

---

## 💻 Chạy local

```bash
npm install
cp .env.example .env.local
# Điền GEMINI_API_KEY vào .env.local
npm run dev
# Mở http://localhost:3000
```

---

## 🛠 Tech Stack

- React 19 + TypeScript + Vite 6
- Google Gemini AI (`@google/genai`)
- PDF.js, JSZip, PDF-lib, Tailwind CSS

---

## ⚠️ Lưu ý bảo mật

- KHÔNG commit `.env.local` lên GitHub (đã được `.gitignore` bảo vệ)
- API key phải lưu trong **Environment Variables** của Vercel

---

## 📁 Cấu trúc project

```
├── App.tsx          # Component chính
├── index.tsx        # Entry point
├── index.html       # HTML template
├── vite.config.ts   # Cấu hình Vite
├── vercel.json      # Cấu hình deploy Vercel  ← MỚI
├── .env.example     # Template biến môi trường ← MỚI
├── .gitignore       # Các file không đưa lên Git
└── package.json     # Dependencies
```
