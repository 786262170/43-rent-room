# UI设计图资源加载指南

## 一、资源目录结构

HarmonyOS 项目中，图片资源需要放在以下目录：

```
entry/src/main/resources/base/media/
```

## 二、从UI设计稿导出图片

### 方法1：从 Figma 设计稿导出

1. **打开设计稿文件**
   - 文件位置：`docs/UI设计稿/硅谷租房项目UI设计稿.fig`
   - 使用 Figma 打开（需要安装 Figma 桌面版或使用网页版）

2. **导出图片资源**
   - 选中需要导出的元素（图标、图片等）
   - 右键选择 "Export" 或使用快捷键
   - 选择导出格式：
     - **图标类**：建议导出为 **SVG** 格式（支持颜色修改）
     - **图片类**：导出为 **PNG** 格式
   - 设置导出尺寸（通常使用 1x、2x、3x 倍率）

3. **命名规范**
   - ⚠️ **重要**：图片名称只能包含：**英文、数字和下划线**
   - ❌ 错误示例：`首页图标.png`、`tab-bar-home.svg`
   - ✅ 正确示例：`tabbar_home.svg`、`tabbar_home_active.svg`、`search_icon.png`

### 方法2：从其他设计工具导出

- **Sketch**：选中元素 → Export → 选择格式和尺寸
- **Adobe XD**：选中元素 → 右键 → Export → 选择格式
- **PSD**：使用 Photoshop 切片工具导出

## 三、将图片放入项目

1. **复制图片文件**
   - 将导出的图片文件复制到：`entry/src/main/resources/base/media/`

2. **检查文件命名**
   - 确保文件名符合规范（只包含英文、数字、下划线）
   - 如果文件名不符合，需要重命名

3. **文件格式支持**
   - PNG（.png）
   - JPEG（.jpg, .jpeg）
   - SVG（.svg）- 推荐用于图标，支持 fillColor 修改颜色
   - WebP（.webp）

## 四、在代码中使用图片资源

### 1. 使用 $r() 引用本地资源

```arkts
// 基本用法
Image($r('app.media.图片名称（不含扩展名）'))
  .width(100)
  .height(100)

// 示例：TabBar 图标
Image($r('app.media.tabbar_home'))
  .width(28)
  .height(28)

// 示例：SVG 图标（支持修改颜色）
Image($r('app.media.search'))
  .width(18)
  .height(18)
  .fillColor('#333333')  // 只有 SVG 图片支持 fillColor
```

### 2. 使用 $rawfile() 引用 rawfile 目录资源

```arkts
// 如果图片放在 entry/src/main/resources/rawfile/ 目录
Image($rawfile('img_phone.png'))
  .width(150)
  .height(150)
```

### 3. 使用网络图片

```arkts
// 直接使用 URL（会自动通过 getImageUrl 处理）
Image('http://127.0.0.1:6060/public/home_banner_1.jpg')
  .width('100%')
  .height(175)
```

## 五、项目需要的图片资源清单

根据代码分析，项目需要以下图片资源：

### TabBar 图标（必需）
- `tabbar_home.svg` / `tabbar_home.png` - 首页图标
- `tabbar_home_active.svg` / `tabbar_home_active.png` - 首页激活图标
- `tabbar_search.svg` / `tabbar_search.png` - 搜索图标
- `tabbar_search_active.svg` / `tabbar_search_active.png` - 搜索激活图标
- `tabbar_add.svg` / `tabbar_add.png` - 添加图标
- `tabbar_add_active.svg` / `tabbar_add_active.png` - 添加激活图标
- `tabbar_message.svg` / `tabbar_message.png` - 消息图标
- `tabbar_message_active.svg` / `tabbar_message_active.png` - 消息激活图标
- `tabbar_profile.svg` / `tabbar_profile.png` - 个人中心图标
- `tabbar_profile_active.svg` / `tabbar_profile_active.png` - 个人中心激活图标

### 搜索栏图标（必需）
- `search.svg` / `search.png` - 搜索图标
- `position.svg` / `position.png` - 位置图标
- `message.svg` / `message.png` - 消息图标

### 房源推荐相关（必需）
- `arrow_right.svg` / `arrow_right.png` - 右箭头图标
- `room_text_bg.png` - 房源文字背景图（或使用渐变）
- `location.svg` / `location.png` - 位置图标

### 其他图标（可选）
- `icon.png` - 返回图标（或使用系统图标）
- `ic_back.png` - 返回按钮
- `ic_more.png` - 更多按钮
- `ic_close.png` - 关闭按钮
- `ic_check.png` - 确认按钮
- `ic_location.png` - 位置图标
- `ic_star.png` - 收藏图标
- `ic_heart.png` - 喜欢图标
- `ic_filter.png` - 筛选图标

## 六、当前项目状态

### 已存在的资源
查看 `entry/src/main/resources/base/media/` 目录，当前只有：
- `background.png`
- `foreground.png`
- `layered_image.json`
- `startIcon.png`

### 缺失的资源
根据代码中的引用，以下资源缺失：
- TabBar 相关图标（代码中使用了 `$r(ICONS.XXX)`，但资源文件不存在）
- 搜索栏相关图标（search、position、message）
- 房源推荐相关图标（arrow_right、location）

## 七、快速操作步骤

1. **打开设计稿**
   ```
   docs/UI设计稿/硅谷租房项目UI设计稿.fig
   ```

2. **导出所需图片**
   - 按照上述清单导出所有图标
   - 确保命名符合规范

3. **复制到项目**
   ```bash
   # 将导出的图片复制到
   entry/src/main/resources/base/media/
   ```

4. **在代码中使用**
   ```arkts
   // 示例：在 Index.ets 中使用 TabBar 图标
   Image($r('app.media.tabbar_home'))
     .width(24)
     .height(24)
   ```

5. **重新编译运行**
   - 图片资源会在编译时自动打包到应用中
   - 无需额外配置

## 八、注意事项

1. **命名规范**
   - ⚠️ 图片名称只能包含：英文、数字和下划线
   - 即使图片未使用，如果命名不符合规范，编译也会报错

2. **文件大小**
   - 建议图标使用 SVG 格式（文件小，支持颜色修改）
   - 大图片使用 PNG 或 WebP 格式

3. **资源引用**
   - 使用 `$r('app.media.文件名（不含扩展名）')` 引用
   - 例如：`tabbar_home.svg` → `$r('app.media.tabbar_home')`

4. **SVG vs PNG**
   - SVG：适合图标，支持 fillColor 修改颜色
   - PNG：适合复杂图片，不支持颜色修改

5. **网络图片**
   - 网络图片会自动通过 `getImageUrl()` 函数处理
   - 相对路径会自动拼接服务器地址 `http://127.0.0.1:6060`

## 九、常见问题

### Q1: 图片不显示怎么办？
- 检查文件名是否符合规范（只包含英文、数字、下划线）
- 检查文件是否放在 `entry/src/main/resources/base/media/` 目录
- 检查代码中的引用是否正确（`$r('app.media.文件名')`）

### Q2: 如何修改 SVG 图标颜色？
```arkts
Image($r('app.media.search'))
  .fillColor('#FF0000')  // 只有 SVG 支持 fillColor
```

### Q3: 可以使用中文文件名吗？
❌ 不可以！必须使用英文、数字和下划线。

### Q4: 图片资源需要重新编译吗？
✅ 是的，添加或修改图片资源后需要重新编译项目。

