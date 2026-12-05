#!/bin/sh
set -eu

cd -- "$(dirname -- "$0")"

echo "Select an action"
echo "(C)reate a new container (L)og in a container (W)ipe containers"
read action_choice

if [ "$action_choice" = "C" ]; then

  echo "(D)efault (C)ustom"
  read container_choice

  if [ "$container_choice" = "D" ]; then
    if [ ! -d default_active_container ]; then
      ./scripts/launch_default_image.sh
    else
      echo "Container already exists"
    fi

  elif [ "$container_choice" = "C" ]; then
    if [ ! -d custom_active_container ]; then
      ./scripts/launch_custom_image.sh
    else
      echo "Container already exists"
    fi
  else
    echo "Wrong choice"
  fi
  
elif [ "$action_choice" = "L" ]; then

  echo "(D)efault (C)ustom"
  read container_choice

  if [ "$container_choice" = "D" ]; then
    if [ -d default_active_container ]; then
      ./scripts/launch_default_image.sh
    else
      echo "No active containers"
    fi

  elif [ "$container_choice" = "C" ]; then
    if [ -d custom_active_container ]; then
      ./scripts/launch_custom_container.sh
    else
      echo "No active containers"
    fi
  else
    echo "Wrong choice"
  fi

elif [ "$action_choice" = "W" ]; then
  if [ -d default_active_container ]  ||
     [ -d custom_active_container  ]; then
    ./scripts/wipe_containers.sh
  else
    echo "No active containers"
  fi
else
  echo "Wrong action_choice"
fi

