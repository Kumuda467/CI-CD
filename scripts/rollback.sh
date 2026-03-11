#!/bin/bash
# Rollback script to revert to previous stable version

set -e

ENVIRONMENT=${1:-staging}
PREVIOUS_TAG=${2:-latest}

echo "================================"
echo "Rolling back $ENVIRONMENT"
echo "Target: $PREVIOUS_TAG"
echo "================================"

# Pull previous image
echo "Pulling previous stable image..."
docker pull "docker.io/yourusername/backend-service:$PREVIOUS_TAG"

# Stop current deployment
echo "Stopping current deployment..."
docker compose -p "$ENVIRONMENT-app" down

# Redeploy with previous image
echo "Deploying previous version..."
docker compose -f docker-compose.yml -p "$ENVIRONMENT-app" up -d

# Wait and verify
sleep 5
if curl -f http://localhost:3000/api/health; then
  echo "✓ Rollback successful"
  docker compose -p "$ENVIRONMENT-app" ps
else
  echo "✗ Rollback failed"
  exit 1
fi
