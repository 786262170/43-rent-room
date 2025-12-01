/**
 * 用户相关API接口
 */
import { httpClient } from '../services/http';

// 发送验证码
export interface SendSMSCodeParams {
  phone: string;
}

export interface SendSMSCodeResponse {
  code: number;
  message: string;
  data: any;
}

export const sendSMSCodeApi = (params: SendSMSCodeParams): Promise<SendSMSCodeResponse> => {
  return httpClient.post<SendSMSCodeResponse>('/sendSMSCode', params);
}

// 登录
export interface LoginParams {
  phone: string;
  code: string;
}

export interface LoginResponse {
  code: number;
  message: string;
  data: {
    token: string;
    [key: string]: any;
  };
}

export const loginApi = (params: LoginParams): Promise<LoginResponse> => {
  return httpClient.post<LoginResponse>('/login', params);
}

// 获取用户信息
export interface UserInfoResponse {
  code: number;
  message: string;
  data: any;
}

export const getUserInfoApi = (token: string): Promise<UserInfoResponse> => {
  return httpClient.get<UserInfoResponse>('/auth/user/userInfo', {}, {
    headers: {
      'token': token
    }
  });
}

