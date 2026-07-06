"""单视频摔倒检测推理。

流程：OpenCV 逐帧读取 -> MediaPipe Pose 提取关键点 -> 计算躯干角度 /
人体宽高比 / 中心点下移速度 -> 规则判定是否疑似摔倒 -> 输出标注视频和
JSON 检测结果（字段与后端 /api/fall-event/add 契约一致）。

用法：
    python infer_fall.py --video videos/fall_01.mp4 \
        --out outputs/fall_01_result.mp4 \
        --json outputs/fall_01_result.json \
        --elderly-id 1
"""
import argparse
import json
from pathlib import Path

import cv2

from pose_backend import POSE_CONNECTIONS, PoseEstimator
from pose_utils import (
    FallDecider,
    LEFT_HIP,
    LEFT_SHOULDER,
    RIGHT_HIP,
    RIGHT_SHOULDER,
    angle_from_vertical,
    body_aspect_ratio,
    center_y,
    get_visible_points,
    midpoint,
    seconds_to_timestamp,
)


def _draw_pose(frame, landmarks, width, height):
    """在帧上手动绘制关键点与骨架连线，避免依赖 solutions.drawing_utils。"""
    pts = [(int(lm.x * width), int(lm.y * height)) for lm in landmarks]
    for a, b in POSE_CONNECTIONS:
        if a < len(pts) and b < len(pts):
            cv2.line(frame, pts[a], pts[b], (0, 200, 255), 2)
    for x, y in pts:
        cv2.circle(frame, (x, y), 3, (0, 0, 255), -1)


def analyze_video(video_path, output_path=None, json_path=None, elderly_id=1):
    cap = cv2.VideoCapture(str(video_path))
    if not cap.isOpened():
        raise RuntimeError(f"无法打开视频：{video_path}")

    fps = cap.get(cv2.CAP_PROP_FPS)
    if not fps or fps <= 1:
        fps = 25.0
    width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
    height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))

    writer = None
    if output_path:
        Path(output_path).parent.mkdir(parents=True, exist_ok=True)
        fourcc = cv2.VideoWriter_fourcc(*"mp4v")
        writer = cv2.VideoWriter(str(output_path), fourcc, fps, (width, height))

    decider = FallDecider(fps)
    total_frames = 0
    first_trigger_time = None
    max_torso_angle = 0.0
    max_aspect_ratio = 0.0
    max_drop_speed = 0.0
    trigger_features = None  # 触发摔倒那一刻的特征快照

    with PoseEstimator() as pose:
        while True:
            ret, frame = cap.read()
            if not ret:
                break
            total_frames += 1
            current_time = total_frames / fps

            rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
            landmarks = pose.process(rgb, current_time * 1000)

            status = "NO_PERSON"
            torso_angle = 0.0
            aspect = 0.0
            drop_speed = 0.0
            is_fall_frame = False

            if landmarks:
                shoulder_mid = midpoint(
                    (landmarks[LEFT_SHOULDER].x * width, landmarks[LEFT_SHOULDER].y * height),
                    (landmarks[RIGHT_SHOULDER].x * width, landmarks[RIGHT_SHOULDER].y * height),
                )
                hip_mid = midpoint(
                    (landmarks[LEFT_HIP].x * width, landmarks[LEFT_HIP].y * height),
                    (landmarks[RIGHT_HIP].x * width, landmarks[RIGHT_HIP].y * height),
                )
                torso_angle = angle_from_vertical(shoulder_mid, hip_mid)

                points = get_visible_points(landmarks, width, height)
                aspect, bbox = body_aspect_ratio(points)
                cur_center_y = center_y(points)

                is_fall_frame, drop_speed = decider.update(torso_angle, aspect, cur_center_y)

                max_torso_angle = max(max_torso_angle, torso_angle)
                max_aspect_ratio = max(max_aspect_ratio, aspect)
                max_drop_speed = max(max_drop_speed, drop_speed)

                if is_fall_frame:
                    status = "FALL"
                    if first_trigger_time is None:
                        first_trigger_time = current_time
                        trigger_features = {
                            "torsoAngle": round(torso_angle, 2),
                            "bodyAspectRatio": round(aspect, 2),
                            "centerDropSpeed": round(drop_speed, 2),
                        }
                else:
                    status = "NORMAL"

                if writer:
                    if bbox:
                        x1, y1, x2, y2 = bbox
                        cv2.rectangle(frame, (x1, y1), (x2, y2), (0, 255, 0), 2)
                    _draw_pose(frame, landmarks, width, height)

            if writer:
                label = f"{status} angle={torso_angle:.1f} aspect={aspect:.2f} drop={drop_speed:.1f}"
                color = (0, 0, 255) if is_fall_frame else (255, 255, 255)
                cv2.putText(frame, label, (20, 40), cv2.FONT_HERSHEY_SIMPLEX, 0.8, color, 2)
                writer.write(frame)

    cap.release()
    if writer:
        writer.release()

    detected = first_trigger_time is not None
    features = trigger_features or {
        "torsoAngle": round(max_torso_angle, 2),
        "bodyAspectRatio": round(max_aspect_ratio, 2),
        "centerDropSpeed": round(max_drop_speed, 2),
    }
    result = {
        "elderlyId": elderly_id,
        "videoName": Path(video_path).name,
        "detected": detected,
        "eventType": "fall" if detected else "normal",
        "riskLevel": "high" if detected else "low",
        "triggerTime": seconds_to_timestamp(first_trigger_time),
        "features": features,
        "message": "检测到疑似跌倒" if detected else "未检测到明显跌倒",
    }

    if json_path:
        Path(json_path).parent.mkdir(parents=True, exist_ok=True)
        with open(json_path, "w", encoding="utf-8") as f:
            json.dump(result, f, ensure_ascii=False, indent=2)

    return result


def main():
    parser = argparse.ArgumentParser(description="MediaPipe 摔倒检测单视频推理")
    parser.add_argument("--video", required=True, help="输入视频路径")
    parser.add_argument("--out", default=None, help="输出标注视频路径")
    parser.add_argument("--json", default=None, help="输出 JSON 结果路径")
    parser.add_argument("--elderly-id", type=int, default=1, help="关联老人 ID")
    args = parser.parse_args()

    result = analyze_video(args.video, args.out, args.json, args.elderly_id)
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
