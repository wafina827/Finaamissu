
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

// Validasi MIME type awal
const fileFilter: multer.Options['fileFilter'] = (
  req,
  file,
  callback
) => {
  if (allowedTypes.includes(file.mimetype)) {
    callback(null, true);
  } else {
    callback(
      createValidationError(
        'Format gambar harus JPG, PNG, atau WEBP'
      )
    );
  }
};

// Konfigurasi Multer
const upload = multer({
  storage,
  fileFilter,
  limits: {
    fileSize: 5 * 1024 * 1024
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

      // Memeriksa signature file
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

      // Memastikan MIME type sesuai dengan isi gambar
      if (detectedType.mime !== req.file.mimetype) {
        return next(
          createValidationError(
            'Tipe file tidak sesuai dengan isi gambar'
          )
        );
      }

      return next();
    };

    void validateFile().catch(next);
  });
};
