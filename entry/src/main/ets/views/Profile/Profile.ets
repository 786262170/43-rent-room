/**
 * 我的页面组件 - 用于TabContent中
 */
import { rentalService } from '../../services/RentalService';
import { RentalHouse } from '../../models/RentalHouse';
import router from '@ohos.router';
import { getImageUrl } from '../../utils/CommonUtils';
import { COLORS, FONT_SIZE, FONT_SIZE_L, SPACING } from '../../constants/CommonConstants';
import { PADDING, BORDER_RADIUS } from '../../constants/size';

interface BookingInfo {
  id: number;
  houseId: number;
  houseTitle: string;
  bookingDate: string;
  status: 'pending' | 'confirmed' | 'cancelled';
  createdAt: string;
}

@Component
export default struct Profile {
  @State selectedTab: number = 0;
  @State favoriteHouses: RentalHouse[] = [];
  @State bookingList: BookingInfo[] = [];
  @State isLoading: boolean = false;
  @State errorMessage: string = '';
  private userId: number = 1; // 假设用户ID为1

  aboutToAppear() {
    this.loadUserFavorites();
  }


  /**
   * 切换标签页时加载数据
   */
  onTabChange(index: number) {
    this.selectedTab = index;
    if (index === 0) {
      this.loadUserFavorites();
    } else {
      this.loadUserBookings();
    }
  }

