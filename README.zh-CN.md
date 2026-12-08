# 音乐卡片

音乐卡片是一个 KDE Plasma 6 音乐部件，显示桌面正在播放的内容。只要播放器支持 MPRIS 就能用，Open Orpheus、Elisa、Chromium、Spotify、VLC 都不用额外配置。两种外观，右键菜单直接切换；放进面板后，单击紧凑条还能在下方展开一张单独设置的大卡片。颜色跟随 Plasma 主题，强调色从专辑封面里取。界面跟随系统语言，目前带英文和简体中文翻译。

[English](README.md) | 简体中文

![两种外观的深浅配色、空闲态和自适应面板紧凑条](screenshots/gallery.png)

## 两种外观

封面晕染：整张卡片铺一层模糊的封面，再用封面主色叠加。深色主题把颜色压暗，浅色主题提亮，两种情况下文字都够清楚。封面缩略图本身保持清晰，模糊只作用在背景上。

封面切块：左边是满高的封面，右边放曲目信息。底板颜色来自 Plasma 主题，进度条、播放键、循环和随机图标的强调色取自封面。

右键菜单或配置页都能切换。

| 桌面上的封面晕染 | 桌面上的封面切块 |
|---|---|
| ![封面晕染卡片](screenshots/desktop-wash.png) | ![封面切块卡片](screenshots/desktop-split.png) |

## 操作

播放/暂停、上一首、下一首、音量（点喇叭静音，拖滑杆调大小）、循环（关、列表、单曲）、随机。进度条可以点也可以拖，拖动时只在本地预览位置，松手才真正 seek。

单击封面或顶部的「应用胶囊」会唤起对应播放器窗口，双击卡片空白处切换播放/暂停；在右下角音量图标及音量滑杆上滚动滚轮调整当前音源音量（带 Plasma OSD），在卡片其余任意区域滚动滚轮则切换聚焦的媒体应用。右键菜单里能切换外观、打开播放器、播放或暂停。

## 顶栏展开大卡片

放进面板后，单击紧凑条的封面、歌名或空白处，会在控件下方展开一张大卡片；播放和上一首/下一首仍然只执行各自按钮的动作。点击外部、按 Esc，或者再点一次紧凑条都能收起。大卡片在设置里单独占一页，可以和桌面卡片分别设置外观、圆角大小与应用胶囊开关。卡片显示封面、竖向多音源指示器、可选应用胶囊、标题、歌手、专辑、进度、播放控制、循环/随机和音量；弹窗打开时，空格播放/暂停，方向键前后 5 秒。

![大卡片的深色与浅色两套外观](screenshots/expanded.png)

## 多音源切换与防抢占

当多个支持 MPRIS 的软件同时运行（例如音乐播放器与浏览器视频并存）时，后开播的应用不会强行覆盖你正在控制的应用：

- **封面右侧竖向指示器**：紧贴封面右缘、与封面等高居中排布（展开大卡片与桌面小组件同步支持，顶栏紧凑条不额外叠加）。单音源时保留固定槽位并透明隐藏，新增或退出媒体通道时右侧文字与控件不会发生横向抖动。
- **动态封面色 + 图标品牌色**：当前聚焦音源展开为竖向长胶囊，显示当前专辑封面的动态强调色；其余音源显示为圆点，自动提取对应软件图标主色并按深/浅主题归一化明度与饱和度（后台播放中更亮、已暂停更克制，黑白或缺失图标自动回退中性色）。
- **放大热区点击 + 全局滚轮切换**：指示器具备加宽点击热区与悬停应用名提示，也可直接在除音量条外的卡片任意位置滚动滚轮切换音源。只要当前应用未退出，即使暂停也不会被后台其他音源抢走焦点。

放进面板会变成紧凑条：封面、歌名、上一首、播放/暂停、下一首，底部一条细进度线。紧凑条会按拿到的空间自适应：顶栏变窄时依次收起上一首/下一首、歌名，最窄只剩封面；顶栏变矮时整体缩小。所有内容都裁在部件范围内，不会盖到相邻部件上。

## 环境要求

