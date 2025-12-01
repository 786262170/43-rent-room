import { rentalService } from '../services/RentalService';
import { RentalHouse } from '../models/RentalHouse';
import router from '@ohos.router';
import { getImageUrl } from '../utils/CommonUtils';

interface BookingInfo {
  id: number;
  houseId: number;
  houseTitle: string;
  bookingDate: string;
  status: 'pending' | 'confirmed' | 'cancelled';
  createdAt: string;
}

interface StatusConfig {
  text: string;
  color: string;
  bgColor: string;
}

@Entry
@Component
struct UserProfile {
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
      // 顶部标题栏
      this.buildHeader()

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
    .backgroundColor('#f5f5f5')
  }

  @Builder
  buildHeader() {
    Row() {
      Button({ type: ButtonType.Circle }) {
        Image($r('sys.media.ohos_ic_public_arrow_left'))
          .width(20)
          .height(20)
          .fillColor('#333')
      }
      .width(40)
      .height(40)
      .backgroundColor('transparent')
      .onClick(() => router.back())

      Text('个人中心')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333')
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor('#fff')
    .justifyContent(FlexAlign.SpaceBetween)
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
        .color('#007AFF')

      Text('正在加载...')
        .fontSize(16)
        .fontColor('#666')
        .margin({ top: 12 })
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
        .margin({ bottom: 16 })

      Text(`加载${type}失败`)
        .fontSize(16)
        .fontColor('#666')
        .margin({ bottom: 20 })

      Button('重新加载')
        .height(44)
        .width(120)
        .backgroundColor('#007AFF')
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
        .margin({ bottom: 16 })

      Text(`暂无${type}内容`)
        .fontSize(16)
        .fontColor('#666')
        .margin({ bottom: 8 })

      Text('快去探索心仪的房源吧')
        .fontSize(14)
        .fontColor('#999')
        .margin({ bottom: 20 })

      Button('去逛逛')
        .height(44)
        .width(120)
        .backgroundColor('#007AFF')
        .borderRadius(22)
        .onClick(() => {
          router.pushUrl({ url: 'pages/Index' }).catch((error: Error) => {
            console.error('Navigation failed:', error);
          });
        })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildFavoritesList() {
    List({ space: 12 }) {
      ForEach(this.favoriteHouses, (house: RentalHouse) => {
        ListItem() {
          this.buildFavoriteItem(house)
        }
      })
    }
    .width('100%')
    .layoutWeight(1)
    .padding({ left: 16, right: 16, top: 16 })
  }

  @Builder
  buildFavoriteItem(house: RentalHouse) {
    Row({ space: 12 }) {
      // 房源图片
      Image(getImageUrl(house.images[0]))
        .width(100)
        .height(100)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
        .alt('房源图片')

      // 房源信息
      Column({ space: 8 }) {
        Row() {
          Text(house.title)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333')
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
          .fontSize(14)
          .fontColor('#666')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row({ space: 12 }) {
          Text(`$${house.price}/月`)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF3B30')

          Text(`${house.bedrooms}室${house.bathrooms}卫`)
            .fontSize(12)
            .fontColor('#666')
            .backgroundColor('#f0f0f0')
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
    .padding(16)
    .backgroundColor('#fff')
    .borderRadius(12)
    .shadow({ radius: 4, color: '#00000010', offsetY: 2 })
    .onClick(() => this.goToHouseDetail(house.id))
  }

  @Builder
  buildBookingsList() {
    List({ space: 12 }) {
      ForEach(this.bookingList, (booking: BookingInfo) => {
        ListItem() {
          this.buildBookingItem(booking)
        }
      })
    }
    .width('100%')
    .layoutWeight(1)
    .padding({ left: 16, right: 16, top: 16 })
  }

  @Builder
  buildBookingItem(booking: BookingInfo) {
    Column({ space: 12 }) {
      Row() {
        Text(booking.houseTitle)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333')
          .layoutWeight(1)

        this.buildStatusBadge(booking.status as 'pending' | 'confirmed' | 'cancelled')
      }
      .width('100%')

      Row({ space: 8 }) {
        Text('🕐')
          .fontSize(16)
          .fontColor('#666')

        Text(`预约时间：${booking.bookingDate}`)
          .fontSize(14)
          .fontColor('#666')
      }

      Row({ space: 8 }) {
        Text('📅')
          .fontSize(16)
          .fontColor('#666')

        Text(`创建时间：${booking.createdAt}`)
          .fontSize(14)
          .fontColor('#666')
      }

      if (booking.status === 'pending') {
        Row({ space: 12 }) {
          Button('查看房源')
            .height(36)
            .layoutWeight(1)
            .backgroundColor('#007AFF')
            .fontColor('#fff')
            .borderRadius(18)
            .onClick(() => this.goToHouseDetail(booking.houseId))

          Button('取消预约')
            .height(36)
            .layoutWeight(1)
            .backgroundColor('#f0f0f0')
            .fontColor('#666')
            .borderRadius(18)
            .onClick(() => this.cancelBooking(booking.id))
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#fff')
    .borderRadius(12)
    .shadow({ radius: 4, color: '#00000010', offsetY: 2 })
  }

  @Builder
  buildStatusBadge(status: 'pending' | 'confirmed' | 'cancelled') {
    if (status === 'pending') {
      Text('待确认')
        .fontSize(12)
        .fontColor('#FF9500')
        .backgroundColor('#FFF4E6')
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .borderRadius(12)
    } else if (status === 'confirmed') {
      Text('已确认')
        .fontSize(12)
        .fontColor('#34C759')
        .backgroundColor('#E6F7ED')
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .borderRadius(12)
    } else {
      Text('已取消')
        .fontSize(12)
        .fontColor('#999999')
        .backgroundColor('#F5F5F5')
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .borderRadius(12)
    }
  }

  }