/**
 * 轮播图组件
 */
import type { IBannerItem, IBannerList } from '../../models/HomeData'
import { getImageUrl } from '../../utils/CommonUtils'

@Component
export default struct SwiperLayout {
  @Prop bannerList: IBannerList = []

  build() {
    Swiper() {
      ForEach(this.bannerList, (banner: IBannerItem) => {
        Image(getImageUrl(banner.imageURL)).width('100%').height(175).objectFit(ImageFit.Fill)
      }, (item: IBannerItem) => item.id + '')
    }
    .loop(true)
    .indicator(
      Indicator.dot()// 设置圆形导航点样式
        .color('#CCCBCB')
        .selectedColor($r('app.color.primary'))
    )
  }
}

