# Deployment Guide

## Deployment Strategies

This guide covers different deployment approaches using the CI/CD pipeline.

## Staging Deployment

### Automatic Staging Deployment
Triggered automatically on every push to `main` branch:

```bash
git push origin main
```

**What happens:**
1. CI pipeline runs (tests, linting, coverage)
2. Docker image built and pushed
3. Security scan runs
4. Deployed to staging with Docker Compose
5. Health checks validate deployment
6. On failure: automatic rollback occurs

### Manual Staging Deployment

Using GitHub CLI:
```bash
gh workflow run cd.yml -f environment=staging
```

Using script:
```bash
bash scripts/deploy.sh staging latest
```

### Monitoring Staging Deployment

```bash
# View deployment status
docker compose -p staging-app ps

# Check logs
docker compose -p staging-app logs backend

# Test API
curl http://localhost:3000/api/health
```

## Production Deployment

### Manual Production Deployment

Via GitHub UI:
1. Go to Actions tab
2. Select CD Pipeline workflow
3. Click "Run workflow"
4. Select `production` environment
5. Confirm deployment

Via GitHub CLI:
```bash
gh workflow run cd.yml -f environment=production
```

**Important:** Production deployment requires:
- Manual approval
- Code review on PR
- All tests passing
- Security scan passing

### Production Deployment Steps

1. **Pre-Deployment Checks**
   - All CI tests passed
   - Security vulnerabilities reviewed
   - Code quality metrics acceptable
   - Documentation updated

2. **Deployment**
   - Image pulled from Docker Hub
   - Services started on production servers
   - Health checks validated
   - Smoke tests registered

3. **Post-Deployment**
   - Monitor error rates
   - Check performance metrics
   - Verify data persistence
   - Send deployment notification

## Rollback Deployment

### Automatic Rollback

Triggered automatically when:
- Health checks fail during deployment
- Smoke tests fail
- Services don't start properly

**Dashboard shows:**
```
Deployment Status: ✗ FAILED
Action: Automatic Rollback Initiated
Target: Previous Stable Version
Status: Rollback Successful
```

### Manual Rollback

Using script:
```bash
bash scripts/rollback.sh staging latest
```

Steps:
1. Gets previous stable image tag
2. Pulls image from Docker Hub
3. Stops current containers
4. Deploys previous version
5. Validates with health checks
6. Confirms rollback success

Using Docker Compose directly:
```bash
# Stop current deployment
docker compose -p staging-app down

# Deploy previous version
docker compose -f docker-compose.yml -p staging-app up -d

# Verify
docker compose -p staging-app ps
curl http://localhost:3000/api/health
```

## Deployment Verification

### Health Checks Endpoint
```bash
curl http://localhost:3000/api/health

# Response:
{
  "status": "healthy",
  "timestamp": "2024-03-11T10:30:00Z",
  "version": "1.0.0",
  "environment": "production"
}
```

### Smoke Tests
```bash
# Get users endpoint
curl http://localhost:3000/api/users

# Post user endpoint
curl -X POST http://localhost:3000/api/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Test","email":"test@example.com"}'
```

### Performance Metrics
```bash
# Check response time
time curl http://localhost:3000/api/health

# Monitor with ab (Apache Bench)
ab -n 100 -c 10 http://localhost:3000/api/health
```

## Blue-Green Deployment

### Setup Multiple Staging Environments

```bash
# Blue environment
docker compose -p blue-app up -d

# Green environment
docker compose -p green-app up -d

# Switch traffic between them
# Update load balancer or DNS
```

## Canary Deployment

### Deploy to Subset of Servers

```yaml
# In deployment stage
deploy-canary:
  runs-on: ubuntu-latest
  strategy:
    matrix:
      server: [server-1, server-2]
    max-parallel: 1
```

## Automated Versioning

### Semantic Versioning

Pipeline automatically creates versions like:
- v1.0.0
- v1.0.1
- v1.1.0
- v2.0.0

### View Versions
```bash
# List all tags
git tag -l

# View latest version
git describe --tags

# Checkout specific version
git checkout v1.0.0
```

