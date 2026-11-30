
import multer from 'multer';
import { fileTypeFromBuffer } from 'file-type';
import type { RequestHandler } from 'express';

// Format gambar yang diizinkan
const allowedTypes = [
  'image/jpeg',
  'image/png',
  'image/webp'
];

// Membuat error validasi dengan status HTTP
const createValidationError = (message: string) => {
  const error = new Error(message) as Error & {
    statusCode: number;
  };

  error.statusCode = 400;
  return error;
};

// Penyimpanan sementara di memori
const storage = multer.memoryStorage();

// Konfigurasi Multer
// MIME dari perangkat klien tidak dijadikan patokan.
// Validasi format dilakukan berdasarkan isi file.
const upload = multer({
  storage,
  limits: {
    fileSize: 5 * 1024 * 1024,
    files: 1
  }
});

// Middleware upload dan validasi isi file
export const uploadProductImage: RequestHandler = (
  req,
  res,
  next
) => {
  upload.single('image')(req, res, (error) => {
    if (error) {
      return next(error);
    }

    const validateFile = async (): Promise<void> => {
      // Gambar bersifat opsional
      if (!req.file) {
        return next();
      }

      // Periksa signature asli file
      const detectedType = await fileTypeFromBuffer(
        req.file.buffer
      );

      if (
        !detectedType ||
        !allowedTypes.includes(detectedType.mime)
      ) {
        return next(
          createValidationError(
            'Isi file bukan gambar JPG, PNG, atau WEBP yang valid'
          )
        );
      }

      return next();
    };

    void validateFile().catch(next);
  });
};
