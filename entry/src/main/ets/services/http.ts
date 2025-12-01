import axios from '@ohos/axios';
import { HTTP_CONFIG } from '../constants/CommonConstants';

/**
 * HTTP 请求封装类
 * 提供统一的 HTTP 请求接口和错误处理
 * 
 * 注意：在 HarmonyOS 模拟器/真机上，不能使用 127.0.0.1 或 localhost
 * 需要使用开发机器的实际 IP 地址
 */
export class HttpClient {
  private instance: any;

  constructor() {
    this.instance = axios.create({
      baseURL: HTTP_CONFIG.BASE_URL,
      timeout: HTTP_CONFIG.TIMEOUT,
      headers: {
        'Content-Type': 'application/json'
      }
    });

    // 请求拦截器
    this.instance.interceptors.request.use(
      (config: any) => {
        // 可以在这里添加 token 等认证信息
        console.log('HTTP Request:', config.method?.toUpperCase(), config.url);
        return config;
      },
      (error: any) => {
        console.error('HTTP Request Error:', error);
        return Promise.reject(error);
      }
    );

    // 响应拦截器
    this.instance.interceptors.response.use(
      (response: any) => {
        console.log('HTTP Response:', response.status, response.config.url);
        console.log('Response Data:', JSON.stringify(response.data));
        return response;
      },
      (error: any) => {
        console.error('HTTP Response Error:', error.message);
        // 统一错误处理
        if (error.response) {
          // 服务器返回错误状态码
          switch (error.response.status) {
            case 401:
              // 未授权，可能需要重新登录
              console.error('Unauthorized access');
              break;
            case 403:
              // 禁止访问
              console.error('Forbidden access');
              break;
            case 404:
              // 资源不存在
              console.error('Resource not found:', error.config?.url);
              break;
            case 500:
              // 服务器内部错误
              console.error('Server internal error');
              break;
            default:
              console.error('HTTP Error:', error.response.status);
          }
        } else if (error.request) {
          // 网络错误
          console.error('Network Error:', error.message);
        } else {
          // 其他错误
          console.error('Error:', error.message);
        }
        return Promise.reject(error);
      }
    );
  }

  /**
   * GET 请求
   */
  async get<T>(url: string, params?: Record<string, string>, config?: { headers?: Record<string, string> }): Promise<T> {
    try {
      console.log('========== HttpClient.get 开始 ==========');
      console.log('请求 URL:', url);
      console.log('请求参数:', JSON.stringify(params));
      console.log('请求配置:', JSON.stringify(config));
      console.log('完整 URL:', this.instance.defaults.baseURL + url);
      const response = await this.instance.get(url, { 
        params,
        headers: config?.headers || {}
      });
      console.log('HttpClient.get 响应状态:', response.status);
      console.log('HttpClient.get 响应数据:', JSON.stringify(response.data));
      console.log('========== HttpClient.get 成功 ==========');
      return response.data;
    } catch (error) {
      console.error('========== HttpClient.get 错误 ==========');
      console.error('错误类型:', typeof error);
      console.error('错误对象:', error);
      if (error instanceof Error) {
        console.error('错误消息:', error.message);
        console.error('错误堆栈:', error.stack);
      }
      if ((error as any).response) {
        console.error('响应状态:', (error as any).response.status);
        console.error('响应数据:', JSON.stringify((error as any).response.data));
      }
      if ((error as any).request) {
        console.error('请求对象:', (error as any).request);
      }
      console.error('========== HttpClient.get 错误结束 ==========');
      throw error;
    }
  }

  /**
   * POST 请求
   */
  async post<T>(url: string, data?: Record<string, Object>, config?: { headers?: Record<string, string> }): Promise<T> {
    const response = await this.instance.post(url, data, {
      headers: config?.headers || {}
    });
    return response.data;
  }

  /**
   * PUT 请求
   */
  async put<T>(url: string, data?: Record<string, Object>): Promise<T> {
    const response = await this.instance.put(url, data);
    return response.data;
  }

  /**
   * DELETE 请求
   */
  async delete<T>(url: string): Promise<T> {
    const response = await this.instance.delete(url);
    return response.data;
  }

  /**
   * 上传文件（暂不实现，HarmonyOS 不支持 FormData）
   */
  async upload<T>(url: string, fileUri: string): Promise<T> {
    // HarmonyOS 中需要使用原生文件上传 API
    console.log('Upload file:', fileUri, 'to:', url);
    return Promise.reject(new Error('File upload not implemented in HarmonyOS'));
  }
}

// 导出单例实例
export const httpClient = new HttpClient();