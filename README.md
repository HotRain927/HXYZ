# HXYZ · 滑县一中东校区

第一人称与第三人称校园漫游。穿过南门，到教室写几行字，在球场投篮，或者从荷塘上方飞过。四季、降雨和积雪可以在游戏内切换。

[**下载 Windows 64 位游戏**](https://github.com/HotRain927/HXYZ/releases/latest/download/HXYZ-Windows-x64.zip)　·　[**下载安卓 64 位 APK**](https://github.com/HotRain927/HXYZ/releases/latest/download/HXYZ-Android-arm64.apk)　·　[开发资源包](https://github.com/HotRain927/HXYZ/releases/latest/download/HXYZ-Assets.zip)　·　[全部版本](https://github.com/HotRain927/HXYZ/releases)

![教学楼与荷塘的傍晚](preview.jpg)

## 开始游戏

**安卓手机（ARM64）**　安装 `HXYZ-Android-arm64.apk` 后横屏游玩。左手推摇杆移动，推到底奔跑，右手滑动转向。点击「展翅」飞行，靠近门、座位或黑板会出现互动键。

1.0.7 版统一了安卓和 Windows 的大笑、螺旋后悬停音效。飞行时启动螺旋，松开摇杆或移动键，等角色开始上浮就能听到。继续移动会停止播放。

安卓在开场先完成两帧阴影绘制，再进入校园。四档画质均使用高精度阴影深度和 FXAA，减少广场地砖上的斜纹。安卓采用 Godot Mobile 渲染器，优先使用 Vulkan，Windows 继续使用 Forward+。加载时先初始化小尺寸的 3D 画面，再绘制原有动态天空和人物，显示南门前恢复所选画质。两端共享校园模型、材质贴图、烘焙光照和四季。移动端使用局部反射探针与教室墙角接触阴影，屏幕空间反射、环境遮蔽和间接光与电脑版有差异。首次安装默认「精细」并以 60 帧为目标，覆盖安装沿用已保存的设置。四档画质都会根据负载调整 3D 分辨率，触控界面保持屏幕分辨率。阴影范围、反射精度及实际帧率受设备和画质设置影响。

**Windows 电脑**　下载 `HXYZ-Windows-x64.zip`，完整解压后运行 `HXYZ/Campus.exe`。把 `Campus.pck` 和程序放在一起。无需安装 Godot。游戏从南门开始，单击画面进入操作。

| 操作 | 默认按键 |
| --- | --- |
| 移动、加速 | WASD、Shift |
| 开门、互动 | E、F |
| 跳跃、展翅或收翼 | 空格、双击空格 |
| 飞行下降、螺旋冲刺 | Q、Shift + T |
| 切换视角、摄影 | V、P |
| 动作轮盘、天气 | 长按鼠标中键、分号键 |
| 设置与改键 | Esc |

## 从源码运行

1. 获取本仓库代码及同版本的 `HXYZ-Assets.zip`。模型、烘焙光照和音效独立打包，单独下载源码无法运行。
2. 将资源包解压到仓库根目录，合并 `Godot` 文件夹。确认 `Godot/Huaxian.glb` 和 `Godot/project.godot` 在同一层。
3. 使用 Godot 4.8 标准版导入 `Godot/project.godot`。首次导入需要处理网格、贴图和光照文件。完成后按 F5。

安装 Godot 命令行工具后，也可以在仓库根目录运行以下检查。

```sh
godot --headless --editor --path Godot --import
godot --headless --fixed-fps 60 --path Godot --script ../Tests/GateDisplay.gd
godot --headless --fixed-fps 60 --path Godot --script ../Tests/Routes.gd
godot --headless --fixed-fps 60 --path Godot --script ../Tests/PhoneRendering.gd -- --phone-profile
godot --headless --rendering-method mobile --path Godot --script ../Tests/AndroidBoot.gd -- --phone-profile --touch-preview
godot --headless --fixed-fps 60 --path Godot --script ../Tests/ActionAudio.gd -- --phone-profile --touch-preview
godot --headless --path Godot --script ../Tests/FrameLoad.gd -- --phone-profile --touch-preview
```

`Godot` 目录包含游玩逻辑和着色器，`Tests` 包含回归检查。`Campus` 和 `Character` 收录辅助建模脚本。开发资源包已含可导入的网格，运行时无需重建模型。原始照片、个人资料、完整录音与本机制作工程不随仓库分发。

修改校园网格后，用 `godot --headless --path Godot --script ../Tests/PrepareMobile.gd -- --phone-profile --bake-walls` 重新生成安卓遮挡数据与启动图。修改荷塘网格或岸线后，用 `godot --headless --path Godot --script ../Tests/PreparePond.gd` 重新生成荷塘缓存。修改地表索引图、岸线、草地区域或绿篱布局后，用 `godot --headless --path Godot --script ../Tests/PrepareStart.gd` 更新安卓启动数据。导出 Android 预设时请在支持 Vulkan 的图形环境中使用 `--rendering-method mobile --rendering-driver vulkan`，以便将预编译着色器打包进安装包。

## 许可

项目代码按 [MIT](LICENSE) 授权。模型、贴图、音频、标志等资源另见 [NOTICE.md](NOTICE.md)。个人制作，非校方官方产品。建筑比例和校园布局按参考资料近似还原。
