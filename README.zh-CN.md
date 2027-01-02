<p align="center">
  <img src="Resources/Mascot/mascot-happy-orange.png" alt="Bonbil" width="150">
</p>

<h1 align="center">Bonbil</h1>

<p align="center">
  <strong>住在 Mac 菜单栏里的可爱订阅提醒助手。</strong><br>
  一眼看清待付账单，及时收到提醒，所有数据都只保存在你自己的 Mac 上。
</p>

<p align="center">
  <a href="README.md">English</a>
  &nbsp;·&nbsp;
  <a href="README.id.md">Bahasa Indonesia</a>
  &nbsp;·&nbsp;
  <a href="README.ja.md">日本語</a>
  &nbsp;·&nbsp;
  <a href="README.ko.md">한국어</a>
  &nbsp;·&nbsp;
  <strong>简体中文</strong>
</p>

<p align="center">
  <a href="https://github.com/molabi-lab/bonbil/releases/latest/download/Bonbil.dmg"><img src="docs/images/download.png" alt="下载 Mac 版" width="260"></a>
  <br><a href="https://molabi-lab.pages.dev/apps/bonbil/"><strong>访问 Bonbil 网站</strong></a>（英文）
</p>

<p align="center">
  免费，源代码公开 &nbsp;·&nbsp; macOS 14 或更高版本 &nbsp;·&nbsp; 支持 Apple 芯片和 Intel
</p>

<p align="center">
  <a href="#install">安装</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/bonbil/releases">所有版本</a>
  &nbsp;·&nbsp;
  <a href="CHANGELOG.md">更新日志</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/bonbil/issues">报告问题</a>
</p>

![Bonbil 窗口和菜单栏面板，显示今天有 1 笔账单，本周有 2 笔账单](docs/images/hero.png)

