# LibreChatty Z.AI Integration - Deployment Readiness Guide

## Executive Summary

This document provides a comprehensive analysis of what has been configured, identifies security concerns, and outlines the steps needed to polish and secure the Z.AI GLM 4.7 integration before production use.

---

## 1. What We Did

### Files Created/Modified

#### ✅ `.env` file (Line 118)
- **Location**: `/home/user/LibreChatty/.env`
- **Changes**: Added `Z_AI_API_KEY=user_provided`
- **Status**: ⚠️ Requires actual API key
- **Protected**: Yes (in .gitignore)

#### ✅ `librechat.yaml`
- **Location**: `/home/user/LibreChatty/librechat.yaml`
- **Configuration**: Complete Z.AI endpoint setup
- **Models**: `glm-4.7` and `glm-4.7-flash`
- **Base URL**: `https://api.z.ai/api/paas/v4/`
- **Protected**: Yes (in .gitignore)

#### ✅ Documentation
- `docs/Z-AI-SETUP.md` - User-facing setup guide
- `docs/DEPLOYMENT-READINESS.md` - This file
- **Status**: Committed to git

### Integration Architecture

```
User Browser
    ↓
LibreChat (Port 3080)
    ↓
Custom Endpoint Handler (/packages/api/src/endpoints/custom/)
    ↓
OpenAI-Compatible Client
    ↓
Z.AI API (https://api.z.ai/api/paas/v4/)
```

The integration uses LibreChatty's custom endpoint feature, which treats Z.AI as an OpenAI-compatible API provider.

---

## 2. Current State Analysis

### ✅ What's Working

1. **Configuration Structure**: Properly set up using LibreChatty's standard custom endpoint pattern
2. **Environment Variables**: Correctly referenced using `${Z_AI_API_KEY}` syntax
3. **Git Protection**: Both `.env` and `librechat.yaml` are in .gitignore
4. **Documentation**: Complete setup guide created
5. **Models Configured**: Both GLM 4.7 variants available
6. **Auto-title Generation**: Enabled using glm-4.7-flash

### ⚠️ What Needs Attention

1. **API Key Placeholder**: Currently set to "user_provided" instead of actual key
2. **Security Hardening**: Multiple security concerns in .env file
3. **Testing**: No verification that Z.AI integration works
4. **librechat.yaml**: Not mounted in Docker container
5. **Rate Limiting**: No configuration for Z.AI-specific limits

---

## 3. Critical Security Concerns

### 🔴 HIGH PRIORITY

#### 1. Hardcoded Secrets in .env
**Lines 278-279, 453-454, 362**

```env
CREDS_KEY=f34be427ebb29de8d88c107a71546019685ed8b241d8f2ed00c3df97ad2566f0
CREDS_IV=e2341419ec3dd3d19b13a1a87fafcbfb
JWT_SECRET=16f8c0ef4a5d391b26034086c628469d3f9f497f08163ab9b40137092f2909ef
JWT_REFRESH_SECRET=eaa5191f2914e30b9387fd84e254e4ba6fc51b4654968a9b0803b456a54b8418
MEILI_MASTER_KEY=DrhYf7zENyR6AlUCKmnz0eYASOQdl6zxH7s7MKFSfFCt
```

**Risk**: These are example values from `.env.example` and MUST be regenerated before production use.

**Impact**:
- Anyone with these keys can decrypt stored credentials
- Can forge authentication tokens
- Can access/modify search index

#### 2. MongoDB Running Without Authentication
**docker-compose.yml Line 37**

```yaml
command: mongod --noauth
```

**Risk**: Database accessible without credentials
**Impact**: Complete data breach if port exposed

#### 3. PostgreSQL Default Credentials
**docker-compose.yml Lines 53-55**

```yaml
POSTGRES_USER: myuser
POSTGRES_PASSWORD: mypassword
```

**Risk**: Default credentials easily guessable
**Impact**: RAG vector database compromise

#### 4. Debug Logging Enabled
**.env Line 61**

