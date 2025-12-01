/**
 * 广告组件
 */
import { SHADOW_RADIUS } from '../../constants/size';
import { getImageUrl } from '../../utils/CommonUtils';

@Component
export default struct Ad {
  @Prop adPicture: string;

  build() {
    Image(getImageUrl(this.adPicture))
      .width('100%')
      .height(61)
      .objectFit(ImageFit.Fill)
      .margin({ top: 9 })
      .shadow({
        radius: SHADOW_RADIUS,
        color: $r('app.color.shadow'),
        offsetX: 0,
        offsetY: 0
      })
  }
}

