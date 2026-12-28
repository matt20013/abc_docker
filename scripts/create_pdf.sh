#!/bin/bash

ABC_DIR="${ABC_DIR:-/abcs}"
# Remove trailing slash from ABC_DIR if present
ABC_DIR="${ABC_DIR%/}"
PDF_DIR="${PDF_DIR:-/pdfs}"
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

echo "DEBUG: User: $(whoami)"
echo "DEBUG: Listing /scripts:"
ls -la /scripts
echo "DEBUG: Listing $ABC_DIR:"
ls -la "$ABC_DIR" || echo "Failed to list $ABC_DIR"
echo "DEBUG: Checking default.fmt:"
stat /scripts/default.fmt || echo "Failed to stat /scripts/default.fmt"
echo "DEBUG: Checking input abc:"
stat "$ABC_DIR/${ABC_FILENAME}.abc" || echo "Failed to stat input abc"

if [[ -z "$ABC_FILENAME" ]]; then
   echo "Empty ABC_FILENAME please set"
   exit 1
fi

# Check for abcm2ps
if ! command -v abcm2ps &> /dev/null; then
    echo "abcm2ps could not be found"
    exit 1
fi

if [[ -z "$ABC_FONTS_PATH" ]]; then
   echo "ABC_FONTS_PATH not set, defaulting to /Library/Fonts"
   ABC_FONTS_PATH=/Library/Fonts
fi

# Ensure output directory exists (for subdirectories in ABC_FILENAME)
mkdir -p "$(dirname "$PDF_DIR/${ABC_FILENAME}_raw.ps")"

# Print the tunebook's version and commit in the footer, in place of the one in
# its format file. Only done when there is a <name>.version file or GIT_HASH is
# set, so other callers keep their own footer.
FOOTER_ARGS=()
VERSION_FILE="$ABC_DIR/${ABC_FILENAME}.version"
if [ -f "$VERSION_FILE" ] || [ -n "$GIT_HASH" ]; then
    LABEL="$(basename "$ABC_FILENAME") Draft"
    if [ -f "$VERSION_FILE" ]; then
        LABEL="$(basename "$ABC_FILENAME") v$(tr -d '[:space:]' < "$VERSION_FILE")"
    fi
    if [ -n "$GIT_HASH" ]; then
        LABEL="$LABEL (Commit: $GIT_HASH)"
    fi

    # Kept out of PDF_DIR because callers commit everything in there.
    FOOTER_DIR="$(mktemp -d)"
    trap 'rm -rf "$FOOTER_DIR"' EXIT
    # A format file takes "footer", not "%%footer", which abcm2ps ignores as a
    # comment. $P0 and $P1 are the page number on even and odd pages.
    printf 'footer "$P0\t%s\t$P1"\n' "$LABEL" > "$FOOTER_DIR/version_footer.fmt"
    # Must come after the main format file, because the last footer wins.
    FOOTER_ARGS=(-F "$FOOTER_DIR/version_footer.fmt")
fi

if test -f "$ABC_DIR/${ABC_FILENAME}.fmt"; then
    abcm2ps -O "$PDF_DIR/${ABC_FILENAME}_raw.ps" -F "$ABC_DIR/${ABC_FILENAME}.fmt" "${FOOTER_ARGS[@]}" "$ABC_DIR/${ABC_FILENAME}.abc"
elif test -f "$ABC_DIR/default.fmt"; then
    echo WARNING "$ABC_DIR/${ABC_FILENAME}.fmt" DOES NOT EXIST. Using "$ABC_DIR/default.fmt"
    abcm2ps -O "$PDF_DIR/${ABC_FILENAME}_raw.ps" -F "$ABC_DIR/default.fmt" "${FOOTER_ARGS[@]}" "$ABC_DIR/${ABC_FILENAME}.abc"
elif test -f "/scripts/default.fmt"; then
    echo WARNING "$ABC_DIR/${ABC_FILENAME}.fmt" DOES NOT EXIST. Using "/scripts/default.fmt"
    abcm2ps -O "$PDF_DIR/${ABC_FILENAME}_raw.ps" -F "/scripts/default.fmt" "${FOOTER_ARGS[@]}" "$ABC_DIR/${ABC_FILENAME}.abc"
elif test -f "$SCRIPT_DIR/default.fmt"; then
    echo WARNING "$ABC_DIR/${ABC_FILENAME}.fmt" DOES NOT EXIST. Using "$SCRIPT_DIR/default.fmt"
    abcm2ps -O "$PDF_DIR/${ABC_FILENAME}_raw.ps" -F "$SCRIPT_DIR/default.fmt" "${FOOTER_ARGS[@]}" "$ABC_DIR/${ABC_FILENAME}.abc"
else
    echo WARNING "$ABC_DIR/${ABC_FILENAME}.fmt" AND default.fmt DO NOT EXIST. Running without format file.
    abcm2ps -O "$PDF_DIR/${ABC_FILENAME}_raw.ps" "${FOOTER_ARGS[@]}" "$ABC_DIR/${ABC_FILENAME}.abc"
fi

RET_CODE=$?
if [ $RET_CODE -eq 0 ] && [ -s "$PDF_DIR/${ABC_FILENAME}_raw.ps" ]; then
    echo "$PDF_DIR/${ABC_FILENAME}_raw.ps" created successfully
elif [ -n "$FORCE_CREATION" ] && [ "$FORCE_CREATION" != "0" ] && [ -s "$PDF_DIR/${ABC_FILENAME}_raw.ps" ]; then
    echo "WARNING: abcm2ps exited with code $RET_CODE but FORCE_CREATION is set. Proceeding..."
else
    echo FAILED to create "$PDF_DIR/${ABC_FILENAME}_raw.ps"
    exit 1
fi

tclsh "$SCRIPT_DIR/abcmaddidx.tcl" "$PDF_DIR/${ABC_FILENAME}_raw.ps" "$PDF_DIR/${ABC_FILENAME}.ps"
#rm pdfs/${ABC_FILENAME}_raw.ps
ps2pdf -sFONTPATH=${ABC_FONTS_PATH} "$PDF_DIR/${ABC_FILENAME}.ps" "$PDF_DIR/${ABC_FILENAME}.pdf"
#rm pdfs/${ABC_FILENAME}.ps
exit 0
