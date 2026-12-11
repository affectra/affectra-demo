#!/bin/sh
# Writes a CycloneDX SBOM for each image of a pib release (https://pib.rocks)
# to dist/pib/, read from the arm64 images pib's CI publishes on ghcr.io.
# pib-backend and cerebra share one version tag, so one tag names them all.
# Needs trivy; nothing is pulled into Docker.
#   pib/sbom.sh v0.7.19
set -eu

version=$1
dist=$(cd "$(dirname "$0")/.." && pwd)/dist/pib
mkdir -p "$dist"

# shortcut: the service list is the matrix of pib-backend's docker-images.yml
# at v0.7.19, update it when a release adds or drops a service.
images="cerebra"
for s in hermes-daemon pib-blockly-server flask-app rosbridge-ws ros-camera \
  ros-motors ros-voice-assistant ros-programs ros-display ros-audio-io; do
  images="$images pib-backend-$s"
done

for image in $images; do
  echo "$image:$version" >&2
  trivy image --quiet --platform linux/arm64 --format cyclonedx \
    --output "$dist/$image.cdx.json" "ghcr.io/pib-rocks/$image:$version"
done
ls -l "$dist"
