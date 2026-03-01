# 每日科技知识 · iPhone Lock Screen Widget

每次亮屏都能在锁屏看到一条计算机知识（网络 / 软件 / 硬件），内容实时从 **维基百科 API** 拉取，每天自动轮换主题，无需填写任何 API Key。

---

## 效果预览

| 锁屏小组件（矩形） | 主屏小组件（小） | 主屏小组件（中） |
|---|---|---|
| 显示分类标签 + 标题 + 摘要前两行 | 分类 + 标题 + 摘要前四行 | 分类 + 完整标题 + 摘要前五行 |

---

## 技术原理

```
每天午夜换一次主题
       │
       ▼
WidgetKit 向 Wikipedia REST API 请求摘要
https://en.wikipedia.org/api/rest_v1/page/summary/{topic}
       │
       ▼
结果缓存到 App Group UserDefaults
（主 App 和 Widget Extension 共享）
       │
       ▼
锁屏 / 主屏小组件渲染展示
```

涵盖 **60+ 个主题**，按年份日序循环，每天一个，不重复地持续约两个月：

- **网络**：TCP/IP · HTTP · DNS · IPv6 · WebSocket · TLS · BGP · QUIC …
- **软件**：算法 · Linux内核 · Docker · Kubernetes · ML · 密码学 · GraphQL …
- **硬件**：CPU · GPU · SSD · 晶体管 · 摩尔定律 · RISC-V · 量子计算 …

---

## 快速开始

### 环境要求

| 工具 | 最低版本 |
|---|---|
| macOS | 13 Ventura |
| Xcode | 15 |
| iOS 目标设备 | iOS 16 |
| XcodeGen | 2.x（`brew install xcodegen`） |

### 1. 克隆并生成项目

```bash
git clone <repo-url>
cd TechFacts
make project   # 等价于 xcodegen generate
open TechFacts.xcodeproj
```

### 2. 配置 Apple 开发者账号

1. 在 Xcode 中选择 **TechFacts** target → Signing & Capabilities
2. 填入你的 Team
3. 对 **TechFactsWidget** target 重复操作
4. 确认 App Group `group.com.techfacts.shared` 已启用（两个 target 都需要）

### 3. 运行 / 安装到手机

用 USB 连接 iPhone → Xcode 选择真机 → ▶ 运行

> ⚠️ WidgetKit 在模拟器上无法联网，建议在真机上测试小组件。

### 4. 添加锁屏小组件

1. **长按**锁屏壁纸，进入编辑模式
2. 点击「**自定义**」
3. 点击锁屏的**小组件区域**
4. 找到「**每日科技知识**」→ 点击添加
5. 右上角「**完成**」保存

之后每次亮屏，锁屏都会显示当天的科技知识，无需任何操作。

---

## 项目结构

```
TechFacts/
├── project.yml              # XcodeGen 描述文件（替代 .xcodeproj）
├── Makefile                 # make project / make open / make clean
├── Shared/                  # 主 App 与 Widget 共用代码
│   ├── TechFact.swift       # 数据模型
│   └── TechFactService.swift# 网络请求 + App Group 缓存
├── TechFacts/               # 主 App target
│   ├── TechFactsApp.swift
│   ├── ContentView.swift    # 展示今日知识 + 添加引导
│   ├── Info.plist
│   └── TechFacts.entitlements
└── TechFactsWidget/         # Widget Extension target
    ├── TechFactsWidget.swift    # Widget 定义 + Bundle 入口
    ├── TechFactProvider.swift   # Timeline Provider
    ├── TechFactEntryView.swift  # 各尺寸 View
    ├── Info.plist
    └── TechFactsWidget.entitlements
```

---

## 自定义

### 修改刷新频率

默认每天午夜刷新一次。如需更频繁，修改 `TechFactProvider.swift` 中的 `nextMidnight()` 即可，例如改为每小时：

```swift
let nextUpdate = Date(timeIntervalSinceNow: 3_600)
```

> 注意：WidgetKit 不保证精确刷新时间，频繁刷新可能被系统节流。

### 添加新主题

在 `TechFactService.swift` 的 `topics` 数组中追加新条目，格式为：

```swift
("Wikipedia_Article_Slug", .networking),  // 或 .software / .hardware
```

Slug 即维基百科 URL 中的文章名（空格用下划线，特殊字符需 percent-encode）。

### 使用中文维基百科

将请求 URL 改为：

```swift
"https://zh.wikipedia.org/api/rest_v1/page/summary/\(slug)"
```

并把 `topics` 中的 slug 替换为中文词条名（如 `"传输控制协议"`）。

---

## 许可

MIT License
