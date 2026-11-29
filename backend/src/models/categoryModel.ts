
import db from '../config/database.js';

export const getAllCategories = async () => {
  const [rows] = await db.query(
    'SELECT * FROM categories ORDER BY id DESC'
  );

  return rows;
};

export const getCategoryById = async (id: number) => {
  const [rows] = await db.query(
    'SELECT * FROM categories WHERE id = ?',
    [id]
  );

  return rows;
};

export const createCategory = async (
  name: string,
  description: string | null
) => {
  const [result] = await db.query(
    'INSERT INTO categories (name, description) VALUES (?, ?)',
    [name, description]
  );

  return result;
};

export const updateCategory = async (
  id: number,
  name: string,
  description: string | null
) => {
  const [result] = await db.query(
    'UPDATE categories SET name = ?, description = ? WHERE id = ?',
    [name, description, id]
  );

  return result;
};

export const deleteCategory = async (id: number) => {
  const [result] = await db.query(
    'DELETE FROM categories WHERE id = ?',
    [id]
  );

  return result;
};
