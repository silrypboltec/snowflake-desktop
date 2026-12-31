#!/usr/bin/env bash
# Disks Utility

disks() {
  case "$1" in
    type)
      watch -n 1 lsblk -f
      ;;
    ext)
      watch -n 1 lsblk -f
      ;;
    fdisk)
      doas watch -n 1 fdisk -l
      ;;
    "")
      watch --color -n 1 '
        lsblk -o NAME,FSTYPE,FSAVAIL,SIZE,MOUNTPOINT,MODEL | awk '\''
NR==1 { print "\033[1m" $0 "\033[0m"; next }
$0 ~ /[[:space:]](\/|\[SWAP\])/ { print "\033[32m" $0 "\033[0m"; next }
$0 ~ /^[├└]/ { print "\033[31m" $0 "\033[0m"; next }
{ print $0 }
        '\'' | cut -c 1-$(tput cols)
      '
      ;;
  esac
}
