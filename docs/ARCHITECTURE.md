# CI/CD Pipeline Architecture Guide

## Overview

This document describes the complete CI/CD pipeline architecture for the Dockerized Node.js application. The pipeline is built using GitHub Actions and implements industry best practices for continuous integration and deployment.

## Pipeline Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         GitHub Events Trigger                            │
│              (Push, PR, Manual Workflow, Tag Creation)                   │
└──────────────────────────┬──────────────────────────────────────────────┘
                           │
                    ┌──────▼──────┐
                    │   CI STAGE  │
                    └──────┬──────┘
                           │
        ┌──────────────────┼──────────────────┐
        │                  │                  │
    ┌───▼────┐        ┌───▼────┐        ┌───▼─────┐
    │ Checkout│       │Dependency│      │ Lint &  │
    │  Code   │       │  Install │      │  Test   │
    └───┬────┘       └───┬────┘        └───┬─────┘
        │                │                 │
        └────────────────┼─────────────────┘
                    ┌────▼─────┐
                    │  Matrix  │
                    │Tests (3x)│  Node: 16, 18, 20
                    └────┬─────┘
                         │
                    ┌────▼──────┐      (Coverage Upload)
                    │ Artifacts │
                    │ Uploaded   │
                    └────┬──────┘
                         │
          ┌──────────────▼──────────────┐
          │   Tests Pass?               │
          │  YES ──→ Continue CD Stage  │
          │  NO  ──→ Notify & Stop      │
          └─────────────────────────────┘
                         │
                ┌────────▼────────┐
                │   CD STAGE      │
                └────────┬────────┘
                         │
        ┌────────────────┼───────────────┐
        │                │               │
    ┌───▼─────┐     ┌────▼──────┐  ┌───▼────┐
    │ Build    │     │ Security  │  │ Docker │
    │ Docker   │     │   Scan    │  │  Push  │
    │ Image    │     │  (Trivy)  │  │        │
    └───┬─────┘     └────┬──────┘  └───┬────┘
        │                │             │
        └────────────────┼─────────────┘
                    ┌────▼──────┐
                    │ Scan Pass?│
                    │ YES ──→   │
                    │ Continue  │
                    └────┬──────┘
                         │
                ┌────────▼──────────┐
                │  Deploy Staging   │
                │  (Docker Compose) │
                └────────┬──────────┘
                         │
                    ┌────▼─────────┐
                    │Health Checks │
                    │Smoke Tests   │
                    └────┬─────────┘
                         │
                  ┌──────▼──────────┐
                  │ All Checks OK?  │
                  │ YES ──→ Success │
                  │ NO  ──→ Rollback│
                  └─────────────────┘
                         │
              ┌──────────▼──────────┐
              │   Notifications    │
              │ (Slack, Email)     │
              │ Deployment Status  │
              └────────────────────┘
