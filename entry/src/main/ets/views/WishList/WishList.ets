/**
 * 想看页面组件 - 预约看房列表
 */
import { getReservationHistoryApi } from '../../api/reservation';
import { getHouseDetailApi } from '../../api/house';
import { getImageUrl } from '../../utils/CommonUtils';
import { PADDING, BORDER_RADIUS } from '../../constants/size';
import { COLORS, FONT_SIZE, FONT_SIZE_S, SPACING } from '../../constants/CommonConstants';
import router from '@ohos.router';

interface ReservationItem {
  id: number;
  houseId: string;
  houseTitle: string;
  housePicture?: string;
  date: string;
  status: 'pending' | 'confirmed' | 'cancelled';
  address?: string;
  rentPrice?: string;
}

interface StatusConfig {
  text: string;
  color: string;
  bgColor: string;
}

interface ReservationApiItem {
  id?: number;
  houseId?: string;
  house_id?: string;
  houseTitle?: string;
  house_title?: string;
  name?: string;
  housePicture?: string;
  house_picture?: string;
  picture?: string;
  date?: string;
  viewingDate?: string;
  viewing_date?: string;
  status?: string;
  address?: string;
  rentPrice?: string;
  rent_price?: string;
}

@Component
export default struct WishList {
  @State reservationList: ReservationItem[] = [];
  @State isLoading: boolean = false;
  @State errorMessage: string = '';

  aboutToAppear() {
    this.loadReservations();
  }


  async loadReservations() {
    try {
      this.isLoading = true;
      this.errorMessage = '';
      console.log('开始加载预约记录...');
      
      // TODO: 从存储中获取token
      const token = '';
      
      const response = await getReservationHistoryApi(token);
      console.log('预约记录响应:', JSON.stringify(response));
      
      if (response && response.code === 200 && response.data) {
        const data = Array.isArray(response.data) ? response.data as ReservationApiItem[] : [];
        this.reservationList = data.map((item: ReservationApiItem): ReservationItem => ({
          id: item.id || 0,
          houseId: item.houseId || item.house_id || '',
          houseTitle: item.houseTitle || item.house_title || item.name || '房源标题',
          housePicture: item.housePicture || item.house_picture || item.picture,
          date: item.date || item.viewingDate || item.viewing_date || '',
          status: (item.status || 'pending') as 'pending' | 'confirmed' | 'cancelled',
          address: item.address || '',
          rentPrice: item.rentPrice || item.rent_price || ''
        }));
        console.log('预约记录加载成功，数量:', this.reservationList.length);
      } else {
        // 如果没有数据，显示空状态
        this.reservationList = [];
      }
    } catch (error) {
      console.error('加载预约记录失败:', error);
      this.errorMessage = '加载预约记录失败，请稍后重试';
      this.reservationList = [];
    } finally {
      this.isLoading = false;
    }
  }

  // 获取状态配置
  getStatusConfig(status: string): StatusConfig {
    switch (status) {
      case 'confirmed':
        return { text: '已确认', color: '#34C759', bgColor: '#E8F5E9' };
      case 'cancelled':
        return { text: '已取消', color: '#999999', bgColor: '#F5F5F5' };
      default:
        return { text: '待确认', color: '#FF9500', bgColor: '#FFF3E0' };
    }
  }

  // 格式化日期
  formatDate(dateStr: string): string {
    if (!dateStr) return '';
    try {
      const date = new Date(dateStr);
      const month = date.getMonth() + 1;
      const day = date.getDate();
      return `${month}月${day}日`;
    } catch {
      return dateStr;
    }
  }

  // 跳转到房源详情
  navigateToDetail(houseId: string) {
    router.pushUrl({
      url: 'pages/HouseDetail',
      params: {
        id: houseId
      }
    });
  }

  // 空状态
  @Builder
  EmptyState() {
    Column() {
      Image($r('app.media.ic_location'))
        .width(80)
        .height(80)
        .opacity(0.3)
      Text('暂无预约记录')
        .fontSize(FONT_SIZE)
        .fontColor(COLORS.TEXT_DISABLED)
        .margin({ top: SPACING.L })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  // 预约卡片
  @Builder
  ReservationCard(item: ReservationItem) {
    Row() {
      // 房源图片
      Stack() {
        if (item.housePicture) {
          Image(getImageUrl(item.housePicture))
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Cover)
            .borderRadius(BORDER_RADIUS)
        } else {
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor(COLORS.LIGHT_GRAY)
            .borderRadius(BORDER_RADIUS)
        }
      }
      .width(120)
      .height(90)
      .borderRadius(BORDER_RADIUS)

      // 房源信息
      Column() {
        Text(item.houseTitle)
          .fontSize(FONT_SIZE)
          .fontColor(COLORS.TEXT_PRIMARY)
          .fontWeight(FontWeight.Medium)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ bottom: SPACING.XS })

        if (item.address) {
          Text(item.address)
            .fontSize(FONT_SIZE_S)
            .fontColor(COLORS.TEXT_SECONDARY)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ bottom: SPACING.XS })
        }

        Row() {
          Text('看房时间：')
            .fontSize(FONT_SIZE_S)
            .fontColor(COLORS.TEXT_SECONDARY)
          Text(this.formatDate(item.date))
            .fontSize(FONT_SIZE_S)
            .fontColor(COLORS.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium)
        }
        .width('100%')
        .margin({ top: SPACING.S })

        Row() {
          Text(this.getStatusConfig(item.status).text)
            .fontSize(FONT_SIZE_S)
            .fontColor(this.getStatusConfig(item.status).color)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor(this.getStatusConfig(item.status).bgColor)
            .borderRadius(4)
        }
        .width('100%')
        .margin({ top: SPACING.XS })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: PADDING })
      .height('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding(PADDING)
    .backgroundColor(COLORS.WHITE)
    .borderRadius(BORDER_RADIUS)
    .margin({ bottom: SPACING.M })
    .onClick(() => {
      this.navigateToDetail(item.houseId);
    })
  }

  build() {
    Column() {
      if (this.isLoading) {
        // 加载状态
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color(COLORS.PRIMARY)
          Text('加载中...')
            .fontSize(FONT_SIZE_S)
            .fontColor(COLORS.TEXT_SECONDARY)
            .margin({ top: SPACING.M })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else if (this.errorMessage) {
        // 错误状态
        Column() {
          Text(this.errorMessage)
            .fontSize(FONT_SIZE)
            .fontColor(COLORS.ERROR)
            .margin({ bottom: SPACING.M })
          Button('重试')
            .type(ButtonType.Normal)
            .onClick(() => {
              this.loadReservations();
            })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else if (this.reservationList.length === 0) {
        // 空状态
        this.EmptyState()
      } else {
        // 预约列表
        Scroll() {
          Column() {
            ForEach(this.reservationList, (item: ReservationItem) => {
              this.ReservationCard(item)
            }, (item: ReservationItem) => item.id.toString())
          }
          .width('100%')
          .padding({ left: PADDING, right: PADDING, top: PADDING })
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(COLORS.BACKGROUND)
    .onAppear(() => {
      // 页面显示时刷新数据
      this.loadReservations();
    })
  }
}

