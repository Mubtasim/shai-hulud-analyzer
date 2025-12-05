#!/bin/bash

# ============================================================
# Shai-Hulud Angular Project Scanner
# Deep security scan for suspicious patterns, malicious code,
# compromised packages, and custom DFIR indicators.
#
# Output goes to: shai-scan-report.txt
# ============================================================

OUTPUT_FILE="shai-scan-report.txt"
> "$OUTPUT_FILE"

echo "=============================================="
echo " Shai-Hulud Angular Project Scan Started"
echo "=============================================="
echo "" | tee -a "$OUTPUT_FILE"

# ------------------------------------------------------------
# Recommended built-in suspicious patterns
# ------------------------------------------------------------

RECOMMENDED_PATTERNS=(
    "eval("
    "new Function"
    "Function("
    "atob("
    "btoa("
    "String.fromCharCode"
    "fetch("
    "XMLHttpRequest"
    "crypto.randomBytes"
    "require("
    "process.env"
    "shell.exec"
    "child_process"
    "exec("
    "spawn("
    "axios"
    "base64"
    "[A-Za-z0-9+/=]\{200,\}"
    "http://"
    "https://"
)

echo "🔍 Running built-in suspicious pattern checks..."
echo "" | tee -a "$OUTPUT_FILE"

SUS_FOUND=()

for pattern in "${RECOMMENDED_PATTERNS[@]}"; do
    echo "🔎 Searching for: $pattern"
    echo "------------------------------" >> "$OUTPUT_FILE"
    echo "Searching for: $pattern" >> "$OUTPUT_FILE"

    MATCHES=$(grep -Rni --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.git -E "$pattern" .)

    if [ ! -z "$MATCHES" ]; then
        echo "⚠️  FOUND suspicious pattern: $pattern"
        SUS_FOUND+=("$pattern")
        echo "$MATCHES" >> "$OUTPUT_FILE"
    else
        echo "✔️  Not found"
    fi

    echo "" >> "$OUTPUT_FILE"
done

echo ""
echo "=============================================="
echo "🔍 Checking custom patterns in patterns.txt"
echo "=============================================="

# ------------------------------------------------------------
# Check for custom patterns provided by user
# ------------------------------------------------------------

if [ ! -f patterns.txt ]; then
    echo "⚠️  No patterns.txt file found. Skipping custom patterns." | tee -a "$OUTPUT_FILE"
else
    while IFS= read -r pattern; do
        [[ -z "$pattern" ]] && continue  # skip empty lines

        echo "🔎 Custom search: $pattern"
        echo "------------------------------" >> "$OUTPUT_FILE"
        echo "Custom search: $pattern" >> "$OUTPUT_FILE"

        MATCHES=$(grep -Rni --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.git -E "$pattern" .)

        if [ ! -z "$MATCHES" ]; then
            echo "⚠️  FOUND custom indicator: $pattern"
            SUS_FOUND+=("$pattern")
            echo "$MATCHES" >> "$OUTPUT_FILE"
        else
            echo "✔️  Not found"
        fi

        echo "" >> "$OUTPUT_FILE"
    done < patterns.txt
fi

echo ""
echo "=============================================="
echo "📦 Scanning package-lock.json & node_modules for bad packages"
echo "=============================================="

if [ -f bad-deps.txt ]; then
    while IFS= read -r dep; do
        [[ -z "$dep" ]] && continue

        echo "🔎 Checking package: $dep"
        echo "------------------------------" >> "$OUTPUT_FILE"
        echo "Checking NPM package: $dep" >> "$OUTPUT_FILE"

        MATCHES=$(grep -Rni "$dep" package-lock.json node_modules 2>/dev/null)

        if [ ! -z "$MATCHES" ]; then
            echo "⚠️  FOUND dependency: $dep"
            SUS_FOUND+=("$dep")
            echo "$MATCHES" >> "$OUTPUT_FILE"
        else
            echo "✔️  Not found"
        fi
        echo "" >> "$OUTPUT_FILE"
    done < bad-deps.txt
else
    echo "⚠️  No bad-deps.txt file supplied. Skipping NPM dependency check." | tee -a "$OUTPUT_FILE"
fi

echo ""
echo "=============================================="
echo "📊 SUMMARY"
echo "==============================================" | tee -a "$OUTPUT_FILE"

if [ ${#SUS_FOUND[@]} -eq 0 ]; then
    echo "✅ No suspicious patterns found." | tee -a "$OUTPUT_FILE"
else
    echo "⚠️  Suspicious patterns detected:" | tee -a "$OUTPUT_FILE"
    for item in "${SUS_FOUND[@]}"; do
        echo " - $item" | tee -a "$OUTPUT_FILE"
    done
fi

echo ""
echo "📄 Detailed report saved to: $OUTPUT_FILE"
echo "Scan complete."

