# [
JETKRNL_REPO="https://github.com/JetomoJetick/JetROM-Kernel-Exynos9820"
JETKRNL_BRANCH="bpf-backport"

BUILD_KERNEL()
{
    local PARENT=$(pwd)
    cd "$KERNEL_TMP_DIR"

    EVAL "./build.sh -m ${TARGET_CODENAME} -k y -r n"

    cd "$PARENT"
}

SAFE_PULL_CHANGES()
{
    set -eo pipefail

    local PARENT=$(pwd)
    cd "$KERNEL_TMP_DIR"

    EVAL "git fetch origin $JETKRNL_BRANCH"

    LOCAL=$(git rev-parse @)
    REMOTE=$(git rev-parse origin/$JETKRNL_BRANCH)

    if [[ "$LOCAL" == "$REMOTE" ]]; then
        LOG "- Local branch is up-to-date with remote."
    else
        LOG "- Updating local kernel repo to origin/$JETKRNL_BRANCH."
        EVAL "git reset --hard origin/$JETKRNL_BRANCH"
        EVAL "git submodule sync --recursive"
        EVAL "git submodule update --init --recursive"
    fi

    cd "$PARENT"
}

REPLACE_KERNEL_BINARIES()
{
    KERNEL_TMP_DIR="out/kernel_tmp-${TARGET_PLATFORM}"
    [[ ! -d "$KERNEL_TMP_DIR" ]] && mkdir -p "$KERNEL_TMP_DIR"

    if [[ -d "$KERNEL_TMP_DIR/.git" ]]; then
        LOG "- Existing git repo found, syncing latest changes"
        SAFE_PULL_CHANGES
    else
        LOG "- Cloning JetKernel"
        EVAL "git clone --branch $JETKRNL_BRANCH --single-branch --recurse-submodules \"$JETKRNL_REPO\" \"$KERNEL_TMP_DIR\""
    fi

    LOG "- Running the kernel build script."
    BUILD_KERNEL

    for i in "boot" "dtb" "dtbo"; do
        [[ -f "$WORK_DIR/kernel/$i.img" ]] && rm -f "$WORK_DIR/kernel/$i.img"
        mv -f "$KERNEL_TMP_DIR/build/out/$TARGET_CODENAME/$i.img" "$WORK_DIR/kernel/$i.img"
    done
}
# ]

REPLACE_KERNEL_BINARIES
