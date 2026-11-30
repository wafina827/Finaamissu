
import db from "../config/database.js";

import type {
  PoolConnection,
  ResultSetHeader,
  RowDataPacket,
} from "mysql2/promise";

interface OrderItemInput {
  product_id: number;
  quantity: number;
}

interface ProductRow extends RowDataPacket {
  id: number;
  name: string;
  price: number | string;
  stock: number | null;
}

interface OrderDetailRow extends RowDataPacket {
  order_id: number;
  user_id: number;
  customer_name: string | null;
  customer_email: string | null;
  order_date: Date | string;
  total_price: number | string;
  status: string;
  payment_method: string | null;
  payment_status: string | null;
  payment_amount: number | string | null;
  order_item_id: number | null;
  product_id: number | null;
  product_name: string | null;
  product_image: string | null;
  quantity: number | null;
  price: number | string | null;
  subtotal: number | string | null;
}

interface OrderListRow extends RowDataPacket {
  order_id: number;
  user_id: number;
  customer_name: string | null;
  customer_email: string | null;
  order_date: Date | string;
  total_price: number | string;
  status: string;
  payment_method: string | null;
  payment_status: string | null;
  order_item_id: number | null;
  product_id: number | null;
  product_name: string | null;
  product_image: string | null;
  quantity: number | null;
  price: number | string | null;
  subtotal: number | string | null;
}

export type PaymentMethod = "cash" | "transfer" | "ewallet";

export type OrderStatus =
  | "pending"
  | "confirmed"
  | "completed"
  | "cancelled";

export type PaymentStatus = "unpaid" | "paid" | "failed";

const createOrderError = (message: string, statusCode: number) => {
  const error = new Error(message) as Error & {
    statusCode: number;
  };

  error.statusCode = statusCode;
  return error;
};

// Membuat pesanan baru
export const createOrder = async (
  userId: number,
  items: OrderItemInput[],
  paymentMethod: PaymentMethod,
) => {
  const connection: PoolConnection = await db.getConnection();

  try {
    await connection.beginTransaction();

    if (!Number.isInteger(userId) || userId <= 0) {
      throw createOrderError("User ID tidak valid", 400);
    }

    const allowedMethods: PaymentMethod[] = [
      "cash",
      "transfer",
      "ewallet",
    ];

    if (!allowedMethods.includes(paymentMethod)) {
      throw createOrderError("Metode pembayaran tidak valid", 400);
    }

    if (!Array.isArray(items) || items.length === 0) {
      throw createOrderError("Keranjang masih kosong", 400);
    }

    const itemMap = new Map<number, number>();

    for (const item of items) {
      if (
        !item ||
        !Number.isSafeInteger(item.product_id) ||
        item.product_id <= 0 ||
        !Number.isSafeInteger(item.quantity) ||
        item.quantity <= 0
      ) {
        throw createOrderError(
          "Data produk atau jumlah tidak valid",
          400,
        );
      }

      const currentQuantity = itemMap.get(item.product_id) ?? 0;
      const newQuantity = currentQuantity + item.quantity;

      if (!Number.isSafeInteger(newQuantity)) {
        throw createOrderError(
          "Jumlah produk melebihi batas",
          400,
        );
      }

      itemMap.set(item.product_id, newQuantity);
    }

    const normalizedItems = Array.from(
      itemMap,
      ([product_id, quantity]) => ({
        product_id,
        quantity,
      }),
    ).sort((a, b) => a.product_id - b.product_id);

    let totalPrice = 0;

    const orderDetails: {
      product_id: number;
      name: string;
      quantity: number;
      price: number;
      subtotal: number;
    }[] = [];

    // Periksa produk dan stok
    for (const item of normalizedItems) {
      const [rows] = await connection.execute<ProductRow[]>(
        `SELECT id, name, price, stock
         FROM products
         WHERE id = ?
         FOR UPDATE`,
        [item.product_id],
      );

      const product = rows[0];

      if (!product) {
        throw createOrderError(
          `Produk dengan ID ${item.product_id} tidak ditemukan`,
          404,
        );
      }

      const productStock = Number(product.stock ?? 0);
      const productPrice = Number(product.price);

      if (!Number.isFinite(productPrice) || productPrice <= 0) {
        throw createOrderError("Harga produk tidak valid", 400);
      }

      if (productStock < item.quantity) {
        throw createOrderError(
          `Stok ${product.name} tidak mencukupi`,
          409,
        );
      }

      const subtotal = Number(
        (productPrice * item.quantity).toFixed(2),
      );

      totalPrice = Number(
        (totalPrice + subtotal).toFixed(2),
      );

      orderDetails.push({
        product_id: product.id,
        name: product.name,
        quantity: item.quantity,
        price: productPrice,
        subtotal,
      });
    }

    // Simpan pesanan utama
    const [orderResult] = await connection.execute<ResultSetHeader>(
      `INSERT INTO orders (user_id, total_price)
       VALUES (?, ?)`,
      [userId, totalPrice],
    );

    const orderId = orderResult.insertId;

    // Simpan detail pesanan dan kurangi stok
    for (const item of orderDetails) {
      await connection.execute(
        `INSERT INTO order_items
         (order_id, product_id, quantity, price, subtotal)
         VALUES (?, ?, ?, ?, ?)`,
        [
          orderId,
          item.product_id,
          item.quantity,
          item.price,
          item.subtotal,
        ],
      );

      await connection.execute(
        `UPDATE products
         SET stock = stock - ?
         WHERE id = ?`,
        [item.quantity, item.product_id],
      );
    }

    // Buat data pembayaran
    await connection.execute(
      `INSERT INTO payments
       (order_id, payment_method, amount)
       VALUES (?, ?, ?)`,
      [orderId, paymentMethod, totalPrice],
    );

    await connection.commit();

    return {
      order_id: orderId,
      user_id: userId,
      total_price: totalPrice,
      status: "pending",
      payment_method: paymentMethod,
      payment_status: "unpaid",
      items: orderDetails,
    };
  } catch (error) {
    try {
      await connection.rollback();
    } catch (rollbackError) {
      console.error(
        "Order transaction rollback error:",
        rollbackError,
      );
    }

    throw error;
  } finally {
    connection.release();
  }
};

