#!/bin/sh
set -eu

# Install Home Assistant Tuya-related custom integrations into the NAS-backed
# Home Assistant config directory. This script does not configure credentials,
# device IDs, local keys, or any devices.

HA_CONFIG_DIR="${HA_CONFIG_DIR:-/volume1/docker/homeassistant/config}"
CUSTOM_COMPONENTS_DIR="$HA_CONFIG_DIR/custom_components"
WORKDIR="${WORKDIR:-/tmp/ha-tuya-components}"

TUYA_LOCAL_VERSION="2026.5.4"
LOCALTUYA_VERSION="2025.11.0"
HACS_VERSION="2.0.5"

mkdir -p "$CUSTOM_COMPONENTS_DIR" "$WORKDIR"

install_tar_component() {
  name="$1"
  url="$2"
  source_dir="$3"

  rm -rf "$WORKDIR/$name"
  mkdir -p "$WORKDIR/$name"
  curl -L -o "$WORKDIR/$name/source.tar.gz" "$url"
  tar -xzf "$WORKDIR/$name/source.tar.gz" -C "$WORKDIR/$name" --strip-components=1
  rm -rf "$CUSTOM_COMPONENTS_DIR/$source_dir"
  cp -R "$WORKDIR/$name/custom_components/$source_dir" "$CUSTOM_COMPONENTS_DIR/$source_dir"
}

install_zip_component() {
  name="$1"
  url="$2"
  target_dir="$3"

  rm -rf "$WORKDIR/$name"
  mkdir -p "$WORKDIR/$name" "$CUSTOM_COMPONENTS_DIR/$target_dir"
  curl -L -o "$WORKDIR/$name/source.zip" "$url"

  if command -v unzip >/dev/null 2>&1; then
    unzip -o "$WORKDIR/$name/source.zip" -d "$CUSTOM_COMPONENTS_DIR/$target_dir"
  else
    python3 -c "import zipfile; zipfile.ZipFile('$WORKDIR/$name/source.zip').extractall('$CUSTOM_COMPONENTS_DIR/$target_dir')"
  fi
}

install_tar_component \
  "tuya-local" \
  "https://api.github.com/repos/make-all/tuya-local/tarball/$TUYA_LOCAL_VERSION" \
  "tuya_local"

install_tar_component \
  "hass-localtuya" \
  "https://api.github.com/repos/xZetsubou/hass-localtuya/tarball/$LOCALTUYA_VERSION" \
  "localtuya"

install_zip_component \
  "hacs" \
  "https://github.com/hacs/integration/releases/download/$HACS_VERSION/hacs.zip" \
  "hacs"

cat <<EOF
Installed Home Assistant custom integrations into:
  $CUSTOM_COMPONENTS_DIR

Installed versions:
  - tuya_local: $TUYA_LOCAL_VERSION
  - localtuya: $LOCALTUYA_VERSION
  - hacs: $HACS_VERSION

Restart Home Assistant before adding these integrations in the UI.
EOF
