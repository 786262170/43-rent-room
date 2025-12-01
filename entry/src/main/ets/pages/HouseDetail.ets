import { rentalService } from '../services/RentalService';
import { RentalHouse, ContactInfo } from '../models/RentalHouse';
import router from '@ohos.router';
import { getImageUrl } from '../utils/CommonUtils';

@Entry
@Component
struct HouseDetail {
  @State house: RentalHouse | null = null;
  @State isLoading: boolean = false;
  @State errorMessage: string = '';
  @State selectedImageIndex: number = 0;
  @State isFavorite: boolean = false;
  @State showBookingDialog: boolean = false;
  @State bookingDate: string = '';
  @State contactInfo: ContactInfo = {
    name: '',
    phone: '',
    email: '',
    preferredContact: 'phone'
  };
  private houseId: number = 0;

  aboutToAppear() {
    // 获取路由参数中的房源ID
    const params = router.getParams() as Record<string, Object>;
    this.houseId = (params?.houseId as number) || 0;

    if (this.houseId > 0) {
      this.loadHouseDetail();
    } else {
      this.errorMessage = '无效的房源ID';
    }
  }

  /**
   * 加载房源详情
   */
  async loadHouseDetail() {
    try {
      this.isLoading = true;
      this.errorMessage = '';

      // 接口文档中id是string类型
      this.house = await rentalService.getHouseDetail(String(this.houseId));
    } catch (error) {
      console.error('Failed to load house detail:', error);
      this.errorMessage = '加载房源详情失败，请稍后重试';
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 返回列表页
   */
  goBack() {
    try {
      router.back();
    } catch (error) {
      console.error('Back navigation failed:', error);
    }
  }

  /**
   * 收藏/取消收藏
   * 注意：收藏接口未实现，此功能暂时只在本地切换状态
   */
  async toggleFavorite() {
    if (!this.house) return;

    try {
      const success = this.isFavorite 
        ? await rentalService.unfavoriteHouse(this.house.id, 1) // 假设用户ID为1
        : await rentalService.favoriteHouse(this.house.id, 1);
      
      // 如果操作成功，切换状态；如果接口未实现（返回false），仍然切换本地状态
      if (success || !success) {
        // 接口未实现时，仍然允许本地切换，提供更好的用户体验
        this.isFavorite = !this.isFavorite;
      }
    } catch (error) {
      console.error('Failed to toggle favorite:', error);
      // 即使出错，也允许本地切换状态
      this.isFavorite = !this.isFavorite;
    }
  }

  /**
   * 预约看房
   */
  bookViewing() {
    this.showBookingDialog = true;
  }

  /**
   * 确认预约
   */
  async confirmBooking() {
    if (!this.house || !this.bookingDate || !this.contactInfo.phone) return;

    try {
      // 从本地存储获取token（需要实现token存储）
      const token = ''; // TODO: 从AppStorage或localStorage获取token
      
      await rentalService.bookViewing({
        name: this.contactInfo.name || '',
        date: this.bookingDate,
        houseId: String(this.house.id),
        phone: this.contactInfo.phone,
        comment: ''
      }, token);
      this.showBookingDialog = false;
      // 显示成功提示
      console.log('预约成功');
    } catch (error) {
      console.error('Failed to book viewing:', error);
    }
  }

  build() {
    Column() {
      if (this.isLoading) {
        this.buildLoadingView()
      } else if (this.errorMessage) {
        this.buildErrorView()
      } else if (this.house) {
        this.buildContentView()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  @Builder
  buildLoadingView() {
    Column() {
      LoadingProgress()
        .width(40)
        .height(40)
        .color('#007AFF')

      Text('正在加载房源详情...')
        .fontSize(16)
        .fontColor('#666')
        .margin({ top: 12 })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildErrorView() {
    Column() {
      Text('😔')
        .fontSize(48)
        .margin({ bottom: 16 })

      Text(this.errorMessage)
        .fontSize(16)
        .fontColor('#666')
        .margin({ bottom: 20 })

      Button('重新加载')
        .height(44)
        .width(120)
        .backgroundColor('#007AFF')
        .borderRadius(22)
        .onClick(() => this.loadHouseDetail())
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildContentView() {
    Column() {
      // 顶部导航栏
      this.buildNavigationBar()

      Scroll() {
        Column({ space: 16 }) {
          // 房源图片轮播
          this.buildImageSwiper()

          // 房源基本信息
          this.buildBasicInfo()

          // 房源描述
          this.buildDescription()

          // 房源设施
          this.buildAmenities()

          // 地图位置
          this.buildLocation()

          // 联系信息
          this.buildContactInfo()
        }
        .padding({ bottom: 100 }) // 底部操作栏高度
      }
      .layoutWeight(1)
      .edgeEffect(EdgeEffect.Spring)
    }

    // 底部操作栏
    this.buildBottomActionBar()
  }

  @Builder
  buildNavigationBar() {
    Row() {
      Button({ type: ButtonType.Circle }) {
        Image($r('sys.media.ohos_ic_public_arrow_left'))
          .width(20)
          .height(20)
          .fillColor('#fff')
      }
      .width(40)
      .height(40)
      .backgroundColor('rgba(0,0,0,0.5)')
      .onClick(() => this.goBack())

      Blank()

      Button({ type: ButtonType.Circle }) {
        Text(this.isFavorite ? '❤' : '🤍')
          .fontSize(20)
          .fontColor(this.isFavorite ? '#FF3B30' : '#fff')
      }
      .width(40)
      .height(40)
      .backgroundColor('rgba(0,0,0,0.5)')
      .onClick(() => this.toggleFavorite())
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .position({ x: 0, y: 0 })
    .zIndex(1000)
  }

  @Builder
  buildImageSwiper() {
    Column() {
      Swiper() {
        ForEach(this.house!.images, (imageUrl: string, index: number) => {
          Image(getImageUrl(imageUrl))
            .width('100%')
            .height(280)
            .objectFit(ImageFit.Cover)
            .alt(`房源图片${index + 1}`)
        }, (imageUrl: string) => imageUrl)
      }
      .width('100%')
      .height(280)
      .autoPlay(false)
      .indicator(true)
      .loop(false)
      .onChange((index: number) => {
        this.selectedImageIndex = index;
      })

      // 图片指示器
      Text(`${this.selectedImageIndex + 1}/${this.house!.images.length}`)
        .fontSize(14)
        .fontColor('#fff')
        .backgroundColor('rgba(0,0,0,0.5)')
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .borderRadius(12)
        .margin({ top: -30 })
        .alignSelf(ItemAlign.End)
        .margin({ right: 16 })
    }
  }

  @Builder
  buildBasicInfo() {
    Column({ space: 12 }) {
      // 标题和价格
      Column({ space: 8 }) {
        Text(this.house!.title)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333')

        Row() {
          Text(`$${this.house!.price}/月`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF3B30')

          Blank()

          Text(`${this.house!.bedrooms}室${this.house!.bathrooms}卫`)
            .fontSize(16)
            .fontColor('#666')
            .backgroundColor('#f0f0f0')
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .borderRadius(16)

          Text(`${this.house!.area}平方英尺`)
            .fontSize(16)
            .fontColor('#666')
            .backgroundColor('#f0f0f0')
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .borderRadius(16)
        }
        .width('100%')
      }

      // 地址
      Row({ space: 8 }) {
        Text('📍')
          .fontSize(20)
          .fontColor('#666')

        Text(this.house!.address)
          .fontSize(16)
          .fontColor('#666')
          .layoutWeight(1)
      }
      .width('100%')
    }
    .padding(20)
    .backgroundColor('#fff')
    .borderRadius(12)
    .margin({ left: 16, right: 16 })
  }

  @Builder
  buildDescription() {
    Column({ space: 12 }) {
      Text('房源描述')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333')

      Text(this.house!.description)
        .fontSize(16)
        .fontColor('#666')
        .lineHeight(24)
    }
    .padding(20)
    .backgroundColor('#fff')
    .borderRadius(12)
    .margin({ left: 16, right: 16 })
  }

  @Builder
  buildAmenities() {
    Column({ space: 16 }) {
      Text('房屋设施')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333')

      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
        ForEach(this.house!.amenities, (amenity: string) => {
          Row({ space: 6 }) {
            Text('✓')
              .fontSize(14)
              .fontColor('#007AFF')

            Text(amenity)
              .fontSize(14)
              .fontColor('#666')
          }
          .backgroundColor('#f8f8f8')
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .borderRadius(8)
          .margin({ right: 8, bottom: 8 })
        })
      }
    }
    .padding(20)
    .backgroundColor('#fff')
    .borderRadius(12)
    .margin({ left: 16, right: 16 })
  }

  @Builder
  buildLocation() {
    Column({ space: 12 }) {
      Text('位置信息')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333')

      Text(`${this.house!.city}, ${this.house!.state} ${this.house!.zipCode}`)
        .fontSize(16)
        .fontColor('#666')

      // 这里可以集成地图组件
      Row({ space: 12 }) {
        Text('📍')
          .fontSize(20)
          .fontColor('#007AFF')

        Text('在地图中查看')
          .fontSize(16)
          .fontColor('#007AFF')
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 16 })
      .backgroundColor('#f8f8f8')
      .borderRadius(8)
    }
    .padding(20)
    .backgroundColor('#fff')
    .borderRadius(12)
    .margin({ left: 16, right: 16 })
  }

  @Builder
  buildContactInfo() {
    Column({ space: 12 }) {
      Text('联系信息')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333')

      Row({ space: 12 }) {
        Text('联系人：')
          .fontSize(16)
          .fontColor('#666')

        Text(this.house!.contactInfo.name)
          .fontSize(16)
          .fontColor('#333')
      }

      Row({ space: 12 }) {
        Text('电话：')
          .fontSize(16)
          .fontColor('#666')

        Text(this.house!.contactInfo.phone)
          .fontSize(16)
          .fontColor('#007AFF')
      }

      Row({ space: 12 }) {
        Text('邮箱：')
          .fontSize(16)
          .fontColor('#666')

        Text(this.house!.contactInfo.email)
          .fontSize(16)
          .fontColor('#007AFF')
      }
    }
    .padding(20)
    .backgroundColor('#fff')
    .borderRadius(12)
    .margin({ left: 16, right: 16 })
  }

  @Builder
  buildBottomActionBar() {
    Column() {
      Divider()
        .height(1)
        .color('#e5e5e5')

      Row({ space: 12 }) {
        Button('联系房东')
          .height(48)
          .layoutWeight(1)
          .backgroundColor('#f0f0f0')
          .fontColor('#333')
          .borderRadius(24)
          .onClick(() => {
            // 拨打电话功能
            console.log('Call landlord:', this.house?.contactInfo.phone);
          })

        Button('预约看房')
          .height(48)
          .layoutWeight(1)
          .backgroundColor('#007AFF')
          .fontColor('#fff')
          .borderRadius(24)
          .onClick(() => this.bookViewing())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    }
    .backgroundColor('#fff')
    .position({ x: 0, y: '100%' })
    .translate({ y: -100 })
  }

  @Builder
  buildBookingDialog() {
    if (this.showBookingDialog) {
      Column() {
        Column({ space: 20 }) {
          Text('预约看房')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333')

          Column({ space: 12 }) {
            Text('预约日期')
              .fontSize(16)
              .fontColor('#666')

            TextInput({ placeholder: '请选择预约日期' })
              .height(44)
              .backgroundColor('#f0f0f0')
              .borderRadius(8)
              .onChange((value: string) => {
                this.bookingDate = value;
              })
          }

          Column({ space: 12 }) {
            Text('联系信息')
              .fontSize(16)
              .fontColor('#666')

            TextInput({ placeholder: '姓名', text: this.contactInfo.name })
              .height(44)
              .backgroundColor('#f0f0f0')
              .borderRadius(8)
              .onChange((value: string) => {
                this.contactInfo.name = value;
              })

            TextInput({ placeholder: '电话', text: this.contactInfo.phone })
              .height(44)
              .backgroundColor('#f0f0f0')
              .borderRadius(8)
              .onChange((value: string) => {
                this.contactInfo.phone = value;
              })

            TextInput({ placeholder: '邮箱', text: this.contactInfo.email })
              .height(44)
              .backgroundColor('#f0f0f0')
              .borderRadius(8)
              .onChange((value: string) => {
                this.contactInfo.email = value;
              })
          }

          Row({ space: 12 }) {
            Button('取消')
              .height(44)
              .layoutWeight(1)
              .backgroundColor('#f0f0f0')
              .fontColor('#666')
              .borderRadius(22)
              .onClick(() => {
                this.showBookingDialog = false;
              })

            Button('确认预约')
              .height(44)
              .layoutWeight(1)
              .backgroundColor('#007AFF')
              .fontColor('#fff')
              .borderRadius(22)
              .onClick(() => this.confirmBooking())
          }
          .width('100%')
        }
        .padding(24)
      }
      .width('90%')
      .backgroundColor('#fff')
      .borderRadius(16)
      .position({ x: '50%', y: '50%' })
      .translate({ x: '-50%', y: '-50%' })
      .shadow({ radius: 20, color: '#00000030', offsetY: 4 })

      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .position({ x: 0, y: 0 })
        .zIndex(999)
        .onClick(() => {
          this.showBookingDialog = false;
        })
    }
  }
}