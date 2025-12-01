import { httpClient } from './http';
import {
  RentalHouse,
  SearchParams,
  PaginatedResponse,
  ApiResponse,
  ContactInfo,
  HouseType
} from '../models/RentalHouse';

/**
 * 租房服务类
 * 处理所有租房相关的 API 调用
 */
export class RentalService {
  private readonly apiPrefix = '/api';

  /**
   * 获取房源列表
   */
  async getHouseList(params: SearchParams = {}): Promise<PaginatedResponse<RentalHouse>> {
    const queryString = `page=${params.page || 1}&pageSize=${params.pageSize || 10}${params.city ? `&city=${params.city}` : ''}${params.state ? `&state=${params.state}` : '&state=CA'}${params.minPrice ? `&minPrice=${params.minPrice}` : ''}${params.maxPrice ? `&maxPrice=${params.maxPrice}` : ''}${params.bedrooms ? `&bedrooms=${params.bedrooms}` : ''}${params.bathrooms ? `&bathrooms=${params.bathrooms}` : ''}${params.houseType ? `&houseType=${params.houseType}` : ''}${params.amenities ? `&amenities=${params.amenities.join(',')}` : ''}`;

    try {
      const response = await httpClient.get<PaginatedResponse<RentalHouse>>(
        `${this.apiPrefix}/houses?${queryString}`
      );
      return response;
    } catch (error) {
      console.error('Failed to get house list:', error);
      throw error;
    }
  }

  /**
   * 获取房源详情
   */
  async getHouseDetail(id: string | number): Promise<RentalHouse> {
    try {
      // 使用接口文档中的路径 /house/detail?id=xxx
      const response = await httpClient.get<any>(
        '/house/detail',
        { id: String(id) }
      );
      // 处理响应数据格式 { code, message, data }
      if (response.code === 200 && response.data) {
        return response.data as RentalHouse;
      }
      throw new Error(response.message || '获取房源详情失败');
    } catch (error) {
      console.error(`Failed to get house detail for id ${id}:`, error);
      throw error;
    }
  }

  /**
   * 搜索房源
   */
  async searchHouses(params: {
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
  }): Promise<PaginatedResponse<RentalHouse>> {
    try {
      const response = await httpClient.get<any>(
        '/house/search',
        params as any
      );
      // 处理响应数据格式 { code, message, data }
      if (response.code === 200 && response.data) {
        return response.data as PaginatedResponse<RentalHouse>;
      }
      throw new Error(response.message || '搜索房源失败');
    } catch (error) {
      console.error('Failed to search houses:', error);
      throw error;
    }
  }

  /**
   * 获取热门房源
   */
  async getPopularHouses(limit: number = 10): Promise<RentalHouse[]> {
    try {
      const response = await httpClient.get<RentalHouse[]>(
        `${this.apiPrefix}/houses/popular?limit=${limit}`
      );
      return response;
    } catch (error) {
      console.error('Failed to get popular houses:', error);
      throw error;
    }
  }

  /**
   * 获取推荐房源（基于用户偏好）
   */
  async getRecommendedHouses(userId?: number): Promise<RentalHouse[]> {
    try {
      const query = userId ? `?userId=${userId}` : '';
      const response = await httpClient.get<RentalHouse[]>(
        `${this.apiPrefix}/houses/recommended${query}`
      );
      return response;
    } catch (error) {
      console.error('Failed to get recommended houses:', error);
      throw error;
    }
  }

  /**
   * 预约看房
   */
  async bookViewing(params: {
    name: string;
    date: string;
    houseId: string;
    phone: string;
    comment?: string;
  }, token: string): Promise<boolean> {
    try {
      const response = await httpClient.post<any>(
        '/auth/house/reservation',
        params,
        {
          headers: {
            'token': token
          }
        }
      );
      // 处理响应数据格式 { code, message, data }
      if (response.code === 200) {
        return true;
      }
      throw new Error(response.message || '预约失败');
    } catch (error) {
      console.error('Failed to book viewing:', error);
      throw error;
    }
  }

  /**
   * 获取用户预约列表
   */
  async getUserViewings(token: string): Promise<Record<string, Object>[]> {
    try {
      const response = await httpClient.get<any>(
        '/auth/house/history',
        {},
        {
          headers: {
            'token': token
          }
        }
      );
      // 处理响应数据格式 { code, message, data }
      if (response.code === 200 && response.data) {
        return response.data as Record<string, Object>[];
      }
      throw new Error(response.message || '获取预约记录失败');
    } catch (error) {
      console.error('Failed to get user viewings:', error);
      throw error;
    }
  }

