import { ROUTES, ICONS, COLORS, LAYOUT, SPACING, BORDER_RADIUS, FONT_SIZE, FONT_SIZE_S, FONT_SIZE_XXL } from '../constants/CommonConstants';
import { rvp } from '../utils/CommonUtils';
import router from '@ohos.router';
import Home from '../views/Home/Home';
import WishList from '../views/WishList/WishList';
import Service from '../views/Service/Service';
import Discover from '../views/Discover/Discover';
import Profile from '../views/Profile/Profile';

/**
 * 主页面框架 - 包含TabBar
 */
@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @StorageProp('windowTopHeight') windowTopHeight: number = 0;
  @StorageProp('windowBottomHeight') windowBottomHeight: number = 0;
  @StorageProp('currentBreakpoint') currentBreakpoint: string = 'sm';

  private tabsController: TabsController = new TabsController();

  aboutToAppear() {
    // 页面初始化
  }

  /**
   * TabBar构造器
   */
  @Builder
  TabBuilder(index: number, title: string, selectedIcon: Resource, normalIcon: Resource) {
    Column({ space: rvp(SPACING.XS) }) {
      Image(this.currentIndex === index ? selectedIcon : normalIcon)
        .width(rvp(24))
        .height(rvp(24))
        // PNG 图片不支持 fillColor，只有 SVG 支持
        // .fillColor(this.currentIndex === index ? COLORS.PRIMARY : COLORS.TEXT_DISABLED)

      Text(title)
        .fontSize(rvp(FONT_SIZE_S))
        .fontColor(this.currentIndex === index ? COLORS.PRIMARY : COLORS.TEXT_DISABLED)
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 首页
   */
  @Builder
  HomePage() {
    Home()
  }

  /**
   * 想看页面
   */
  @Builder
  WishListPage() {
    WishList()
  }

  /**
   * 服务页面
   */
  @Builder
  ServicePage() {
    Service()
  }

  /**
   * 发现页面
   */
  @Builder
  DiscoverPage() {
    Discover()
  }

  /**
   * 我的页面
   */
  @Builder
  ProfilePage() {
    Profile()
  }

  build() {
    Tabs({
      barPosition: BarPosition.End,
      controller: this.tabsController,
      index: this.currentIndex
    }) {
      TabContent() {
        this.HomePage()
      }
      .tabBar(this.TabBuilder(0, '首页', $r(ICONS.HOME_ACTIVE), $r(ICONS.HOME)))
      .backgroundColor(COLORS.BACKGROUND)

      TabContent() {
        this.WishListPage()
      }
      .tabBar(this.TabBuilder(1, '想看', $r(ICONS.SEARCH_ACTIVE), $r(ICONS.SEARCH)))
      .backgroundColor(COLORS.BACKGROUND)

      TabContent() {
        this.ServicePage()
      }
      .tabBar(this.TabBuilder(2, '服务', $r(ICONS.ADD_ACTIVE), $r(ICONS.ADD)))
      .backgroundColor(COLORS.BACKGROUND)

      TabContent() {
        this.DiscoverPage()
      }
      .tabBar(this.TabBuilder(3, '发现', $r(ICONS.MESSAGE_ACTIVE), $r(ICONS.MESSAGE)))
      .backgroundColor(COLORS.BACKGROUND)

      TabContent() {
        this.ProfilePage()
      }
      .tabBar(this.TabBuilder(4, '我的', $r(ICONS.PROFILE_ACTIVE), $r(ICONS.PROFILE)))
      .backgroundColor(COLORS.BACKGROUND)
    }
    .width('100%')
    .height('100%')
    .barHeight(rvp(LAYOUT.TAB_BAR_HEIGHT + this.windowBottomHeight))
    .animationDuration(300)
    .onChange((index: number) => {
      this.currentIndex = index;
    })
    .backgroundColor(COLORS.WHITE)
    .vertical(false)
  }
}