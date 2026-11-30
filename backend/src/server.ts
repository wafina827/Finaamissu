
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import dotenv from 'dotenv';
import multer from 'multer';
import dashboardRoutes from './routes/dashboardRoutes.js';
import authRoutes from './routes/authRoutes.js';
import categoryRoutes from './routes/categoryRoutes.js';
import productRoutes from './routes/productRoutes.js';
import orderRoutes from './routes/orderRoutes.js';

import db from './config/database.js';

import {
  apiLimiter,
  authLimiter
} from './middleware/rateLimitMiddleware.js';

import type {
  ErrorRequestHandler
} from 'express';

dotenv.config();

const app = express();

// Security middleware
app.use(helmet());
app.use(cors());
app.use(express.json());

// Global API rate limiter
app.use('/api', apiLimiter);

// Authentication rate limiter
app.use('/api/auth', authLimiter);

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/categories', categoryRoutes);
app.use('/api/products', productRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/dashboard', dashboardRoutes);
// Halaman utama
app.get('/', (req, res) => {
  res.status(200).json({
    message: 'Dessert Shop API berhasil dijalankan!'
  });
});

// Tes koneksi database
app.get('/test-db', async (req, res) => {
  try {
    const connection = await db.getConnection();
    connection.release();

    return res.status(200).json({
      message: 'Database MySQL berhasil terhubung!'
    });
  } catch (error) {
    console.error('Database connection error:', error);

    return res.status(500).json({
      message: 'Koneksi database gagal'
    });
  }
});

// Global Error Handler
const errorHandler: ErrorRequestHandler = (
  error,
  req,
  res,
  next
) => {
  console.error('Server error:', error);

  // Error dari Multer
  if (error instanceof multer.MulterError) {
    const statusCode =
      error.code === 'LIMIT_FILE_SIZE' ? 413 : 400;

    return res.status(statusCode).json({
      message:
        statusCode === 413
          ? 'Ukuran gambar maksimal 5 MB'
          : 'Upload file gagal'
    });
  }

  // Error yang memiliki statusCode khusus
  const statusCode =
    typeof error?.statusCode === 'number'
      ? error.statusCode
      : 500;

  if (statusCode >= 400 && statusCode < 500) {
    return res.status(statusCode).json({
      message: error.message || 'Request tidak valid'
    });
  }

  // Error internal tidak dibocorkan kepada client
  return res.status(500).json({
    message: 'Terjadi kesalahan pada server'
  });
};

// Harus dipasang setelah seluruh routes
app.use(errorHandler);

// Menjalankan server
const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`Server berjalan di port ${PORT}`);
});
