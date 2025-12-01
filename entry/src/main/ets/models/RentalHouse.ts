/**
 * 租房房源数据模型
 */
export interface RentalHouse {
  id: number;
  title: string;
  description: string;
  price: number;
  address: string;
  city: string;
  state: string;
  zipCode: string;
  bedrooms: number;
  bathrooms: number;
  area: number; // 面积（平方英尺）
  type: HouseType;
  images: string[]; // 图片URL数组
  amenities: string[]; // 设施列表
  availableDate: string; // 可入住日期
  latitude: number;
  longitude: number;
  contactInfo: ContactInfo;
  createdAt: string;
  updatedAt: string;
}

/**
 * 房源类型
 */
export enum HouseType {
  APARTMENT = 'apartment',
  HOUSE = 'house',
  CONDO = 'condo',
  STUDIO = 'studio',
  TOWNHOUSE = 'townhouse'
}

/**
 * 联系信息
 */
export interface ContactInfo {
  name: string;
  phone: string;
  email: string;
  preferredContact: 'phone' | 'email' | 'text';
}

/**
 * 搜索条件
 */
export interface SearchParams {
  city?: string;
  state?: string;
  minPrice?: number;
  maxPrice?: number;
  bedrooms?: number;
  bathrooms?: number;
  houseType?: HouseType;
  amenities?: string[];
  page?: number;
  pageSize?: number;
}

/**
 * 分页响应数据
 */
export interface PaginatedResponse<T> {
  data: T[];
  total: number;
  page: number;
  pageSize: number;
  totalPages: number;
}

/**
 * API 响应包装
 */
export interface ApiResponse<T> {
  code: number;
  message: string;
  data: T;
  success: boolean;
}