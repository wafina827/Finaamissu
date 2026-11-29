
import type { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';

export interface AuthRequest extends Request {
  user?: {
    id: number;
    role: 'admin' | 'customer';
  };
}

// Memeriksa token JWT
export const authenticateToken = (
  req: AuthRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const authHeader = req.headers.authorization;

    const token = authHeader?.startsWith('Bearer ')
      ? authHeader.split(' ')[1]
      : undefined;

    if (!token) {
      return res.status(401).json({
        message: 'Token tidak ditemukan. Silakan login.'
      });
    }

    const secret = process.env.JWT_SECRET;

    if (!secret) {
      throw new Error('JWT_SECRET belum diatur');
    }

  const decoded = jwt.verify(token, secret, {
  algorithms: ['HS256']
});

    if (
      typeof decoded === 'string' ||
      typeof decoded.id !== 'number' ||
      (decoded.role !== 'admin' && decoded.role !== 'customer')
    ) {
      return res.status(401).json({
        message: 'Token tidak valid'
      });
    }

    req.user = {
      id: decoded.id,
      role: decoded.role
    };

    next();

  } catch {
    return res.status(401).json({
      message: 'Token tidak valid atau sudah kedaluwarsa'
    });
  }
};

// Memeriksa role pengguna
export const authorizeRole = (...roles: Array<'admin' | 'customer'>) => {
  return (
    req: AuthRequest,
    res: Response,
    next: NextFunction
  ) => {
    if (!req.user || !roles.includes(req.user.role)) {
      return res.status(403).json({
        message: 'Kamu tidak memiliki izin untuk mengakses fitur ini'
      });
    }

    next();
  };
};
