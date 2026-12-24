import type { ErrorRequestHandler, RequestHandler } from 'express';
import { sendError } from '../lib/apiResponse';
import { AppError } from '../lib/errors';

export const notFound: RequestHandler = (_req, _res, next) => {
  next(new AppError('NOT_FOUND', 'Alamat tidak ditemukan.'));
};

function isBadBody(err: unknown): boolean {
  if (typeof err !== 'object' || err === null || !('status' in err)) return false;
  return typeof err.status === 'number' && err.status >= 400 && err.status < 500;
}

export const errorHandler: ErrorRequestHandler = (err, req, res, next) => {
  if (res.headersSent) {
    next(err);
    return;
  }
  if (err instanceof AppError) {
    sendError(res, err.status, err.code, err.message, err.details);
    return;
  }
  // body-parser reports malformed or oversized input as an error with a 4xx status.
  if (isBadBody(err)) {
    sendError(res, 400, 'VALIDATION', 'Isi permintaan tidak dapat dibaca.');
    return;
  }
  req.log.error({ err }, 'Unhandled error');
  sendError(res, 500, 'INTERNAL', 'Terjadi kesalahan di server.');
};
