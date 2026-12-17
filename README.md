# 铠甲勇士激斗传 · Armor Hero

用浏览器玩横版动作游戏。电脑版支持键盘双人对战和合作闯关，手机版提供横屏触控。24 关战役中，每五关进入一次黑暗对决，最后一关迎战九只黑魔兽。

![帝皇对战黑魔兽](build/taptap-store-0.135.7/游戏截图/03-帝皇对战黑魔兽.jpg)

## 本地运行

已含电脑版 **0.135.10**、手机网页版 **0.1.11** 的 SWF、音乐和 Ruffle 0.6.0 引擎。准备 Python 3.9 或更高版本，无需 Flash 插件或重新编译。

```sh
git clone https://github.com/flypop2-coder/armor-hero.git
cd armor-hero
python3 tools/serve.py
```

浏览器会打开 [版本选择页](http://127.0.0.1:61144/)。macOS 也可以双击 `启动游戏.command`。Windows 可将命令里的 `python3` 换成 `py -3`。停止服务时在终端按 Ctrl+C。

- **电脑**　A / D 移动，J / K 攻击。详情见[使用说明](使用说明.txt)和[刑天四铠说明](刑天四铠说明.txt)。
- **手机**　在可信的同一 Wi-Fi 下运行 `python3 手机版/tools/serve_mobile.py`，用手机打开终端显示的局域网地址。预览服务器会共享项目目录，使用后请关闭。详见[触屏说明](手机版/使用说明.txt)。

## 开发与打包

| 路径 | 内容 |
| --- | --- |
| `source/`、`手机版/source/` | 不同开发阶段的 ActionScript、战役逻辑、角色技能和触控适配 |
| `runtime/`、`手机版/web/` | 网页播放器、音频、缓存、触屏和 Ruffle 引擎 |
| `手机版/douyin/` | 抖音小游戏适配。发布自己的版本前请用 `手机版/tools/configure.py` 配置自己的 AppID 与 HTTPS 资源地址 |
| `assets/`、`audio-assets/` | 角色图集、动作视频、音乐、分轨、音效和来源清单 |
| `build/`、`手机版/web/assets/` | SWF 游戏包。当前版本路径见两个 HTML 入口 |
| `tools/`、`tests/` | SWF 处理工具、素材处理脚本和回归测试 |

在项目根目录运行 `python3 tools/package_web.py` 可将当前游戏打包到 `build/web-publish/`。该命令会重建输出目录，生成静态文件、gzip 副本和 SHA-256 清单。部署静态站点时只需使用这个目录。

战斗脚本按版本在已有 SWF 上增量修改。各工具的输入、输出版本见脚本开头，历史脚本可能覆盖同版本文件。修改前建议另存副本。部分工具需要 JDK、JPEXS FFDec、Pillow、NumPy 或 SciPy。使用 FFDec 时按脚本参数传入 `--ffdec`，或为读取环境变量的脚本设置 `FFDEC_JAR`。

### 重建当前版本

`tools/build_xingtian_arcade.py` 从仓库里的电脑版 0.135.9 和手机版 0.1.10 读取上一版时间轴，再导入 `assets/xingtian-arcade/` 中的动作帧。它会覆盖两个当前版本的 SWF，建议在干净的副本中运行。以下为 macOS / Linux 示例。

```sh
python3 -m venv .venv
.venv/bin/python -m pip install numpy Pillow
.venv/bin/python tools/build_xingtian_arcade.py
git diff --exit-code -- build/armor-hero-web-0.135.10.swf 手机版/web/assets/armor-mobile-web-0.1.11.swf
```

若最后一条命令没有输出且退出码为 0，说明两个生成文件均与提交的版本一致。历史版本的构建与测试资料分散在 `build/` 下。仓库保留了各阶段 SWF、参考脚本、动作帧、音频及来源索引，省略本机记录、日志和重复打包产物。原始版本记录中的部分路径指向当时的测试输出。

### 测试

使用 Node.js 在本地运行触控与画面测试。

```sh
node 手机版/tests/adapter-events.cjs
node 手机版/tests/native-present.cjs
```

运行双端回归测试还需要 Chrome 和 Playwright。先启动本地服务，再在另一终端执行以下命令。激励视频测试使用模拟广告。

```sh
npm install --no-save --package-lock=false playwright
export GAME_BASE=http://127.0.0.1:61144
node tests/rewarded-ads.cjs
node tests/rewarded-ads.cjs --mobile
node tests/battle-flow.cjs
node tests/battle-flow.cjs --mobile
```

## 推广视频

[推广视频素材剪辑](推广视频素材剪辑/) 中的三段对战视频可直接播放。完整解说版和男声解说版原本指向同一份 342,775,914 字节的 MP4。仓库以 8 个分卷保存这份视频，无转码。运行以下命令会校验 SHA-256 并恢复两个文件名。游玩无需执行这一步。

```sh
python3 tools/restore_video.py
```

如需接入 TapTap 广告，请在加载 `runtime/taptap-ads.js` 前设置自己的 `window.armorAdUnitId`。

## 许可与素材来源

本项目原创部分使用 [Apache-2.0](LICENSE)。第三方内容沿用各自的许可和署名，详见 [NOTICE](NOTICE)。仓库包含原游戏、角色、影视原声和音乐等素材，未单独核实各项素材的再授权范围。

- [Ruffle MIT](runtime/ruffle/LICENSE_MIT) · [Ruffle Apache-2.0](runtime/ruffle/LICENSE_APACHE)
- [战斗音效来源](audio-assets/combat-v3/SOURCES.json) · [打击音效来源](audio-assets/combat-v4/SOURCES.json) · [帝皇原声说明](audio-assets/emperor-v5/README.md)
