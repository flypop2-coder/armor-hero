# 八套铠甲打击音效 · 0.132.0

针对“打击没有力量感”重做 358 段音效：替换原 272 段，新增 86 段独立命中变化。炎龙、风鹰保留原声音；人声与背景音乐素材保留。

| 铠甲 | 专用声音方向 |
|---|---|
| 地虎 | 土石重击、裂地刀、落地碎石 |
| 黑犀 | 硬甲拳击、枪锋穿刺、水压爆发 |
| 雪獒 | 沉重斧刃、金属闷击、短促震雷 |
| 帝皇 | 厚重拳击、明亮剑锋、宽厚能量冲击 |
| 刑天 | 利落拳掌、火刑剑切击、快枪爆破 |
| 飞影 | 短促连踢、轻刀快斩、疾影箭穿透 |
| 金刚 | 机械重拳、钻头咬合、重炮冲击 |
| 修罗 | 低沉刀锋、魔匕突刺、电弧炼狱劈斩 |

拳脚用新的撞击录音构成接触瞬间，加上身体冲击、甲片与元素材质。重点补强 220–2200 Hz 的可听撞击；重击增加短促的压缩密度，峰值仍受控。出招破风和蓄势降低，命中时声音突出；配音播放期间，接触声采用独立的音量控制，避免被全部压低。

普通拳、踢击、重拳和重踢使用不同素材。武器与能量技能按铠甲和招式选择命中音色；刑天、飞影、金刚必杀随掌／腿、刀／钻、枪／炮三个阶段变化。飞行道具在生成时记录声音类型，命中时仍使用对应武器声。修罗神魔灭绝劈的第 69 帧动作与释放音效仍同步。

`clips/` 内为已嵌入 SWF 的单声道 44.1 kHz、16-bit PCM 文件，离线可播放。`manifest.json` 记录每一段的图层、来源、滤波、变速、音量与校验值。

- [新版片段](combat-preview.wav)：依次为地虎、黑犀、雪獒、帝皇、刑天、飞影、金刚、修罗，每套 2.7 秒。
- [前后对照](before-after.wav)：同一顺序，每套先旧版 2.7 秒，再新版 2.7 秒；包含拳、腿、武器和重击。

新增原始素材：

- Independent.nu（qubodup 整理）：[37 hits/punches](https://opengameart.org/content/37-hitspunches)，CC0。
- Brian MacIntosh / BMacZero：[Metal Impact Sounds](https://opengameart.org/content/metal-impact-sounds)，CC0。
- qubodup：[Earth Element Magic Spell](https://opengameart.org/content/earth-element-magic-spell)，CC0。
- ezwa（qubodup 剪辑）：[6 Short water splashes](https://opengameart.org/content/6-short-water-splashes)，CC0。

继续使用已下载的 StarNinjas 刀锋、artisticdude 破风、faxcorp 与 BMacZero 电流、Kenney 撞击与科幻音效。完整来源、原网页许可证据与文件校验见 [SOURCES.json](SOURCES.json) 和 `sources/`。

构建：`tools/build_combat_audio_v4_assets.py`、`tools/build_combat_audio_v4.py`。
运行验证：`tests/combat-audio-v4.cjs`；记录：`build/combat-v4-qa/`。

353 项实机检查通过，覆盖八套铠甲的 38 个技能、24 组拳脚、挥空、命中、分阶段必杀、帝皇循环蓄力、暂停恢复、双人混音与退出清理。实际 Web Audio 输出无削波。原有 143 个受保护声音定义及所有人物图像和时间轴逐字节保留。