> [!NOTE]
> Bonbil 尚未经过 Apple 公证，因此首次打开时会被 macOS 阻止。
> 只需点按几下即可[打开它](#first-open)。

## 认识 Bonbil

Bonbil 是一张住在菜单栏里的小收据。看一眼它的表情，就知道账单的情况。

| <img src="Resources/Mascot/mascot-happy-orange.png" width="110" alt="开心"> | <img src="Resources/Mascot/mascot-asleep.png" width="110" alt="睡着了"> | <img src="Resources/Mascot/mascot-surprised.png" width="110" alt="惊讶"> | <img src="Resources/Mascot/mascot-grumpy.png" width="110" alt="生气"> |
| :---: | :---: | :---: | :---: |
| **开心** | **睡着了** | **惊讶** | **生气** |
| 等你添加第一个订阅 | 今天没有账单 | 今天有账单要付 | 有逾期账单 |

## 功能

- **随时可见。** 菜单栏会显示逾期账单、今天到期的账单和下一笔账单。
- **提醒由你决定。** 可选择提前 14、7、3、1 天以及到期当天，在你设定的时间收到通知。
- **一键前往付款。** 保存订阅的付款页面，就能从列表或通知中直接打开。
- **账单日历。** 查看每笔账单在哪天到期，以及整个月的总额。
- **了解支出。** 查看每月或每年的平均支出、最贵的订阅，以及未来 6 个月的账单。
- **按需使用的分组。** 把同一项目的订阅放在一起。菜单栏和提醒不会显示分组名称。
- **标记已付。** 账单会自动跳到下一个到期日。点错了也可以撤销。
- **任意付款周期。** 每月、每 3 个月、每年，或自定义天数、周数、月数和年数。
- **五种货币。** 支持 USD、IDR、KRW、CNY 和 JPY。各货币分别合计，不做换算。
- **五种语言。** 英语、印尼语、韩语、简体中文和日语。
- **随心搭配。** 浅色和深色主题，以及四种吉祥物颜色。
- **自动更新。** 新版本准备好后，Bonbil 会告诉你。点按**安装**，它就会以最新版本重新打开。
- **备份。** 将列表导出为文件，再导入到另一台 Mac。

## 截图

<p align="center">
  <img src="docs/images/month.png" alt="月历上按到期日显示每笔账单，并显示当月总额" width="700"><br>
  一个月的账单，日历上一目了然
</p>

<p align="center">
  <img src="docs/images/spending.png" alt="支出页面，显示每月平均支出、最贵的订阅和未来 6 个月的图表" width="700"><br>
  你的支出，以及哪个月花费最多
</p>

| 按到期日排列的所有订阅 | 深色主题下的设置 |
| :---: | :---: |
| ![按到期日排列的所有订阅](docs/images/subscriptions.png) | ![深色主题下的设置](docs/images/settings.png) |

<p align="center">
  <img src="docs/images/calendar.png" alt="一键选择到期日" width="420"><br>
  一键选择到期日
</p>

<a id="install"></a>

## 安装

1. [下载 Bonbil.dmg](https://github.com/molabi-lab/bonbil/releases/latest/download/Bonbil.dmg)。
2. 打开文件，将 Bonbil 拖到**应用程序**（Applications）文件夹。
3. 从应用程序文件夹中打开 Bonbil。

<a id="first-open"></a>

### 首次打开

Apple 只检查付费开发者账号发布的应用，而 Bonbil 目前还没有这样的账号，所以 macOS 会提示无法验证 Bonbil。请按以下步骤打开：

1. 先打开一次 Bonbil，然后关闭警告。不要选择**移到废纸篓**。
2. 打开**系统设置 → 隐私与安全**（部分版本显示为“隐私与安全性”），向下滚动到有关 Bonbil 的提示。
3. 点按**仍要打开**并确认。

只有自己下载的版本才需要这样操作，由 Bonbil 安装的更新则不需要。请只从本页面下载 Bonbil。如需校验下载的文件，请将其 SHA-256 与[发布页面](https://github.com/molabi-lab/bonbil/releases/latest)中的 `Bonbil.dmg.sha256` 进行对比：

```bash
shasum -a 256 ~/Downloads/Bonbil.dmg
```

想自己构建？请参阅[从源代码构建](#build)。

### 更新或删除

- **更新：** Bonbil 会自动下载新版本，并在安装前询问你。你也可以在**设置 → 更新**中手动检查。你的订阅数据会保留。
- **1.1.0 或更早版本：** 这些版本还不能自动更新，请再手动下载一次新版本，替换应用程序文件夹中的 Bonbil。
- **删除：** 将 Bonbil 移到废纸篓。如需同时删除数据，请删除 `~/Library/Application Support/Bonbil` 文件夹。

## 你的数据

Bonbil 没有账号、服务器、广告或跟踪，它只会连接 GitHub，用来查找和下载新版本。你的列表绝不会被发送，也可以在**设置 → 更新**中关闭此功能。订阅信息以普通 JSON 文件的形式保存在你的 Mac 上：

```text
~/Library/Application Support/Bonbil/subscriptions.json
~/Library/Application Support/Bonbil/preferences.json
```

其他地方没有副本，所以请不时从**设置 → 数据**导出备份。详情请参阅 [PRIVACY.md](PRIVACY.md)（英文）。

## 常见问题

<details>
<summary><strong>Bonbil 会替我付款吗？</strong></summary>

不会。它只负责提醒，并打开你保存的付款页面，绝不会接触你的银行卡或账户信息。
</details>

<details>
<summary><strong>我收不到提醒</strong></summary>

打开**系统设置 → 通知 → Bonbil**，开启**允许通知**。然后确认 Bonbil 设置中的**发送提醒**已开启。
</details>

<details>
<summary><strong>关闭窗口后，Bonbil 去哪儿了？</strong></summary>

它还在菜单栏里。点按它的脸即可打开面板。如果菜单栏已满，请从应用程序文件夹中再次打开 Bonbil。
</details>

<details>
<summary><strong>更改货币后，价格会自动换算吗？</strong></summary>

不会。该设置只用于新订阅，已保存的价格不会改变。
</details>

<a id="build"></a>

## 从源代码构建

需要 macOS 14 或更高版本，以及包含 Swift 6 的 Apple Command Line Tools。不需要 Xcode，也没有其他依赖。

```bash
git clone https://github.com/molabi-lab/bonbil.git
cd bonbil
./scripts/build-app.sh
open build/Bonbil.app
```

| 命令 | 作用 |
| --- | --- |
| `swift test` | 运行测试 |
| `./scripts/build-app.sh` | 为这台 Mac 构建 `build/Bonbil.app` |
| `./scripts/package.sh` | 构建同时支持 Apple 芯片和 Intel 的 `build/Bonbil.dmg` |
| `./design/screenshots.sh` | 用真实应用生成 README 图片 |
| `./design/export.sh` | 重新绘制吉祥物和应用图标 |

| 文件夹 | 内容 |
| --- | --- |
| `Sources/SubscriptionCore` | 日期、金额、提醒、存储和翻译 |
| `Sources/Bonbil` | 应用本体：菜单栏、面板、窗口和通知 |
| `Tests/BonbilTests` | 逻辑和界面测试 |

## 参与贡献

欢迎报告问题、提出想法和改进翻译。应用和本页面的中文尚未经过母语者审校，如果发现不自然的地方，请告诉我们。请先阅读 [CONTRIBUTING.md](CONTRIBUTING.md)（英文）。安全问题请按照 [SECURITY.md](SECURITY.md) 中的说明报告。

如果 Bonbil 帮到了你，欢迎点亮 Star，让更多人发现它。

## 许可证

Bonbil 由 [Molabi Lab](https://github.com/molabi-lab) 制作并拥有。代码以 [PolyForm Noncommercial 许可证 1.0.0](LICENSE) 发布。你可以出于非商业目的（例如个人使用）使用、修改和分享代码。出售或其他商业用途需要事先获得许可，请[提交 issue](https://github.com/molabi-lab/bonbil/issues) 咨询。1.2.0 及更早版本仍适用 MIT 许可证。

更新由 [Sparkle](https://sparkle-project.org) 安装，它有[自己的许可证](THIRD-PARTY-LICENSES.txt)。

Bonbil 的名称、吉祥物和应用图标**不**在该许可证范围内，Molabi Lab 保留所有权利。你可以在不修改的前提下，将它们用于构建和运行 Bonbil，或参与本项目。如果要发布自己的版本，请使用不同的名称、吉祥物和图标。

本页面为译文。如有差异，以[英文 README](README.md#license) 为准。
