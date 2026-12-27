#!/usr/bin/env python3
"""将 client_patches/ 与 custom_assets/demon9999/ 注入基础 APK 并执行 zipalign + V1/V2/V3 签名。"""
import argparse
import shutil
import subprocess
import tempfile
import zipfile
from pathlib import Path


def build(base_apk: Path, out_apk: Path, repo_root: Path, keystore: Path, alias: str, storepass: str, keypass: str):
    patches_dir = repo_root / "client_patches"
    slime_dir = repo_root / "custom_assets" / "demon9999"

    replacements = {}
    for p in sorted(patches_dir.rglob("*.lua")):
        arcname = "assets/src/" + p.relative_to(patches_dir).as_posix()
        replacements[arcname] = p.read_bytes()
    if slime_dir.exists():
        for p in sorted(slime_dir.iterdir()):
            if p.is_file():
                replacements[f"assets/res/anim/enemy/{p.name}"] = p.read_bytes()

    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)
        unsigned_apk = tmp / "unsigned.apk"
        aligned_apk = tmp / "aligned.apk"
        with zipfile.ZipFile(base_apk, "r") as zin, zipfile.ZipFile(unsigned_apk, "w", compression=zipfile.ZIP_DEFLATED) as zout:
            written = set()
            for item in zin.infolist():
                if item.filename.upper().startswith("META-INF/"):
                    continue
                if item.filename in replacements:
                    zout.writestr(item.filename, replacements[item.filename])
                    written.add(item.filename)
                else:
                    # 保持未压缩条目（如 resources.arsc / .ogg）原始存储方式
                    info = zipfile.ZipInfo(item.filename, date_time=item.date_time)
                    info.compress_type = item.compress_type
                    info.external_attr = item.external_attr
                    zout.writestr(info, zin.read(item.filename))
            for arcname, data in replacements.items():
                if arcname not in written:
                    zout.writestr(arcname, data)

        zipalign = shutil.which("zipalign")
        apksigner = shutil.which("apksigner")
        if not zipalign or not apksigner:
            raise RuntimeError("请先将 Android build-tools (zipalign / apksigner) 加入 PATH")

        subprocess.run([zipalign, "-f", "-p", "4", str(unsigned_apk), str(aligned_apk)], check=True)
        out_apk.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run([
            apksigner, "sign",
            "--ks", str(keystore),
            "--ks-key-alias", alias,
            "--ks-pass", f"pass:{storepass}",
            "--key-pass", f"pass:{keypass}",
            "--v1-signing-enabled", "true",
            "--v2-signing-enabled", "true",
            "--v3-signing-enabled", "true",
            "--out", str(out_apk),
            str(aligned_apk),
        ], check=True)
        subprocess.run([apksigner, "verify", "--verbose", str(out_apk)], check=True)
        print(f"构建与签名完成: {out_apk} (注入 {len(replacements)} 个文件)")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--base-apk", type=Path, required=True)
    ap.add_argument("--out-apk", type=Path, required=True)
    ap.add_argument("--repo-root", type=Path, default=Path(__file__).resolve().parent.parent)
    ap.add_argument("--ks", type=Path, required=True)
    ap.add_argument("--alias", required=True)
    ap.add_argument("--ks-pass", required=True)
    ap.add_argument("--key-pass", required=True)
    args = ap.parse_args()
    build(args.base_apk, args.out_apk, args.repo_root, args.ks, args.alias, args.ks_pass, args.key_pass)


if __name__ == "__main__":
    main()
