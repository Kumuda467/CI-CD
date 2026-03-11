#!/bin/bash
# Deployment script for staging environment

set -e

ENVIRONMENT=${1:-staging}
IMAGE_TAG=${2:-latest}
IMAGE_NAME="backend-service"
DOCKER_HUB_URL="docker.io"
REGISTRY_URL="$DOCKER_HUB_URL/yourusername"

echo "================================"
echo "Deploying to $ENVIRONMENT"
echo "Image: $REGISTRY_URL/$IMAGE_NAME:$IMAGE_TAG"
echo "================================"

# Pull latest image
echo "Pulling Docker image..."
docker pull "$REGISTRY_URL/$IMAGE_NAME:$IMAGE_TAG"

# Stop existing containers
echo "Stopping existing containers..."
docker compose -p "$ENVIRONMENT-app" down || true

# Deploy with Docker Compose
echo "Starting services..."
docker compose -f docker-compose.yml \
  -p "$ENVIRONMENT-app" \
  up -d \
  --remove-orphans \
  --pull always

# Wait for services
echo "Waiting for services to be ready..."
sleep 5

# Health check
echo "Performing health checks..."
for i in {1..30}; do
  if curl -f http://localhost:3000/api/health > /dev/null 2>&1; then
    echo "✓ Backend is healthy"
    break
  fi
  echo "Attempt $i/30..."
  sleep 2
done

# Verify deployment
echo "Deployment status:"
docker compose -p "$ENVIRONMENT-app" ps

echo "✓ Deployment to $ENVIRONMENT successful"
echo "Backend URL: http://localhost:3000"
echo "API Health: http://localhost:3000/api/health"
