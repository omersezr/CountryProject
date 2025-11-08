/**
 * Cüzdanım Backend API
 * Security-first proxy for Flutter app
 */

require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const { OpenAI } = require('openai');

const app = express();
const PORT = process.env.PORT || 3000;

// Initialize OpenAI (server-side only, key never exposed)
const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY,
});

// Middleware
app.use(helmet()); // Security headers
app.use(cors({
  origin: process.env.ALLOWED_ORIGINS || '*', // Configure in production
}));
app.use(express.json());

// Global rate limiter
const globalLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // 100 requests per window per IP
  message: 'Too many requests from this IP, please try again later.',
});
app.use('/api/', globalLimiter);

// AI endpoint rate limiter (more restrictive)
const aiLimiter = rateLimit({
  windowMs: 60 * 1000, // 1 minute
  max: 5, // 5 requests per minute per user
  keyGenerator: (req) => req.user?.id || req.ip,
  handler: (req, res) => {
    res.status(429).json({
      error: 'Rate limit exceeded',
      message: 'Maximum 5 AI requests per minute. Please try again later.',
    });
  },
});

// Simple in-memory store (use Redis in production)
const userQuota = new Map(); // userId -> { used: number, resetAt: Date }

// Middleware: Authenticate JWT
function authenticateUser(req, res, next) {
  const authHeader = req.headers.authorization;
  
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Unauthorized', message: 'Missing or invalid token' });
  }
  
  const token = authHeader.substring(7);
  
  // TODO: Verify JWT with your auth provider (Firebase, Auth0, etc.)
  // For now, stub implementation
  try {
    // const decoded = verifyJWT(token);
    // req.user = decoded;
    
    // STUB: Accept any token and create dummy user
    req.user = {
      id: 'user_123',
      isPremium: false, // Check from database
    };
    
    next();
  } catch (error) {
    return res.status(401).json({ error: 'Unauthorized', message: 'Invalid token' });
  }
}

// Middleware: Check quota
function checkQuota(req, res, next) {
  const userId = req.user.id;
  const isPremium = req.user.isPremium;
  
  // Premium users have unlimited quota
  if (isPremium) {
    return next();
  }
  
  // Check free tier quota (5 per month)
  const now = new Date();
  const monthStart = new Date(now.getFullYear(), now.getMonth(), 1);
  
  let quota = userQuota.get(userId);
  if (!quota || quota.resetAt < monthStart) {
    quota = { used: 0, resetAt: new Date(now.getFullYear(), now.getMonth() + 1, 1) };
    userQuota.set(userId, quota);
  }
  
  if (quota.used >= 5) {
    return res.status(429).json({
      error: 'Quota exceeded',
      message: 'You have reached your monthly limit of 5 AI suggestions. Upgrade to Premium for unlimited access.',
      usage: {
        used: quota.used,
        limit: 5,
        remaining: 0,
      },
      upgradeUrl: '/premium',
    });
  }
  
  next();
}

// Middleware: Audit logging
function auditLog(req, res, next) {
  const start = Date.now();
  
  res.on('finish', () => {
    const duration = Date.now() - start;
    
    console.log(JSON.stringify({
      timestamp: new Date().toISOString(),
      method: req.method,
      path: req.path,
      userId: req.user?.id,
      statusCode: res.statusCode,
      duration: `${duration}ms`,
      ip: req.ip,
      userAgent: req.headers['user-agent'],
    }));
    
    // TODO: Send to logging service (Datadog, CloudWatch, etc.)
  });
  
  next();
}

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// API Routes

/**
 * POST /api/v1/ai/suggest
 * Get AI budget suggestion
 */
