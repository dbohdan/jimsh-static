#! /bin/sh
# Only the target architectures amd64 and i386 have been tested. The target
# architecture is checked to be one of the official architectures in order to
# guard against typosquatting and name squatting attacks on the Docker Hub.

set -eu
cd "$(dirname "$0")"

archs="(amd64|arm32v6|arm64v8|i386|ppc64le|s390x)"

usage() {
    echo "usage: $(basename "$0") $archs [revision]" >&2
}

if [ "$#" -ne 1 ] && [ "$#" -ne 2 ]; then
    usage
    exit 1
fi

arch="$1"
revision="${2:-HEAD}"

if [ -z "$arch" ]; then
    echo 'no target architecture' >&2
    usage
    exit 1
elif ! echo "$arch" | grep -E -q "$archs"; then
    echo "unknown architecture: \"$arch\"" >&2
    usage
    exit 1
fi
echo "target architecture is $arch"

case "$arch" in
    amd64) platform=linux/amd64 ;;
    arm32v6) platform=linux/arm/v6 ;;
    arm64v8) platform=linux/arm64 ;;
    i386) platform=linux/386 ;;
    ppc64le) platform=linux/ppc64le ;;
    s390x) platform=linux/s390x ;;
esac

tag=jimsh-static:$revision-$arch
echo "building $tag"

mkdir -p inbox/

docker buildx build \
    --platform "$platform" \
    --build-arg arch="$arch" \
    --build-arg revision="$revision" \
    --load \
    --tag "$tag" \
    . \

docker run \
    --rm \
    --platform "$platform" \
    --tty \
    --volume "$(pwd)/inbox:/inbox" \
    "$tag" \
    sh -c \
    'cd jimtcl \
     && cp jimsh \
           "/inbox/jimsh-$(./jimsh --version)-$(git rev-parse HEAD \
                                                | cut -c 1-10)-$0"' \
    "$arch"
