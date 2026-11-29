#!/usr/bin/env python3
"""解压 Pokemon_Consonancia_1.2_CHS_v3.1.0.zip

压缩包内文件名没有 UTF-8 标志位，且混用了 CP437（西文重音字符，如 é/í/ñ）
和 GBK（中文文件名）两种编码。这里按每个名字的实际情况选择正确编码，
避免解压出乱码文件名导致游戏找不到图片/音频/插件。
"""
import os
import shutil
import sys
import time
import zipfile

ZIP = "Pokemon_Consonancia_1.2_CHS_v3.1.0.zip"
OUT = "."
BOX = set("\u2500\u2501\u2502\u2503\u250c\u2510\u2514\u2518\u251c\u2524\u252c\u2534\u253c"
          "\u2550\u2551\u2554\u2557\u255a\u255d\u2560\u2563\u2566\u2569\u256c"
          "\u2591\u2592\u2593\u2588\u2584\u258c\u2590\u25a0\u25cb\u25d8\u25d9"
          "\u2665\u2666\u2663\u2660\u2022\u25d8\u00a1\u00bf\u00ac\u00a4\u00a2\u00a3")


def decode_name(info):
    raw = info.orig_filename.encode("cp437")
    if all(b < 0x80 for b in raw):
        return info.filename
    cp = raw.decode("cp437")
    if any(ch in BOX for ch in cp):
        try:
            gb = raw.decode("gbk")
            if not any(ch in BOX for ch in gb):
                return gb
        except UnicodeDecodeError:
            pass
    return cp


def main():
    zf = zipfile.ZipFile(ZIP)
    infos = zf.infolist()
    total = len(infos)
    total_bytes = sum(i.file_size for i in infos)
    done = 0
    copied = 0
    t0 = time.time()
    for idx, info in enumerate(infos, 1):
        name = decode_name(info)
        target = os.path.join(OUT, name)
        if info.is_dir():
            os.makedirs(target, exist_ok=True)
            continue
        parent = os.path.dirname(target)
        if parent:
            os.makedirs(parent, exist_ok=True)
        with zf.open(info) as src, open(target, "wb") as dst:
            shutil.copyfileobj(src, dst, 1024 * 1024)
        try:
            mtime = time.mktime(info.date_time + (0, 0, -1))
            os.utime(target, (mtime, mtime))
        except (OverflowError, ValueError):
            pass
        copied += 1
        done += info.file_size
        if idx % 2000 == 0:
            pct = done / total_bytes * 100
            print(f"[{idx}/{total}] {pct:5.1f}%  {done/1e6:8.1f}/{total_bytes/1e6:.0f} MB  "
                  f"{time.time()-t0:5.1f}s", flush=True)
    print(f"完成：{copied} 个文件，{done/1e6:.1f} MB，用时 {time.time()-t0:.1f}s", flush=True)


if __name__ == "__main__":
    main()