```

## Pipeline Stages

### Stage 1: Code Checkout
- **Trigger:** Push to main/develop or PR to main
- **Action:** GitHub Actions automatically checks out the code
- **Duration:** ~5-10 seconds

### Stage 2: Dependency Installation
- **Command:** `npm ci` (clean install)
- **Caching:** Enables faster builds using cache for node_modules
- **Parallelization:** Runs for both backend and frontend
- **Duration:** First run: ~2-3 minutes, Cached: ~15-30 seconds

### Stage 3: Static Code Analysis (ESLint)
- **Tool:** ESLint with Airbnb config
- **Target:** Backend and Frontend code
- **Output:** Warnings logged (non-blocking)
- **Duration:** ~30-45 seconds

### Stage 4: Automated Testing (Jest)
- **Matrix Build:** Tests run on Node versions 16, 18, and 20
- **Coverage:** Generates coverage reports
- **Upload:** Artifacts stored for 7 days
- **Upload to Codecov:** Tracks coverage over time
- **Duration:** ~2-3 minutes per Node version
- **Parallel Execution:** All 3 versions run simultaneously

### Stage 5: Docker Build
- **Base Image:** node:18-alpine
- **Multi-stage Build:** Reduces final image size
- **Security:** Non-root user (nodejs:nodejs)
- **Health Check:** Included in image
- **Layer Caching:** BuildKit cache optimization
- **Duration:** First run: ~3-4 minutes, Cached: ~30-45 seconds

### Stage 6: Security Scan (Trivy)
- **Scanner:** Aqua Security Trivy
- **Format:** SARIF for GitHub integration
- **Severity Levels:** Scans for CRITICAL and HIGH
- **Artifacts:** Uploaded to GitHub Security tab and artifacts
- **Failure Policy:** Non-blocking (allows deployment)
- **Duration:** ~1-2 minutes

### Stage 7: Docker Push
- **Registry:** Docker Hub
- **Authentication:** Secrets-based credentials
- **Tags:** Semantic versioning, branch name, SHA
- **Cache:** Remote registry cache for faster rebuilds
- **Duration:** ~2-3 minutes

### Stage 8: Deployment Simulation (Staging)
- **Tool:** Docker Compose
- **Environment:** Staging environment
- **Services:** Backend + Frontend
- **Health Checks:** Waits for services to be healthy
- **Smoke Tests:** Validates API endpoints
- **Rollback Trigger:** Failed health checks trigger automatic rollback
- **Duration:** ~1-2 minutes

## Advanced DevOps Features

### 1. Pipeline Caching
**Implementation:**
```yaml
- Uses actions/cache@v3 for npm modules
- BuildKit cache for Docker layers
- Remote registry cache for Docker images
```
**Benefits:**
- Reduces build time from 5+ minutes to 1-2 minutes
- Minimizes bandwidth usage
- Faster feedback loop for developers

### 2. Parallel Jobs
**Matrix Strategy:**
- 3 Node versions run tests simultaneously (16.x, 18.x, 20.x)
- Independent build and deploy jobs
- Results in faster pipeline execution

**Benefits:**
- Comprehensive compatibility testing
- Better resource utilization
- Faster overall pipeline completion

### 3. Build Badges
**Usage:** Add to README.md
```markdown
![CI Pipeline](https://github.com/username/repo/actions/workflows/ci.yml/badge.svg)
![CD Pipeline](https://github.com/username/repo/actions/workflows/cd.yml/badge.svg)
```

### 4. Automatic Semantic Versioning
**Process:**
1. Extracts latest Git tag
2. Increments patch version
3. Creates new Git tag automatically
4. Pushes tag to repository

**Tag Format:** v1.0.0 → v1.0.1 → v1.0.2

### 5. Slack/Email Notifications
**Conditions:**
- Send on CI failure
- Send on CD failure
- Send on production deployment

**Secrets Required:**
- `SLACK_WEBHOOK` - Slack incoming webhook URL
- `NOTIFICATION_EMAIL` - Email recipient
- `MAIL_SERVER` - SMTP server address

### 6. Artifact Storage
**Artifacts Stored:**
- Coverage reports (7 days)
- Test results (30 days)
- Trivy security reports (30 days)
- Deployment logs (30 days)

### 7. Rollback Capability
**Automatic Rollback Triggers:**
- Failed health checks during deployment
- Failed smoke tests
- Service failures

**Manual Rollback:**
```bash
bash scripts/rollback.sh staging latest
```

### 8. Matrix Builds
**Node.js Versions Tested:**
- 16.x - Long-term support
- 18.x - Current LTS
- 20.x - Latest features

**Fail Fast:** Set to false (tests continue even if one version fails)

## GitHub Actions Secrets

Configure these in Settings → Secrets and Variables → Actions:

```
DOCKER_HUB_USERNAME      # Docker Hub username
DOCKER_HUB_PASSWORD      # Docker Hub access token
SLACK_WEBHOOK            # Slack webhook URL (optional)
NOTIFICATION_EMAIL       # Email for alerts (optional)
MAIL_SERVER             # SMTP server (optional)
MAIL_PORT               # SMTP port (optional)
MAIL_USERNAME           # SMTP username (optional)
MAIL_PASSWORD           # SMTP password (optional)
```

## Environment Variables

### Backend (.env)
```env
NODE_ENV=production
PORT=3000
APP_VERSION=1.0.0
LOG_LEVEL=info
DATABASE_URL=
API_KEY=
```

### Docker Compose
```yaml
environment:
  NODE_ENV: production
  PORT: 3000
  LOG_LEVEL: info
```

## Performance Metrics

| Stage | Duration (First) | Duration (Cached) |
|-------|------------------|-------------------|
| Checkout | 5-10s | 5-10s |
| Dependencies | 2-3m | 15-30s |
| Lint | 30-45s | 30-45s |
| Test (1 version) | 2-3m | 2-3m |
| Docker Build | 3-4m | 30-45s |
| Security Scan | 1-2m | 1-2m |
| Docker Push | 2-3m | 2-3m |
| Deployment | 1-2m | 1-2m |
| **Total (First)** | **15-20m** | - |
| **Total (Cached)** | - | **5-8m** |

## Failure Handling

### CI Failures
1. Stop pipeline execution
2. Send Slack notification (if webhook configured)
3. Send email notification (if mail configured)
4. Developer receives alert immediately

### CD Failures
1. Stop deployment
2. Trigger automatic rollback
3. Restore previous working version
4. Send notifications for investigation

### Security Scan Failures
1. Non-blocking (deployment continues)
2. Results uploaded to GitHub Security
3. Alert development team for review
4. Consider adding to prevent deployment

## Monitoring and Logging

### View Logs
1. Go to GitHub repository
2. Click "Actions" tab
3. Select workflow run
4. View step outputs and logs

### Download Artifacts
1. Click workflow run
2. Scroll to artifacts section
3. Download coverage, test results, or security reports

### Access Deployed Containers
```bash
# View running containers
docker compose -p staging-app ps

# View container logs
docker compose -p staging-app logs backend

# Access container shell
docker exec -it staging-app-backend-1 sh
```

## Local Development

### Setup Development Environment
```bash
bash scripts/setup.sh
```

### Run Tests Locally
```bash
npm test
```

### Run Linting
```bash
npm run lint:check
```

### Run Docker Locally
```bash
docker-compose up -d
curl http://localhost:3000/api/health
```

### Manual Deployment
```bash
bash scripts/deploy.sh staging latest
```

## Troubleshooting

### Tests Failing
1. Check Node version compatibility (16, 18, 20)
2. Review coverage requirements
3. Check for race conditions in async tests

### Docker Build Failing
1. Verify Dockerfile syntax
2. Check for missing dependencies
3. Review Docker build logs

### Deployment Failing
1. Check Docker credentials
2. Verify services are healthy
3. Review container logs
4. Check port availability

### Security Scan Failing
1. Review Trivy scan results
2. Update dependencies if needed
3. Address critical vulnerabilities

## Best Practices

1. **Always test locally before pushing**
2. **Use meaningful commit messages**
3. **Keep images small (multi-stage builds)**
4. **Use specific base image tags (not latest)**
5. **Run security scans regularly**
6. **Monitor deployment metrics**
7. **Maintain rollback capability**
8. **Document changes in PR descriptions**
9. **Review test coverage reports**
10. **Keep secrets secure (never commit)**

## Next Steps

1. Configure GitHub Secrets
2. Connect Docker Hub account
3. Test pipeline with sample changes
4. Set up notifications (Slack/Email)
5. Monitor first production deployment
6. Optimize caching strategies
7. Add custom health checks
8. Implement production deployment
