#!/bin/sh
set -eu

cd -- "$(dirname -- "$0")"
cd ..

echo "Wipe (c)ustom (d)efault (A)LL containers"
read choice
if [ "$choice" = "c" ]; then
  rm -rf custom_active_container
  echo "Successful removal"
elif [ "$choice" = "d" ]; then
  rm -rf default_active_container
  echo "Successful removal"
elif [ "$choice" = "A" ]; then
  rm -rf default_active_container custom_active_container
  echo "Successful removal"
else
  echo "Wrong choice"
fi

