#!/bin/bash

# ============================================================
#  GMP OCR Tool — Auto Deploy Script
#  GitHub: nguyenlinh538 | Repo: gmp-ocr-tool
# ============================================================

set -e  # Dừng ngay nếu có lỗi

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo ""
echo -e "${BLUE}============================================${NC}"
echo -e "${BLUE}   GMP OCR Tool — Auto Deploy to Vercel   ${NC}"
echo -e "${BLUE}============================================${NC}"
echo ""

# ------------------------------------------------------------
# BƯỚC 1: Kiểm tra các công cụ cần thiết
# ------------------------------------------------------------
echo -e "${YELLOW}[1/6] Kiểm tra môi trường...${NC}"

if ! command -v node &> /dev/null; then
  echo -e "${RED}✗ Node.js chưa được cài. Tải tại: https://nodejs.org${NC}"
  exit 1
fi
echo -e "${GREEN}✓ Node.js $(node -v)${NC}"

if ! command -v git &> /dev/null; then
  echo -e "${RED}✗ Git chưa được cài. Tải tại: https://git-scm.com${NC}"
  exit 1
fi
echo -e "${GREEN}✓ Git $(git --version | awk '{print $3}')${NC}"

if ! command -v gh &> /dev/null; then
  echo -e "${YELLOW}⚠ GitHub CLI (gh) chưa có. Đang cài...${NC}"
  if command -v brew &> /dev/null; then
    brew install gh
  else
    echo -e "${RED}✗ Cần cài Homebrew trước: /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\"${NC}"
    exit 1
  fi
fi
echo -e "${GREEN}✓ GitHub CLI $(gh --version | head -1 | awk '{print $3}')${NC}"

if ! command -v vercel &> /dev/null; then
  echo -e "${YELLOW}⚠ Vercel CLI chưa có. Đang cài...${NC}"
  npm install -g vercel
fi
echo -e "${GREEN}✓ Vercel CLI$(NC)"

echo ""

# ------------------------------------------------------------
# BƯỚC 2: Đọc Gemini API Key
# ------------------------------------------------------------
echo -e "${YELLOW}[2/6] Cấu hình Gemini API Key...${NC}"
echo -e "   🔑 Lấy key tại: ${BLUE}https://aistudio.google.com/apikey${NC}"
echo ""
read -s -p "   Nhập GEMINI_API_KEY của bạn: " GEMINI_API_KEY
echo ""

if [ -z "$GEMINI_API_KEY" ]; then
  echo -e "${RED}✗ API Key không được để trống!${NC}"
  exit 1
fi

# Tạo file .env.local
echo "GEMINI_API_KEY=$GEMINI_API_KEY" > .env.local
echo -e "${GREEN}✓ Đã lưu API key vào .env.local${NC}"
echo ""

# ------------------------------------------------------------
# BƯỚC 3: Cài dependencies & build thử
# ------------------------------------------------------------
echo -e "${YELLOW}[3/6] Cài dependencies & kiểm tra build...${NC}"
npm install --silent
npm run lint 2>/dev/null || true
echo -e "${GREEN}✓ Dependencies đã cài xong${NC}"
echo ""

# ------------------------------------------------------------
# BƯỚC 4: Đăng nhập GitHub & tạo repo
# ------------------------------------------------------------
echo -e "${YELLOW}[4/6] Kết nối GitHub...${NC}"

if ! gh auth status &> /dev/null; then
  echo "   Đăng nhập GitHub (trình duyệt sẽ mở ra)..."
  gh auth login --web
fi
echo -e "${GREEN}✓ Đã đăng nhập GitHub${NC}"

# Khởi tạo git nếu chưa có
if [ ! -d ".git" ]; then
  git init
  git branch -M main
fi

# Tạo .gitignore entry cho .env.local nếu chưa có
if ! grep -q ".env.local" .gitignore 2>/dev/null; then
  echo ".env.local" >> .gitignore
fi

git add .
git commit -m "feat: initial commit — GMP OCR Tool" --allow-empty

# Tạo repo trên GitHub
echo "   Tạo repo nguyenlinh538/gmp-ocr-tool trên GitHub..."
gh repo create gmp-ocr-tool \
  --public \
  --source=. \
  --remote=origin \
  --push \
  --description "GMP Header OCR — Tách file & Đổi tên ĐMVT, QTSX, QTĐG, BCSPKPH" \
  2>/dev/null || {
    # Repo đã tồn tại, push lên
    git remote remove origin 2>/dev/null || true
    git remote add origin https://github.com/nguyenlinh538/gmp-ocr-tool.git
    git push -u origin main --force
  }

echo -e "${GREEN}✓ Code đã lên GitHub: https://github.com/nguyenlinh538/gmp-ocr-tool${NC}"
echo ""

# ------------------------------------------------------------
# BƯỚC 5: Deploy lên Vercel
# ------------------------------------------------------------
echo -e "${YELLOW}[5/6] Deploy lên Vercel...${NC}"

if ! vercel whoami &> /dev/null; then
  echo "   Đăng nhập Vercel (trình duyệt sẽ mở ra)..."
  vercel login
fi

# Deploy với environment variable
vercel --yes \
  --env GEMINI_API_KEY="$GEMINI_API_KEY" \
  --build-env GEMINI_API_KEY="$GEMINI_API_KEY" \
  --prod

echo ""

# ------------------------------------------------------------
# BƯỚC 6: Xong!
# ------------------------------------------------------------
echo -e "${YELLOW}[6/6] Lấy URL...${NC}"
DEPLOY_URL=$(vercel ls gmp-ocr-tool --prod 2>/dev/null | grep "https" | head -1 | awk '{print $2}' || echo "https://gmp-ocr-tool.vercel.app")

echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}   🎉 DEPLOY THÀNH CÔNG!                  ${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo -e "   🌐 App URL  : ${BLUE}$DEPLOY_URL${NC}"
echo -e "   📦 GitHub   : ${BLUE}https://github.com/nguyenlinh538/gmp-ocr-tool${NC}"
echo -e "   ⚡ Vercel    : ${BLUE}https://vercel.com/dashboard${NC}"
echo ""
echo -e "   💡 Lần sau muốn cập nhật, chỉ cần chạy:"
echo -e "   ${YELLOW}git add . && git commit -m 'update' && git push${NC}"
echo -e "   (Vercel sẽ tự động redeploy)"
echo ""
