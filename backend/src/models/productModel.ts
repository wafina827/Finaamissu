
import db from '../config/database.js';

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

export const getProductById = async (id: number) => {
  const [rows] = await db.query(
    `SELECT *
     FROM products
     WHERE id = ? AND is_active = TRUE`,
    [id]
  );

  return rows;
};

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
