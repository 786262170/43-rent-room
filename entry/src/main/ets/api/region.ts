/**
 * 地区联动相关API接口
 */
import { httpClient } from '../services/http';

// 获取所有省份
export interface ProvinceResponse {
  code: number;
  message: string;
  data: any[];
}

export const getProvinceApi = (): Promise<ProvinceResponse> => {
  return httpClient.get<ProvinceResponse>('/province');
}

// 根据省份code获取城市
export interface CityParams {
  provinceCode: string;
}

export interface CityResponse {
  code: number;
  message: string;
  data: any[];
}

export const getCityApi = (params: CityParams): Promise<CityResponse> => {
  return httpClient.get<CityResponse>('/city', params as any);
}

// 根据城市code获取区县
export interface AreaParams {
  cityCode: string;
}

export interface AreaResponse {
  code: number;
  message: string;
  data: any[];
}

export const getAreaApi = (params: AreaParams): Promise<AreaResponse> => {
  return httpClient.get<AreaResponse>('/area', params as any);
}