```env
DEBUG_LOGGING=true
```

**Risk**: Sensitive data logged to disk
**Impact**: API keys, user data exposure in logs

### 🟡 MEDIUM PRIORITY

#### 5. User-Provided API Keys
Multiple services configured with `user_provided`:
- OpenAI (line 243)
- Anthropic (line 124)
- Google (line 175)
- Assistants API (line 264)
- **Z.AI (line 118)**

**Impact**: Application won't work until actual keys provided

#### 6. Permissive Registration Settings
**.env Lines 442-448**

```env
ALLOW_EMAIL_LOGIN=true
ALLOW_REGISTRATION=true
ALLOW_UNVERIFIED_EMAIL_LOGIN=true
```

**Risk**: Open registration without email verification
**Impact**: Spam accounts, abuse, cost overruns

#### 7. Session Configuration
**.env Lines 450-451**

```env
SESSION_EXPIRY=1000 * 60 * 15  # 15 minutes
REFRESH_TOKEN_EXPIRY=(1000 * 60 * 60 * 24) * 7  # 7 days
```

**Issue**: Very short session expiry might frustrate users

---

## 4. Polish & Security Checklist

### Phase 1: Essential Security (MUST DO BEFORE USE)

- [ ] **1. Generate New Secrets**
  ```bash
  # Generate CREDS_KEY (64 hex chars)
  openssl rand -hex 32

  # Generate CREDS_IV (32 hex chars)
  openssl rand -hex 16

  # Generate JWT_SECRET (64 hex chars)
  openssl rand -hex 32

  # Generate JWT_REFRESH_SECRET (64 hex chars)
  openssl rand -hex 32

  # Generate MEILI_MASTER_KEY
  openssl rand -base64 32
  ```
  Update lines 278, 279, 453, 454, 362 in `.env`

- [ ] **2. Add Your Z.AI API Key**
  ```env
  # Replace line 118 in .env
  Z_AI_API_KEY=your_actual_zai_api_key_here
  ```

- [ ] **3. Secure MongoDB**
  Create `docker-compose.override.yml`:
  ```yaml
  services:
    mongodb:
      environment:
        MONGO_INITDB_ROOT_USERNAME: admin
        MONGO_INITDB_ROOT_PASSWORD: <generate-strong-password>
      command: mongod --auth
    api:
      environment:
        MONGO_URI: mongodb://admin:<password>@mongodb:27017/LibreChat?authSource=admin
  ```

- [ ] **4. Secure PostgreSQL**
  Update `docker-compose.override.yml`:
  ```yaml
  services:
    vectordb:
      environment:
        POSTGRES_USER: librechat_rag
        POSTGRES_PASSWORD: <generate-strong-password>
        POSTGRES_DB: librechat_vectors
  ```

- [ ] **5. Disable Debug Logging**
  ```env
  # Update line 61 in .env
  DEBUG_LOGGING=false
  DEBUG_CONSOLE=false
  ```

- [ ] **6. Mount librechat.yaml in Docker**
  Add to `docker-compose.override.yml`:
  ```yaml
  services:
    api:
      volumes:
        - type: bind
          source: ./librechat.yaml
          target: /app/librechat.yaml
  ```

### Phase 2: Access Control

- [ ] **7. Configure Registration Policy**

  **Option A: Disable Public Registration**
  ```env
  ALLOW_REGISTRATION=false
  ALLOW_EMAIL_LOGIN=true
  ALLOW_UNVERIFIED_EMAIL_LOGIN=false
  ```

  **Option B: Email Verification Required**
  ```env
  ALLOW_REGISTRATION=true
  ALLOW_UNVERIFIED_EMAIL_LOGIN=false
  # Configure email settings (lines 604-613)
  EMAIL_SERVICE=your_service
  EMAIL_HOST=smtp.example.com
  EMAIL_USERNAME=noreply@yourdomain.com
  EMAIL_PASSWORD=<email-password>
  ```

