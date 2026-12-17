# 刑天动作素材

以本项目的刑天皮套参考照校正头盔、胸甲、腰带和胫甲的位置。用游戏包中炎龙与风鹰的行走、待机和首段出拳核对画面比例、像素边缘和停帧时间。

model.png 是为项目生成的正侧、纯侧两视图底稿，提示词见 model-prompt.txt。身体与四肢分层，按脚底、膝、髋、肩、肘和腕设置关节。游戏内展示的是这套铠甲重新编排的二维动画。

1. 在项目根目录运行 .venv/bin/python tools/render_xingtian_arcade.py 生成每秒 32 帧、带透明通道的无损母片 motion.mkv。该步骤需安装 FFmpeg、NumPy、SciPy 和 Pillow。
2. 同一脚本解码母片并逐字节核对，再按动作时序取帧。frames.json 的 sampleFrame 记录从零开始的母片帧号，sequences 保存对应的去重图集索引。video-poses.png 由解码后的像素组成。
3. 运行 .venv/bin/python tools/build_xingtian_arcade.py 导入桌面及手机网页资源。构建时核对原来的打击、位移和受击控制标签及各动作的总帧数。
4. game-preview.mp4 为桌面浏览器实机录屏。游戏页面只需加载对应的 SWF。
