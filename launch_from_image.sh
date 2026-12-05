#!/bin/sh
set -eu

mkdir -p active_container/.upper active_container/.work active_container/merged

exec unshare \
  --net --uts --kill-child \
  --ipc --mount --pid --fork \
  --user --map-root-user \
  /usr/bin/sh -eu -c '
  rootfs="active_container/merged"

  mount --make-rprivate /

  mount -t overlay overlay \
  -o "lowerdir=container_image/,upperdir=active_container/.upper,workdir=active_container/.work,userxattr" \
  "$rootfs"

  cd "$rootfs"
  mkdir -p proc
  mount -t proc proc proc

  mkdir .old_root
  pivot_root . .old_root
  cd /

  /busybox umount -l /.old_root
  /busybox rmdir /.old_root

  export PATH=/usr/bin:/bin
  exec setpriv \
    --bounding-set=-all \
    --inh-caps=-all \
    --ambient-caps=-all \
    --no-new-privs \
    /busybox sh
  '