- [ ] **8. Set Domain Configuration**
  ```env
  # Update lines 33-34
  DOMAIN_CLIENT=https://yourdomain.com
  DOMAIN_SERVER=https://yourdomain.com
  ```

- [ ] **9. Adjust Rate Limiting**
  Review and adjust lines 413-428 based on your needs:
  ```env
  LOGIN_MAX=7              # Max login attempts
  CONCURRENT_MESSAGE_MAX=2  # Simultaneous conversations
  MESSAGE_IP_MAX=40        # Messages per IP per minute
  ```

### Phase 3: Production Optimization

- [ ] **10. Optimize Z.AI Configuration**

  Test and potentially enable:
  ```yaml
  # In librechat.yaml
  - name: 'Z.AI'
    apiKey: '${Z_AI_API_KEY}'
    baseURL: 'https://api.z.ai/api/paas/v4/'
    models:
      fetch: true  # Auto-fetch available models

    # Add rate limiting if needed
    streamRate: 50  # Milliseconds between stream chunks

    # Optional: Custom parameters
    addParams:
      temperature: 0.7
      max_tokens: 4096
  ```

- [ ] **11. Enable Redis Caching** (Optional but Recommended)
  ```env
  USE_REDIS=true
  REDIS_URI=redis://redis:6379
  ```

  Add to docker-compose.override.yml:
  ```yaml
  services:
    redis:
      image: redis:7-alpine
      container_name: chat-redis
      restart: always
      volumes:
        - redis_data:/data
  volumes:
    redis_data:
  ```

- [ ] **12. Configure File Upload Limits**
  ```env
  # Uncomment and set reasonable limit (line 695)
  CONVERSATION_IMPORT_MAX_FILE_SIZE_BYTES=52428800  # 50MB
  ```

- [ ] **13. Set Up Backup Strategy**
  Create backup script for:
  - MongoDB data (`./data-node/`)
  - PostgreSQL vectors
  - Uploaded files (`./uploads/`)
  - Configuration files (`.env`, `librechat.yaml`)

- [ ] **14. Configure Logging**
  ```env
  # For production (lines 55-62)
  CONSOLE_JSON=true  # Structured logging for cloud
  DEBUG_LOGGING=false
  DEBUG_CONSOLE=false
  ```

### Phase 4: Testing & Validation

- [ ] **15. Test Z.AI Integration**
  ```bash
  # Start services
  docker compose up -d

  # Check logs
  docker compose logs -f api

  # Look for Z.AI initialization messages
  ```

- [ ] **16. Verify Authentication Flow**
  - [ ] Create test account
  - [ ] Verify email (if enabled)
  - [ ] Test login/logout
  - [ ] Check session persistence

- [ ] **17. Test Z.AI Models**
  - [ ] Select glm-4.7 model
  - [ ] Send test message
  - [ ] Verify response
  - [ ] Test glm-4.7-flash
  - [ ] Check conversation titles generated

- [ ] **18. Monitor API Usage**
  - [ ] Check Z.AI dashboard for API calls
  - [ ] Verify billing/usage tracking
  - [ ] Test rate limiting behavior

- [ ] **19. Security Scan**
  ```bash
  # Check for exposed secrets
  grep -r "sk-" . --exclude-dir=node_modules
  grep -r "api.*key.*=" . --exclude-dir=node_modules

  # Verify file permissions
  ls -la .env librechat.yaml
  # Should be readable only by owner
  ```

- [ ] **20. Load Testing** (Optional)
  - Test concurrent users
  - Monitor resource usage
  - Check response times

---

## 5. Deployment Architecture Recommendations

### Current Setup (Development)
```
┌─────────────┐
│   Browser   │
└──────┬──────┘
       │ http://localhost:3080
       ↓
┌─────────────────────────────┐
│   LibreChat Container       │
│   - No HTTPS                │
│   - Port 3080 exposed       │
└──────┬──────────────────────┘
       ↓
┌──────────────────────┐
│  MongoDB (no auth)   │
└──────────────────────┘
```

