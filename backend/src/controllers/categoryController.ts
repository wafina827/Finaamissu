
import type {
  Request,
  Response,
  NextFunction
} from 'express';

import {
  getAllCategories,
  getCategoryById,
  createCategory,
  updateCategory,
  deleteCategory
} from '../models/categoryModel.js';

// Validasi deskripsi kategori
const parseDescription = (
  value: unknown
): string | null | undefined => {
  if (value === undefined || value === null) {
    return null;
  }

  if (typeof value !== 'string') {
    return undefined;
  }

  return value.trim() || null;
};

// Mengambil semua kategori
export const getCategories = async (
  req: Request,
  res: Response,
  next: NextFunction
) => {
  try {
    const categories = await getAllCategories();

    return res.status(200).json({
      message: 'Berhasil mengambil data kategori',
      data: categories
    });
  } catch (error) {
    return next(error);
  }
};

// Mengambil kategori berdasarkan ID
export const getCategory = async (
  req: Request,
  res: Response,
  next: NextFunction
) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        message: 'ID kategori tidak valid'
      });
    }

    const categories = await getCategoryById(id);

    if (!Array.isArray(categories) || categories.length === 0) {
      return res.status(404).json({
        message: 'Kategori tidak ditemukan'
      });
    }

    return res.status(200).json({
      message: 'Berhasil mengambil kategori',
      data: categories[0]
    });
  } catch (error) {
    return next(error);
  }
};

// Menambahkan kategori
export const addCategory = async (
  req: Request,
  res: Response,
  next: NextFunction
) => {
  try {
    const { name, description } = req.body ?? {};

    // Validasi nama
    if (
      typeof name !== 'string' ||
      !name.trim() ||
      name.trim().length > 100
    ) {
      return res.status(400).json({
        message: 'Nama kategori wajib diisi dan maksimal 100 karakter'
      });
    }

    // Validasi deskripsi
    const categoryDescription = parseDescription(description);

    if (categoryDescription === undefined) {
      return res.status(400).json({
        message: 'Deskripsi kategori harus berupa teks'
      });
    }

    const result = await createCategory(
      name.trim(),
      categoryDescription
    );

    return res.status(201).json({
      message: 'Kategori berhasil ditambahkan',
      data: result
    });
  } catch (error) {
    return next(error);
  }
};

// Mengubah kategori
export const editCategory = async (
  req: Request,
  res: Response,
  next: NextFunction
) => {
  try {
    const id = Number(req.params.id);
    const { name, description } = req.body ?? {};

    // Validasi ID
    if (!Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        message: 'ID kategori tidak valid'
      });
    }

    // Memeriksa keberadaan kategori
    const existingCategory = await getCategoryById(id);

    if (
      !Array.isArray(existingCategory) ||
      existingCategory.length === 0
    ) {
      return res.status(404).json({
        message: 'Kategori tidak ditemukan'
      });
    }

    // Validasi nama
    if (
      typeof name !== 'string' ||
      !name.trim() ||
      name.trim().length > 100
    ) {
      return res.status(400).json({
        message: 'Nama kategori wajib diisi dan maksimal 100 karakter'
      });
    }

    // Validasi deskripsi
    const categoryDescription = parseDescription(description);

    if (categoryDescription === undefined) {
      return res.status(400).json({
        message: 'Deskripsi kategori harus berupa teks'
      });
    }

    const result = await updateCategory(
      id,
      name.trim(),
      categoryDescription
    );

    return res.status(200).json({
      message: 'Kategori berhasil diperbarui',
      data: result
    });
  } catch (error) {
    return next(error);
  }
};

// Menghapus kategori
export const removeCategory = async (
  req: Request,
  res: Response,
  next: NextFunction
) => {
  try {
    const id = Number(req.params.id);

    // Validasi ID
    if (!Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        message: 'ID kategori tidak valid'
      });
    }

    // Memeriksa keberadaan kategori
    const existingCategory = await getCategoryById(id);

    if (
      !Array.isArray(existingCategory) ||
      existingCategory.length === 0
    ) {
      return res.status(404).json({
        message: 'Kategori tidak ditemukan'
      });
    }

    const result = await deleteCategory(id);

    return res.status(200).json({
      message: 'Kategori berhasil dihapus',
      data: result
    });
  } catch (error) {
    return next(error);
  }
};
