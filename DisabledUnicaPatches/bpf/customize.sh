if [ "$TARGET_BOARD_API_LEVEL" -gt "31" ]; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    return 0
fi

APEX_SRC="$WORK_DIR/system/system/apex/com.google.android.tethering_compressed.apex"
APEX_DST="$WORK_DIR/system/system/apex/com.google.android.tethering.apex"

if [ -f "$APEX_SRC" ]; then
    LOG "- Patching com.google.android.tethering APEX (BPF bypass)"
    TMP_APEX="$(mktemp -d)"
    unzip -p "$APEX_SRC" original_apex > "$TMP_APEX/original.apex"
    unzip -q "$TMP_APEX/original.apex" apex_payload.img -d "$TMP_APEX/"

    avbtool erase_footer --image "$TMP_APEX/apex_payload.img"
    e2fsck -f -y -E unshare_blocks "$TMP_APEX/apex_payload.img" >/dev/null 2>&1
    tune2fs -m 0 "$TMP_APEX/apex_payload.img" >/dev/null 2>&1
    resize2fs "$TMP_APEX/apex_payload.img" 36M >/dev/null 2>&1

    mkdir -p "$TMP_APEX/mnt"
    sudo mount -o loop "$TMP_APEX/apex_payload.img" "$TMP_APEX/mnt"

    sudo sed -i 's/reboot_on_failure/# reboot_on_failure/g' "$TMP_APEX/mnt/etc/netbpfload"*.rc

    # 1. Patch service-connectivity.jar (BpfNetMaps.initBpfMaps + IllegalStateException helper)
    "$TOOLS_DIR/bin/apktool" d -q -f "$TMP_APEX/mnt/javalib/service-connectivity.jar" -o "$TMP_APEX/smali_out"
    TMP_APEX="$TMP_APEX" python3 -c '
import os, re

base = os.path.join(os.environ["TMP_APEX"], "smali_out")
bpf_maps = os.path.join(base, "smali/android/net/connectivity/com/android/server/BpfNetMaps.smali")
s = open(bpf_maps).read()
s = re.sub(
    r"(\.method private static initBpfMaps\(Landroid/net/connectivity/com/android/server/BpfNetMaps\$Dependencies;\)V\n    \.locals \d+)",
    r"\1\n\n    return-void",
    s,
    count=1
)
open(bpf_maps, "w").write(s)

for root, _, files in os.walk(base):
    for fn in files:
        if "ExternalSyntheticBUOutline0.smali" in fn:
            p = os.path.join(root, fn)
            txt = open(p).read()
            if "Ljava/lang/IllegalStateException;" in txt:
                txt = re.sub(
                    r"(\.method public static synthetic m\(Ljava/lang/String;Ljava/lang/Throwable;\)V\n)[\s\S]*?(\.end method)",
                    r"\1    .locals 0\n\n    return-void\n\2",
                    txt,
                    count=1
                )
                open(p, "w").write(txt)
'
    "$TOOLS_DIR/bin/apktool" b -q -f "$TMP_APEX/smali_out" -o "$TMP_APEX/service-connectivity-patched.jar"
    sudo cp "$TMP_APEX/service-connectivity-patched.jar" "$TMP_APEX/mnt/javalib/service-connectivity.jar"
    sudo chown root:root "$TMP_APEX/mnt/javalib/service-connectivity.jar"
    sudo chmod 0644 "$TMP_APEX/mnt/javalib/service-connectivity.jar"

    # 2. Patch native binaries inside APEX
    sudo TMP_APEX="$TMP_APEX" python3 -c '
import os, struct, subprocess

mnt = os.path.join(os.environ["TMP_APEX"], "mnt")

def patch_va(path, va_list, insn):
    loads = subprocess.check_output(["readelf", "-lW", path], text=True)
    segs = []
    for line in loads.splitlines():
        parts = line.split()
        if len(parts) >= 6 and parts[0] == "LOAD":
            segs.append((int(parts[1], 16), int(parts[2], 16), int(parts[4], 16)))
    with open(path, "r+b") as f:
        for target in va_list:
            for off, va, fsz in segs:
                if va <= target < va + fsz:
                    f.seek(off + (target - va))
                    f.write(insn)
                    break

# 2a. Stub netbpfload -> exit(0)
code = struct.pack("<III", 0x52800000, 0xd2800ba8, 0xd4000001)
vaddr, ehdr_size, phdr_size = 0x400000, 64, 56
offset = ehdr_size + phdr_size
filesz = offset + len(code)
ehdr = struct.pack("<16sHHIQQQIHHHHHH", b"\x7fELF\x02\x01\x01" + b"\x00"*9, 2, 183, 1, vaddr + offset, ehdr_size, 0, 0, ehdr_size, phdr_size, 1, 0, 0, 0)
phdr = struct.pack("<IIQQQQQQ", 1, 5, 0, vaddr, vaddr, filesz, filesz, 0x1000)
open(os.path.join(mnt, "bin/netbpfload"), "wb").write(ehdr + phdr + code)

