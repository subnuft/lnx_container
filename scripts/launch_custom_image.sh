#!/bin/sh
set -eu

cd -- "$(dirname -- "$0")"
cd ..

echo "Input the image directory name (image should be in the lnx_container)"
read image_dir

if [ ! -d "$image_dir" ]; then
  echo "There's no such image"
  exit 1
fi

echo "Input the shell path inside your image (e.g. /bin/bash)"
read shell_path

if [ ! -f "$image_dir$shell_path" ] ||
   [ ! -x "$image_dir$shell_path" ]; then
  echo "There's no such shell"
  exit 1
fi

mkdir -p custom_active_container/upper custom_active_container/work custom_active_container/merged
echo -e "$image_dir" > custom_active_container/image_dir
echo -e "$shell_path" > custom_active_container/shell_path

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

