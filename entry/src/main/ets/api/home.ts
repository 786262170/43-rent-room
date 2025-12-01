/**
 * 首页相关API接口
 */
import { httpClient } from '../services/http';
import type { IHomeData } from '../models/HomeData';
import type { IRoomRecommendList } from '../models/RoomRecommendDataSource';

// 获取首页数据
export const getHomeDataApi = (): Promise<IHomeData> => {
  console.log('调用 getHomeDataApi，请求 /home/info');
  return httpClient.get<any>('/home/info').then((response) => {
    console.log('getHomeDataApi 响应:', JSON.stringify(response));
    // 处理响应数据格式 { code, message, data }
    if (response && response.code === 200 && response.data) {
      return response.data as IHomeData;
    }
    // 如果响应直接就是数据（没有包装），直接返回
    if (response && response.bannerList) {
      return response as IHomeData;
    }
    const errorMsg = response?.message || '获取首页数据失败';
    throw new Error(errorMsg);
  }).catch((error) => {
    console.error('getHomeDataApi 错误:', error);
    throw error;
  });
}

// 获取首页周边房源数据
export const getRoomRecommendListApi = (): Promise<IRoomRecommendList> => {
  console.log('========== getRoomRecommendListApi 开始调用 ==========');
  console.log('请求路径: /house/nearbyHouses');
  console.log('调用时间:', new Date().toISOString());
  return httpClient.get<any>('/house/nearbyHouses').then((response) => {
    console.log('========== getRoomRecommendListApi 收到响应 ==========');
    console.log('响应类型:', typeof response);
    console.log('响应是否为数组:', Array.isArray(response));
    console.log('响应内容:', JSON.stringify(response));
    
    // 处理响应数据格式 { code, message, data }
    if (response && response.code === 200 && response.data) {
      console.log('响应格式: { code, data }，返回 data 字段');
      console.log('data 内容:', JSON.stringify(response.data));
      return response.data as IRoomRecommendList;
    }
    // 如果响应直接就是数组，直接返回
    if (Array.isArray(response)) {
      console.log('响应格式: 直接数组，返回数组');
      console.log('数组长度:', response.length);
      return response as IRoomRecommendList;
    }
    console.error('响应格式不匹配，响应:', JSON.stringify(response));
    const errorMsg = response?.message || '获取周边房源失败';
    throw new Error(errorMsg);
  }).catch((error) => {
    console.error('========== getRoomRecommendListApi 捕获错误 ==========');
    console.error('错误类型:', typeof error);
    console.error('错误对象:', error);
    if (error instanceof Error) {
      console.error('错误消息:', error.message);
      console.error('错误堆栈:', error.stack);
    }
    console.error('========== getRoomRecommendListApi 错误结束 ==========');
    throw error;
  });
}