// Mengambil pesanan milik customer
export const getOrdersByUserId = async (userId: number) => {
  const [rows] = await db.execute(
    `SELECT
      o.id AS order_id,
      o.user_id,
      o.order_date,
      o.total_price,
      o.status,
      p.payment_method,
      p.payment_status,
      oi.id AS order_item_id,
      oi.product_id,
      pr.name AS product_name,
      pr.image AS product_image,
      oi.quantity,
      oi.price,
      oi.subtotal
    FROM orders o
    LEFT JOIN payments p ON p.order_id = o.id
    LEFT JOIN order_items oi ON oi.order_id = o.id
    LEFT JOIN products pr ON pr.id = oi.product_id
    WHERE o.user_id = ?
    ORDER BY o.order_date DESC, oi.id ASC`,
    [userId],
  );

  return rows;
};

// Mengambil detail satu pesanan
export const getOrderDetail = async (
  orderId: number,
  userId?: number,
) => {
  let query = `
    SELECT
      o.id AS order_id,
      o.user_id,
      u.name AS customer_name,
      u.email AS customer_email,
      o.order_date,
      o.total_price,
      o.status,
      p.payment_method,
      p.payment_status,
      p.amount AS payment_amount,
      oi.id AS order_item_id,
      oi.product_id,
      pr.name AS product_name,
      pr.image AS product_image,
      oi.quantity,
      oi.price,
      oi.subtotal
    FROM orders o
    LEFT JOIN users u ON u.id = o.user_id
    LEFT JOIN payments p ON p.order_id = o.id
    LEFT JOIN order_items oi ON oi.order_id = o.id
    LEFT JOIN products pr ON pr.id = oi.product_id
    WHERE o.id = ?
  `;

  const params: number[] = [orderId];

  if (userId !== undefined) {
    query += " AND o.user_id = ?";
    params.push(userId);
  }

  query += " ORDER BY oi.id ASC";

  const [rows] = await db.execute<OrderDetailRow[]>(
    query,
    params,
  );

  if (rows.length === 0) {
    return null;
  }

  const firstRow = rows[0];

  return {
    order_id: firstRow.order_id,
    user_id: firstRow.user_id,
    customer_name: firstRow.customer_name,
    customer_email: firstRow.customer_email,
    order_date: firstRow.order_date,
    total_price: firstRow.total_price,
    status: firstRow.status,

    payment: {
      method: firstRow.payment_method,
      status: firstRow.payment_status,
      amount: firstRow.payment_amount,
    },

    items: rows
      .filter((row) => row.order_item_id !== null)
      .map((row) => ({
        order_item_id: row.order_item_id,
        product_id: row.product_id,
        product_name: row.product_name,
        product_image: row.product_image,
        quantity: row.quantity,
        price: row.price,
        subtotal: row.subtotal,
      })),
  };
};

