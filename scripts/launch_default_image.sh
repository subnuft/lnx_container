#!/bin/sh
set -eu

cd -- "$(dirname -- "$0")"
cd ..

mkdir -p default_active_container/upper default_active_container/work default_active_container/merged

exec unshare \
  --net --uts --kill-child \
  --ipc --mount --pid --fork \
  --user --map-root-user \
  /usr/bin/sh -eu -c '
  rootfs="default_active_container/merged"
  host_busybox="$PWD/scripts/busybox"

  mount --make-rprivate /

  mount -t overlay overlay \
  -o "lowerdir=default_image/,upperdir=default_active_container/upper,workdir=default_active_container/work,userxattr" \
  "$rootfs"

  cd "$rootfs"
  mkdir -p proc
  mount -t proc proc proc

  mkdir .old_root
  pivot_root . .old_root
  cd /

  "/.old_root$host_busybox" umount -n -i -l /.old_root
  /busybox rmdir /.old_root

  export PATH=/usr/bin:/bin
  exec setpriv \
    --bounding-set=-all \
    --inh-caps=-all \
    --ambient-caps=-all \
    --no-new-privs \
    /busybox sh
  '

