/**
 * 房源推荐组件
 */
import { IRoomRecommendItem, ITagItem, RoomRecommendDataSource } from '../../models/RoomRecommendDataSource'
import { getRoomRecommendListApi } from '../../api/home'
import { getImageUrl } from '../../utils/CommonUtils'

import { BORDER_RADIUS, PADDING } from '../../constants/size'

@Component
export default struct RoomRecommend {
  // 获取推荐房源列表
  @State roomRecommendDataSource: RoomRecommendDataSource = new RoomRecommendDataSource([])
  @State isDataLoaded: boolean = false

  aboutToAppear() {
    console.log('RoomRecommend aboutToAppear 被调用');
    this.getRoomRecommendList();
  }

  async getRoomRecommendList() {
    try {
      console.log('========== 开始获取房源推荐列表 ==========');
      console.log('调用 getRoomRecommendListApi...');
      const roomRecommendList = await getRoomRecommendListApi();
      console.log('获取房源推荐列表成功:', JSON.stringify(roomRecommendList));
      console.log('数据长度:', roomRecommendList?.length || 0);
      this.roomRecommendDataSource = new RoomRecommendDataSource(roomRecommendList || [])
      this.isDataLoaded = true;
      console.log('数据源已更新，列表长度:', this.roomRecommendDataSource.roomRecommendList.length);
      console.log('========== 获取房源推荐列表完成 ==========');
    } catch (error) {
      console.error('========== 获取房源推荐列表失败 ==========');
      console.error('错误类型:', typeof error);
      console.error('错误对象:', error);
      console.error('错误详情:', JSON.stringify(error));
      if (error instanceof Error) {
        console.error('错误消息:', error.message);
        console.error('错误堆栈:', error.stack);
      }
      console.error('========== 错误信息结束 ==========');
    }
  }

  // 头部导航
  @Builder
  RoomNav() {
    Row() {
      Text() {
        Span('周边房源')
        Span('推荐').fontColor($r('app.color.primary'))
      }.fontSize(18)

      Row({ space: 6 }) {
        Text('更多推荐').fontColor($r('app.color.gray_second')).fontSize(12)
        Image($r('app.media.arrow_right'))
          .width(8)
          .height(8)
      }
    }
    .width('100%')
    .height(67)
    .justifyContent(FlexAlign.SpaceBetween)
    .backgroundColor($r('app.color.white'))
    .padding({ left: PADDING, right: PADDING, top: 23 })
  }

  // 房源列表
  @Builder
  RoomList() {
    if (this.roomRecommendDataSource.roomRecommendList.length) {
      Grid() {
        LazyForEach(this.roomRecommendDataSource, (room: IRoomRecommendItem) => {
          GridItem() {
            Stack({ alignContent: Alignment.TopStart }) {
              Column() {
                Image(getImageUrl(room.housePicture)).width('100%').height(120).objectFit(ImageFit.Fill).borderRadius({
                  topLeft: BORDER_RADIUS,
                  topRight: BORDER_RADIUS
                })
                Column() {
                  Row() {
                    Text() {
                      Span(room.rentPriceListing).fontSize(16).fontColor('#E03810')
                      Span(room.rentPriceUnit).fontSize(14).fontColor('#E03810')
                    }.height(22)

                    Text(room.rentArea + '㎡').fontSize(12).fontColor($r('app.color.gray'))
                  }.width('100%').justifyContent(FlexAlign.SpaceBetween)

                  Text(room.houseTitle)
                    .fontSize(14)
                    .margin({ top: 1 })
                    .height(19)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Row({ space: 6 }) {
                    ForEach(room.tags.slice(0, 2), (tag: ITagItem, index) => {
                      Text(tag.name)
                        .padding({
                          top: 1,
                          bottom: 1,
                          left: 6,
                          right: 6
                        })
                        .fontColor(index === 0 ? $r('app.color.white') : '#B3B3B3')
                        .backgroundColor(index === 0 ? $r('app.color.primary') : $r('app.color.bg_gray'))
                        .fontSize(12)
                    }, (tag: ITagItem) => tag.name)
                  }.width('100%').margin({ top: 9 })
                }.padding(12).alignItems(HorizontalAlign.Start).height(91)
              }.width('100%')

              // 背景遮罩层和地址文本
              Column() {
                Column()
                  .width('100%')
                  .height(30)
                  .backgroundColor('#80000000')
                Row({ space: 6 }) {
                  Image($r('app.media.location'))
                    .width(12)
                    .height(14)
                  Text(room.address).fontSize(12).fontColor($r('app.color.white'))
                }
                  .width('100%')
                  .padding({ left: 8 })
                  .margin({ top: -30 })
              }
              .width('100%')
              .height(120)
              .alignItems(HorizontalAlign.Start)
              .justifyContent(FlexAlign.End)
            }
            .width('100%')
            .backgroundColor($r('app.color.white'))
          }.height(210)
        }, (room: IRoomRecommendItem) => room.id)
      }
      .columnsTemplate('1fr 1fr')
      .columnsGap(8)
      .rowsGap(8)
      .width('100%')
      .padding({
        left: PADDING,
        right: PADDING,
        top: 8,
        bottom: 8
      })
      .backgroundColor($r('app.color.bg_gray'))
      .borderRadius(BORDER_RADIUS)
    } else {
      // 空状态显示，用于调试
      Column() {
        Text('暂无房源数据')
          .fontSize(14)
          .fontColor($r('app.color.gray'))
          .padding(20)
      }
      .width('100%')
      .padding({ top: 8, bottom: 8 })
    }
  }

  build() {
    Column() {
      this.RoomNav()
      this.RoomList()
    }
    .width('100%')
    .onAppear(() => {
      console.log('RoomRecommend Column onAppear 被调用');
      if (!this.isDataLoaded) {
        console.log('RoomRecommend 数据未加载，开始获取数据');
        this.getRoomRecommendList();
      }
    })
  }
}

