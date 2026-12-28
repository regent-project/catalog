# Docker's own package repository, for the distribution of the host
. /etc/os-release
umask 022
case " $ID ${ID_LIKE-} " in
  *' debian '* | *' ubuntu '*)
    case $ID in
      debian | ubuntu) distribution=$ID codename=$VERSION_CODENAME ;;
      *) distribution=ubuntu codename=${UBUNTU_CODENAME:?no Docker repository for $ID} ;;
    esac
    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get install -y ca-certificates curl
    mkdir -p /etc/apt/keyrings
    curl -fsSL -o "$REGENT_RUN_DIR/docker.asc" "https://download.docker.com/linux/$distribution/gpg"
    install -m 0644 "$REGENT_RUN_DIR/docker.asc" /etc/apt/keyrings/docker.asc
    cat >/etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/$distribution
Suites: $codename
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
    apt-get update
    ;;
  *)
    case $ID in
      fedora | rhel) distribution=$ID ;;
      centos | rocky | almalinux) distribution=centos ;;
      *) echo "Docker has no repository for $ID" >&2; exit 1 ;;
    esac
    curl -fsSL -o "$REGENT_RUN_DIR/docker-ce.repo" "https://download.docker.com/linux/$distribution/docker-ce.repo"
    install -m 0644 "$REGENT_RUN_DIR/docker-ce.repo" /etc/yum.repos.d/docker-ce.repo
    ;;
esac
