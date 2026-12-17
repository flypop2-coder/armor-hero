# 八套铠甲打斗音效 · 0.131.0

本目录包含已经嵌入游戏的 272 段混音，使用网上下载的真实刀锋、挥击、电流录音，配合项目已有的 Kenney 打击与科幻素材。全部新增素材来自 CC0 音效包，逐条混音来源、变速、延迟、音量与文件校验值记录在 [manifest.json](manifest.json)。

炎龙、风鹰的原配音及原有人声、背景音乐保持原样。此次更新覆盖拳脚、武器、能量技能与命中音效。

| 铠甲 | 主要声音 |
|---|---|
| 地虎 | 沉重拳掌、土石撞击、裂地刀 |
| 黑犀 | 金属枪锋、水流感能量、重甲撞击 |
| 雪獒 | 厚重斧刃、金属碰撞、震雷重拳 |
| 帝皇 | 金属剑锋、能量爆发、护盾、电流蓄力 |
| 刑天 | 火刑剑、快枪、收魔掌、分阶段必杀 |
| 飞影 | 轻快破风、疾影刀、疾影箭、连续踢击 |
| 金刚 | 重拳、机械钻击、炮击、护盾 |
| 修罗 | 低沉刀锋、电弧、魔匕、炼狱劈斩 |

每套铠甲的 J/K 基础攻击各有五组破风声，以及多组命中和技能音效。挥击在出手阶段播放，撞击只在实际命中时触发。蓄力、施放、命中各自控制，帝皇 K 蓄力使用无缝边界的循环音，松键后淡出。音效嵌入 SWF，游玩时无需联网下载。

[混音试听](combat-preview.wav)（顺序：地虎、黑犀、雪獒、帝皇、刑天、飞影、金刚、修罗；每套约 2.4 秒）。

素材来源与致谢：

- StarNinjas：[20 Sword Sound Effects](https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes)，刀锋与格挡金属录音，CC0。
- artisticdude：[Swishes Sound Pack](https://opengameart.org/content/swishes-sound-pack)，轻重挥击，CC0。
- faxcorp：[Electricity Game Sound Pack](https://opengameart.org/content/electricity-game-sound-pack)，电流、蓄力、爆发、护盾与瞬移，CC0。
- Brian MacIntosh / BMacZero：[Electricity Sound Effects](https://opengameart.org/content/electricity-sound-effects-0)，Tesla 电弧录音，CC0。
- Kenney：[Impact Sounds](https://kenney.nl/assets/impact-sounds) 与 [Sci-Fi Sounds](https://kenney.nl/assets/sci-fi-sounds)，撞击、能量和爆炸，CC0。项目保留对应 License.txt。

新下载源文件位于 `sources/`，可编辑混音位于 `clips/`。构建脚本为 `tools/build_combat_audio_assets.py` 和 `tools/build_combat_audio.py`，运行验证记录位于 `build/combat-audio-qa/`。
