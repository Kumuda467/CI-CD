#!/bin/bash
# CI/CD Pipeline Verification Script
# This script verifies local setup before pushing to GitHub

echo "================================"
echo "CI/CD Pipeline Verification"
echo "================================"
echo ""

# Check Node.js
echo "✓ Checking Node.js..."
node --version || echo "✗ Node.js not found"
npm --version || echo "✗ npm not found"

# Check Docker
echo ""
echo "✓ Checking Docker..."
docker --version || echo "✗ Docker not found"
docker compose --version || echo "✗ Docker Compose not found"

# Check Git
echo ""
echo "✓ Checking Git..."
git --version || echo "✗ Git not found"

# Check project structure
echo ""
echo "✓ Verifying project structure..."
FILES=(
    ".github/workflows/ci.yml"
    ".github/workflows/cd.yml"
    "backend/package.json"
    "frontend/package.json"
    "Dockerfile"
    "docker-compose.yml"
    "README.md"
)

for file in "${FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "  ✓ $file"
    else
        echo "  ✗ $file MISSING"
    fi
done

# Check dependencies
echo ""
echo "✓ Checking dependencies..."
if [ -d "backend/node_modules" ]; then
    echo "  ✓ Backend dependencies installed"
else
    echo "  ⚠ Backend dependencies not installed (run: cd backend && npm install)"
fi

# Verify Docker builds
echo ""
echo "✓ Verifying Docker builds..."
if docker images | grep -q "backend-service"; then
    echo "  ✓ Backend image built"
else
    echo "  ⚠ Backend image not built (run: docker build -f Dockerfile -t backend-service .)"
fi

# Test endpoints
echo ""
echo "✓ Testing local services..."
if [ "$(docker ps -q -f name=staging-app-backend)" ]; then
    if curl -s http://localhost:3000/api/health > /dev/null; then
        echo "  ✓ Backend service responding"
    else
        echo "  ✗ Backend service not responding"
    fi
else
    echo "  ⚠ Services not running (run: docker-compose up -d)"
fi

echo ""
echo "================================"
echo "Verification Complete!"
echo "================================"
echo ""
echo "Next steps before pushing:"
echo "1. npm test              - Run tests"
echo "2. npm run lint:check    - Check code quality"
echo "3. git push origin main  - Push to trigger pipeline"
echo ""
