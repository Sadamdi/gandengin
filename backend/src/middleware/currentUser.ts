import type { Response } from 'express';
import type { User } from '../contract/schemas';

/** Pengguna yang sudah diperiksa `requireAuth`. */
export const currentUser = (res: Response) => res.locals.user as User;
