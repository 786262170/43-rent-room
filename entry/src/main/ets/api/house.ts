/**
 * 房源相关API接口
 */
import { httpClient } from '../services/http';

// 搜索房源
export interface SearchHouseParams {
  page: string;
  limit: string;
  provinceCode?: string;
  cityCode?: string;
  districtCode?: string;
  minRent?: string;
  maxRent?: string;
  paymentType?: string;
  orderBy?: 'area' | 'price';
  orderType?: 'desc' | '';
}

export interface SearchHouseResponse {
  code: number;
  message: string;
  data: any;
}

export const searchHouseApi = (params: SearchHouseParams): Promise<SearchHouseResponse> => {
  return httpClient.get<SearchHouseResponse>('/house/search', params as any);
}

// 获取房屋详情
export interface HouseDetailParams {
  id: string;
}

export interface HouseDetailResponse {
  code: number;
  message: string;
  data: any;
}

export const getHouseDetailApi = (params: HouseDetailParams): Promise<HouseDetailResponse> => {
  return httpClient.get<HouseDetailResponse>('/house/detail', params as any);
}

// 获取附近房源（已存在，但需要确认路径）
export const getNearbyHousesApi = (): Promise<any> => {
  return httpClient.get<any>('/house/nearbyHouses');
}

