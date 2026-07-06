"""批量摔倒检测测试。

遍历 videos/ 目录下所有视频，逐个推理并生成标注视频与单视频 JSON，
最终汇总为 outputs/summary.json，供测试报告与后端批量接入使用。

用法：
    python batch_test.py --elderly-id 1
"""
import argparse
import json
from pathlib import Path

from infer_fall import analyze_video

VIDEO_SUFFIXES = {".mp4", ".avi", ".mov", ".mkv"}


def main():
    parser = argparse.ArgumentParser(description="批量摔倒检测测试")
    parser.add_argument("--videos", default="videos", help="视频目录")
    parser.add_argument("--outputs", default="outputs", help="输出目录")
    parser.add_argument("--elderly-id", type=int, default=1, help="关联老人 ID")
    args = parser.parse_args()

    video_dir = Path(args.videos)
    output_dir = Path(args.outputs)
    output_dir.mkdir(parents=True, exist_ok=True)

    videos = sorted(p for p in video_dir.glob("*") if p.suffix.lower() in VIDEO_SUFFIXES)
    if not videos:
        print(f"未在 {video_dir} 找到视频文件，请放入 .mp4 等测试视频后重试。")
        return

    all_results = []
    for video_path in videos:
        print(f"Testing {video_path.name} ...")
        out_video = output_dir / f"{video_path.stem}_result.mp4"
        out_json = output_dir / f"{video_path.stem}_result.json"
        result = analyze_video(video_path, out_video, out_json, args.elderly_id)
        all_results.append({
            "videoName": result["videoName"],
            "detected": result["detected"],
            "eventType": result["eventType"],
            "riskLevel": result["riskLevel"],
            "triggerTime": result["triggerTime"],
            "torsoAngle": result["features"]["torsoAngle"],
            "bodyAspectRatio": result["features"]["bodyAspectRatio"],
            "centerDropSpeed": result["features"]["centerDropSpeed"],
            "message": result["message"],
        })

    summary_path = output_dir / "summary.json"
    with open(summary_path, "w", encoding="utf-8") as f:
        json.dump(all_results, f, ensure_ascii=False, indent=2)
    print(f"Done. {len(all_results)} 个视频，汇总已保存到 {summary_path}")


if __name__ == "__main__":
    main()