  /**
   * 取消预约（接口文档中未提供，保留原方法但可能需要调整）
   */
  async cancelViewing(viewingId: number): Promise<boolean> {
    try {
      // 注意：接口文档中未提供取消预约的接口
      // 如果需要实现，可能需要联系后端添加接口
      console.warn('Cancel viewing API not found in documentation');
      return false;
    } catch (error) {
      console.error('Failed to cancel viewing:', error);
      throw error;
    }
  }

  /**
   * 收藏房源
   * 注意：接口文档中未提供收藏相关接口，如果接口不存在（404），返回false
   */
  async favoriteHouse(houseId: number, userId: number): Promise<boolean> {
    try {
      await httpClient.post(`${this.apiPrefix}/users/${userId}/favorites`, {
        houseId
      });
      return true;
    } catch (error) {
      // 如果接口不存在（404），返回false而不是抛出错误
      const errorObj = error as Record<string, Object>;
      const responseStatus = (errorObj.response as Record<string, Object>)?.status as number;
      const errorCode = errorObj.code as number;
      
      if (responseStatus === 404 || errorCode === 404) {
        console.warn('收藏接口未实现，操作失败');
        return false;
      }
      console.error('Failed to favorite house:', error);
      return false;
    }
  }

  /**
   * 取消收藏
   * 注意：接口文档中未提供收藏相关接口，如果接口不存在（404），返回false
   */
  async unfavoriteHouse(houseId: number, userId: number): Promise<boolean> {
    try {
      await httpClient.delete(`${this.apiPrefix}/users/${userId}/favorites/${houseId}`);
      return true;
    } catch (error) {
      // 如果接口不存在（404），返回false而不是抛出错误
      const errorObj = error as Record<string, Object>;
      const responseStatus = (errorObj.response as Record<string, Object>)?.status as number;
      const errorCode = errorObj.code as number;
      
      if (responseStatus === 404 || errorCode === 404) {
        console.warn('收藏接口未实现，操作失败');
        return false;
      }
      console.error('Failed to unfavorite house:', error);
      return false;
    }
  }

  /**
   * 获取用户收藏列表
   * 注意：接口文档中未提供收藏相关接口，如果接口不存在（404），返回空数组
   */
  async getUserFavorites(userId: number): Promise<RentalHouse[]> {
    try {
      const response = await httpClient.get<RentalHouse[]>(
        `${this.apiPrefix}/users/${userId}/favorites`
      );
      return response;
    } catch (error) {
      // 如果接口不存在（404），返回空数组而不是抛出错误
      const errorObj = error as Record<string, Object>;
      const responseStatus = (errorObj.response as Record<string, Object>)?.status as number;
      const errorCode = errorObj.code as number;
      
      if (responseStatus === 404 || errorCode === 404) {
        console.warn('收藏接口未实现，返回空列表');
        return [];
      }
      console.error('Failed to get user favorites:', error);
      // 其他错误也返回空数组，避免页面崩溃
      return [];
    }
  }

  /**
   * 获取房源类型列表
   */
  getHouseTypes(): HouseType[] {
    return Object.values(HouseType);
  }

  /**
   * 获取热门城市列表
   */
  async getPopularCities(): Promise<string[]> {
    try {
      const response = await httpClient.get<string[]>(
        `${this.apiPrefix}/cities/popular`
      );
      return response;
    } catch (error) {
      console.error('Failed to get popular cities:', error);
      // 返回默认硅谷城市列表
      return [
        'San Francisco', 'San Jose', 'Palo Alto',
        'Mountain View', 'Sunnyvale', 'Santa Clara',
        'Redwood City', 'Menlo Park', 'Cupertino'
      ];
    }
  }

  /**
   * 上传房源图片（暂不实现，需要使用 HarmonyOS 原生 API）
   */
  async uploadHouseImage(houseId: number, imageUri: string): Promise<string> {
    try {
      // HarmonyOS 中需要使用原生文件上传功能
      console.log('Upload image for house:', houseId, 'image:', imageUri);
      // TODO: 实现原生图片上传功能
      throw new Error('Image upload not implemented in HarmonyOS yet');
    } catch (error) {
      console.error('Failed to upload house image:', error);
      throw error;
    }
  }
}

// 导出单例实例
export const rentalService = new RentalService();