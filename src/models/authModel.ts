
import db from '../config/database.js';
import type { ResultSetHeader, RowDataPacket } from 'mysql2';

interface User extends RowDataPacket {
  id: number;
  name: string;
  email: string;
  password: string;
  role: 'admin' | 'customer';
}

// Mencari pengguna berdasarkan email
export const findUserByEmail = async (email: string) => {
  const [rows] = await db.execute<User[]>(
    'SELECT * FROM users WHERE email = ?',
    [email]
  );

  return rows[0] ?? null;
};

// Mendaftarkan pengguna baru
export const createUser = async (
  name: string,
  email: string,
  password: string
) => {
  const [result] = await db.execute<ResultSetHeader>(
    `INSERT INTO users (name, email, password)
     VALUES (?, ?, ?)`,
    [name, email, password]
  );

  return result;
};