  /**
   * 加载用户收藏
   */
  async loadUserFavorites() {
    try {
      this.isLoading = true;
      this.errorMessage = '';
      this.favoriteHouses = await rentalService.getUserFavorites(this.userId);
      // 如果返回空数组，不显示错误信息（可能是接口未实现）
      if (this.favoriteHouses.length === 0) {
        this.errorMessage = '';
      }
    } catch (error) {
      console.error('Failed to load favorites:', error);
      // 如果接口未实现，不显示错误信息
      this.favoriteHouses = [];
      this.errorMessage = '';
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 加载用户预约
   */
  async loadUserBookings() {
    try {
      this.isLoading = true;
      this.errorMessage = '';
      
      // 从本地存储获取token（需要实现token存储）
      const token = ''; // TODO: 从AppStorage或localStorage获取token
      
      const bookings = await rentalService.getUserViewings(token);

      // 转换预约数据格式
      this.bookingList = bookings.map((booking: Record<string, Object>): BookingInfo => ({
        id: booking.id as number,
        houseId: booking.houseId as number,
        houseTitle: (booking.houseTitle as string) || (booking.name as string) || '房源标题',
        bookingDate: (booking.date as string) || (booking.viewingDate as string) || '',
        status: ((booking.status as string) || 'pending') as 'pending' | 'confirmed' | 'cancelled',
        createdAt: (booking.createdAt as string) || (booking.date as string) || ''
      }));
    } catch (error) {
      console.error('Failed to load bookings:', error);
      this.errorMessage = '加载预约失败，请稍后重试';
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 取消收藏
   */
  async unfavoriteHouse(houseId: number) {
    try {
      await rentalService.unfavoriteHouse(houseId, this.userId);
      this.favoriteHouses = this.favoriteHouses.filter(house => house.id !== houseId);
    } catch (error) {
      console.error('Failed to unfavorite house:', error);
    }
  }

  /**
   * 跳转到房源详情
   */
  goToHouseDetail(houseId: number) {
    router.pushUrl({
      url: 'pages/HouseDetail',
      params: { houseId }
    }).catch((error: Error) => {
      console.error('Navigation failed:', error);
    });
  }

  /**
   * 取消预约
   */
  async cancelBooking(bookingId: number) {
    try {
      await rentalService.cancelViewing(bookingId);
      this.bookingList = this.bookingList.filter(booking => booking.id !== bookingId);
    } catch (error) {
      console.error('Failed to cancel booking:', error);
    }
  }

  build() {
    Column() {
      // 标签页
      Tabs({ barPosition: BarPosition.Start }) {
        TabContent() {
          this.buildFavoritesTab()
        }
        .tabBar('我的收藏')

        TabContent() {
          this.buildBookingsTab()
        }
        .tabBar('我的预约')
      }
      .onChange((index: number) => this.onTabChange(index))
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(COLORS.BACKGROUND)
    .onAppear(() => {
      if (this.selectedTab === 0) {
        this.loadUserFavorites();
      } else {
        this.loadUserBookings();
      }
    })
  }

  @Builder
  buildFavoritesTab() {
    if (this.isLoading) {
      this.buildLoadingView()
    } else if (this.errorMessage) {
      this.buildErrorView('收藏')
    } else if (this.favoriteHouses.length === 0) {
      this.buildEmptyView('收藏')
    } else {
      this.buildFavoritesList()
    }
  }

  @Builder
  buildBookingsTab() {
    if (this.isLoading) {
      this.buildLoadingView()
    } else if (this.errorMessage) {
      this.buildErrorView('预约')
    } else if (this.bookingList.length === 0) {
      this.buildEmptyView('预约')
    } else {
      this.buildBookingsList()
    }
  }

  @Builder
  buildLoadingView() {
    Column() {
      LoadingProgress()
        .width(40)
        .height(40)
        .color(COLORS.PRIMARY)

      Text('正在加载...')
        .fontSize(FONT_SIZE)
        .fontColor(COLORS.TEXT_SECONDARY)
        .margin({ top: SPACING.M })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildErrorView(type: string) {
    Column() {
      Text('😔')
        .fontSize(48)
        .margin({ bottom: SPACING.L })

      Text(`加载${type}失败`)
        .fontSize(FONT_SIZE)
        .fontColor(COLORS.TEXT_SECONDARY)
        .margin({ bottom: SPACING.L })

      Button('重新加载')
        .height(44)
        .width(120)
        .backgroundColor(COLORS.PRIMARY)
        .borderRadius(22)
        .onClick(() => {
          if (this.selectedTab === 0) {
            this.loadUserFavorites();
          } else {
            this.loadUserBookings();
          }
        })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildEmptyView(type: string) {
    Column() {
      Text('📋')
        .fontSize(48)
        .margin({ bottom: SPACING.L })

      Text(`暂无${type}内容`)
        .fontSize(FONT_SIZE)
        .fontColor(COLORS.TEXT_SECONDARY)
        .margin({ bottom: SPACING.XS })

      Text('快去探索心仪的房源吧')
        .fontSize(FONT_SIZE - 2)
        .fontColor(COLORS.TEXT_DISABLED)
        .margin({ bottom: SPACING.L })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildFavoritesList() {
    Scroll() {
      Column() {
        ForEach(this.favoriteHouses, (house: RentalHouse) => {
          this.buildFavoriteItem(house)
        }, (house: RentalHouse) => house.id.toString())
      }
      .width('100%')
      .padding({ left: PADDING, right: PADDING, top: PADDING })
    }
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  buildFavoriteItem(house: RentalHouse) {
    Row({ space: SPACING.M }) {
      // 房源图片
      Image(getImageUrl(house.images[0]))
        .width(100)
        .height(100)
        .borderRadius(BORDER_RADIUS)
        .objectFit(ImageFit.Cover)

      // 房源信息
      Column({ space: SPACING.S }) {
        Row() {
          Text(house.title)
            .fontSize(FONT_SIZE_L)
            .fontWeight(FontWeight.Medium)
            .fontColor(COLORS.TEXT_PRIMARY)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)

          Button({ type: ButtonType.Circle }) {
            Text('❤')
              .fontSize(20)
              .fontColor('#FF3B30')
          }
          .width(32)
          .height(32)
          .backgroundColor('#fff1f1f')
          .onClick(() => this.unfavoriteHouse(house.id))
        }
        .width('100%')

        Text(house.address)
          .fontSize(FONT_SIZE)
          .fontColor(COLORS.TEXT_SECONDARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row({ space: SPACING.M }) {
          Text(`$${house.price}/月`)
            .fontSize(FONT_SIZE_L)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF3B30')

          Text(`${house.bedrooms}室${house.bathrooms}卫`)
            .fontSize(FONT_SIZE - 2)
            .fontColor(COLORS.TEXT_SECONDARY)
            .backgroundColor(COLORS.LIGHT_GRAY)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(12)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(PADDING)
    .backgroundColor(COLORS.WHITE)
    .borderRadius(BORDER_RADIUS)
    .margin({ bottom: SPACING.M })
    .onClick(() => this.goToHouseDetail(house.id))
  }

  @Builder
  buildBookingsList() {
    Scroll() {
      Column() {
        ForEach(this.bookingList, (booking: BookingInfo) => {
          this.buildBookingItem(booking)
        }, (booking: BookingInfo) => booking.id.toString())
      }
      .width('100%')
      .padding({ left: PADDING, right: PADDING, top: PADDING })
    }
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  buildBookingItem(booking: BookingInfo) {
    Column({ space: SPACING.M }) {
      Row() {
        Text(booking.houseTitle)
          .fontSize(FONT_SIZE_L)
          .fontWeight(FontWeight.Medium)
          .fontColor(COLORS.TEXT_PRIMARY)
          .layoutWeight(1)

        this.buildStatusBadge(booking.status)
      }
      .width('100%')

      Row({ space: SPACING.S }) {
        Text('🕐')
          .fontSize(FONT_SIZE)
        Text(`预约时间：${booking.bookingDate}`)
          .fontSize(FONT_SIZE)
          .fontColor(COLORS.TEXT_SECONDARY)
      }

      Row({ space: SPACING.S }) {
        Text('📅')
          .fontSize(FONT_SIZE)
        Text(`创建时间：${booking.createdAt}`)
          .fontSize(FONT_SIZE)
          .fontColor(COLORS.TEXT_SECONDARY)
      }

      if (booking.status === 'pending') {
        Row({ space: SPACING.M }) {
          Button('查看房源')
            .height(36)
            .layoutWeight(1)
            .backgroundColor(COLORS.PRIMARY)
            .fontColor(COLORS.WHITE)
            .borderRadius(18)
            .onClick(() => this.goToHouseDetail(booking.houseId))

          Button('取消预约')
            .height(36)
            .layoutWeight(1)
            .backgroundColor(COLORS.LIGHT_GRAY)
            .fontColor(COLORS.TEXT_SECONDARY)
            .borderRadius(18)
            .onClick(() => this.cancelBooking(booking.id))
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(PADDING)
    .backgroundColor(COLORS.WHITE)
    .borderRadius(BORDER_RADIUS)
    .margin({ bottom: SPACING.M })
  }

  @Builder
  buildStatusBadge(status: 'pending' | 'confirmed' | 'cancelled') {
    if (status === 'pending') {
      Text('待确认')
        .fontSize(FONT_SIZE - 2)
        .fontColor('#FF9500')
        .backgroundColor('#FFF4E6')
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .borderRadius(12)
    } else if (status === 'confirmed') {
      Text('已确认')
        .fontSize(FONT_SIZE - 2)
        .fontColor('#34C759')
        .backgroundColor('#E6F7ED')
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .borderRadius(12)
    } else {
      Text('已取消')
        .fontSize(FONT_SIZE - 2)
        .fontColor(COLORS.TEXT_DISABLED)
        .backgroundColor(COLORS.LIGHT_GRAY)
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .borderRadius(12)
    }
  }
}

