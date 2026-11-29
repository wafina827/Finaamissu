
import { Router } from 'express';

import {
  getCategories,
  getCategory,
  addCategory,
  editCategory,
  removeCategory
} from '../controllers/categoryController.js';

import {
  authenticateToken,
  authorizeRole
} from '../middleware/authMiddleware.js';

const router = Router();

// Mengambil semua kategori
router.get('/', getCategories);

// Mengambil kategori berdasarkan ID
router.get('/:id', getCategory);

// Menambahkan kategori (khusus admin)
router.post(
  '/',
  authenticateToken,
  authorizeRole('admin'),
  addCategory
);

// Mengubah kategori (khusus admin)
router.put(
  '/:id',
  authenticateToken,
  authorizeRole('admin'),
  editCategory
);

// Menghapus kategori (khusus admin)
router.delete(
  '/:id',
  authenticateToken,
  authorizeRole('admin'),
  removeCategory
);

export default router;
