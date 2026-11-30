
import db from '../config/database.js';

// Mengambil semua produk aktif
export const getAllProducts = async () => {
  const [rows] = await db.query(`
    SELECT
      products.*,
      categories.name AS category_name
    FROM products
    JOIN categories
      ON products.category_id = categories.id
    WHERE products.is_active = TRUE
    ORDER BY products.id DESC
  `);

  return rows;
};

// Mengambil detail produk berdasarkan ID
export const getProductById = async (id: number) => {
  const [rows] = await db.query(
    `SELECT *
     FROM products
     WHERE id = ? AND is_active = TRUE`,
    [id]
  );

  return rows;
};

// Mengambil 3 produk Best Seller
// Hanya menghitung pesanan yang sudah completed
export const getBestSellingProducts = async () => {
  const [rows] = await db.query(`
    SELECT
      products.*,
      categories.name AS category_name,
      sales.total_sold
    FROM products
    INNER JOIN (
      SELECT
        order_items.product_id,
        SUM(order_items.quantity) AS total_sold
      FROM order_items
      INNER JOIN orders
        ON order_items.order_id = orders.id
      WHERE orders.status = 'completed'
      GROUP BY order_items.product_id
    ) AS sales
      ON products.id = sales.product_id
    LEFT JOIN categories
      ON products.category_id = categories.id
    WHERE products.is_active = TRUE
    ORDER BY sales.total_sold DESC, products.id DESC
    LIMIT 3
  `);

  return rows;
};

// Mengambil 3 produk terbaru
export const getNewProducts = async () => {
  const [rows] = await db.query(`
    SELECT
      products.*,
      categories.name AS category_name
    FROM products
    LEFT JOIN categories
      ON products.category_id = categories.id
    WHERE products.is_active = TRUE
    ORDER BY products.created_at DESC, products.id DESC
    LIMIT 3
  `);

  return rows;
};

// Menambahkan produk
export const createProduct = async (
  category_id: number,
  name: string,
  description: string | null,
  price: number,
  stock: number,
  image: string | null
) => {
  const [result] = await db.query(
    `INSERT INTO products
    (category_id, name, description, price, stock, image, is_active)
    VALUES (?, ?, ?, ?, ?, ?, TRUE)`,
    [category_id, name, description, price, stock, image]
  );

  return result;
};

// Mengubah produk
export const updateProduct = async (
  id: number,
  category_id: number,
  name: string,
  description: string | null,
  price: number,
  stock: number,
  image: string | null
) => {
  const [result] = await db.query(
    `UPDATE products
     SET category_id = ?, name = ?, description = ?,
         price = ?, stock = ?, image = ?
     WHERE id = ? AND is_active = TRUE`,
    [category_id, name, description, price, stock, image, id]
  );

  return result;
};

// Soft Delete: menonaktifkan produk tanpa menghapus datanya
export const deleteProduct = async (id: number) => {
  const [result] = await db.query(
    `UPDATE products
     SET is_active = FALSE
     WHERE id = ? AND is_active = TRUE`,
    [id]
  );

  return result;
};