## Deployment Notifications

### Slack Notification Format
```
Channel: #deployments

🚀 Production Deployment Successful
Repository: your-org/your-repo
Image: docker.io/username/backend-service:latest
Deployed by: username
Timestamp: 2024-03-11T10:30:00Z
```

### Email Notification Format
```
Subject: ✓ Production Deployment - Repository: your-repo

Deployment Completed Successfully
========================================
Repository: your-org/your-repo
Environment: production
Image: docker.io/username/backend-service:latest
Version: v1.0.0
Deployed by: username

Health Status: HEALTHY
All Services: RUNNING
  - Backend: Running on :3000
  - Frontend: Running on :3001

Next Action:
Monitor logs and metrics
```

## Deployment Configuration

### Environment Variables
```bash
# Development
NODE_ENV=development
LOG_LEVEL=debug
API_SERVER=http://localhost:3000

# Staging
NODE_ENV=staging
LOG_LEVEL=info
API_SERVER=http://localhost:3000

# Production
NODE_ENV=production
LOG_LEVEL=error
API_SERVER=https://api.example.com
```

### Docker Compose Override
```yaml
# docker-compose.prod.yml
version: '3.9'
services:
  backend:
    image: docker.io/username/backend-service:latest
    replicas: 3
    environment:
      NODE_ENV: production
      LOG_LEVEL: error
```

Deploy with:
```bash
docker-compose -f docker-compose.yml \
  -f docker-compose.prod.yml up -d
```

## Disaster Recovery

### Backup Strategy
```bash
# Backup data
docker compose exec backend \
  tar czf /tmp/backup.tar.gz /data

# Copy to safe location
docker cp staging-app-backend-1:/tmp/backup.tar.gz ./backups/
```

### Recovery Procedure
```bash
# Stop services
docker compose -p staging-app down

# Restore data
docker compose up -d
docker cp ./backups/backup.tar.gz staging-app-backend-1:/tmp/
docker compose exec backend \
  tar xzf /tmp/backup.tar.gz -C /
```

## Performance Optimization

### Load Balancing
```yaml
# Update docker-compose.yml to add multiple instances
backend:
  deploy:
    replicas: 3
```

### Caching Strategy
- Use Redis for session caching
- Cache Docker images locally
- Leverage CDN for static assets

### Database Optimization
- Use connection pooling
- Implement database indexing
- Monitor query performance

## Cost Optimization

### Resource Limits
```yaml
services:
  backend:
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 512M
        reservations:
          cpus: '0.25'
          memory: 256M
```

### Image Size Optimization
- Use alpine base images
- Remove unnecessary dependencies
- Use multi-stage builds
- Clean package manager cache

## Monitoring and Logging

### View Deployment Logs
```bash
# Real-time logs
docker compose logs -f backend

# Last 100 lines
docker compose logs --tail=100 backend

# Search logs
docker compose logs backend | grep -i error
```

### External Monitoring
- Send logs to centralized service
- Set up alerts for critical errors
- Track deployment metrics
- Monitor resource usage

## Post-Deployment Checklist

- [ ] Health checks passing
- [ ] All services running
- [ ] API responding correctly
- [ ] Database connections established
- [ ] No error logs in containers
- [ ] Deployment notifications sent
- [ ] Performance metrics acceptable
- [ ] User reported no issues

## Troubleshooting

### Deployment Fails
```bash
# Check service logs
docker compose logs backend

# Inspect container
docker inspect staging-app-backend-1

# Network connectivity
docker compose exec backend ping frontend
```

### Health Check Failing
```bash
# Manual check
curl -v http://localhost:3000/api/health

# Check in container
docker compose exec backend curl http://localhost:3000/api/health
```

### Port Conflicts
```bash
# Find process using port
netstat -ano | findstr :3000  # Windows
lsof -i :3000                  # Mac/Linux

# Kill process
kill -9 <PID>  # Mac/Linux
taskkill /PID <PID> /F  # Windows
```
