#!/bin/sh
set -eu

cd -- "$(dirname -- "$0")"
cd ..

shell_path=$(cat custom_active_container/shell_path)
image_dir=$(cat custom_active_container/image_dir)

exec unshare \
  --net --uts --kill-child \
  --ipc --mount --pid --fork \
  --user --map-root-user \
  /usr/bin/sh -eu -c '
  rootfs="custom_active_container/merged"
  host_busybox="$PWD/scripts/busybox"

  mount --make-rprivate /

  mount -t overlay overlay \
  -o "lowerdir=$1/,upperdir=custom_active_container/upper,workdir=custom_active_container/work,userxattr" \
  "$rootfs"

  cd "$rootfs"
  mkdir -p proc
  mount -t proc proc proc

  mkdir -p .old_root
  pivot_root . .old_root
  cd /

  "/.old_root$host_busybox" umount -n -i -l /.old_root
  rmdir /.old_root

  export PATH=/usr/bin:/bin
  exec setpriv \
    --bounding-set=-all \
    --inh-caps=-all \
    --ambient-caps=-all \
    --no-new-privs \
    "$2"
  ' container-init "$image_dir" "$shell_path"

