import { BadRequestException, Injectable } from '@nestjs/common';
import { existsSync, mkdirSync } from 'fs';
import { join } from 'path';
import { randomUUID } from 'crypto';
import { ErrorCodes } from '../common/constants/error-codes.js';

const ALLOWED = new Set([
  'image/jpeg',
  'image/png',
  'application/pdf',
]);
const MAX_BYTES = 5 * 1024 * 1024;

@Injectable()
export class UploadsService {
  constructor() {
    const dir = this.uploadDir();
    if (!existsSync(dir)) mkdirSync(dir, { recursive: true });
  }

  uploadDir() {
    return join(process.cwd(), process.env.UPLOAD_DIR ?? 'uploads');
  }

  validate(file?: Express.Multer.File) {
    if (!file) {
      throw new BadRequestException({
        code: ErrorCodes.VALIDATION_ERROR,
        message: 'File is required',
      });
    }
    if (!ALLOWED.has(file.mimetype)) {
      throw new BadRequestException({
        code: ErrorCodes.VALIDATION_ERROR,
        message: 'Only jpg, png, and pdf files are allowed',
      });
    }
    if (file.size > MAX_BYTES) {
      throw new BadRequestException({
        code: ErrorCodes.VALIDATION_ERROR,
        message: 'File exceeds 5MB limit',
      });
    }
  }

  filename(file: Express.Multer.File) {
    const ext = file.originalname.split('.').pop() ?? 'bin';
    return `${randomUUID()}.${ext}`;
  }
}
