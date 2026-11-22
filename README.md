# Music Card · Plasma 6 音乐卡片

一个给自己写的 KDE Plasma 6 桌面/面板音乐部件：读当前任意 MPRIS 播放器（Open Orpheus、Chromium、Elisa…），
两种外观可自由切换，颜色按配色方案（深/浅）自动适配。

![外观对照](screenshots/gallery.png)

## 功能

- **两种外观，随时切换**
  - **A · 封面晕染**：整张封面模糊铺底，再用封面主色做 HSL 归一化叠加。深色配色取暗 L、浅色配色取亮 L，两种主题下文字对比都够。
  - **C · 封面切块**：左边满高封面、右边信息区；底板颜色跟随系统配色（BreezeDark → 深色，BreezeLight → 浅色），强调色（进度、播放键、循环/随机）取自封面。
  - 切换方式：右键部件 →「切换为封面切块 / 切换为封面晕染」；或右键 →「配置」→ 外观。
- **控制**：播放/暂停、上一首、下一首、可点可拖的进度条、音量（静音 + 滑杆）、循环（关/列表/单曲）、随机。
- **播放器跟随**：自动选「正在播放」的播放器；暂停时保留当前曲目，不会跳到一个空的播放器。
- **空闲态**：没有播放器时保留卡片，显示「未在播放」，控件置灰。
- **面板模式**：塞进顶栏/任务栏时用紧凑条（封面 + 标题 + 上一首/播放/下一首 + 底部进度线）。
- **交互**：单击封面唤起播放器窗口、双击卡片空白处播放/暂停、滚轮调音量（带 Plasma OSD）、右键菜单。

## 安装

```bash
./install.sh           # 安装到 ~/.local/share/plasma/plasmoids/
# 或者手动：
kpackagetool6 --type Plasma/Applet --install package/org.meteorimpact.musiccard
kpackagetool6 --type Plasma/Applet --upgrade package/org.meteorimpact.musiccard   # 更新
```

装好后：桌面右键 →「添加部件」→ 搜「音乐卡片」，拖到桌面即可。

卸载：

```bash
kpackagetool6 --type Plasma/Applet --remove org.meteorimpact.musiccard
```

## 配置项（右键 → 配置）

| 项 | 取值 | 默认 |
|---|---|---|
| 外观 | 封面晕染（A） / 封面切块（C） | 封面晕染 |
| 显示 · 专辑名 | 开 / 关 | 开 |
| 显示 · 音量控制 | 开 / 关 | 开 |

## 目录结构

```
package/org.meteorimpact.musiccard/   部件本体（可安装）
  metadata.json
  contents/config/main.xml            配置项定义
  contents/config/config.qml          配置页注册
  contents/ui/main.qml                PlasmoidItem 入口、右键动作、双 representation
  contents/ui/PlayerBridge.qml        MPRIS 桥：播放器选择、进度插值、控制方法
  contents/ui/WashCard.qml            外观 A
  contents/ui/SplitCard.qml           外观 C
  contents/ui/CompactCard.qml         面板紧凑条
  contents/ui/{CoverArt,MaskedImage,TintedIcon,IconButton,SeekBar,VolumeControl,PlayButton}.qml
  contents/ui/ColorUtils.js           HSL 归一化、主色采样、明暗判断
  contents/ui/Format.js               时间格式化
  contents/ui/assets/*.svg            单色图标
dev/                                  开发辅助（不安装）
  preview.py                          PySide6 离屏预览器：按真实尺寸抓图
  gallery/                            深浅配色 + 播放/空闲状态的对照台
prototype/                            HTML 原型（A/B/C 三方向，供对照）
docs/                                 截图
```

## 开发预览

不需要装到桌面、也不需要重启 plasmashell：

```bash
python3 dev/preview.py dev/gallery/contents/ui/main.qml /tmp/gallery.png 2800
```

预览台通过 `dev/gallery/contents/ui/cards` 这个软链接直接用部件本体里的 QML 组件。
在真实 Plasma 里调试单个部件：

```bash
plasmawindowed org.meteorimpact.musiccard
```

## 实现要点（踩过的坑）

- 颜色/主题用 **Kirigami.Theme**；Plasma 6.8 里 `PlasmaCore.Theme` 已经不存在。
- MPRIS 用 Plasma 自带的 `org.kde.plasma.private.mpris`（`Mpris2Model` / `PlayerContainer`），纯 QML 即可，无需 C++。
  - `length` / `position` 单位是**微秒**，显示前除 1e6。
  - 枚举：`Mpris.PlaybackStatus.Playing=2`、`LoopStatus.None/Playlist/Track=1/2/3`、`ShuffleStatus.Off/On=1/2`。
  - KMPRIS 默认只给第 0 个播放器，需要自己扫描 `currentIndex` 找正在播放的那个。
- 封面模糊/圆角/图标着色都用 **QtQuick.Effects `MultiEffect`**。
- **Qt 6 的 Canvas 不能 `drawImage(QML Image item)`**（画进去是空的），要传 URL 字符串让 Canvas 自己异步加载，
  加载完走 `onImageLoaded` 再取色。这是取色功能的坑点。
- 部件里 `Item` 已有 `palette` 属性（Qt 6.6+），自定义色板属性不能叫 `palette`，这里用 `uiPalette`。

## 已知限制

- 只做 MPRIS 能提供的东西：没有歌词、没有频谱、没有播放列表（这些需要播放器自己的接口）。
- 封面取色是「色相分桶加权」的启发式主色，个别封面（大面积灰阶）会退化成主题高亮色。
- C 外观在极窄（< 300×150）时标题可能被压缩，建议保持默认尺寸。
- 需要在 Plasma 6.x + KF6 + Qt 6.5 以上（`MultiEffect`）。

## 状态

- 已安装到本机 `~/.local/share/plasma/plasmoids/org.meteorimpact.musiccard`，并替换了桌面右上角原来的 C++ mediacontroller。
- 原桌面配置备份：`~/.config/plasma-org.kde.plasma.desktop-appletsrc.bak-musiccard`。
  恢复：把备份覆盖回 appletsrc，然后 `systemctl --user restart plasma-plasmashell`。
