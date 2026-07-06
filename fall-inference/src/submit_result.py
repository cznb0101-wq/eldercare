"""将 AI 摔倒检测结果提交到后端，生成预警记录。

支持提交单个结果 JSON，或提交 batch_test 生成的 summary.json（数组）。
提交前会补齐后端契约所需的 elderlyId 字段。

用法：
    # 提交单个结果
    python submit_result.py --json outputs/fall_01_result.json --elderly-id 1

    # 提交批量汇总（只提交 detected=true 的记录，可加 --all 提交全部）
    python submit_result.py --json outputs/summary.json --elderly-id 1
"""
import argparse
import json

import requests

DEFAULT_ENDPOINT = "http://localhost:8080/api/fall-event/add"


def to_payload(item, elderly_id):
    """把推理结果整理成后端 /api/fall-event/add 需要的结构。"""
    features = item.get("features")
    if features is None:
        features = {
            "torsoAngle": item.get("torsoAngle"),
            "bodyAspectRatio": item.get("bodyAspectRatio"),
            "centerDropSpeed": item.get("centerDropSpeed"),
        }
    return {
        "elderlyId": item.get("elderlyId") or elderly_id,
        "videoName": item.get("videoName"),
        "detected": item.get("detected"),
        "riskLevel": item.get("riskLevel"),
        "triggerTime": item.get("triggerTime"),
        "features": features,
        "message": item.get("message"),
    }


def submit(payload, endpoint):
    resp = requests.post(endpoint, json=payload, timeout=10)
    resp.raise_for_status()
    return resp.json()


def main():
    parser = argparse.ArgumentParser(description="提交摔倒检测结果到后端")
    parser.add_argument("--json", required=True, help="结果 JSON 或 summary.json 路径")
    parser.add_argument("--elderly-id", type=int, default=1, help="关联老人 ID")
    parser.add_argument("--endpoint", default=DEFAULT_ENDPOINT, help="后端接口地址")
    parser.add_argument("--all", action="store_true", help="批量模式下提交所有记录（默认仅 detected=true）")
    args = parser.parse_args()

    with open(args.json, "r", encoding="utf-8") as f:
        data = json.load(f)

    items = data if isinstance(data, list) else [data]
    submitted = 0
    for item in items:
        if isinstance(data, list) and not args.all and not item.get("detected"):
            continue
        payload = to_payload(item, args.elderly_id)
        result = submit(payload, args.endpoint)
        submitted += 1
        print(f"提交 {payload.get('videoName')} -> {json.dumps(result, ensure_ascii=False)}")

    if submitted == 0:
        print("没有需要提交的记录（未检测到摔倒，可加 --all 提交全部）。")
    else:
        print(f"共提交 {submitted} 条摔倒检测结果。")


if __name__ == "__main__":
    main()