### Recommended Production Setup
```
┌─────────────┐
│   Browser   │
└──────┬──────┘
       │ https://yourdomain.com
       ↓
┌──────────────────────┐
│  Reverse Proxy       │
│  (nginx/Caddy)       │
│  - SSL/TLS           │
│  - Rate limiting     │
│  - CORS headers      │
└──────┬───────────────┘
       │ http://localhost:3080
       ↓
┌─────────────────────────────┐
│   LibreChat Container       │
│   - Internal network        │
│   - Redis caching           │
└──────┬──────────────────────┘
       ↓
┌──────────────────────┐
│  MongoDB (auth)      │
│  - Credentials       │
│  - Backups enabled   │
└──────────────────────┘
```

### Reverse Proxy Configuration

#### Option A: Caddy (Easiest)
```caddyfile
# Caddyfile
yourdomain.com {
    reverse_proxy localhost:3080
    # TLS automatic via Let's Encrypt
}
```

#### Option B: nginx
```nginx
server {
    listen 443 ssl http2;
    server_name yourdomain.com;

    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;

    location / {
        proxy_pass http://localhost:3080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

---

## 6. Z.AI Specific Considerations

### API Rate Limits by Subscription Tier

| Tier | Price | Likely Limits |
|------|-------|---------------|
| Basic | $3/month | Lower RPM (requests per minute) |
| Middle | $7/month | Moderate RPM |
| Premium | $15/month | Higher RPM |

**Action Items**:
- [ ] Check Z.AI documentation for specific rate limits
- [ ] Configure LibreChat rate limiting to stay within Z.AI limits
- [ ] Add monitoring for API usage

### Model Selection Strategy

```yaml
# Recommended configuration
- name: 'Z.AI'
  models:
    default:
      - 'glm-4.7-flash'  # Faster, cheaper - use for titles and quick tasks
      - 'glm-4.7'        # Full reasoning - use for complex tasks

  # Use flash for title generation (faster, cheaper)
  titleModel: 'glm-4.7-flash'

  # Use flash for summaries if enabled
  summaryModel: 'glm-4.7-flash'
```

### Cost Optimization

1. **Use glm-4.7-flash for**:
   - Conversation titles
   - Simple queries
   - Quick responses

2. **Use glm-4.7 for**:
   - Complex reasoning
   - Code generation
   - Detailed analysis

---

## 7. Monitoring & Maintenance

### Logs to Monitor

```bash
# LibreChat application logs
docker compose logs -f api | grep -i "z.ai\|error\|warning"

# MongoDB logs
docker compose logs -f mongodb

# System resource usage
docker stats
```

### Health Checks

Create a health check script:

```bash
#!/bin/bash
# health-check.sh

echo "Checking LibreChat services..."

# Check container status
docker compose ps

# Check API health
curl -f http://localhost:3080/api/health || echo "API health check failed"

# Check MongoDB
docker compose exec mongodb mongosh --eval "db.adminCommand('ping')" || echo "MongoDB check failed"

# Check disk space
df -h | grep -E "data-node|meili_data|uploads"

echo "Health check complete"
```

### Backup Script

```bash
#!/bin/bash
# backup.sh

BACKUP_DIR="./backups/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "Backing up LibreChat data..."

# Backup MongoDB
docker compose exec mongodb mongodump --out=/data/backup
cp -r ./data-node/backup "$BACKUP_DIR/mongodb"

# Backup uploads
cp -r ./uploads "$BACKUP_DIR/"

# Backup configuration (excluding secrets)
cp librechat.yaml "$BACKUP_DIR/"
echo "Note: .env contains secrets - backup separately and securely"

echo "Backup complete: $BACKUP_DIR"
```

---

## 8. Quick Start Commands

### First Time Setup

```bash
# 1. Generate all secrets
./scripts/generate-secrets.sh  # Create this script with openssl commands above

# 2. Add your Z.AI API key to .env
nano .env  # Edit line 118

# 3. Create production docker-compose.override.yml
cp docker-compose.override.yml.example docker-compose.override.yml
# Edit and configure

