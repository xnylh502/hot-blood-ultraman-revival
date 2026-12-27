#!/usr/bin/env python3
"""《热血奥特超人》本地存档 user.db 编解码工具（Base64 JSON）。"""
import argparse
import base64
import json
from pathlib import Path


def decode_save(src: Path) -> dict:
    raw = src.read_bytes().strip()
    return json.loads(base64.b64decode(raw).decode("utf-8"))


def encode_save(obj: dict) -> bytes:
    text = json.dumps(obj, ensure_ascii=False, separators=(",", ":"))
    return base64.b64encode(text.encode("utf-8"))


def main():
    ap = argparse.ArgumentParser(description="Decode/encode rxatm user.db (Base64 JSON)")
    sub = ap.add_subparsers(dest="cmd", required=True)

    p_dec = sub.add_parser("decode", help="解码 user.db 为格式化 JSON")
    p_dec.add_argument("input", type=Path)
    p_dec.add_argument("-o", "--output", type=Path, default=None)

    p_enc = sub.add_parser("encode", help="将 JSON 编码回 user.db")
    p_enc.add_argument("input", type=Path)
    p_enc.add_argument("-o", "--output", type=Path, required=True)

    p_sum = sub.add_parser("summary", help="仅打印关键字段摘要")
    p_sum.add_argument("input", type=Path)

    args = ap.parse_args()
    if args.cmd == "decode":
        data = decode_save(args.input)
        text = json.dumps(data, ensure_ascii=False, indent=2)
        if args.output:
            args.output.write_text(text, encoding="utf-8")
            print(f"已写出解码 JSON: {args.output} ({len(text)} chars)")
        else:
            print(text)
    elif args.cmd == "encode":
        obj = json.loads(args.input.read_text(encoding="utf-8"))
        out = encode_save(obj)
        args.output.write_bytes(out)
        print(f"已写出编码存档: {args.output} ({len(out)} bytes)")
    elif args.cmd == "summary":
        obj = decode_save(args.input)
        keys = ["level", "coins", "diamonds", "power", "combat", "attack", "defense", "life", "levelPassNumber", "levelPassNumberJy"]
        print(f"顶层字段数: {len(obj)}")
        for k in keys:
            if k in obj:
                print(f"  {k}: {obj[k]}")


if __name__ == "__main__":
    main()