app.post('/api/v1/ai/suggest', authenticateUser, aiLimiter, checkQuota, auditLog, async (req, res) => {
  try {
    const { prompt } = req.body;
    
    if (!prompt || typeof prompt !== 'string' || prompt.length > 500) {
      return res.status(400).json({ error: 'Invalid prompt' });
    }
    
    // Call OpenAI (server-side, key never exposed to client)
    const completion = await openai.chat.completions.create({
      model: 'gpt-4-turbo',
      messages: [
        {
          role: 'system',
          content: 'You are a helpful financial advisor for a Turkish budget app called Cüzdanım. Give concise, actionable budget advice in Turkish.',
        },
        {
          role: 'user',
          content: prompt,
        },
      ],
      max_tokens: 150,
      temperature: 0.7,
    });
    
    const suggestion = completion.choices[0].message.content;
    
    // Increment quota for free users
    if (!req.user.isPremium) {
      const userId = req.user.id;
      const quota = userQuota.get(userId);
      quota.used += 1;
      userQuota.set(userId, quota);
    }
    
    // Get current quota status
    const quota = userQuota.get(req.user.id) || { used: 0, resetAt: null };
    
    res.json({
      suggestion,
      usage: {
        used: quota.used,
        limit: req.user.isPremium ? 'unlimited' : 5,
        remaining: req.user.isPremium ? 'unlimited' : Math.max(0, 5 - quota.used),
      },
    });
  } catch (error) {
    console.error('AI suggestion error:', error);
    
    // Don't expose internal errors to client
    res.status(500).json({
      error: 'Internal server error',
      message: 'Failed to generate AI suggestion. Please try again later.',
    });
  }
});

/**
 * POST /api/v1/premium/verify
 * Verify premium subscription status
 */
app.post('/api/v1/premium/verify', authenticateUser, auditLog, async (req, res) => {
  try {
    const userId = req.user.id;
    
    // TODO: Check with RevenueCat or your subscription provider
    // For now, stub implementation
    const isPremium = false; // Check from database
    
    res.json({
      isPremium,
      expiresAt: isPremium ? '2025-12-31T23:59:59Z' : null,
      features: isPremium ? [
        'unlimited_ai',
        'pdf_export',
        'cloud_backup',
        'advanced_analytics',
        'ad_free',
      ] : [],
    });
  } catch (error) {
    console.error('Premium verification error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * GET /api/v1/quota
 * Get current user quota status
 */
app.get('/api/v1/quota', authenticateUser, (req, res) => {
  const userId = req.user.id;
  const isPremium = req.user.isPremium;
  
  if (isPremium) {
    return res.json({
      tier: 'premium',
      used: 'unlimited',
      limit: 'unlimited',
      remaining: 'unlimited',
    });
  }
  
  const quota = userQuota.get(userId) || { used: 0, resetAt: new Date() };
  
  res.json({
    tier: 'free',
    used: quota.used,
    limit: 5,
    remaining: Math.max(0, 5 - quota.used),
    resetAt: quota.resetAt,
  });
});

/**
 * Webhook: RevenueCat subscription events
 */
app.post('/webhooks/revenuecat', express.raw({ type: 'application/json' }), async (req, res) => {
  try {
    // TODO: Verify webhook signature
    const event = JSON.parse(req.body);
    
    console.log('RevenueCat webhook received:', event.type);
    
    // Handle subscription events
    switch (event.type) {
      case 'INITIAL_PURCHASE':
      case 'RENEWAL':
        // Update user to premium
        // await db.users.update({ rcUserId: event.app_user_id }, { isPremium: true });
        break;
        
      case 'CANCELLATION':
      case 'EXPIRATION':
        // Downgrade user to free
        // await db.users.update({ rcUserId: event.app_user_id }, { isPremium: false });
        break;
    }
    
    res.status(200).send('OK');
  } catch (error) {
    console.error('Webhook error:', error);
    res.status(500).send('Error');
  }
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({ error: 'Not found' });
});

// Error handler
app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({ error: 'Internal server error' });
});

// Start server
app.listen(PORT, () => {
  console.log(`🚀 Cüzdanım Backend API listening on port ${PORT}`);
  console.log(`📝 Environment: ${process.env.NODE_ENV || 'development'}`);
  console.log(`🔐 OpenAI API: ${process.env.OPENAI_API_KEY ? 'Configured' : '❌ Missing'}`);
});

