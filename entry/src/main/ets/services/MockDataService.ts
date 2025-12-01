import { RentalHouse, HouseType, ContactInfo } from '../models/RentalHouse';

/**
 * 模拟数据服务
 * 用于在开发和测试阶段提供示例数据
 */
export class MockDataService {

  private static mockCities = [
    'San Francisco', 'San Jose', 'Palo Alto', 'Mountain View',
    'Sunnyvale', 'Santa Clara', 'Redwood City', 'Menlo Park',
    'Cupertino', 'Saratoga', 'Los Altos', 'Fremont'
  ];

  private static mockAmenities = [
    'WiFi', '空调', '暖气', '洗衣机', '烘干机', '停车位',
    '健身房', '游泳池', '宠物友好', '阳台', '洗碗机',
    '微波炉', '冰箱', '壁炉', '储物间', '花园'
  ];

  private static mockTitles = [
    '现代公寓，地理位置优越', '舒适独栋别墅，环境优美', '豪华公寓，设施齐全',
    '温馨小屋，价格实惠', '高端公寓，景观绝佳', '精品公寓，交通便利',
    '别墅出租，车位充足', '河景公寓，景色宜人', '山景小屋，空气清新',
    '市中心公寓，生活便利', '花园别墅，私密性好', '现代公寓，装修精美'
  ];

  private static mockDescriptions = [
    '这套精心设计的住宅位于城市的核心地段，交通便利，周边配套设施完善。房间宽敞明亮，装修现代，提供舒适的居住体验。',
    '美丽的独栋住宅，拥有私人花园和充足停车位。适合家庭居住，社区环境安全友好。',
    '豪华公寓配备高端家电和现代化设施。24小时安保，健身中心和游泳池为住户提供。',
    '温馨舒适的小户型公寓，价格实惠。适合单身人士或情侣，生活设施齐全。',
    '景观绝佳的高端公寓，可欣赏城市全景。落地窗设计，采光充足，装修豪华。'
  ];

  /**
   * 生成模拟房源数据
   */
  static generateMockHouses(count: number = 20): RentalHouse[] {
    const houses: RentalHouse[] = [];

    for (let i = 1; i <= count; i++) {
      const house = this.generateSingleHouse(i);
      houses.push(house);
    }

    return houses.sort((a, b) => b.id - a.id); // 按ID降序排列
  }

  /**
   * 生成单个房源
   */
  private static generateSingleHouse(id: number): RentalHouse {
    const city = this.getRandomElement(this.mockCities);
    const houseType = this.getRandomHouseType();
    const bedrooms = Math.floor(Math.random() * 5) + 1; // 1-5室
    const bathrooms = Math.floor(Math.random() * 3) + 1; // 1-3卫
    const area = Math.floor(Math.random() * 2000) + 600; // 600-2600平方英尺
    const price = Math.floor(Math.random() * 8000) + 1500; // $1500-$9500

    return {
      id,
      title: this.getRandomElement(this.mockTitles),
      description: this.getRandomElement(this.mockDescriptions),
      price,
      address: this.generateRandomAddress(city),
      city,
      state: 'CA',
      zipCode: this.generateRandomZipCode(),
      bedrooms,
      bathrooms,
      area,
      type: houseType,
      images: this.generateMockImages(id),
      amenities: this.generateRandomAmenities(),
      availableDate: this.generateRandomAvailableDate(),
      latitude: this.generateRandomLatitude(city),
      longitude: this.generateRandomLongitude(city),
      contactInfo: this.generateContactInfo(),
      createdAt: this.generateRandomDate(),
      updatedAt: new Date().toISOString()
    };
  }

  /**
   * 生成随机地址
   */
  private static generateRandomAddress(city: string): string {
    const streets = [
      'Market St', 'Geary Blvd', 'Ocean Ave', 'El Camino Real',
      'University Ave', 'Castro St', 'Valley Blvd', 'Mission St',
      'California St', 'Pine St', 'Oak St', 'Maple Ave',
      'First St', 'Second St', 'Third Ave', 'Park Blvd'
    ];

    const numbers = Math.floor(Math.random() * 9000) + 1000;
    const street = this.getRandomElement(streets);

    return `${numbers} ${street}, ${city}`;
  }

