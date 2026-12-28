# The sticky bit on every directory anyone can write to (local file systems)
mounts=$(findmnt -rn -o TARGET -t ext2,ext3,ext4,xfs,btrfs,f2fs,zfs,jfs,tmpfs | sort -u)
# shellcheck disable=SC2086
find $mounts -xdev \
  \( -path /var/lib/docker -o -path /var/lib/containers -o -path /var/lib/containerd -o -path /var/lib/kubelet -o -name .snapshots \) -prune \
  -o -type d -perm -0002 ! -perm -1000 -print -exec chmod +t '{}' + || true
