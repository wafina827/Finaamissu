
import type { Request, Response } from 'express';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';

import {
  findUserByEmail,
  createUser
} from '../models/authModel.js';

// JWT SECRET
const getJwtSecret = (): string => {
  const secret = process.env.JWT_SECRET;

  if (!secret) {
    throw new Error('JWT_SECRET belum diatur di file .env');
  }

  return secret;
};

// REGISTER
export const register = async (
  req: Request,
  res: Response
) => {
  try {
    const { name, email, password } = req.body ?? {};

    // Validasi tipe data
    if (
      typeof name !== 'string' ||
      typeof email !== 'string' ||
      typeof password !== 'string'
    ) {
      return res.status(400).json({
        message: 'Format data tidak valid'
      });
    }

    const cleanName = name.trim();
    const cleanEmail = email.trim().toLowerCase();

    // Validasi nama
    if (!cleanName || cleanName.length > 100) {
      return res.status(400).json({
        message: 'Nama wajib diisi dan maksimal 100 karakter'
      });
    }

    // Validasi email
    if (
      cleanEmail.length > 100 ||
      !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(cleanEmail)
    ) {
      return res.status(400).json({
        message: 'Format email tidak valid'
      });
    }

    // Validasi password
    if (
      password.length < 8 ||
      Buffer.byteLength(password, 'utf8') > 72
    ) {
      return res.status(400).json({
        message: 'Password harus minimal 8 karakter dan maksimal 72 byte'
      });
    }

    // Periksa email yang sudah terdaftar
    const existingUser = await findUserByEmail(cleanEmail);

    if (existingUser) {
      return res.status(409).json({
        message: 'Email sudah terdaftar'
      });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Simpan user
    await createUser(
      cleanName,
      cleanEmail,
      hashedPassword
    );

    return res.status(201).json({
      message: 'Registrasi berhasil'
    });

  } catch (error) {
    console.error('Register error:', error);

    return res.status(500).json({
      message: 'Terjadi kesalahan pada server'
    });
  }
};

// LOGIN
export const login = async (
  req: Request,
  res: Response
) => {
  try {
    const { email, password } = req.body ?? {};

    // Validasi tipe data
    if (
      typeof email !== 'string' ||
      typeof password !== 'string'
    ) {
      return res.status(400).json({
        message: 'Format data tidak valid'
      });
    }

    const cleanEmail = email.trim().toLowerCase();

    // Validasi email dan password
    if (
      !cleanEmail ||
      cleanEmail.length > 100 ||
      !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(cleanEmail) ||
      !password
    ) {
      return res.status(400).json({
        message: 'Email atau password tidak valid'
      });
    }

    // Cari user
    const user = await findUserByEmail(cleanEmail);

    if (!user) {
      return res.status(401).json({
        message: 'Email atau password salah'
      });
    }

    // Verifikasi password
    const isPasswordValid = await bcrypt.compare(
      password,
      user.password
    );

    if (!isPasswordValid) {
      return res.status(401).json({
        message: 'Email atau password salah'
      });
    }

    // Buat JWT
    const token = jwt.sign(
      {
        id: user.id,
        role: user.role
      },
      getJwtSecret(),
      {
        algorithm: 'HS256',
        expiresIn: '1d'
      }
    );

    return res.status(200).json({
      message: 'Login berhasil',
      token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role
      }
    });

  } catch (error) {
    console.error('Login error:', error);

    return res.status(500).json({
      message: 'Terjadi kesalahan pada server'
    });
  }
};
