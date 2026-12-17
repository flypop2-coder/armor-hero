# 修罗头部与神魔灭绝劈 · 0.131.2

使用内置 `image_gen`，以项目内的修罗造型照片和既有像素图为参考，重绘并细调头部。所有选定素材已保存到本项目。

- `XL-helmet-v3.png`：最终头部图集，6 × 4 布局、24 个全身姿势。银色尖顶、金色 V 形额饰、白银色额盘及红色中心、红色目镜、深色面罩；替换修罗 58 套动作以及头像、选人图。
- `XL-finisher-v2.png`：神魔灭绝劈专用图集，4 × 4 布局、16 个完整姿势。刀匕合戟、举戟、蓄势、重心前移、落劈、低位随挥、回收与复位。
- `final-prompts.json`：最终两套素材的完整提示词。
- `XL-helmet-v2.png` 和 `prompts.json`：头部第一版及生成记录，保留作过程参考。
- `manifest.json`：图集裁切范围、原生位图编号、位置与帧调度，可用于复现导入。

参考图片：`../xingtian/references/XL.jpg`；来源记录：`../xingtian/references/sources.json`。本次是参考造型重新制作像素素材。

修罗继续使用原有放大 12% 的人物尺寸。导入时提取完整人物与武器，以最近邻采样缩小，并按身体中心和脚底对齐；保留透明背景。头部新图存在跨名义单元格的武器，所以按实际完整轮廓裁切，避免丢失戟刃。程序没有重画或拼接头盔。

R 神魔灭绝劈使用 16 张离散姿势，动作、像素斩光、地面冲击与专用电流劈斩音效由同一技能时钟驱动。第 69 技能帧落劈命中；原 110 帧动作、1050 伤害、350 范围、750 能量消耗和 560 冷却配置保留。

技能特效在低分辨率位图中绘制，并以最近邻放大：合戟时聚拢粒子，举戟时沿刃上移，蓄势时双端电弧，劈落时紫白分层斩光，落点出现环形震荡、裂地亮线和碎屑。局部亮光避免遮住整个人物。

游戏文件：`../../build/armor-hero-shura-refinement-0.131.2.swf`。
源代码：`../../source/shura-refinement/XingtianSkill.as`。
构建：`.venv/bin/python tools/build_shura_refinement.py --ffdec /完整路径/ffdec`。
实测：`PLAYWRIGHT_MODULE=/完整路径/playwright node tests/shura-refinement.cjs`。
检查记录和实机截图：`../../build/shura-refinement-qa/`。
