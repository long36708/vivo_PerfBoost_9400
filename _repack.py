import os, zipfile, shutil

SRC = "src"
OUT = "vivo_PerfBoost_9400.zip"

# 备份旧 zip
if os.path.exists(OUT):
    shutil.copy2(OUT, OUT + ".bak")
    print("backed up old zip ->", OUT + ".bak")

if os.path.exists(OUT):
    os.remove(OUT)

# 用标准 deflate 重新打包，去掉任何 ./ 前缀，确保 Android unzip 能解出顶层文件
with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as z:
    for root, _, files in os.walk(SRC):
        for f in files:
            full = os.path.join(root, f)
            # 以 SRC 为根，去掉 SRC/ 前缀
            arcname = os.path.relpath(full, SRC)
            arcname = arcname.replace(os.sep, "/")
            z.write(full, arcname)
            print("+", arcname)

# 校验：列出顶层条目
with zipfile.ZipFile(OUT) as z:
    bad = [n for n in z.namelist() if n.startswith("./")]
    print("total entries:", len(z.namelist()))
    print("entries with ./ prefix (should be 0):", len(bad))
    print("has module.prop:", any(n == "module.prop" for n in z.namelist()))
    print("has customize.sh:", any(n == "customize.sh" for n in z.namelist()))
    print("has update-binary:", any(n.endswith("update-binary") for n in z.namelist()))
