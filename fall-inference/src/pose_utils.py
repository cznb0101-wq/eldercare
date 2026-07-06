"""姿态特征计算工具。

将纯几何计算与 MediaPipe / OpenCV 解耦，便于单独测试摔倒判定规则。
所有函数只依赖坐标数据，不依赖任何推理框架。
"""
import math

import numpy as np

# MediaPipe Pose 关键点索引
LEFT_SHOULDER = 11
RIGHT_SHOULDER = 12
LEFT_HIP = 23
RIGHT_HIP = 24


def midpoint(p1, p2):
    return ((p1[0] + p2[0]) / 2.0, (p1[1] + p2[1]) / 2.0)


def angle_from_vertical(shoulder_mid, hip_mid):
    """躯干相对竖直方向的角度。

    站立时肩-髋连线接近竖直，角度接近 0；横躺/摔倒时接近 90。
    """
    dx = shoulder_mid[0] - hip_mid[0]
    dy = shoulder_mid[1] - hip_mid[1]
    if abs(dy) < 1e-6:
        return 90.0
    return math.degrees(math.atan2(abs(dx), abs(dy)))


def get_visible_points(landmarks, width, height, visibility_threshold=0.5):
    """把可见的归一化关键点转换为像素坐标列表。

    部分 MediaPipe 构建（Tasks API）不返回 visibility 或全为 0，
    此时退化为使用全部关键点，保证特征仍可计算。
    """
    points = []
    for lm in landmarks:
        vis = getattr(lm, "visibility", 1.0)
        if vis is None:
            vis = 1.0
        if vis >= visibility_threshold:
            points.append((lm.x * width, lm.y * height))
    if not points:
        points = [(lm.x * width, lm.y * height) for lm in landmarks]
    return points


def body_aspect_ratio(points):
    """人体关键点包围框的宽高比。

    站立时通常较小（高 > 宽）；横躺后宽高比明显变大。
    返回 (ratio, bbox)，bbox 为 (min_x, min_y, max_x, max_y)。
    """
    if not points:
        return 0.0, None
    xs = [p[0] for p in points]
    ys = [p[1] for p in points]
    min_x, max_x = min(xs), max(xs)
    min_y, max_y = min(ys), max(ys)
    width = max_x - min_x
    height = max_y - min_y
    ratio = 999.0 if height <= 1e-6 else width / height
    bbox = (int(min_x), int(min_y), int(max_x), int(max_y))
    return ratio, bbox


def center_y(points):
    """人体关键点的垂直中心（像素）。"""
    if not points:
        return None
    return float(np.mean([p[1] for p in points]))


def seconds_to_timestamp(seconds):
    """把秒数转换成 HH:MM:SS.mmm 字符串，用于 triggerTime 字段。"""
    if seconds is None:
        return None
    total_ms = int(round(seconds * 1000))
    hours, rem = divmod(total_ms, 3600 * 1000)
    minutes, rem = divmod(rem, 60 * 1000)
    secs, ms = divmod(rem, 1000)
    return f"{hours:02d}:{minutes:02d}:{secs:02d}.{ms:03d}"


class FallDecider:
    """基于规则的摔倒判定状态机。

    规则（文档初始阈值）：
      - 躯干角度 > angle_threshold 或 宽高比 > aspect_threshold  -> 横向姿态
      - 中心点下移速度 > drop_threshold                        -> 快速下落
      - 连续 fps*hold_ratio 帧横向，或「横向 + 快速下落」        -> 判定摔倒
    """

    def __init__(self, fps, angle_threshold=60.0, aspect_threshold=1.15,
                 drop_threshold=25.0, hold_ratio=0.5):
        self.fps = fps if fps and fps > 1 else 25.0
        self.angle_threshold = angle_threshold
        self.aspect_threshold = aspect_threshold
        self.drop_threshold = drop_threshold
        self.hold_frames = max(1, int(self.fps * hold_ratio))
        self._fall_frames = 0
        self._prev_center_y = None

    def update(self, torso_angle, aspect, cur_center_y):
        """输入单帧特征，返回 (is_fall_frame, drop_speed)。"""
        drop_speed = 0.0
        if cur_center_y is not None and self._prev_center_y is not None:
            drop_speed = cur_center_y - self._prev_center_y
        if cur_center_y is not None:
            self._prev_center_y = cur_center_y

        horizontal = torso_angle > self.angle_threshold or aspect > self.aspect_threshold
        sudden_drop = drop_speed > self.drop_threshold

        if horizontal:
            self._fall_frames += 1
        else:
            self._fall_frames = max(0, self._fall_frames - 1)

        is_fall = self._fall_frames >= self.hold_frames or (horizontal and sudden_drop)
        return is_fall, drop_speed
