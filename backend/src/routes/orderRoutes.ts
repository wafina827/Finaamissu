
import { Router } from 'express';

import {
  checkout,
  getMyOrders,
  getOrderDetailById,
  getOrders,
  editOrderStatus
} from '../controllers/orderController.js';

import {
  authenticateToken,
  authorizeRole
} from '../middleware/authMiddleware.js';

const router = Router();

// Customer
router.post(
  '/checkout',
  authenticateToken,
  authorizeRole('customer'),
  checkout
);

router.get(
  '/my-orders',
  authenticateToken,
  authorizeRole('customer'),
  getMyOrders
);

// Detail pesanan untuk customer dan admin
router.get(
  '/:id',
  authenticateToken,
  getOrderDetailById
);

// Admin
router.put(
  '/:id/status',
  authenticateToken,
  authorizeRole('admin'),
  editOrderStatus
);

router.get(
  '/',
  authenticateToken,
  authorizeRole('admin'),
  getOrders
);

export default router;