- Plasma 6.x，带 KF6
- Qt 6.5 以上（QtQuick.Effects 的 MultiEffect）
- 至少一个支持 MPRIS 的播放器

## 安装

```bash
git clone https://github.com/ADP-P-P/plasma-music-player.git
cd plasma-music-player
./install.sh
```

装完后桌面右键，选「添加部件」，搜「音乐卡片」。

`install.sh` 会调用 `kpackagetool6`，已经装过就执行升级。手动安装：

```bash
kpackagetool6 --type Plasma/Applet --install package/org.meteorimpact.musiccard
kpackagetool6 --type Plasma/Applet --upgrade package/org.meteorimpact.musiccard
```

卸载用 `./uninstall.sh`，或者：

```bash
kpackagetool6 --type Plasma/Applet --remove org.meteorimpact.musiccard
```

卸载只移除部件，不动你的桌面布局。

## 配置

右键部件，选「配置」。设置对话框分「顶栏」「展开卡片」「桌面」三页，三边的选项互不影响。

### 顶栏

| 项 | 取值 | 默认 |
|---|---|---|
| 显示专辑封面 | 开 / 关 | 开 |
| 显示歌曲名称 | 开 / 关 | 开 |
| 显示上一首/下一首 | 开 / 关 | 开 |
| 显示进度线 | 开 / 关 | 开 |
| 显示圆角底色 | 开 / 关 | 开 |
| 单击展开大卡片 | 开 / 关 | 开 |
| 控件宽度 | 120–400 px | 240 px |
| 字号 | 跟随面板高度 / 10–24 px | 跟随面板高度 |
| 自动布局 | 开 / 关 | 开 |
| 封面尺寸 | 16–40 px | 28 px |
| 按钮尺寸 | 16–36 px | 27 px |
| 内边距 | 2–12 px | 6 px |
| 封面与歌名间距 | 0–16 px | 7 px |
| 歌名与控制间距 | 0–16 px | 7 px |
| 按钮间距 | 0–12 px | 7 px |

「自动布局」打开时，紧凑条继续跟随面板高度缩放；关掉后就用上表里的像素值控制封面、按钮、内边距和三种间距。字号有单独的「跟随面板高度」开关。所有尺寸仍会按顶栏高度收紧；顶栏空间不足时，歌曲名称和上一首/下一首会自动收起，最窄只剩封面。

### 展开卡片

| 项 | 取值 | 默认 |
|---|---|---|
| 外观 | 封面晕染 / 封面切块 | 封面晕染 |
| 圆角大小 | 0–36 px | 18 px |
| 显示应用胶囊 | 开 / 关 | 开 |
| 显示专辑名 | 开 / 关 | 开 |
| 显示音量控制 | 开 / 关 | 开 |
| 标题字号 | 16–22 px | 20 px |
| 卡片宽度 | 360–520 px | 420 px |
| 卡片高度 | 220–340 px | 240 px |

这些设置只影响从顶栏展开的大卡片；顶栏紧凑条和桌面卡片仍使用各自的设置。大卡片默认 420 × 240、标题 20 px、圆角 18 px。

### 桌面

| 项 | 取值 | 默认 |
|---|---|---|
| 外观 | 封面晕染 / 封面切块 | 封面晕染 |
| 圆角大小 | 0–36 px | 18 px |
| 显示应用胶囊 | 开 / 关 | 开 |
| 显示专辑名 | 开 / 关 | 开 |
| 显示音量控制 | 开 / 关 | 开 |
| 标题字号 | 12–20 px | 16 px |
| 卡片宽度 | 300–600 px | 360 px |
| 卡片高度 | 150–360 px | 180 px |

标题字号会带动歌手名、专辑名和时间文字一起调整。卡片宽高是默认尺寸，放好后仍然可以直接拖动调整。

## 翻译

QML 里写英文原文，用 `i18n()` 查翻译；需要上下文、域名或富文本时也可以用 `i18nc()`、`i18nd()`、`xi18n()`。译文放在 `package/org.meteorimpact.musiccard/contents/locale/<lang>/LC_MESSAGES/`，Plasma 按系统语言自动选，所以部件本身没有语言设置。

