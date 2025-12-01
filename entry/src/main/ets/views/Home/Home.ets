/**
 * 首页组件
 */
import SwiperLayout from './SwiperLayout';
import SearchBar from './SearchBar';
import NavList from './NavList';
import TileList from './TileList';
import PlanList from './PlanList';
import Ad from './Ad';
import RoomRecommend from './RoomRecommend';

import { getHomeDataApi } from '../../api/home';
import { BannerListDataSource, INavList, IPlanList, ITileList } from '../../models/HomeData';
import { PADDING } from '../../constants/size';

@Component
export default struct Home {
  // 首页数据
  @State bannerList: BannerListDataSource = new BannerListDataSource([]);
  @State navList: INavList = [];
  @State tileList: ITileList = [];
  @State planList: IPlanList = [];
  @State adPicture: string = '';
  scrollY: number = 0;
  @State bgColor: string = 'rgba(255, 255, 255, 0)'
  @State fontColor: string = 'rgb(255, 255, 255)'

  // 组件生命周期
  aboutToAppear() {
    this.getHomeData()
  }

  async getHomeData() {
    try {
      console.log('开始获取首页数据...');
      const homeData = await getHomeDataApi()
      console.log('获取首页数据成功:', JSON.stringify(homeData));
      this.bannerList = new BannerListDataSource(homeData.bannerList || []);
      this.navList = homeData.navList || [];
      this.tileList = homeData.tileList || [];
      this.planList = homeData.planList || [];
      this.adPicture = homeData.adPicture || '';
      console.log('首页数据已更新，banner数量:', this.bannerList.bannerList.length, 'nav数量:', this.navList.length);
    } catch (error) {
      console.error('获取首页数据失败:', error);
      console.error('错误详情:', JSON.stringify(error));
    }
  }

  // 处理滚动
  handleScroll = (xOffset: number, yOffset: number) => {
    this.scrollY += yOffset;
    if (this.scrollY < 0) {
      this.scrollY = 0;
    }
    this.calcColor()
  }
  // 计算颜色
  calcColor = () => {
    // 滚动计算的 scrollY 的值到达顶部可能不是 0，给点误差
    if (this.scrollY > 10) {
      this.bgColor = 'rgba(255, 255, 255, 1)'
      this.fontColor = 'rgb(0, 0, 0)'
    } else {
      this.bgColor = 'rgba(255, 255, 255, 0)'
      this.fontColor = 'rgb(255, 255, 255)'
    }
  }

  build() {
    Stack() {
      Scroll() {
        Column() {
          SwiperLayout({ bannerList: this.bannerList.bannerList })

          Column() {
            NavList({ navList: this.navList })
            TileList({ tileList: this.tileList })
            PlanList({ planList: this.planList })
            Ad({ adPicture: this.adPicture })
          }.padding({ left: PADDING, right: PADDING })

          RoomRecommend()
        }
        .justifyContent(FlexAlign.Start)
      }
      .height('100%')
      .align(Alignment.TopStart)
      .scrollBar(BarState.Off)
      .onDidScroll(this.handleScroll)

      SearchBar({ bgColor: this.bgColor, fontColor: this.fontColor })
    }
    .height('100%')
    .alignContent(Alignment.TopStart)
  }
}

