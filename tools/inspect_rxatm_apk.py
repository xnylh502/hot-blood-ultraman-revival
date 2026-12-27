#!/usr/bin/env python3
"""检查《热血奥特超人》APK 内的 LuaJIT/明文 Lua 分布、自定义资源与补丁标记。"""
import argparse
import zipfile
from collections import Counter
from pathlib import Path


def inspect_apk(apk_path: Path):
    with zipfile.ZipFile(apk_path, "r") as z:
        infos = z.infolist()
        lua_enc = Counter()
        plain = []
        non_2016 = []
        for zi in infos:
            if zi.date_time[0] != 2016:
                non_2016.append((zi.filename, zi.file_size, zi.date_time))
            if zi.filename.endswith(".lua"):
                d = z.read(zi.filename)
                if d.startswith(b"\x1bLJ"):
                    lua_enc["luajit"] += 1
                elif d.startswith(b"\x1bLua"):
                    lua_enc["luac"] += 1
                else:
                    lua_enc["plaintext"] += 1
                    markers = [
                        kw for kw in ("[PATCH]", "[SLIME PATCH]", "SHIELDING_GUIDE", "SLIME_SPAWN_CHANCE")
                        if kw.encode("utf-8") in d
                    ]
                    plain.append((zi.filename, zi.file_size, markers))
        print(f"APK: {apk_path.name} ({apk_path.stat().st_size:,} B), entries={len(infos)}")
        print(f"Lua 编码分布: {dict(lua_enc)}")
        print("明文 Lua（补丁集中于此）:")
        for fn, sz, mk in sorted(plain):
            print(f"  - {fn} ({sz:,} B) markers={mk}")
        print(f"非 2016 年时间戳条目 ({len(non_2016)}):")
        for fn, sz, dt in non_2016:
            print(f"  - {fn} ({sz:,} B) date={dt}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("apk", type=Path)
    args = ap.parse_args()
    inspect_apk(args.apk)


if __name__ == "__main__":
    main()
