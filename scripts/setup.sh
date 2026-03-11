#!/bin/bash/
# Local development setup script

echo "Setting up local development environment..."

# Install dependencies
echo "Installing backend dependencies..."
cd backend
npm install
cd ..

echo "Installing frontend dependencies..."
cd frontend
npm install
cd ..

echo "Installing test dependencies..."
npm install

# Create .env files
echo "Creating .env files..."
cp backend/.env.example backend/.env
cp frontend/.env.example frontend/.env 2>/dev/null || true

# Build local Docker images
echo "Building Docker images..."
docker build -f Dockerfile -t backend-service:dev .
docker build -f Dockerfile.frontend -t frontend-service:dev .

echo "✓ Setup complete!"
echo ""
echo "Next steps:"
echo "1. Run 'npm test' to test"
echo "2. Run 'npm run lint:check' to check code quality"
echo "3. Run 'docker-compose up' to start services"
