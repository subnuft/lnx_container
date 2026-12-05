#!/bin/sh
set -eu

cd -- "$(dirname -- "$0")"

echo "Select an action"
echo "(C)reate a new container (L)og in a container (W)ipe containers"
read choice
if [ "$choice" = "C" ]; then
  if [ ! -d default_active_container ]; then
    ./scripts/launch_from_image.sh
  else
    echo "Container already exists, please wipe it before creating a new one"
  fi
elif [ "$choice" = "L" ]; then
  if [ -d default_active_container ]; then
    ./scripts/launch_from_image.sh
  else
    echo "No active containers"
  fi
elif [ "$choice" = "W" ]; then
  if [ -d default_active_container ]; then
    ./scripts/wipe_containers.sh
  else
    echo "No active containers"
  fi
else
  echo "Wrong choice"
fi

