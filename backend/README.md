# Cüzdanım Backend API

**Security-First Backend Proxy for Flutter App**

This backend acts as a secure proxy between your Flutter app and third-party APIs (OpenAI, currency services, etc.), ensuring API keys never get exposed in the APK.

---

## 🎯 Purpose

**Why do we need a backend?**
1. **API Key Security:** Keys stay on server, not in APK
2. **Rate Limiting:** Control usage per user
3. **Quota Management:** Free (5/month) vs Premium (unlimited)
4. **Audit Logging:** Track all API calls
5. **Cost Control:** Monitor and limit API expenses

---

## 🏗️ Architecture

```
Flutter App → Your Backend → Third-Party APIs
   (JWT)        (API Key)      (OpenAI, etc.)
```

**Flow:**
1. User authenticates → receives JWT token (15 min expiry)
2. App sends request with JWT
3. Backend verifies JWT
4. Backend checks quota (5 free, unlimited premium)
5. Backend calls third-party API with server-side key
6. Backend returns response to app

---

## 📦 Setup

### Prerequisites
- Node.js 18+
- npm or yarn
- Firebase account (for JWT verification)
- OpenAI API key

### Installation

```bash
cd backend
npm install
```

### Environment Variables

Create `.env` file:
```env
# Server
PORT=3000
NODE_ENV=production

# OpenAI
OPENAI_API_KEY=sk-proj-YOUR-KEY-HERE

# JWT Secret (generate with: openssl rand -base64 32)
JWT_SECRET=YOUR-SECRET-HERE

# Database (PostgreSQL recommended for production)
DATABASE_URL=postgresql://user:password@localhost:5432/cuzdanim

# Redis (for rate limiting)
REDIS_URL=redis://localhost:6379

# Firebase (optional, for JWT verification)
FIREBASE_PROJECT_ID=your-project-id
```

### Run Development

```bash
npm run dev
```

### Run Production

```bash
npm run build
npm start
```

---

## 🔐 Security Features

✅ **JWT Authentication:** All requests require valid JWT  
✅ **Rate Limiting:** 5 requests/minute per user  
✅ **Quota Tracking:** Free (5/month), Premium (unlimited)  
✅ **Audit Logging:** All API calls logged  
✅ **IP Whitelisting:** (Optional) Restrict to app servers  
✅ **CORS:** Configured for Flutter app  
✅ **Input Validation:** Sanitize all inputs  
✅ **Error Sanitization:** No sensitive data in responses

---

## 📡 API Endpoints

### 1. AI Suggest

**POST** `/api/v1/ai/suggest`

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
Content-Type: application/json
```

**Body:**
```json
{
  "prompt": "Bu hafta dışarıda yemek harcamalarım nasıl?"
}
```

**Response:**
```json
{
  "suggestion": "Bu hafta dışarıda yemeğe 450₺ harcadınız, geçen haftadan 100₺ fazla...",
  "usage": {
    "used": 3,
    "limit": 5,
    "remaining": 2
  }
}
```

**Errors:**
- 401: Unauthorized (invalid JWT)
- 429: Quota exceeded (free tier limit)
- 500: Internal server error

---

### 2. Premium Verify

**POST** `/api/v1/premium/verify`

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
```

**Response:**
```json
{
  "isPremium": true,
  "expiresAt": "2025-01-15T10:30:00Z",
  "features": ["unlimited_ai", "pdf_export", "cloud_backup"]
}
```

---

### 3. Currency Rates (Future)

**GET** `/api/v1/currency/rates?base=TRY&symbols=USD,EUR`

**Response:**
```json
{
  "base": "TRY",
  "rates": {
    "USD": 0.033,
    "EUR": 0.031
  },
  "timestamp": 1699459200
}
```

---

## 🧪 Testing

```bash
# Unit tests
npm test

# Integration tests
npm run test:integration

# Load testing
npm run test:load
```

---

## 🚀 Deployment

### Option 1: Docker

```bash
docker build -t cuzdanim-backend .
docker run -p 3000:3000 --env-file .env cuzdanim-backend
```

### Option 2: Google Cloud Run

```bash
gcloud run deploy cuzdanim-backend \
  --source . \
  --region europe-west1 \
  --allow-unauthenticated
```

### Option 3: AWS Lambda + API Gateway

```bash
serverless deploy
```

---

## 📊 Monitoring

### Metrics to Track
- Request rate (req/s)
- Error rate (%)
- Response time (p50, p95, p99)
- OpenAI API cost ($)
- Quota usage (free vs premium)

### Tools
- Prometheus + Grafana
- DataDog
- New Relic
- Google Cloud Monitoring

---

## 🔧 Maintenance

### Daily
- [ ] Check error logs
- [ ] Monitor API costs
- [ ] Review rate limit violations

### Weekly
- [ ] Review quota usage
- [ ] Check for security alerts
- [ ] Update dependencies

### Monthly
- [ ] Rotate API keys
- [ ] Security audit
- [ ] Performance optimization

---

## 📚 Documentation

See `docs/` for detailed documentation:
- `API.md` - Full API reference
- `SECURITY.md` - Security best practices
- `DEPLOYMENT.md` - Deployment guide

---

## 🆘 Support

- Email: backend@cuzdanim.app
- Docs: https://docs.cuzdanim.app
- Status: https://status.cuzdanim.app

