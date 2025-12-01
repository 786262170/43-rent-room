/**
 * 预约相关API接口
 */
import { httpClient } from '../services/http';

// 预约租房
export interface ReservationParams {
  name: string;
  date: string;
  houseId: string;
  phone: string;
  comment?: string;
}

export interface ReservationResponse {
  code: number;
  message: string;
  data: any;
}

export const reservationApi = (params: ReservationParams, token: string): Promise<ReservationResponse> => {
  return httpClient.post<ReservationResponse>('/auth/house/reservation', params as unknown as Record<string, Object>, {
    headers: {
      'token': token
    }
  });
}

// 查询预约记录
export interface ReservationHistoryResponse {
  code: number;
  message: string;
  data: any[];
}

export const getReservationHistoryApi = (token: string): Promise<ReservationHistoryResponse> => {
  return httpClient.get<ReservationHistoryResponse>('/auth/house/history', {}, {
    headers: {
      'token': token
    }
  });
}

