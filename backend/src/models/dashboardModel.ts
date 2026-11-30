import db from "../config/database.js";

import type { RowDataPacket } from "mysql2/promise";

interface CountRow extends RowDataPacket {
  total: number | string;
}

interface RevenueRow extends RowDataPacket {
  total_revenue: number | string;
}

// Mengambil statistik utama dashboard admin
export const getDashboardStats = async () => {
  const [productRows, orderRows, customerRows, revenueRows] = await Promise.all(
    [
      // Total produk
      db.query<CountRow[]>(`
  SELECT COUNT(*) AS total
  FROM products
  WHERE is_active = TRUE
`),

      // Total pesanan
      db.query<CountRow[]>(
        `SELECT COUNT(*) AS total
       FROM orders`,
      ),

      // Total pelanggan (tidak termasuk admin)
      db.query<CountRow[]>(
        `SELECT COUNT(*) AS total
       FROM users
       WHERE role = 'customer'`,
      ),

      // Total pendapatan dari pembayaran berhasil
      db.query<RevenueRow[]>(
        `SELECT COALESCE(SUM(amount), 0) AS total_revenue
       FROM payments
       WHERE payment_status = 'paid'`,
      ),
    ],
  );

  return {
    total_products: Number(productRows[0][0].total),
    total_orders: Number(orderRows[0][0].total),
    total_customers: Number(customerRows[0][0].total),
    total_revenue: Number(revenueRows[0][0].total_revenue),
  };
};
