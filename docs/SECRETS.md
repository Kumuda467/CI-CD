# GitHub Actions Secrets Configuration

This file documents all required and optional secrets for the CI/CD pipeline.

## Required Secrets

### Docker Hub Credentials

| Secret Name | Description | Example |
|------------|-------------|---------|
| `DOCKER_HUB_USERNAME` | Docker Hub username | `john_doe` |
| `DOCKER_HUB_PASSWORD` | Docker Hub personal access token | `dckr_pat_abcd...` |

**How to get Docker Hub PAT:**
1. Log in to Docker Hub
2. Click profile → Account Settings
3. Security → New Access Token
4. Create token with read/write permissions
5. Copy token value

## Optional Secrets (For Notifications)

### Slack Notifications

| Secret Name | Description | Example |
|------------|-------------|---------|
| `SLACK_WEBHOOK` | Slack Incoming Webhook URL | `https://hooks.slack.com/services/T00...` |

**How to get Slack Webhook:**
1. Go to Slack workspace
2. Create app or use existing
3. Enable Incoming Webhooks
4. Create New Webhook to Channel
5. Copy Webhook URL

### Email Notifications

| Secret Name | Description | Example |
|------------|-------------|---------|
| `NOTIFICATION_EMAIL` | Email recipient | `devops@example.com` |
| `MAIL_SERVER` | SMTP server address | `smtp.gmail.com` |
| `MAIL_PORT` | SMTP port | `587` |
| `MAIL_USERNAME` | SMTP username | `your-email@gmail.com` |
| `MAIL_PASSWORD` | SMTP password or app password | `xxxx xxxx xxxx xxxx` |

**Gmail Setup:**
1. Enable 2FA on Gmail account
2. Create App Password (not regular password)
3. Use app password in `MAIL_PASSWORD`

**Other Email Providers:**
- Office 365: smtp.office365.com, port 587
- Outlook: smtp.office365.com, port 587
- Custom: Check provider documentation

## Setting Up Secrets in GitHub

### Step-by-Step

1. Go to your repository on GitHub
2. Navigate to **Settings**
3. Select **Secrets and variables** → **Actions**
4. Click **New repository secret**
5. Enter secret name and value
6. Click **Add secret**

### Using GitHub CLI

```bash
# Set secret
gh secret set DOCKER_HUB_USERNAME -b "your_username"
gh secret set DOCKER_HUB_PASSWORD -b "your_token"
gh secret set SLACK_WEBHOOK -b "https://hooks.slack.com/..."

# List secrets (names only)
gh secret list

# Remove secret
gh secret delete SLACK_WEBHOOK
```

## Security Best Practices

✅ **DO:**
- Use strong, unique tokens
- Rotate tokens regularly (every 90 days)
- Use minimal required permissions
- Review secret access logs
- Store backup in secure location
- Use environment-specific tokens

❌ **DON'T:**
- Commit secrets to repository
- Share token values
- Use personal passwords
- Hardcode secrets in scripts
- Leave old tokens active

## Troubleshooting

### Secret Not Found
```
Error: Secret not found
```
**Solution:**
- Verify secret name matches exactly (case-sensitive)
- Check under correct repository settings
- Confirm you're in Actions tab, not Code tab

### Secret Not Accessible
```
Error: Secret not accessible
```
**Solution:**
- Ensure you have repository write permissions
- Check workflow is in public or private repo
- Verify secret is stored at repository level

### Notification Not Working
- Test Slack webhook URL separately: `curl -X POST -H 'Content-type: application/json' --data '{"text":"test"}' [WEBHOOK_URL]`
- Verify email credentials
- Check workflow logs for error messages

## Managing Secrets at Scale

For organization-level secrets:

1. Go to **Settings** → **Secrets and variables** → **Actions**
2. Select **Organization secrets**
3. Click **New organization secret**
4. Set access permissions for repositories
5. Secrets available to all permitted repositories

## Rotating Secrets

### Monthly Rotation Process

```bash
# Generate new token from provider (Docker Hub, etc.)
# Update GitHub secret
gh secret set DOCKER_HUB_PASSWORD -b "new_token_value"

# Verify by running a workflow
# Old token becomes invalid

# Document rotation date
# Add to team calendar
```

## Audit and Compliance

### Track Secret Usage
- GitHub Actions logs show when secrets are used
- Sensitive values are masked in logs
- Review deployed workflows regularly

### Compliance Checklist
- [ ] Secrets rotated regularly
- [ ] Unused secrets removed
- [ ] Extra permissions removed
- [ ] Access logs reviewed
- [ ] Backup tokens stored securely

## References

- [GitHub Secrets Documentation](https://docs.github.com/en/actions/security-guides/encrypted-secrets)
- [Docker Hub Personal Access Tokens](https://docs.docker.com/docker-hub/access-tokens/)
- [Slack Incoming Webhooks](https://api.slack.com/messaging/webhooks)
- [GitHub CLI Secret Management](https://cli.github.com/manual/gh_secret)
