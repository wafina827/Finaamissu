
import { Router } from 'express';

import {
  checkout,
  getMyOrders,
  getOrderDetailById,
  getOrders,
  editOrderStatus,
  editPaymentStatus
} from '../controllers/orderController.js';

import {
  authenticateToken,
  authorizeRole
} from '../middleware/authMiddleware.js';

const router = Router();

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

router.get(
  '/:id',
  authenticateToken,
  getOrderDetailById
);

router.put(
  '/:id/status',
  authenticateToken,
  authorizeRole('admin'),
  editOrderStatus
);

router.put(
  '/:id/payment-status',
  authenticateToken,
  authorizeRole('admin'),
  editPaymentStatus
);

router.get(
  '/',
  authenticateToken,
  authorizeRole('admin'),
  getOrders
);

export default router;
