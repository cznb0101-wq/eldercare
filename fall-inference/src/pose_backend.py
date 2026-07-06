"""姿态估计后端抽象。

不同版本的 MediaPipe 暴露的 API 不同：
  - 旧版（<=0.10.x 部分构建）提供 mp.solutions.pose（教程常用）；
  - 新版仅提供 Tasks API（mediapipe.tasks.python.vision.PoseLandmarker），
    需要一个 .task 模型文件。

本模块统一为 PoseEstimator：给定 RGB 帧，返回归一化关键点列表
（每个元素含 .x / .y / .visibility）。infer_fall.py 只依赖这个抽象，
无需关心底层用的是哪套 API。
"""
import os
import urllib.request
from pathlib import Path

import mediapipe as mp

POSE_CONNECTIONS = [
    (11, 12), (11, 23), (12, 24), (23, 24),
    (11, 13), (13, 15), (12, 14), (14, 16),
    (23, 25), (25, 27), (24, 26), (26, 28),
]

_MODEL_URL = ("https://storage.googleapis.com/mediapipe-models/pose_landmarker/"
              "pose_landmarker_lite/float16/1/pose_landmarker_lite.task")
_MODEL_DIR = Path(__file__).resolve().parent.parent / "models"
_MODEL_PATH = _MODEL_DIR / "pose_landmarker_lite.task"


def _has_legacy_solutions():
    return hasattr(mp, "solutions") and hasattr(mp.solutions, "pose")


def _ensure_task_model():
    if _MODEL_PATH.exists():
        return _MODEL_PATH
    _MODEL_DIR.mkdir(parents=True, exist_ok=True)
    print(f"下载 Pose 模型到 {_MODEL_PATH} ...")
    urllib.request.urlretrieve(_MODEL_URL, _MODEL_PATH)
    return _MODEL_PATH


class PoseEstimator:
    """上下文管理器，process(rgb, timestamp_ms) 返回关键点列表或 None。"""

    def __init__(self):
        self._backend = None
        self._impl = None

    def __enter__(self):
        if _has_legacy_solutions():
            self._backend = "legacy"
            self._impl = mp.solutions.pose.Pose(
                static_image_mode=False,
                model_complexity=1,
                smooth_landmarks=True,
                enable_segmentation=False,
                min_detection_confidence=0.5,
                min_tracking_confidence=0.5,
            )
        else:
            self._backend = "tasks"
            from mediapipe.tasks import python as mp_python
            from mediapipe.tasks.python import vision
            model_path = _ensure_task_model()
            options = vision.PoseLandmarkerOptions(
                base_options=mp_python.BaseOptions(model_asset_path=str(model_path)),
                running_mode=vision.RunningMode.VIDEO,
            )
            self._impl = vision.PoseLandmarker.create_from_options(options)
        return self

    def __exit__(self, exc_type, exc, tb):
        if self._impl is not None:
            self._impl.close()

    @property
    def backend(self):
        return self._backend

    def process(self, rgb_frame, timestamp_ms):
        if self._backend == "legacy":
            result = self._impl.process(rgb_frame)
            if result.pose_landmarks:
                return result.pose_landmarks.landmark
            return None

        mp_image = mp.Image(image_format=mp.ImageFormat.SRGB, data=rgb_frame)
        result = self._impl.detect_for_video(mp_image, int(timestamp_ms))
        if result.pose_landmarks:
            return result.pose_landmarks[0]
        return None