# 2b. Patch libnetd_updatable_init -> mov w0, #0; ret
so_path = os.path.join(mnt, "lib64/libnetd_updatable.so")
syms = subprocess.check_output(["readelf", "-sW", so_path], text=True)
for line in syms.splitlines():
    if " libnetd_updatable_init@@" in line:
        patch_va(so_path, [int(line.split()[1], 16)], struct.pack("<II", 0x52800000, 0xd65f03c0))
        break

# 2c. Patch libnetd_resolv.so DnsProxyListener::DnsProxyListener() abort branch -> nop
resolv_so = os.path.join(mnt, "lib64/libnetd_resolv.so")
out = subprocess.check_output(["llvm-objdump", "-d", resolv_so], text=True)
lines = out.splitlines()
for i, line in enumerate(lines):
    if "<abort@plt>" in line and "bl" in line:
        abort_va = line.split(":")[0].strip()
        for prev in lines[max(0, i-40):i]:
            if ("cbnz" in prev or "b." in prev) and abort_va in prev:
                patch_va(resolv_so, [int(prev.split(":")[0].strip(), 16)], struct.pack("<I", 0xd503201f))
                break

# 2d. Patch libservice-connectivity.so ClatCoordinator abort branch -> nop
conn_so = os.path.join(mnt, "lib64/libservice-connectivity.so")
out = subprocess.check_output(["llvm-objdump", "-d", conn_so], text=True)
lines = out.splitlines()
in_clat = False
for i, line in enumerate(lines):
    if "register_com_android_server_connectivity_ClatCoordinator" in line and ">:" in line:
        in_clat = True
    elif in_clat and ">:" in line:
        break
    elif in_clat and "<abort@plt>" in line and "bl" in line:
        abort_va = line.split(":")[0].strip()
        for prev in lines[max(0, i-120):i]:
            if "b.eq" in prev and abort_va in prev:
                patch_va(conn_so, [int(prev.split(":")[0].strip(), 16)], struct.pack("<I", 0xd503201f))
                break
        break
