
import type { Request, Response, NextFunction } from "express";
import type { ResultSetHeader } from "mysql2/promise";

import {
  getAllProducts,
  getProductById,
  getBestSellingProducts,
  getNewProducts,
  createProduct,
  updateProduct,
  deleteProduct,
} from "../models/productModel.js";

import { uploadToCloudinary } from "../services/cloudinaryService.js";

// Memeriksa angka dari request
const parseNumber = (value: unknown): number | null => {
  if (typeof value !== "string" && typeof value !== "number") {
    return null;
  }

  if (typeof value === "string" && !value.trim()) {
    return null;
  }

  const result = Number(value);

  return Number.isFinite(result) ? result : null;
};

// Memeriksa deskripsi produk
const parseDescription = (value: unknown): string | null | undefined => {
  if (value === undefined || value === null) {
    return null;
  }

  if (typeof value !== "string") {
    return undefined;
  }

  return value.trim() || null;
};

// Mengambil semua produk aktif
export const getProducts = async (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  try {
    const products = await getAllProducts();

    return res.status(200).json({
      message: "Berhasil mengambil data produk",
      data: products,
    });
  } catch (error) {
    return next(error);
  }
};

// Mengambil 3 produk Best Seller
export const getBestSellers = async (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  try {
    const products = await getBestSellingProducts();

    return res.status(200).json({
      message: "Berhasil mengambil produk Best Seller",
      data: products,
    });
  } catch (error) {
    return next(error);
  }
};

// Mengambil 3 produk terbaru
export const getNewArrivals = async (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  try {
    const products = await getNewProducts();

    return res.status(200).json({
      message: "Berhasil mengambil produk terbaru",
      data: products,
    });
  } catch (error) {
    return next(error);
  }
};

// Mengambil produk berdasarkan ID
export const getProduct = async (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  try {
    const id = parseNumber(req.params.id);

    if (id === null || !Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        message: "ID produk tidak valid",
      });
    }

    const products = await getProductById(id);

    if (!Array.isArray(products) || products.length === 0) {
      return res.status(404).json({
        message: "Produk tidak ditemukan",
      });
    }

    return res.status(200).json({
      message: "Berhasil mengambil data produk",
      data: products[0],
    });
  } catch (error) {
    return next(error);
  }
};

// Menambahkan produk
export const addProduct = async (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  try {
    const { category_id, name, description, price, stock } = req.body ?? {};

    const categoryId = parseNumber(category_id);
    const productPrice = parseNumber(price);
    const productStock = stock === undefined ? 0 : parseNumber(stock);

    if (
      categoryId === null ||
      !Number.isInteger(categoryId) ||
      categoryId <= 0
    ) {
      return res.status(400).json({
        message: "Kategori produk tidak valid",
      });
    }

    if (typeof name !== "string" || !name.trim() || name.trim().length > 150) {
      return res.status(400).json({
        message: "Nama produk wajib diisi dan maksimal 150 karakter",
      });
    }

    const productDescription = parseDescription(description);

    if (productDescription === undefined) {
      return res.status(400).json({
        message: "Deskripsi produk harus berupa teks",
      });
    }

    if (productPrice === null || productPrice <= 0) {
      return res.status(400).json({
        message: "Harga produk harus lebih besar dari 0",
      });
    }

    if (
      productStock === null ||
      !Number.isInteger(productStock) ||
      productStock < 0
    ) {
      return res.status(400).json({
        message: "Stok produk harus berupa bilangan bulat minimal 0",
      });
    }

    let imageUrl: string | null = null;

    if (req.file) {
      const uploadedImage = await uploadToCloudinary(req.file.buffer);
      imageUrl = uploadedImage.secure_url;
    }

    const result = await createProduct(
      categoryId,
      name.trim(),
      productDescription,
      productPrice,
      productStock,
      imageUrl,
    );

    return res.status(201).json({
      message: "Produk berhasil ditambahkan",
      data: result,
      image: imageUrl,
    });
  } catch (error) {
    return next(error);
  }
};

// Mengubah produk
export const editProduct = async (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  try {
    const id = parseNumber(req.params.id);

    if (id === null || !Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        message: "ID produk tidak valid",
      });
    }

    const existingProducts = await getProductById(id);

    if (!Array.isArray(existingProducts) || existingProducts.length === 0) {
      return res.status(404).json({
        message: "Produk tidak ditemukan",
      });
    }

    const existingProduct = existingProducts[0] as {
      image: string | null;
    };

    const { category_id, name, description, price, stock } = req.body ?? {};

    const categoryId = parseNumber(category_id);

    if (
      categoryId === null ||
      !Number.isInteger(categoryId) ||
      categoryId <= 0
    ) {
      return res.status(400).json({
        message: "Kategori produk tidak valid",
      });
    }

    if (typeof name !== "string" || !name.trim() || name.trim().length > 150) {
      return res.status(400).json({
        message: "Nama produk wajib diisi dan maksimal 150 karakter",
      });
    }

    const productDescription = parseDescription(description);

    if (productDescription === undefined) {
      return res.status(400).json({
        message: "Deskripsi produk harus berupa teks",
      });
    }

    const productPrice = parseNumber(price);

    if (productPrice === null || productPrice <= 0) {
      return res.status(400).json({
        message: "Harga produk harus lebih besar dari 0",
      });
    }

    const productStock = parseNumber(stock);

    if (
      productStock === null ||
      !Number.isInteger(productStock) ||
      productStock < 0
    ) {
      return res.status(400).json({
        message: "Stok produk harus berupa bilangan bulat minimal 0",
      });
    }

    let imageUrl: string | null = existingProduct.image;

    if (req.file) {
      const uploadedImage = await uploadToCloudinary(req.file.buffer);
      imageUrl = uploadedImage.secure_url;
    }

    const result = await updateProduct(
      id,
      categoryId,
      name.trim(),
      productDescription,
      productPrice,
      productStock,
      imageUrl,
    );

    return res.status(200).json({
      message: "Produk berhasil diperbarui",
      data: result,
      image: imageUrl,
    });
  } catch (error) {
    return next(error);
  }
};

// Menonaktifkan produk (Soft Delete)
export const removeProduct = async (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  try {
    const id = parseNumber(req.params.id);

    if (id === null || !Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        message: "ID produk tidak valid",
      });
    }

    const result = (await deleteProduct(id)) as ResultSetHeader;

    if (result.affectedRows === 0) {
      return res.status(404).json({
        message: "Produk tidak ditemukan atau sudah dinonaktifkan",
      });
    }

    return res.status(200).json({
      message: "Produk berhasil dinonaktifkan",
      data: result,
    });
  } catch (error) {
    return next(error);
  }
};
