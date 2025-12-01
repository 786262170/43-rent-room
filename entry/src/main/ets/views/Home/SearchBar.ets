/**
 * 搜索栏组件
 */
import { PADDING } from '../../constants/size'

@Component
export default struct SearchBar {
  @Prop bgColor: string = 'rgba(255, 255, 255, 0)'
  @Prop fontColor: string = 'rgb(255, 255, 255)'

  build() {
    Row() {
      Text("北京").fontSize(14).fontColor(this.fontColor)
      Row() {
        Image($r('app.media.search'))
          .width(18)
          .height(18)
          .margin({ right: 10 })
        // layoutWeight(1) 占剩下的空间的1份（占据剩下空间）
        TextInput({ placeholder: '公司/地铁/小区，马上搜索' })
          .layoutWeight(1)
          .height('100%')
          .fontSize(12)
          .placeholderColor($r('app.color.gray'))
          .placeholderFont({ size: 12 })
          .caretColor($r('app.color.gray'))// 光标颜色
          .padding(0)
          .backgroundColor($r('app.color.white'))
          .stateStyles({
            // 状态样式
            pressed: textInputStyles // 按下状态的样式
          })

        Column() {
        }.width(1).height(18).backgroundColor('#D7D7D7').margin({ left: 10 })

        Image($r('app.media.position'))
          .width(18)
          .height(18)
          .margin({ left: 16 })
      }
      .width(244)
      .height(38)
      .backgroundColor($r('app.color.white'))
      .padding({ left: PADDING, right: PADDING })
      .border({
        width: 1,
        radius: 52,
        color: '#D7D7D7'
      })

      // 消息图标
      Image($r('app.media.message'))
        .width(24)
        .height(24)
    }
    .width('100%')
    .padding({
      left: PADDING,
      right: PADDING,
      top: 4,
      bottom: 4
    })
    .justifyContent(FlexAlign.SpaceBetween)
    .backgroundColor(this.bgColor)
  }
}

@Extend(Image)
function imageStyles(size: number) {
  .width(size).height(size).objectFit(ImageFit.Fill)
}

@Styles
function textInputStyles() {
  .backgroundColor('#fff')
}

