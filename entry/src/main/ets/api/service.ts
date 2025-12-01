/**
 * 服务和发现页相关API接口
 */
import { httpClient } from '../services/http';

// 获取服务页信息
export interface ServiceInfoResponse {
  code: number;
  message: string;
  data: any;
}

export const getServiceInfoApi = (): Promise<ServiceInfoResponse> => {
  return httpClient.get<ServiceInfoResponse>('/service/info');
}

// 获取发现页信息
export interface DiscoverInfoResponse {
  code: number;
  message: string;
  data: any;
}

export const getDiscoverInfoApi = (): Promise<DiscoverInfoResponse> => {
  return httpClient.get<DiscoverInfoResponse>('/discover/info');
}

