# 测试视频目录

将测试视频放入本目录后运行 `python src/batch_test.py`。建议准备约 12 个视频覆盖不同姿态：

| 文件名 | 真实标签 | 期望结果 |
|--------|----------|----------|
| fall_01.mp4 | 摔倒 | 检测到跌倒 |
| fall_02.mp4 | 摔倒 | 检测到跌倒 |
| fall_03.mp4 | 摔倒 | 检测到跌倒 |
| normal_01.mp4 | 正常走动 | 未检测到 |
| normal_02.mp4 | 正常站立 | 未检测到 |
| sit_01.mp4 | 坐下 | 未检测到 |
| sit_02.mp4 | 坐下 | 未检测到 |
| lie_01.mp4 | 主动躺下 | 视场景而定 |
| bend_01.mp4 | 弯腰捡东西 | 未检测到 |
| bend_02.mp4 | 弯腰 | 未检测到 |
| squat_01.mp4 | 下蹲 | 未检测到 |
| walk_01.mp4 | 正常走动 | 未检测到 |

视频文件本身不纳入版本控制（见根目录 `.gitignore`）。公开测试视频可从 UR Fall Detection Dataset、Le2i Fall Detection Dataset 等公开数据集获取，或自行录制模拟片段。
