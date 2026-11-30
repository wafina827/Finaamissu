
import { Router } from 'express';

import {
  getStats
} from '../controllers/dashboardController.js';

import {
  authenticateToken,
  authorizeRole
} from '../middleware/authMiddleware.js';

const router = Router();

// Statistik dashboard (khusus admin)
router.get(
  '/stats',
  authenticateToken,
  authorizeRole('admin'),
  getStats
);

export default router;
