/**
 * 计划列表组件
 */
import type { IPlanItem, IPlanList } from '../../models/HomeData';
import { getImageUrl } from '../../utils/CommonUtils';

@Component
export default struct PlanList {
  @Prop planList: IPlanList;

  build() {
    Row() {
      ForEach(this.planList, (plan: IPlanItem) => {
        Image(getImageUrl(plan.imageURL)).width(78).height(60).objectFit(ImageFit.Fill)
      }, (plan: IPlanItem) => plan.id + '')
    }.width('100%').margin({ top: 18 }).justifyContent(FlexAlign.SpaceBetween)
  }
}

