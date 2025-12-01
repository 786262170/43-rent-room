/**
 * 服务页面组件 - 租房相关服务
 */
import { getServiceInfoApi } from '../../api/service';
import { PADDING, BORDER_RADIUS } from '../../constants/size';
import { COLORS, FONT_SIZE, FONT_SIZE_L, FONT_SIZE_S, SPACING } from '../../constants/CommonConstants';

interface ServiceItem {
  id: number;
  title: string;
  description: string;
  icon?: string;
  type: 'rent' | 'consult' | 'legal' | 'maintenance' | 'other';
}

type ServiceType = 'rent' | 'consult' | 'legal' | 'maintenance' | 'other';

interface ServiceApiItem {
  id?: number;
  title?: string;
  name?: string;
  description?: string;
  desc?: string;
  icon?: string;
  type?: string;
}

@Component
export default struct Service {
  @State serviceList: ServiceItem[] = [];
  @State isLoading: boolean = false;
  @State errorMessage: string = '';

  aboutToAppear() {
    this.loadServices();
  }


  async loadServices() {
    try {
      this.isLoading = true;
      this.errorMessage = '';
      console.log('开始加载服务信息...');
      
      const response = await getServiceInfoApi();
      console.log('服务信息响应:', JSON.stringify(response));
      
      if (response && response.code === 200 && response.data) {
        const data = Array.isArray(response.data) ? response.data as ServiceApiItem[] : [];
        this.serviceList = data.map((item: ServiceApiItem, index: number): ServiceItem => ({
          id: item.id || index,
          title: item.title || item.name || '服务标题',
          description: item.description || item.desc || '服务描述',
          icon: item.icon,
          type: (item.type || 'other') as ServiceType
        }));
        console.log('服务信息加载成功，数量:', this.serviceList.length);
      } else {
        // 如果没有数据，使用默认服务列表
        this.serviceList = this.getDefaultServices();
      }
    } catch (error) {
      console.error('加载服务信息失败:', error);
      // 使用默认服务列表
      this.serviceList = this.getDefaultServices();
    } finally {
      this.isLoading = false;
    }
  }

  // 获取默认服务列表
  getDefaultServices(): ServiceItem[] {
    return [
      {
        id: 1,
        title: '房源推荐',
        description: '根据您的需求，为您推荐合适的房源',
        type: 'rent'
      },
      {
        id: 2,
        title: '租房咨询',
        description: '专业的租房顾问为您解答疑问',
        type: 'consult'
      },
      {
        id: 3,
        title: '合同审核',
        description: '专业律师帮您审核租房合同',
        type: 'legal'
      },
      {
        id: 4,
        title: '房屋维修',
        description: '提供房屋维修和保养服务',
        type: 'maintenance'
      },
      {
        id: 5,
        title: '搬家服务',
        description: '提供专业的搬家服务',
        type: 'other'
      },
      {
        id: 6,
        title: '房屋保险',
        description: '为您的房屋提供保险服务',
        type: 'other'
      }
    ];
  }

  // 获取服务图标
  getServiceIcon(type: string): Resource {
    // 根据服务类型返回不同的图标
    // 这里使用通用图标，实际项目中可以使用具体图标
    return $r('app.media.ic_location');
  }

  // 服务卡片
  @Builder
  ServiceCard(item: ServiceItem) {
    Row() {
      // 图标
      Stack() {
        if (item.icon) {
          Image(item.icon)
            .width(40)
            .height(40)
        } else {
          Image(this.getServiceIcon(item.type))
            .width(40)
            .height(40)
            .opacity(0.6)
        }
      }
      .width(60)
      .height(60)
      .backgroundColor(COLORS.LIGHT_GRAY)
      .borderRadius(BORDER_RADIUS)
      .alignContent(Alignment.Center)

      // 服务信息
      Column() {
        Text(item.title)
          .fontSize(FONT_SIZE_L)
          .fontColor(COLORS.TEXT_PRIMARY)
          .fontWeight(FontWeight.Medium)
          .margin({ bottom: SPACING.XS })

        Text(item.description)
          .fontSize(FONT_SIZE_S)
          .fontColor(COLORS.TEXT_SECONDARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: PADDING })
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding(PADDING)
    .backgroundColor(COLORS.WHITE)
    .borderRadius(BORDER_RADIUS)
    .margin({ bottom: SPACING.M })
    .onClick(() => {
      // 点击服务卡片，可以跳转到详情页或显示联系方式
      console.log('点击服务:', item.title);
    })
  }

  // 空状态
  @Builder
  EmptyState() {
    Column() {
      Image($r('app.media.ic_location'))
        .width(80)
        .height(80)
        .opacity(0.3)
      Text('暂无服务信息')
        .fontSize(FONT_SIZE)
        .fontColor(COLORS.TEXT_DISABLED)
        .margin({ top: SPACING.L })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('服务')
          .fontSize(FONT_SIZE_L)
          .fontColor(COLORS.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .height(56)
      .padding({ left: PADDING, right: PADDING })
      .backgroundColor(COLORS.WHITE)
      .justifyContent(FlexAlign.Start)
      .alignItems(VerticalAlign.Center)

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
        .layoutWeight(1)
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
              this.loadServices();
            })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.serviceList.length === 0) {
        // 空状态
        Column() {
          this.EmptyState()
        }
        .width('100%')
        .layoutWeight(1)
      } else {
        // 服务列表
        Scroll() {
          Column() {
            ForEach(this.serviceList, (item: ServiceItem) => {
              this.ServiceCard(item)
            }, (item: ServiceItem) => item.id.toString())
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
      this.loadServices();
    })
  }
}

