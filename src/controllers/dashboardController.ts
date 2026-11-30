
import type { Request, Response } from 'express';

import {
  getDashboardStats
} from '../models/dashboardModel.js';

export const getStats = async (
  req: Request,
  res: Response
) => {
  try {
    const stats = await getDashboardStats();

    return res.status(200).json({
      message: 'Statistik dashboard berhasil diambil',
      data: stats
    });
  } catch (error) {
    console.error('Dashboard stats error:', error);

    return res.status(500).json({
      message: 'Gagal mengambil statistik dashboard'
    });
  }
};