英文是源语言，不需要翻译文件。简体中文在 `po/zh_CN.po`。

加一种语言：

1. 把 `po/plasma_applet_org.meteorimpact.musiccard.pot` 复制成 `po/<lang>.po`，填好 `msgstr`。
2. 跑 `./dev/build-locale.sh`，把翻译编译进部件包。
3. 用 `./install.sh` 重装，再重启 plasmashell 让部件重新加载 QML 和翻译。

`./install.sh` 安装前会按 `po/*.po` 重新编译翻译，包里的 `.mo` 不会落后于译文。`./dev/check-translations.sh` 会检查 QML 里的每条文案是否都进了 `.po`，并报告未翻译或模糊的条目；`./dev/update-translations.sh` 会自动完成抽取、`msgmerge` 合并、检查和重新编译，缺翻译时会直接失败，避免悄悄装出英文界面。这些脚本都要装 gettext。

## 不安装也能预览

`dev/gallery` 会把两种外观的深浅两套配色、空闲态，以及几种不同宽高的面板紧凑条放在一张图里。`dev/preview.py` 用 PySide6 加载它，按真实尺寸存成 PNG：

```bash
python3 -m pip install -r dev/requirements.txt
python3 dev/preview.py dev/gallery/contents/ui/main.qml /tmp/gallery.png 2800
```

预览台通过 `dev/gallery/contents/ui/cards` 这个软链接引用部件本体，所以预览的就是最终安装的那份文件。它也会按系统语言加载部件包里的翻译。

展开大卡片有一份独立预览，包含深浅两套配色、两种外观、空闲态和允许的最小尺寸：

```bash
python3 dev/preview.py dev/gallery/contents/ui/expanded-preview.qml /tmp/expanded.png 2800
```

在真实 Plasma 里单独调试一个部件：

```bash
plasmawindowed org.meteorimpact.musiccard
```

## 目录结构

```
package/org.meteorimpact.musiccard/   部件本体，可直接安装
  metadata.json
  contents/config/main.xml            配置项定义
  contents/config/config.qml          注册三个配置页
  contents/ui/main.qml                PlasmoidItem、右键动作、两种 representation
  contents/ui/PlayerBridge.qml        MPRIS 桥：播放器选择、进度、控制方法
  contents/ui/WashCard.qml            封面晕染外观
  contents/ui/SplitCard.qml           封面切块外观
  contents/ui/ExpandedCard.qml        顶栏弹出层里的大卡片
  contents/ui/SourceIndicator.qml     封面右侧竖向多音源指示器与图标取色
  contents/ui/PlayerKicker.qml        顶部紧凑应用胶囊标签
  contents/ui/CompactCard.qml         自适应面板紧凑条
  contents/ui/configPanel.qml         顶栏设置页
  contents/ui/configExpanded.qml      展开卡片设置页
  contents/ui/configDesktop.qml       桌面设置页
  contents/ui/*.qml                   共用组件（封面、进度条、音量、按钮）
  contents/ui/ColorUtils.js           HSL 归一化、主色采样、明暗判断
  contents/ui/Format.js               时间格式化
  contents/ui/assets/*.svg            单色图标
  contents/locale/<lang>/LC_MESSAGES/ 编译好的翻译文件
po/
  plasma_applet_org.meteorimpact.musiccard.pot   翻译模板
  zh_CN.po                            简体中文翻译
dev/
  preview.py                          PySide6 离屏渲染
  gallery/                            深浅配色预览台，含空闲态、展开卡片和面板态
  build-locale.sh                     把 po 编译进部件包
  extract-strings.py                  从 i18n 家族调用重抽模板
  check-translations.sh               检查缺失、未翻译和模糊条目
  update-translations.sh              抽取、合并、检查、重编
prototype/                            A/B/C 三个方向和顶栏展开的 HTML 原型
  assets/                             原型里用的示例封面
screenshots/                          本文用到的截图
```

## 实现时踩过的坑

