# CI/CD Pipeline Quick Reference

## 🚀 Quick Start (5 minutes)

### 1. Configure Secrets
```bash
# Go to: Settings → Secrets and Variables → Actions

# Add these:
DOCKER_HUB_USERNAME = your_username
DOCKER_HUB_PASSWORD = your_access_token
```

### 2. Setup Locally
```bash
bash scripts/setup.sh
```

### 3. Push Code
```bash
git push origin main
```

✓ Pipeline runs automatically!

---

## 📋 Common Commands

### Local Development
```bash
# Install dependencies
npm install

# Run tests
npm test

# Check code quality
npm run lint:check

# Start services
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f backend
```

### Deployment
```bash
# Deploy to staging
bash scripts/deploy.sh staging latest

# Rollback deployment
bash scripts/rollback.sh staging latest

# Manual workflow trigger
gh workflow run cd.yml -f environment=staging
```

---

## 🔗 Pipeline Stages

```
Code Push → CI Tests → Docker Build → Scan → Push → Deploy
```

| Stage | Time | Status |
|-------|------|--------|
| Tests | 3m | Matrix (16,18,20) |
| Build | 1m | Cached |
| Scan | 1m | Trivy |
| Push | 2m | Docker Hub |
| Deploy | 2m | Docker Compose |

---

## 📊 Key Metrics

| Metric | Target |
|--------|--------|
| Build Time | < 8 min |
| Test Coverage | > 80% |
| Success Rate | > 95% |
| Deploy Time | < 2 min |

---

## 🔐 Secrets Setup

| Secret | Where to Get |
|--------|-------------|
| DOCKER_HUB_USERNAME | Docker Hub |
| DOCKER_HUB_PASSWORD | Docker Hub → Settings → Security |
| SLACK_WEBHOOK | Slack App |
| NOTIFICATION_EMAIL | Your email |

---

## 🐛 Troubleshooting

| Issue | Fix |
|-------|-----|
| Tests fail | `npm install && npm test` |
| Docker push fails | Check Docker Hub credentials |
| Deploy fails | `docker-compose logs backend` |
| Notifications fail | Verify webhook URL |

---

## 📁 Important Files

| File | Purpose |
|------|---------|
| .github/workflows/ci.yml | Build & test |
| .github/workflows/cd.yml | Deploy |
| Dockerfile | Backend image |
| docker-compose.yml | Local environment |
| scripts/deploy.sh | Auto deploy |
| README.md | Main docs |

---

## 🎯 API Endpoints

```bash
# Health Check
curl http://localhost:3000/api/health

# Get Users
curl http://localhost:3000/api/users

# Create User
curl -X POST http://localhost:3000/api/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Test","email":"test@example.com"}'
```

---

## 📈 Monitor Pipeline

### GitHub Actions
1. Go to Actions tab
2. View workflow runs
3. Check logs and artifacts

### Docker Hub
1. Log in to Docker Hub
2. View pushed images
3. Check vulnerability scans

### Slack Notifications
- Automatic on failure
- Deployment status

---

## ✅ Pre-Push Checklist

- [ ] Tests passing locally: `npm test`
- [ ] Code quality OK: `npm run lint:check`
- [ ] Docker builds: `docker build -f Dockerfile .`
- [ ] Meaningful commit message
- [ ] .env not committed

---

## 🔄 Deployment Flow

```
Developer          GitHub          Actions         Docker Hub      Staging
   │                 │                │                │              │
   ├─git push────────>│                │                │              │
   │                  ├──trigger────>│                │              │
   │                  │    Test       ├─build docker──>│              │
   │                  │    Build      ├─push image────>│              │
   │                  │    Scan       │                └─deploy──────>│
   │                  │              │                ├─health check  │
   │                  │              │                └─smoke tests   │
   │                  │<─success──────┤                               │
   │<────notify────────┤                                              │
```

---

## 💾 Backup & Recovery

### Backup Data
```bash
docker compose exec backend tar czf /tmp/backup.tar.gz /data
docker cp staging-app-backend-1:/tmp/backup.tar.gz ./backups/
```

### Restore Data
```bash
docker cp ./backups/backup.tar.gz staging-app-backend-1:/tmp/
docker compose exec backend tar xzf /tmp/backup.tar.gz -C /
```

---

## 🔗 Useful Links

- [GitHub Actions Docs](https://docs.github.com/en/actions)
- [Docker Docs](https://docs.docker.com)
- [Docker Hub](https://hub.docker.com)
- [Node.js LTS](https://nodejs.org)

---

## 📞 Need Help?

1. **Check Logs** - GitHub Actions tab
2. **Read Docs** - docs/ folder
3. **Review Code** - Check workflow YAML
4. **Test Locally** - Run commands locally first
5. **Check Secrets** - Verify GitHub Secrets

---

## 🎓 Learning Tips

1. **Start small** - Test with simple changes
2. **Monitor logs** - Watch Actions tab
3. **Read docs** - Full guides in docs/ folder
4. **Ask questions** - Review workflow comments
5. **Iterate** - Gradually add complexity

---

## ⚡ Performance Tips

- Use cache: `npm ci` not `npm install`
- Branch cache keys differently
- Keep Dockerfile small
- Use .dockerignore
- Leverage layer caching

---

## 🎉 You're Ready!

1. ✅ Pipeline configured
2. ✅ Documentation available
3. ✅ Scripts provided
4. ✅ Ready to deploy

**Next:** Push code and watch it work! 🚀
