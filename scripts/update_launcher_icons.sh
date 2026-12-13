#!/bin/bash
# Regenerates the per-device launcher icon paths in monkey.jungle from the SDK's device data.
#
# Every launcher icon size lives once in launcher-icons/<width>x<height>/. Each device whose
# size (launcherIcon in its compiler.json) differs from the default icon in resources/ gets that
# folder added to its resource path. Create a missing size with `make launcher-icon SIZE=WxH`.
set -e

JUNGLE_FILE="$1"
MANIFEST_FILE="$2"
SDK_DEVICES_DIR="$3"

BEGIN_MARKER="# --- BEGIN GENERATED LAUNCHER ICONS"
END_MARKER="# --- END GENERATED LAUNCHER ICONS"

ICONS_DIR="launcher-icons"
DEFAULT_SIZE="40x40"

if ! grep -q "^$BEGIN_MARKER" "$JUNGLE_FILE" || ! grep -q "^$END_MARKER" "$JUNGLE_FILE"; then
    echo "error: $JUNGLE_FILE is missing the generated block markers" >&2
    exit 1
fi

ACTIVE_PRODUCTS=($(grep -o '^[[:space:]]*<iq:product id="[^"]*"' "$MANIFEST_FILE" | sed -E 's/.*<iq:product id="([^"]+)"/\1/' | sort))

LINES=()
MISSING=()

for dev in "${ACTIVE_PRODUCTS[@]}"; do
    compiler="$SDK_DEVICES_DIR/$dev/compiler.json"

    if [ ! -f "$compiler" ]; then
        echo "warning: no SDK data for $dev, it will use the default launcher icon" >&2
        continue
    fi

    icon=$(grep -A3 '"launcherIcon"' "$compiler")
    width=$(echo "$icon" | sed -n -E 's/.*"width": *([0-9]+).*/\1/p')
    height=$(echo "$icon" | sed -n -E 's/.*"height": *([0-9]+).*/\1/p')
    size="${width}x${height}"

    if [ -z "$width" ] || [ -z "$height" ]; then
        echo "warning: no launcher icon size for $dev, it will use the default launcher icon" >&2
        continue
    fi

    [ "$size" = "$DEFAULT_SIZE" ] && continue

    LINES+=("$dev.resourcePath = \$($dev.resourcePath);$ICONS_DIR/$size")
    [ -d "$ICONS_DIR/$size" ] || MISSING+=("$size $dev")
done

TMP_FILE=$(mktemp)
{
    echo "$BEGIN_MARKER ---"
    for line in "${LINES[@]}"; do
        echo "$line"
    done
    echo "$END_MARKER ---"
} > "$TMP_FILE"

awk -v newblock="$TMP_FILE" -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
    index($0, begin) == 1 {
        while ((getline line < newblock) > 0) print line
        close(newblock)
        skip=1
        next
    }
    index($0, end) == 1 { skip=0; next }
    { if (!skip) print }
' "$JUNGLE_FILE" > "${JUNGLE_FILE}.tmp"

mv "${JUNGLE_FILE}.tmp" "$JUNGLE_FILE"
rm "$TMP_FILE"

echo "monkey.jungle: ${#LINES[@]} devices use an icon from $ICONS_DIR/, $(( ${#ACTIVE_PRODUCTS[@]} - ${#LINES[@]} )) the $DEFAULT_SIZE default"

if [ ${#MISSING[@]} -gt 0 ]; then
    printf '%s\n' "${MISSING[@]}" | awk '
        { devices[$1] = ($1 in devices) ? devices[$1] ", " $2 : $2 }
        END { for (size in devices) print size "\t" devices[size] }
    ' | sort -t x -k1,1n -k2,2n | while IFS=$'\t' read -r size devices; do
        echo "missing $ICONS_DIR/$size ($devices): run make launcher-icon SIZE=$size" >&2
    done
fi
