
import { Router } from 'express';

import {
  getProducts,
  getProduct,
  getBestSellers,
  getNewArrivals,
  addProduct,
  editProduct,
  removeProduct
} from '../controllers/productController.js';

import {
  authenticateToken,
  authorizeRole
} from '../middleware/authMiddleware.js';

import {
  uploadProductImage
} from '../middleware/uploadMiddleware.js';

const router = Router();

// Mengambil semua produk
router.get('/', getProducts);

// Mengambil 3 produk Best Seller
router.get('/best-sellers', getBestSellers);

// Mengambil 3 produk terbaru
router.get('/new-arrivals', getNewArrivals);

// Mengambil produk berdasarkan ID
router.get('/:id', getProduct);

// Menambahkan produk (khusus admin)
router.post(
  '/',
  authenticateToken,
  authorizeRole('admin'),
  uploadProductImage,
  addProduct
);

// Mengubah produk (khusus admin)
router.put(
  '/:id',
  authenticateToken,
  authorizeRole('admin'),
  uploadProductImage,
  editProduct
);

// Menghapus produk (khusus admin)
router.delete(
  '/:id',
  authenticateToken,
  authorizeRole('admin'),
  removeProduct
);

export default router;
