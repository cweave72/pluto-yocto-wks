#!/bin/sh
# Compare the two copies of amp_pipe_shm.h.
#
# Master: drivers/amp_pipe/amp_pipe_shm.h in the zephyr-common repository.
# Copy:   recipes-kernel/amp-pipe/files/amp_pipe_shm.h in meta-pluto-platform.
#
# Usage: scripts/check-amp-pipe-abi.sh [zephyr-common directory]
# The default directory is ~/zephyr-workspace/common.

ZEPHYR_COMMON=${1:-$HOME/zephyr-workspace/common}
root=$(dirname "$(realpath "$0")")/..
master=$ZEPHYR_COMMON/drivers/amp_pipe/amp_pipe_shm.h
copy=$root/meta-pluto-platform/recipes-kernel/amp-pipe/files/amp_pipe_shm.h

if diff -u "$copy" "$master"; then
    echo "OK: the two copies are identical"
else
    echo "ERROR: the two copies are different. Copy the master to the Yocto layer:" >&2
    echo "  cp $master $(realpath -m "$copy")" >&2
    exit 1
fi
