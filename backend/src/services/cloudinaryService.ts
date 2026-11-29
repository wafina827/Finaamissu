import cloudinary from '../config/cloudinary.js';
import type {
  UploadApiResponse,
  UploadApiErrorResponse
} from 'cloudinary';

export const uploadToCloudinary = (
  fileBuffer: Buffer
): Promise<UploadApiResponse> => {
  return new Promise((resolve, reject) => {
    const uploadStream = cloudinary.uploader.upload_stream(
      {
        folder: 'finaamisu/products',
        resource_type: 'image'
      },
      (
        error?: UploadApiErrorResponse,
        result?: UploadApiResponse
      ) => {
        if (error) {
          reject(error);
          return;
        }

        if (!result) {
          reject(new Error('Upload gambar gagal'));
          return;
        }

        resolve(result);
      }
    );

    uploadStream.end(fileBuffer);
  });
};