# 4. Start services
docker compose up -d

# 5. Check logs
docker compose logs -f

# 6. Access application
# Open browser to http://localhost:3080
```

### Daily Operations

```bash
# View logs
docker compose logs -f api

# Restart services
docker compose restart

# Update containers
docker compose pull
docker compose up -d

# Backup data
./scripts/backup.sh

# Check disk space
df -h
```

---

## 9. Troubleshooting

### Issue: Z.AI model not appearing

**Solutions**:
1. Check `.env` has actual Z.AI API key (not "user_provided")
2. Verify `librechat.yaml` is mounted in container
3. Check logs: `docker compose logs -f api | grep -i "z.ai"`
4. Restart: `docker compose restart api`

### Issue: API key errors

**Solutions**:
1. Verify key is correct in Z.AI dashboard
2. Check key has no extra whitespace
3. Verify subscription is active
4. Test key with curl:
   ```bash
   curl -X POST "https://api.z.ai/api/paas/v4/chat/completions" \
     -H "Authorization: Bearer YOUR_KEY" \
     -H "Content-Type: application/json" \
     -d '{"model":"glm-4.7","messages":[{"role":"user","content":"test"}]}'
   ```

### Issue: Container won't start

**Solutions**:
1. Check port 3080 not in use: `lsof -i :3080`
2. Verify UID/GID in .env: `echo "UID=$(id -u):GID=$(id -g)"`
3. Check disk space: `df -h`
4. View startup logs: `docker compose logs api`

### Issue: Database connection errors

**Solutions**:
1. Ensure MongoDB started: `docker compose ps mongodb`
2. Check MONGO_URI in .env matches docker-compose config
3. Verify network: `docker network ls`
4. Reset containers: `docker compose down && docker compose up -d`

---

## 10. Success Criteria

Before considering the deployment "ready to use":

- ✅ All secrets regenerated (not default values)
- ✅ Z.AI API key configured and tested
- ✅ MongoDB secured with authentication
- ✅ PostgreSQL secured with strong password
- ✅ Debug logging disabled
- ✅ librechat.yaml mounted in container
- ✅ Registration policy configured
- ✅ Rate limiting configured appropriately
- ✅ Backup strategy implemented
- ✅ Can successfully send message to glm-4.7
- ✅ Can successfully send message to glm-4.7-flash
- ✅ Conversation titles auto-generate
- ✅ No errors in application logs
- ✅ Z.AI dashboard shows API usage

---

## 11. Next Steps After Initial Setup

1. **Monitor for 24-48 hours**
   - Watch logs for errors
   - Track Z.AI API usage
   - Monitor resource usage

2. **User Acceptance Testing**
   - Test with small group
   - Gather feedback
   - Adjust configuration

3. **Performance Tuning**
   - Add Redis if needed
   - Adjust rate limits
   - Configure model parameters

4. **Production Hardening**
   - Add reverse proxy
   - Configure SSL/TLS
   - Set up monitoring alerts

5. **Documentation**
   - Create runbook for ops team
   - Document troubleshooting steps
   - Train administrators

---

## 12. Support Resources

- **Z.AI Documentation**: https://docs.z.ai/guides/llm/glm-4.7
- **Z.AI Subscription**: https://z.ai/subscribe
- **LibreChat Docs**: https://www.librechat.ai/docs
- **LibreChat Custom Endpoints**: https://www.librechat.ai/docs/configuration/librechat_yaml/ai_endpoints
- **Setup Guide**: See `docs/Z-AI-SETUP.md` in this repository

---

## Summary

**Current Status**: ⚠️ **NOT PRODUCTION READY**

**Blockers**:
1. Default secrets still in use
2. Z.AI API key not configured
3. Databases not secured
4. librechat.yaml not mounted

**Time to Production Ready**: ~2-4 hours with this checklist

**Difficulty Level**: Medium (requires basic Docker and security knowledge)

Follow the Phase 1 checklist items as an absolute minimum before use. Phases 2-4 should be completed before any production deployment or multi-user access.