  /**
   * 生成随机邮编
   */
  private static generateRandomZipCode(): string {
    const codes = ['94102', '94103', '94107', '94108', '94109', '94110',
                   '95112', '95113', '95120', '95121', '95122', '95123',
                   '94301', '94303', '94304', '94305', '94306',
                   '94025', '94026', '94027', '94028', '94039',
                   '94022', '94023', '94024', '94025', '94040'];

    return this.getRandomElement(codes);
  }

  /**
   * 生成随机房源图片
   */
  private static generateMockImages(houseId: number): string[] {
    const imageCount = Math.floor(Math.random() * 4) + 3; // 3-6张图片
    const images: string[] = [];

    for (let i = 1; i <= imageCount; i++) {
      images.push(`https://picsum.photos/800/600?random=${houseId}${i}`);
    }

    return images;
  }

  /**
   * 生成随机设施列表
   */
  private static generateRandomAmenities(): string[] {
    const selectedCount = Math.floor(Math.random() * 8) + 5; // 5-12个设施
    const shuffled = [...this.mockAmenities].sort(() => Math.random() - 0.5);

    return shuffled.slice(0, selectedCount);
  }

  /**
   * 生成随机可入住日期
   */
  private static generateRandomAvailableDate(): string {
    const now = new Date();
    const daysInFuture = Math.floor(Math.random() * 60) + 15; // 15-75天后
    const availableDate = new Date(now.getTime() + daysInFuture * 24 * 60 * 60 * 1000);

    return availableDate.toISOString().split('T')[0];
  }

  /**
   * 生成随机纬度
   */
  private static generateRandomLatitude(city: string): number {
    const latRanges: { [key: string]: [number, number] } = {
      'San Francisco': [37.71, 37.80],
      'San Jose': [37.30, 37.40],
      'Palo Alto': [37.40, 37.48],
      'Mountain View': [37.35, 37.42],
      'Sunnyvale': [37.32, 37.41],
      'Santa Clara': [37.15, 37.25],
      'Redwood City': [37.45, 37.52],
      'Menlo Park': [37.42, 37.48],
      'Cupertino': [37.28, 37.35],
      'Saratoga': [37.23, 37.30],
      'Los Altos': [37.35, 37.42],
      'Fremont': [37.48, 37.60]
    };

    const range = latRanges[city] || [37.0, 38.0];
    return Math.random() * (range[1] - range[0]) + range[0];
  }

  /**
   * 生成随机经度
   */
  private static generateRandomLongitude(city: string): number {
    const lngRanges: { [key: string]: [number, number] } = {
      'San Francisco': [-122.50, -122.38],
      'San Jose': [-121.95, -121.85],
      'Palo Alto': [-122.18, -122.13],
      'Mountain View': [-122.10, -122.05],
      'Sunnyvale': [-122.05, -121.98],
      'Santa Clara': [-121.98, -121.92],
      'Redwood City': [-122.26, -122.20],
      'Menlo Park': [-122.20, -122.15],
      'Cupertino': [-122.08, -122.02],
      'Saratoga': [-122.05, -121.98],
      'Los Altos': [-122.15, -122.08],
      'Fremont': [-122.00, -121.88]
    };

    const range = lngRanges[city] || [-122.5, -121.8];
    return Math.random() * (range[1] - range[0]) + range[0];
  }

  /**
   * 生成联系信息
   */
  private static generateContactInfo(): ContactInfo {
    const firstNames = ['张', '李', '王', '刘', '陈', '杨', '赵', '黄', '周', '吴', '徐'];
    const lastNames = ['先生', '女士', '经理', '房东'];

    return {
      name: this.getRandomElement(firstNames) + this.getRandomElement(lastNames),
      phone: this.generateRandomPhone(),
      email: this.generateRandomEmail(),
      preferredContact: this.getRandomElement(['phone', 'email', 'text'])
    };
  }

