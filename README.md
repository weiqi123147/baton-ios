# 应援棒 iOS App（蓝牙直连 · 免 WiFi）

把你的应援棒控制台做成真正的 iPhone 软件：打开 App → 选棒子 → 按钮控制，**全程不碰 WiFi**。
界面和网页控制台一致：主题 / 灯效 / 音乐律动 / 颜色 / 亮度 / 速度 / 智能模式。

> 为什么不能直接网页连蓝牙：苹果不允许任何网页使用蓝牙（Safari、Chrome 都不行），
> 所以用原生 App 走苹果官方蓝牙接口。你没有 Mac 也没关系——本工程在 GitHub 云端免费编译，
> 再用 AltStore/Sideloadly 免费装进 iPhone。

---

## 准备清单

| 需要 | 说明 |
|---|---|
| GitHub 账号 | 免费注册 github.com，用于云端编译 |
| 一个 Apple ID | 建议注册一个**备用 Apple ID**（免费），不要用主账号 |
| iPhone | iOS 15 及以上 |
| 数据线 | iPhone 连电脑 |
| Windows 电脑 | 你已经有了 |

---

## 第一步：把工程传到 GitHub（5 分钟）

1. 打开 https://github.com 注册/登录
2. 右上角 **+ → New repository**，名字随便填（如 `baton-ios`），选 **Public**（公开免费编译），点 Create
3. 进入仓库页，点 **Add file → Upload files**
4. 把本文件夹（`ios-baton`）里的**所有内容**拖进去，点 **Commit changes**
   （把 `project.yml`、`Baton` 文件夹、`.github` 文件夹全部上传）

上传完成后，GitHub 会自动开始编译（`.github/workflows/build.yml` 生效）。

## 第二步：下载编译好的安装包（约 10 分钟）

1. 仓库页顶部点 **Actions** 标签
2. 看到名为 `Build iOS IPA` 的任务在跑（黄色圆点在转）——等它变**绿色对勾**
3. 点进去 → 页面底部 **Artifacts** 区域 → 点 **Baton-unsigned** 下载，得到 `Baton-unsigned.zip`
4. 解压得到 **`Baton.ipa`** ← 这就是 App 安装包，传到手机方便的地方（微信文件传输助手/网盘均可，或直接从电脑导入）

## 第三步：装进 iPhone（两条路，二选一）

### 路线 A：AltStore（长期推荐，以后无线续签）

1. 电脑打开 https://altstore.io 下载 **AltServer for Windows** 并安装
2. 还要装两个苹果官方组件（AltServer 提示里有链接）：
   - **iTunes**（从 apple.com 下载的版本，不要用微软商店版）
   - **iCloud**（apple.com 下载版本）
3. iPhone 数据线连电脑 → 解锁手机 → 电脑右下角 AltServer 图标 → **Install AltStore → 选你的 iPhone**
4. 输入**备用 Apple ID** 账号密码 → AltStore 会出现在手机桌面
5. 手机上：设置 → 通用 → VPN 与设备管理 → 信任该开发者
6. 把 `Baton.ipa` 发到手机（微信/AirDrop/网盘都行）→ 长按/分享 → **用 AltStore 打开** → 输入 Apple ID → 装好
7. 首次打开 App：设置 → 通用 → VPN 与设备管理 → 再信任一次 → 完成

### 路线 B：Sideloadly（最简单，7 天到期待办一次）

1. 电脑打开 https://sideloadly.io 下载安装 Sideloadly
2. iPhone 数据线连电脑 → 打开 Sideloadly → 把 `Baton.ipa` 拖进去
3. 输入**备用 Apple ID** → Start → 手机桌面出现 App
4. 手机上信任开发者（设置 → 通用 → VPN 与设备管理）→ 完成

## 使用

1. 棒子电池供电开机（它会自动广播 `BATON-xxxx`）
2. iPhone 打开「应援棒」App → 允许蓝牙权限 → 点**扫描棒子** → 点你的棒子
3. 连上后就是完整控制台：主题、灯效、音乐律动、颜色、亮度、速度、智能模式
4. 断开/棒子关机后 App 会自动重新扫描，再点一下就连

## 续签说明（重要）

免费 Apple ID 装的 App 有效期 **7 天**：

- **AltStore 路线**：电脑开着 AltServer 且手机和电脑连**同一个 WiFi**（或插着线）时，
  打开手机上的 AltStore → My Apps → 点 **Refresh All**，App 自动续签。
  出门看演唱会前在家续一次，管 7 天。
- **Sideloadly 路线**：7 天到期后重新插线装一次即可。

> 有付费开发者账号（¥688/年）可以一年不用续签，日常用免费方案完全够。

## 常见问题

- **编译失败/红叉**：进 Actions 看日志，把报错截图发给开发者
- **手机找不到棒子**：确认棒子已开机、App 有蓝牙权限、附近没有其他手机占着连接
- **连上没反应**：断开重连一次；棒子重启后重新扫描
- **App 打不开/闪退**：续签过期了，按上面的续签步骤刷新
- **两根棒怎么选**：扫描列表会列出所有 `BATON-xxxx`，点哪根控哪根
