
import type {
  Response,
  NextFunction
} from 'express';

import type { AuthRequest } from '../middleware/authMiddleware.js';

import {
  createOrder,
  getOrdersByUserId,
  getAllOrders,
  getOrderDetail,
  updateOrderStatus,
  updatePaymentStatus
} from '../models/orderModel.js';

import type {
  PaymentMethod,
  OrderStatus,
  PaymentStatus
} from '../models/orderModel.js';

// Membuat pesanan baru (Checkout)
export const checkout = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const userId = req.user?.id;

    if (!userId) {
      return res.status(401).json({
        message: 'Silakan login terlebih dahulu'
      });
    }

    const { items, payment_method } = req.body ?? {};

    if (!Array.isArray(items) || items.length === 0) {
      return res.status(400).json({
        message: 'Keranjang tidak boleh kosong'
      });
    }

    const allowedMethods: PaymentMethod[] = [
      'cash',
      'transfer',
      'ewallet'
    ];

    if (
      typeof payment_method !== 'string' ||
      !allowedMethods.includes(payment_method as PaymentMethod)
    ) {
      return res.status(400).json({
        message: 'Metode pembayaran tidak valid'
      });
    }

    for (const item of items) {
      if (
        !item ||
        !Number.isSafeInteger(item.product_id) ||
        item.product_id <= 0 ||
        !Number.isSafeInteger(item.quantity) ||
        item.quantity <= 0
      ) {
        return res.status(400).json({
          message: 'Format produk dalam keranjang tidak valid'
        });
      }
    }

    const order = await createOrder(
      userId,
      items,
      payment_method as PaymentMethod
    );

    return res.status(201).json({
      message: 'Pesanan berhasil dibuat',
      data: order
    });
  } catch (error) {
    return next(error);
  }
};

// Mengambil riwayat pesanan customer
export const getMyOrders = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const userId = req.user?.id;

    if (!userId) {
      return res.status(401).json({
        message: 'Silakan login terlebih dahulu'
      });
    }

    const orders = await getOrdersByUserId(userId);

    return res.status(200).json({
      message: 'Riwayat pesanan berhasil diambil',
      data: orders
    });
  } catch (error) {
    return next(error);
  }
};

// Mengambil detail pesanan berdasarkan role
export const getOrderDetailById = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const orderId = Number(req.params.id);
    const user = req.user;

    if (!Number.isSafeInteger(orderId) || orderId <= 0) {
      return res.status(400).json({
        message: 'ID pesanan tidak valid'
      });
    }

    if (!user) {
      return res.status(401).json({
        message: 'Silakan login terlebih dahulu'
      });
    }

    let order;

    if (user.role === 'customer') {
      order = await getOrderDetail(orderId, user.id);
    } else if (user.role === 'admin') {
      order = await getOrderDetail(orderId);
    } else {
      return res.status(403).json({
        message: 'Anda tidak memiliki akses'
      });
    }

    if (!order) {
      return res.status(404).json({
        message: 'Pesanan tidak ditemukan'
      });
    }

    return res.status(200).json({
      message: 'Detail pesanan berhasil diambil',
      data: order
    });
  } catch (error) {
    return next(error);
  }
};

// Mengambil seluruh pesanan (admin)
export const getOrders = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const orders = await getAllOrders();

    return res.status(200).json({
      message: 'Seluruh pesanan berhasil diambil',
      data: orders
    });
  } catch (error) {
    return next(error);
  }
};

// Memperbarui status pesanan (admin)
export const editOrderStatus = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const orderId = Number(req.params.id);
    const { status } = req.body ?? {};

    const allowedStatuses: OrderStatus[] = [
      'pending',
      'confirmed',
      'completed',
      'cancelled'
    ];

    if (!Number.isSafeInteger(orderId) || orderId <= 0) {
      return res.status(400).json({
        message: 'ID pesanan tidak valid'
      });
    }

    if (
      typeof status !== 'string' ||
      !allowedStatuses.includes(status as OrderStatus)
    ) {
      return res.status(400).json({
        message: 'Status pesanan tidak valid'
      });
    }

    const updated = await updateOrderStatus(
      orderId,
      status as OrderStatus
    );

    if (!updated) {
      return res.status(404).json({
        message: 'Pesanan tidak ditemukan'
      });
    }

    return res.status(200).json({
      message: 'Status pesanan berhasil diperbarui',
      data: {
        order_id: orderId,
        status
      }
    });
  } catch (error) {
    return next(error);
  }
};

// Memperbarui status pembayaran (admin)
export const editPaymentStatus = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const orderId = Number(req.params.id);
    const { payment_status } = req.body ?? {};

    const allowedStatuses: PaymentStatus[] = [
      'paid',
      'failed'
    ];

    if (!Number.isSafeInteger(orderId) || orderId <= 0) {
      return res.status(400).json({
        message: 'ID pesanan tidak valid'
      });
    }

    if (
      typeof payment_status !== 'string' ||
      !allowedStatuses.includes(payment_status as PaymentStatus)
    ) {
      return res.status(400).json({
        message: 'Status pembayaran tidak valid'
      });
    }

    const updated = await updatePaymentStatus(
      orderId,
      payment_status as PaymentStatus
    );

    if (!updated) {
      return res.status(404).json({
        message: 'Data pembayaran tidak ditemukan'
      });
    }

    return res.status(200).json({
      message: 'Status pembayaran berhasil diperbarui',
      data: {
        order_id: orderId,
        payment_status
      }
    });
  } catch (error) {
    return next(error);
  }
};
