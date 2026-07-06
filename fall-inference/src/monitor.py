"""文件夹监听式跌倒监测服务（方案 B）。

模拟"无硬件"的持续监控：脚本常驻运行，持续盯着 videos/ 目录，
一旦有新视频文件被放入（手动拷贝或其他程序生成），就自动：
  1. 复用 infer_fall.analyze_video 做姿态检测 + 跌倒判定；
  2. 生成标注视频与结果 JSON 到 outputs/；
  3. 若检测到跌倒，实时把结果 POST 到后端 /api/fall-event/add 生成预警。

已处理过的文件会记录在 outputs/.monitor_state.json，重启后不会重复处理。

用法：
    # 持续监听（后端已在 8080 运行时会自动上报）
    python src/monitor.py --elderly-id 1

    # 启动时先把目录里已存在的视频也处理一遍
    python src/monitor.py --process-existing

    # 后端没启动时，只做检测不上报
    python src/monitor.py --no-submit
"""
import argparse
import json
import time
from pathlib import Path

from infer_fall import analyze_video

try:
    from submit_result import DEFAULT_ENDPOINT, submit, to_payload
except Exception:  # pragma: no cover - 仅在 requests 缺失等极端情况下兜底
    DEFAULT_ENDPOINT = "http://localhost:8080/api/fall-event/add"
    submit = None
    to_payload = None

VIDEO_SUFFIXES = {".mp4", ".avi", ".mov", ".mkv"}
STATE_FILE_NAME = ".monitor_state.json"


def _load_state(state_path):
    if state_path.exists():
        try:
            with open(state_path, "r", encoding="utf-8") as f:
                return set(json.load(f).get("processed", []))
        except (json.JSONDecodeError, OSError):
            return set()
    return set()


def _save_state(state_path, processed):
    state_path.parent.mkdir(parents=True, exist_ok=True)
    with open(state_path, "w", encoding="utf-8") as f:
        json.dump({"processed": sorted(processed)}, f, ensure_ascii=False, indent=2)


def _is_file_stable(path, wait=1.0):
    """判断文件是否拷贝完成：短暂间隔前后大小不变则认为稳定。"""
    try:
        size1 = path.stat().st_size
    except OSError:
        return False
    if size1 == 0:
        return False
    time.sleep(wait)
    try:
        size2 = path.stat().st_size
    except OSError:
        return False
    return size1 == size2


def _process_one(video_path, output_dir, elderly_id, endpoint, do_submit):
    print(f"[{time.strftime('%H:%M:%S')}] 发现新视频：{video_path.name}，开始检测 ...")
    out_video = output_dir / f"{video_path.stem}_result.mp4"
    out_json = output_dir / f"{video_path.stem}_result.json"
    result = analyze_video(video_path, out_video, out_json, elderly_id)

    tag = "⚠ 检测到跌倒" if result["detected"] else "正常"
    print(f"    结果：{tag} | risk={result['riskLevel']} "
          f"| triggerTime={result['triggerTime']} | 特征={result['features']}")

    if result["detected"] and do_submit:
        if submit is None or to_payload is None:
            print("    [跳过上报] requests 不可用，无法提交后端。")
        else:
            try:
                payload = to_payload(result, elderly_id)
                resp = submit(payload, endpoint)
                print(f"    已上报后端 -> {json.dumps(resp, ensure_ascii=False)}")
            except Exception as exc:  # 后端未启动 / 网络异常，不影响监控继续
                print(f"    [上报失败] {exc}（后端是否已在 {endpoint} 启动？）")
    return result


def monitor(videos_dir, outputs_dir, elderly_id, endpoint,
            interval, do_submit, process_existing):
    video_dir = Path(videos_dir)
    output_dir = Path(outputs_dir)
    video_dir.mkdir(parents=True, exist_ok=True)
    output_dir.mkdir(parents=True, exist_ok=True)
    state_path = output_dir / STATE_FILE_NAME

    processed = _load_state(state_path)

    if not process_existing:
        # 不处理历史文件：把当前已有的视频标记为已处理，只等新增文件
        for p in video_dir.glob("*"):
            if p.suffix.lower() in VIDEO_SUFFIXES:
                processed.add(p.name)
        _save_state(state_path, processed)

    print("=" * 60)
    print("跌倒监测服务已启动（方案 B：文件夹监听）")
    print(f"  监听目录 : {video_dir.resolve()}")
    print(f"  输出目录 : {output_dir.resolve()}")
    print(f"  轮询间隔 : {interval}s | 关联老人ID: {elderly_id}")
    print(f"  实时上报 : {'开启 -> ' + endpoint if do_submit else '关闭 (--no-submit)'}")
    print(f"  历史文件 : {'一并处理' if process_existing else '忽略，仅处理新增'}")
    print("  提示：把测试视频（.mp4/.avi/.mov/.mkv）拷贝进监听目录即可自动检测。")
    print("  按 Ctrl+C 停止。")
    print("=" * 60)

    try:
        while True:
            current = sorted(
                p for p in video_dir.glob("*")
                if p.suffix.lower() in VIDEO_SUFFIXES
            )
            for video_path in current:
                if video_path.name in processed:
                    continue
                if not _is_file_stable(video_path):
                    # 文件可能还在拷贝，下一轮再试
                    continue
                try:
                    _process_one(video_path, output_dir, elderly_id, endpoint, do_submit)
                except Exception as exc:
                    print(f"    [处理失败] {video_path.name}: {exc}")
                finally:
                    processed.add(video_path.name)
                    _save_state(state_path, processed)
            time.sleep(interval)
    except KeyboardInterrupt:
        print("\n监测服务已停止。")


def main():
    parser = argparse.ArgumentParser(description="文件夹监听式跌倒监测服务（方案 B）")
    parser.add_argument("--videos", default="videos", help="监听的视频目录")
    parser.add_argument("--outputs", default="outputs", help="结果输出目录")
    parser.add_argument("--elderly-id", type=int, default=1, help="关联老人 ID")
    parser.add_argument("--endpoint", default=DEFAULT_ENDPOINT, help="后端上报接口地址")
    parser.add_argument("--interval", type=float, default=3.0, help="轮询间隔（秒）")
    parser.add_argument("--no-submit", action="store_true",
                        help="只检测不上报后端（后端未启动时使用）")
    parser.add_argument("--process-existing", action="store_true",
                        help="启动时把目录里已存在的视频也处理一遍")
    args = parser.parse_args()

    monitor(
        videos_dir=args.videos,
        outputs_dir=args.outputs,
        elderly_id=args.elderly_id,
        endpoint=args.endpoint,
        interval=args.interval,
        do_submit=not args.no_submit,
        process_existing=args.process_existing,
    )


if __name__ == "__main__":
    main()
