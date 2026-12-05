#!/usr/bin/env bash
set -euo pipefail

GALLERY="gal_labs_26"
IMAGE_DEF="img-lab007-base"
GALLERY_RG="rg-common-26"

if [[ -z "${ARM_SUBSCRIPTION_ID:-}" ]]; then
  echo "ARM_SUBSCRIPTION_ID must be set." >&2
  exit 1
fi
for command in az packer python3; do
  if ! command -v "$command" >/dev/null 2>&1; then
    echo "Required command not found: $command" >&2
    exit 1
  fi
done
az account show --subscription "$ARM_SUBSCRIPTION_ID" --output none

VERSIONS=$(az sig image-version list \
  --gallery-name "$GALLERY" \
  --gallery-image-definition "$IMAGE_DEF" \
  --resource-group "$GALLERY_RG" \
  --subscription "$ARM_SUBSCRIPTION_ID" \
  --query "[].name" \
  --output tsv)

LATEST_VERSION=$(printf '%s\n' "$VERSIONS" | python3 -c '
import re
import sys

versions = [line.strip() for line in sys.stdin if line.strip()]
for version in versions:
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", version):
        raise SystemExit(f"Unexpected image version: {version}")
print(max(versions, key=lambda value: tuple(map(int, value.split(".")))) if versions else "0.0.0")
')
if [[ "$LATEST_VERSION" == "0.0.0" ]]; then
  NEW_VERSION="1.0.0"
else
  IFS='.' read -r MAJOR MINOR PATCH <<< "$LATEST_VERSION"
  NEW_PATCH=$((PATCH + 1))
  NEW_VERSION="$MAJOR.$MINOR.$NEW_PATCH"
fi

echo "Latest version: $LATEST_VERSION"
echo "New version: $NEW_VERSION"

packer init .
packer validate .
packer build -var "image_version=$NEW_VERSION" .

END_OF_LIFE_MONTHS=6
if date -u -v"+${END_OF_LIFE_MONTHS}m" +%Y-%m-%dT%H:%M:%SZ >/dev/null 2>&1; then
  END_DATE=$(date -u -v"+${END_OF_LIFE_MONTHS}m" +%Y-%m-%dT%H:%M:%SZ)
else
  END_DATE=$(date -u -d "+${END_OF_LIFE_MONTHS} months" +%Y-%m-%dT%H:%M:%SZ)
fi

az sig image-version update \
  --gallery-name "$GALLERY" \
  --gallery-image-definition "$IMAGE_DEF" \
  --gallery-image-version "$NEW_VERSION" \
  --resource-group "$GALLERY_RG" \
  --subscription "$ARM_SUBSCRIPTION_ID" \
  --end-of-life-date "$END_DATE" \
  --recommended '{"vCPUsAvailable":{"min":1,"max":2},"memoryGB":{"min":1,"max":4}}'

echo "Image version updated with end of life date: $END_DATE and recommended specs."
