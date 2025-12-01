/**
 * 通用常量定义
 */

// 边距
export const PADDING_XS = 8;
export const PADDING_S = 10;
export const PADDING = 16;
export const PADDING_L = 20;
export const PADDING_XL = 24;

// 圆角
export const BORDER_RADIUS_S = 8;
export const BORDER_RADIUS = 12;
export const BORDER_RADIUS_L = 16;
export const BORDER_RADIUS_XL = 20;
export const BORDER_RADIUS_FULL = 50;

// 字体大小
export const FONT_SIZE_XS = 10;
export const FONT_SIZE_S = 12;
export const FONT_SIZE = 14;
export const FONT_SIZE_L = 16;
export const FONT_SIZE_XL = 18;
export const FONT_SIZE_XXL = 20;
export const FONT_SIZE_XXXL = 24;

// 颜色
export const COLORS = {
  PRIMARY: '#007AFF',
  SUCCESS: '#34C759',
  WARNING: '#FF9500',
  ERROR: '#FF3B30',
  INFO: '#5AC8FA',
  TEXT_PRIMARY: '#333333',
  TEXT_SECONDARY: '#666666',
  TEXT_DISABLED: '#999999',
  BACKGROUND: '#F5F5F5',
  WHITE: '#FFFFFF',
  GRAY: '#F0F0F0',
  LIGHT_GRAY: '#E6E6E6',
  BORDER: '#E5E5E5',
  SHADOW: 'rgba(0, 0, 0, 0.1)'
};

// 间距
export const SPACING = {
  XS: 4,
  S: 8,
  M: 12,
  L: 16,
  XL: 20,
  XXL: 24
};

// 布局
export const LAYOUT = {
  HEADER_HEIGHT: 56,
  TAB_BAR_HEIGHT: 56,
  STATUS_BAR_HEIGHT: 24,
  BOTTOM_SAFE_HEIGHT: 34,
  CARD_MAX_WIDTH: 400,
  BUTTON_HEIGHT: 44,
  INPUT_HEIGHT: 44,
  LIST_ITEM_HEIGHT: 80
};

// 图标路径
export const ICONS = {
  HOME: 'app.media.tabbar_home',
  HOME_ACTIVE: 'app.media.tabbar_home_active',
  SEARCH: 'app.media.tabbar_search',
  SEARCH_ACTIVE: 'app.media.tabbar_search_active',
  ADD: 'app.media.tabbar_add',
  ADD_ACTIVE: 'app.media.tabbar_add_active',
  MESSAGE: 'app.media.tabbar_message',
  MESSAGE_ACTIVE: 'app.media.tabbar_message_active',
  PROFILE: 'app.media.tabbar_profile',
  PROFILE_ACTIVE: 'app.media.tabbar_profile_active',
  BACK: 'app.media.ic_back',
  MORE: 'app.media.ic_more',
  CLOSE: 'app.media.ic_close',
  CHECK: 'app.media.ic_check',
  LOCATION: 'app.media.ic_location',
  STAR: 'app.media.ic_star',
  HEART: 'app.media.ic_heart',
  FILTER: 'app.media.ic_filter'
};

// 页面路由名称
export const ROUTES = {
  INDEX: 'pages/Index',
  HOME: 'pages/Home',
  WISHLIST: 'pages/WishList',
  SERVICE: 'pages/Service',
  DISCOVER: 'pages/Discover',
  PROFILE: 'pages/Profile',
  ROOM_LIST: 'pages/RentRoomList',
  ROOM_DETAIL: 'pages/RoomDetail',
  LOGIN_PHONE: 'pages/LoginPhone',
  LOGIN_CODE: 'pages/LoginCode',
  APPOINTMENT: 'pages/Appointment',
  APPOINTMENT_LIST: 'pages/AppointmentList'
};

// 网络请求
// 注意：在 HarmonyOS 模拟器/真机上，不能使用 127.0.0.1 或 localhost
// 需要使用开发机器的实际 IP 地址
// 获取 IP 方法：
//   macOS/Linux: ifconfig | grep "inet " | grep -v 127.0.0.1
//   Windows: ipconfig (查找 IPv4 地址)
export const HTTP_CONFIG = {
  BASE_URL: 'http://192.168.200.140:6060', // 请根据实际情况修改为你的开发机器 IP
  TIMEOUT: 10000,
  MAX_RETRY: 3
};

// 本地存储键名
export const STORAGE_KEYS = {
  USER_TOKEN: 'user_token',
  USER_INFO: 'user_info',
  SEARCH_HISTORY: 'search_history',
  WISHLIST: 'wishlist',
  APP_SETTINGS: 'app_settings'
};

// 业务常量
export const BUSINESS = {
  MAX_IMAGES: 9,
  MAX_SEARCH_HISTORY: 10,
  DEBOUNCE_TIME: 300,
  PAGE_SIZE: 10,
  MAX_UPLOAD_SIZE: 5 * 1024 * 1024 // 5MB
};