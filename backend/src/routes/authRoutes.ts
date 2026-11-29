
import { Router } from 'express';

import {
  register,
  login
} from '../controllers/authController.js';

const router = Router();

// Endpoint registrasi
router.post('/register', register);

// Endpoint login
router.post('/login', login);

export default router;