- 主题色用 `Kirigami.Theme`，Plasma 6.8 里 `PlasmaCore.Theme` 已经没有了。
- MPRIS 走 Plasma 自带的 `org.kde.plasma.private.mpris`，整个部件是纯 QML，没有 C++。`length` 和 `position` 的单位是微秒，显示前除 1e6。
- 枚举值：`Mpris.PlaybackStatus.Playing = 2`，`LoopStatus.None/Playlist/Track = 1/2/3`，`ShuffleStatus.Off/On = 1/2`。
- `Mpris2Model` 的第 0 行是 `MultiplexerModel`（`isMultiplexer === true`），每当有新音源开播就会自动改写聚合目标；`PlayerBridge` 过滤掉该行并直接绑定各音源独立的 `PlayerContainer`，从根源上避免后台新媒体强行抢占当前焦点。
- 未聚焦音源圆点通过 `Kirigami.ImageColors` 直接按系统图标名提取主色，再经 `ColorUtils.accentFrom()` 归一化明度与饱和度并按图标名缓存。
- KWin Wayland 下 Qt 6.8 的 `WheelHandler` 默认只接收 `PointerDevice.Mouse`，会丢弃上报为 `TouchPad` 或 `Unknown` 的指针轴滚动事件；改用 `MouseArea`（`acceptedButtons: Qt.NoButton` + `onWheel`）能在不影响左键点击的前提下兼容所有指针设备。
- Qt 6 的 Canvas 不能 `drawImage()` 一个 QML `Image` 项，画进去是空的。要传 URL 字符串让 Canvas 自己异步加载，在 `onImageLoaded` 里取色。
- Qt 6.6 起 `Item` 自带 `palette` 属性，所以传给外观的自定义色板叫 `uiPalette`。
- MPRIS 的 position 更新很粗，桥接层用 250ms 定时器本地推进位置，再在播放器事件里重新同步，否则进度条会一跳一跳。
- Qt 6.9 起 MultiEffect 的颜色调整是增量语义：`saturation` 0 表示不变，-1 是全灰。旧写法 `saturation: 1.0`（旧语义下等于不变）在新 Qt 上会把封面拉成过饱和、和原图对不上，所以 `MaskedImage` 现在只负责圆角和模糊，不动颜色。此外 `MultiEffect` 默认的 `maskThresholdMin: 0` 与 `maskSpreadAtMin: 0` 会把遮罩边缘所有非零半透明像素直接二值化拉满，导致圆角出现锯齿和亮边；显式设为 `maskThresholdMin: 0.5`、`maskSpreadAtMin: 1.0`，并在 `WashCard` 中先把模糊封面与深浅压暗渐变合成为一层再统一做圆角裁切，边角才干净平滑。
- 面板紧凑表示的尺寸由根节点上的 `Layout.*` 附加属性决定。不声明这组属性时，面板会把它当成图标大小的方块：之前 51px 高的顶栏只给紧凑条 43px 宽，内容就画到相邻部件上了。`CompactCard` 现在声明了 `Layout.minimumWidth`、`Layout.preferredWidth` 等尺寸提示。
- 面板里把 `Plasmoid.expanded` 设成 `true`，shell 就会在弹窗里显示 `fullRepresentation`；桌面上这个属性不用，`fullRepresentation` 本身就是桌面卡片。用 `Plasmoid.formFactor !== PlasmaCore.Types.Planar` 区分两种情况。弹窗底板、点击外部和 Esc 都由 shell 处理，部件只负责卡片尺寸和设置 `expanded`。

## 已知限制

- 只用 MPRIS 能提供的东西：没有歌词、频谱、播放列表，这些得靠播放器自己的接口。
- 封面取色是色相分桶加权的启发式算法，大面积灰阶的封面会退化成主题高亮色。
- 封面切块在 300×150 以下会挤，默认的 360×180 才是它设计时用的尺寸。
- 目前只有英文和简体中文两种语言，其他语言回退到英文原文。
- 紧凑条主要按水平面板调优。竖排面板里宽度会被限制成面板厚度，因此只会显示封面。

## 许可证

MIT，见 [LICENSE](LICENSE)。