  /**
   * 生成随机电话号码
   */
  private static generateRandomPhone(): string {
    const areaCodes = ['415', '650', '408', '510', '669', '209', '925', '408'];
    const areaCode = this.getRandomElement(areaCodes);
    const prefix = Math.floor(Math.random() * 800) + 200; // 200-999
    const lineNumber = Math.floor(Math.random() * 9000) + 1000; // 1000-9999

    return `(${areaCode}) ${prefix}-${lineNumber}`;
  }

  /**
   * 生成随机邮箱
   */
  private static generateRandomEmail(): string {
    const domains = ['gmail.com', 'yahoo.com', 'outlook.com', 'hotmail.com', 'aol.com'];
    const names = ['landlord', 'owner', 'rental', 'property', 'manager'];
    const randomName = this.getRandomElement(names);
    const randomNumber = Math.floor(Math.random() * 999);
    const domain = this.getRandomElement(domains);

    return `${randomName}${randomNumber}@${domain}`;
  }

  /**
   * 生成随机日期
   */
  private static generateRandomDate(): string {
    const now = new Date();
    const daysAgo = Math.floor(Math.random() * 30); // 0-30天前
    const pastDate = new Date(now.getTime() - daysAgo * 24 * 60 * 60 * 1000);

    return pastDate.toISOString();
  }

  /**
   * 获取随机房源类型
   */
  private static getRandomHouseType(): HouseType {
    const types = Object.values(HouseType);
    return this.getRandomElement(types);
  }

  /**
   * 从数组中获取随机元素
   */
  private static getRandomElement<T>(array: T[]): T {
    return array[Math.floor(Math.random() * array.length)];
  }

  /**
   * 搜索房源
   */
  static searchHouses(keyword: string, city?: string): RentalHouse[] {
    const allHouses = this.generateMockHouses(50);

    return allHouses.filter(house => {
      let matches = true;

      if (keyword && keyword.trim()) {
        const keywordLower = keyword.toLowerCase();
        const matchesTitle = house.title.toLowerCase().includes(keywordLower);
        const matchesCity = house.city.toLowerCase().includes(keywordLower);
        const matchesAddress = house.address.toLowerCase().includes(keywordLower);

        matches = matchesTitle || matchesCity || matchesAddress;
      }

      if (city && city !== 'All Cities') {
        matches = matches && house.city === city;
      }

      return matches;
    });
  }

  /**
   * 获取热门房源
   */
  static getPopularHouses(limit: number = 8): RentalHouse[] {
    const allHouses = this.generateMockHouses(30);
    // 模拟热门度：价格适中、设施齐全的房源优先
    return allHouses
      .sort((a, b) => {
        const scoreA = this.calculatePopularityScore(a);
        const scoreB = this.calculatePopularityScore(b);
        return scoreB - scoreA;
      })
      .slice(0, limit);
  }

  /**
   * 计算房源热门度分数
   */
  private static calculatePopularityScore(house: RentalHouse): number {
    let score = 0;

    // 价格适中得分
    if (house.price >= 2000 && house.price <= 5000) {
      score += 10;
    } else if (house.price < 2000) {
      score += 8;
    }

    // 设施数量得分
    score += Math.min(house.amenities.length * 2, 20);

    // 面积适中得分
    if (house.area >= 800 && house.area <= 1500) {
      score += 5;
    }

    return score;
  }

  /**
   * 根据条件筛选房源
   */
  static filterHouses(houses: RentalHouse[], filters: {
    minPrice?: number;
    maxPrice?: number;
    bedrooms?: number;
    bathrooms?: number;
    houseType?: HouseType;
    amenities?: string[];
  }): RentalHouse[] {
    return houses.filter(house => {
      if (filters.minPrice && house.price < filters.minPrice) return false;
      if (filters.maxPrice && house.price > filters.maxPrice) return false;
      if (filters.bedrooms && house.bedrooms !== filters.bedrooms) return false;
      if (filters.bathrooms && house.bathrooms !== filters.bathrooms) return false;
      if (filters.houseType && house.type !== filters.houseType) return false;
      if (filters.amenities && filters.amenities.length > 0) {
        const hasAllAmenities = filters.amenities.every(amenity =>
          house.amenities.includes(amenity)
        );
        if (!hasAllAmenities) return false;
      }

      return true;
    });
  }
}