'
    sudo chmod 0750 "$TMP_APEX/mnt/bin/netbpfload"
    sudo chown root:root "$TMP_APEX/mnt/bin/netbpfload"

    sudo umount "$TMP_APEX/mnt"
    e2fsck -f -y "$TMP_APEX/apex_payload.img" >/dev/null 2>&1

    avbtool add_hashtree_footer \
        --do_not_generate_fec \
        --algorithm SHA256_RSA4096 \
        --hash_algorithm sha256 \
        --key "$SRC_DIR/security/avb/testkey_rsa4096.pem" \
        --prop "apex.key:com.android.tethering" \
        --image "$TMP_APEX/apex_payload.img"

    avbtool extract_public_key \
        --key "$SRC_DIR/security/avb/testkey_rsa4096.pem" \
        --output "$TMP_APEX/apex_pubkey"

    mkdir -p "$TMP_APEX/zip_dir"
    unzip -q "$TMP_APEX/original.apex" -d "$TMP_APEX/zip_dir" -x "META-INF/*" "apex_payload.img" "apex_pubkey"
    cp "$TMP_APEX/apex_payload.img" "$TMP_APEX/zip_dir/"
    cp "$TMP_APEX/apex_pubkey" "$TMP_APEX/zip_dir/"

    (cd "$TMP_APEX/zip_dir" && zip -q -0 -X ../unsigned.apex apex_payload.img assets/* 2>/dev/null; zip -q -r -X ../unsigned.apex . -x "apex_payload.img" "assets/*")

    java -jar "$TOOLS_DIR/bin/signapk.jar" \
        -a 4096 \
        "$SRC_DIR/security/aosp_testkey.x509.pem" \
        "$SRC_DIR/security/aosp_testkey.pk8" \
        "$TMP_APEX/unsigned.apex" \
        "$APEX_DST"

    # Было:
	# rm -f "$APEX_SRC"
	# rm -rf "$TMP_APEX"

	# Стало:
	mv "$APEX_DST" "$APEX_SRC"   # подменяем содержимое, имя остаётся прежним
	rm -rf "$TMP_APEX"

#     WORK_DIR="$WORK_DIR" python3 -c '
# import os
# wd = os.environ["WORK_DIR"]
# fs = os.path.join(wd, "configs/fs_config-system")
# fc = os.path.join(wd, "configs/file_context-system")
# open(fs, "w").write(open(fs).read().replace("com.google.android.tethering_compressed.apex", "com.google.android.tethering.apex"))
# open(fc, "w").write(open(fc).read().replace(r"com\.google\.android\.tethering_compressed\.apex", r"com\.google\.android\.tethering\.apex"))
# '
fi

# 3. Patch /system/bin/netd Controllers::init() BPF exits & Samsung BPF controllers
if [ -f "$WORK_DIR/system/system/bin/netd" ]; then
    LOG "- Patching /system/bin/netd BPF checks"
    WORK_DIR="$WORK_DIR" python3 -c '
import os, subprocess, struct
netd = os.path.join(os.environ["WORK_DIR"], "system/system/bin/netd")
data = open(netd, "rb").read()
str_off = data.find(b"Failed to initialize BandwidthController")
page = hex(str_off & ~0xfff)
low = hex(str_off & 0xfff)
out = subprocess.check_output(["llvm-objdump", "-d", netd], text=True)
lines = out.splitlines()
patches = {}
for i, line in enumerate(lines):
    if low in line and "add" in line:
        if any(page in p and "adrp" in p for p in lines[max(0, i-4):i]):
            for nxt in lines[i:i+35]:
                if "bl" in nxt and "<exit@plt>" in nxt:
                    va = int(nxt.split(":")[0].strip(), 16)
                    patches[va] = 0xd503201f
            break

# Jump over Samsung BPF controllers (SemApe .. ETSM) to Controllers::init epilogue
epilogue_va = None
jump_va = None
for i, line in enumerate(lines):
    if "ldp\tx20, x19, [sp, #0x150]" in line:
        for prev in lines[max(0, i-6):i]:
            if "ldr\tx8, [x23, #0x28]" in prev:
                epilogue_va = int(prev.split(":")[0].strip(), 16)
                break
        if epilogue_va:
            for prev in lines[max(0, i-180):i]:
                if "sub\tx8, x29, #0x50" in prev and "add\tx0, x19, #0x7c8" in lines[lines.index(prev)+1]:
                    jump_va = int(prev.split(":")[0].strip(), 16)
                    break
            break

if jump_va and epilogue_va:
    imm26 = ((epilogue_va - jump_va) // 4) & 0x3ffffff
    patches[jump_va] = 0x14000000 | imm26

loads = subprocess.check_output(["readelf", "-lW", netd], text=True)
for line in loads.splitlines():
    parts = line.split()
    if len(parts) >= 6 and parts[0] == "LOAD":
        off, va, fsz = int(parts[1], 16), int(parts[2], 16), int(parts[4], 16)
        with open(netd, "r+b") as f:
            for t, insn in patches.items():
                if va <= t < va + fsz:
                    f.seek(off + (t - va))
                    f.write(struct.pack("<I", insn))
'
fi

if [ -f "$WORK_DIR/system/system/etc/init/netd.rc" ]; then
    grep -q "ANDROID_FDSAN_ERROR_LEVEL" "$WORK_DIR/system/system/etc/init/netd.rc" || \
        sed -i '/class main/a \    setenv ANDROID_FDSAN_ERROR_LEVEL warn' "$WORK_DIR/system/system/etc/init/netd.rc"
fi

# Гарантируем наличие правила для корня в file_contexts
FC="$WORK_DIR/configs/file_context-system"
if [ -f "$FC" ] && ! grep -q '^/ ' "$FC"; then
    LOG "- Adding root label to file_contexts"
    echo '/ u:object_r:rootfs:s0' >> "$FC"
fi

# Пересобираем бинарный file_contexts.bin, если он уже существует
FC_BIN="$WORK_DIR/configs/file_contexts.bin"
if [ -f "$FC_BIN" ]; then
    SEFCONTEXT_COMPILE=""
    for p in "$TOOLS_DIR/bin/sefcontext_compile" \
             "/home/jetomo/Projects/JetROM/JetROM/out/host/linux-x86/bin/sefcontext_compile"; do
        if [ -x "$p" ]; then SEFCONTEXT_COMPILE="$p"; break; fi
    done
    if [ -n "$SEFCONTEXT_COMPILE" ]; then
        LOG "- Recompiling file_contexts.bin"
        "$SEFCONTEXT_COMPILE" -o "$FC_BIN" "$FC"
    else
        LOG "\033[0;33m! sefcontext_compile not found, skipping file_contexts.bin rebuild\033[0m"
    fi
fi

# rm -f "$WORK_DIR/system/system/framework/oat/arm64/apex@com.android.tethering@javalib@service-connectivity.jar@"*
# sed -i '/apex@com\.android\.tethering@javalib@service-connectivity\.jar@/d' \
#     "$WORK_DIR/configs/fs_config-system" \
#     "$WORK_DIR/configs/file_context-system"