// Mengambil seluruh pesanan admin
export const getAllOrders = async () => {
  const [rows] = await db.execute<OrderListRow[]>(
    `SELECT
      o.id AS order_id,
      o.user_id,
      u.name AS customer_name,
      u.email AS customer_email,
      o.order_date,
      o.total_price,
      o.status,
      p.payment_method,
      p.payment_status,
      oi.id AS order_item_id,
      oi.product_id,
      pr.name AS product_name,
      pr.image AS product_image,
      oi.quantity,
      oi.price,
      oi.subtotal
    FROM orders o
    LEFT JOIN users u ON u.id = o.user_id
    LEFT JOIN payments p ON p.order_id = o.id
    LEFT JOIN order_items oi ON oi.order_id = o.id
    LEFT JOIN products pr ON pr.id = oi.product_id
    ORDER BY o.order_date DESC, oi.id ASC`,
  );

  const orderMap = new Map<
    number,
    {
      order_id: number;
      user_id: number;
      customer_name: string | null;
      customer_email: string | null;
      order_date: Date | string;
      total_price: number | string;
      status: string;
      payment_method: string | null;
      payment_status: string | null;
      items: {
        order_item_id: number;
        product_id: number | null;
        product_name: string | null;
        product_image: string | null;
        quantity: number | null;
        price: number | string | null;
        subtotal: number | string | null;
      }[];
    }
  >();

  for (const row of rows) {
    if (!orderMap.has(row.order_id)) {
      orderMap.set(row.order_id, {
        order_id: row.order_id,
        user_id: row.user_id,
        customer_name: row.customer_name,
        customer_email: row.customer_email,
        order_date: row.order_date,
        total_price: row.total_price,
        status: row.status,
        payment_method: row.payment_method,
        payment_status: row.payment_status,
        items: [],
      });
    }

    if (row.order_item_id !== null) {
      orderMap.get(row.order_id)!.items.push({
        order_item_id: row.order_item_id,
        product_id: row.product_id,
        product_name: row.product_name,
        product_image: row.product_image,
        quantity: row.quantity,
        price: row.price,
        subtotal: row.subtotal,
      });
    }
  }

  return Array.from(orderMap.values());
};

// Memperbarui status pesanan
export const updateOrderStatus = async (
  orderId: number,
  status: OrderStatus,
): Promise<boolean> => {
  const [existingOrders] = await db.execute<RowDataPacket[]>(
    `SELECT id FROM orders WHERE id = ?`,
    [orderId],
  );

  if (existingOrders.length === 0) {
    return false;
  }

  await db.execute(
    `UPDATE orders
     SET status = ?
     WHERE id = ?`,
    [status, orderId],
  );

  return true;
};

// Memperbarui status pembayaran
export const updatePaymentStatus = async (
  orderId: number,
  status: PaymentStatus,
): Promise<boolean> => {
  const [existingPayments] = await db.execute<RowDataPacket[]>(
    `SELECT id
     FROM payments
     WHERE order_id = ?`,
    [orderId],
  );

  if (existingPayments.length === 0) {
    return false;
  }

  await db.execute(
    `UPDATE payments
     SET payment_status = ?,
         payment_date = CASE
           WHEN ? = 'paid' THEN CURRENT_TIMESTAMP
           ELSE payment_date
         END
     WHERE order_id = ?`,
    [status, status, orderId],
  );

  return true;
};
