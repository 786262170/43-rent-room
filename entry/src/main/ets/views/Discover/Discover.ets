/**
 * 发现页面组件 - 租房资讯和攻略
 */
import { getDiscoverInfoApi } from '../../api/service';
import { getImageUrl } from '../../utils/CommonUtils';
import { PADDING, BORDER_RADIUS } from '../../constants/size';
import { COLORS, FONT_SIZE, FONT_SIZE_L, FONT_SIZE_S, SPACING } from '../../constants/CommonConstants';

interface DiscoverItem {
  id: number;
  title: string;
  content: string;
  image?: string;
  author?: string;
  publishTime?: string;
  type: 'guide' | 'news' | 'tips' | 'other';
  viewCount?: number;
}

type DiscoverType = 'guide' | 'news' | 'tips' | 'other';

interface DiscoverApiItem {
  id?: number;
  title?: string;
  name?: string;
  content?: string;
  description?: string;
  desc?: string;
  image?: string;
  imageUrl?: string;
  image_url?: string;
  author?: string;
  publishTime?: string;
  publish_time?: string;
  time?: string;
  type?: string;
  viewCount?: number;
  view_count?: number;
}

@Component
export default struct Discover {
  @State discoverList: DiscoverItem[] = [];
  @State isLoading: boolean = false;
  @State errorMessage: string = '';

  aboutToAppear() {
    this.loadDiscover();
  }


  async loadDiscover() {
    try {
      this.isLoading = true;
      this.errorMessage = '';
      console.log('开始加载发现页信息...');
      
      const response = await getDiscoverInfoApi();
      console.log('发现页信息响应:', JSON.stringify(response));
      
      if (response && response.code === 200 && response.data) {
        const data = Array.isArray(response.data) ? response.data as DiscoverApiItem[] : [];
        this.discoverList = data.map((item: DiscoverApiItem, index: number): DiscoverItem => ({
          id: item.id || index,
          title: item.title || item.name || '标题',
          content: item.content || item.description || item.desc || '内容描述',
          image: item.image || item.imageUrl || item.image_url,
          author: item.author || '小编',
          publishTime: item.publishTime || item.publish_time || item.time || '',
          type: (item.type || 'other') as DiscoverType,
          viewCount: item.viewCount || item.view_count || 0
        }));
        console.log('发现页信息加载成功，数量:', this.discoverList.length);
      } else {
        // 如果没有数据，使用默认内容
        this.discoverList = this.getDefaultDiscover();
      }
    } catch (error) {
      console.error('加载发现页信息失败:', error);
      // 使用默认内容
      this.discoverList = this.getDefaultDiscover();
    } finally {
      this.isLoading = false;
    }
  }

  // 获取默认发现内容
  getDefaultDiscover(): DiscoverItem[] {
    return [
      {
        id: 1,
        title: '硅谷租房攻略：如何找到心仪的房子',
        content: '在硅谷租房需要注意哪些事项？如何选择合适的区域？本文为你详细解答...',
        type: 'guide',
        author: '租房助手',
        publishTime: '2024-12-01',
        viewCount: 1234
      },
      {
        id: 2,
        title: '2024年硅谷租房市场趋势分析',
        content: '了解最新的租房市场动态，掌握租金变化趋势，为你的租房决策提供参考...',
        type: 'news',
        author: '市场分析师',
        publishTime: '2024-11-28',
        viewCount: 2567
      },
      {
        id: 3,
        title: '租房避坑指南：这些陷阱要小心',
        content: '租房过程中常见的陷阱和注意事项，帮你避免不必要的损失...',
        type: 'tips',
        author: '租房助手',
        publishTime: '2024-11-25',
        viewCount: 3456
      },
      {
        id: 4,
        title: '硅谷各区域租房价格对比',
        content: '对比硅谷不同区域的租房价格，帮你找到性价比最高的房源...',
        type: 'guide',
        author: '数据分析师',
        publishTime: '2024-11-20',
        viewCount: 1890
      },
      {
        id: 5,
        title: '租房合同注意事项',
        content: '签订租房合同时需要注意哪些条款？如何保护自己的权益？',
        type: 'tips',
        author: '法律顾问',
        publishTime: '2024-11-15',
        viewCount: 2100
      }
    ];
  }

  // 格式化时间
  formatTime(timeStr: string): string {
    if (!timeStr) return '';
    try {
      const date = new Date(timeStr);
      const month = date.getMonth() + 1;
      const day = date.getDate();
      return `${month}-${day}`;
    } catch {
      return timeStr;
    }
  }

  // 格式化浏览量
  formatViewCount(count: number): string {
    if (count >= 1000) {
      return `${(count / 1000).toFixed(1)}k`;
    }
    return count.toString();
  }

  // 发现卡片
  @Builder
  DiscoverCard(item: DiscoverItem) {
    Column() {
      // 图片
      if (item.image) {
        Stack() {
          Image(getImageUrl(item.image))
            .width('100%')
            .height(180)
            .objectFit(ImageFit.Cover)
            .borderRadius({
              topLeft: BORDER_RADIUS,
              topRight: BORDER_RADIUS
            })
        }
        .width('100%')
        .height(180)
      } else {
        Stack() {
          Column()
            .width('100%')
            .height(180)
            .backgroundColor(COLORS.LIGHT_GRAY)
        }
        .width('100%')
        .height(180)
        .borderRadius({
          topLeft: BORDER_RADIUS,
          topRight: BORDER_RADIUS
        })
      }

      // 内容
      Column() {
        Text(item.title)
          .fontSize(FONT_SIZE_L)
          .fontColor(COLORS.TEXT_PRIMARY)
          .fontWeight(FontWeight.Medium)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ bottom: SPACING.S })

        Text(item.content)
          .fontSize(FONT_SIZE_S)
          .fontColor(COLORS.TEXT_SECONDARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ bottom: SPACING.M })

        // 底部信息
        Row() {
          Text(item.author || '小编')
            .fontSize(FONT_SIZE_S)
            .fontColor(COLORS.TEXT_DISABLED)

          Blank()

          if (item.publishTime) {
            Text(this.formatTime(item.publishTime))
              .fontSize(FONT_SIZE_S)
              .fontColor(COLORS.TEXT_DISABLED)
              .margin({ right: SPACING.M })
          }

          if (item.viewCount !== undefined) {
            Row({ space: 4 }) {
              Text('👁')
                .fontSize(FONT_SIZE_S)
              Text(this.formatViewCount(item.viewCount))
                .fontSize(FONT_SIZE_S)
                .fontColor(COLORS.TEXT_DISABLED)
            }
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .padding(PADDING)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .backgroundColor(COLORS.WHITE)
    .borderRadius(BORDER_RADIUS)
    .margin({ bottom: SPACING.M })
    .onClick(() => {
      // 点击卡片，可以跳转到详情页
      console.log('点击发现:', item.title);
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
      Text('暂无内容')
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
        Text('发现')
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
              this.loadDiscover();
            })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.discoverList.length === 0) {
        // 空状态
        Column() {
          this.EmptyState()
        }
        .width('100%')
        .layoutWeight(1)
      } else {
        // 发现列表
        Scroll() {
          Column() {
            ForEach(this.discoverList, (item: DiscoverItem) => {
              this.DiscoverCard(item)
            }, (item: DiscoverItem) => item.id.toString())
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
      this.loadDiscover();
    })
  }
}

