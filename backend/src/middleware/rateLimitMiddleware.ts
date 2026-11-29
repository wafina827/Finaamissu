
import rateLimit from 'express-rate-limit';

// Pembatas untuk seluruh API
export const apiLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 100,
  standardHeaders: 'draft-8',
  legacyHeaders: false,
  message: {
    message: 'Terlalu banyak request. Silakan coba lagi nanti.'
  }
});

// Pembatas khusus authentication
export const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 10,
  standardHeaders: 'draft-8',
  legacyHeaders: false,
  message: {
    message: 'Terlalu banyak percobaan login atau registrasi. Silakan coba lagi nanti.'
  }
});
