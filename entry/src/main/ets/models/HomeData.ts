/**
 * 首页数据模型
 */

// 轮播图类型
export interface IBannerItem {
  "id": number
  "name": string
  "imageURL": string
}

export type IBannerList = IBannerItem[]

// 导航列表类型
export interface INavItem {
  "id": number
  "title": string
  "imageURL": string
}

export type INavList = INavItem[]

// 瓷片列表类型
export interface ITileItem {
  "id": number
  "imageURL": string
  "title": string
  "sub_title": string
}

export type ITileList = ITileItem[]

// 计划列表类型
export interface IPlanItem {
  "id": number
  "imageURL": string
}

export type IPlanList = IPlanItem[]

// 首页数据接口
export interface IHomeData {
  "bannerList": IBannerList
  "navList": INavList
  "tileList": ITileList
  "planList": IPlanList
  "adPicture": string
}

// Banner数据源类
export class BannerListDataSource implements IDataSource {
  bannerList: IBannerList = []

  constructor(bannerList: IBannerList) {
    this.bannerList = bannerList;
  }

  getData(index: number) {
    return this.bannerList[index];
  }

  totalCount() {
    return this.bannerList.length;
  }

  registerDataChangeListener() {
  }

  unregisterDataChangeListener() {
  }
}

