#!/bin/bash
#
# Deep scan a batch of Node projects for known bad NPM packages, as listed in bad-deps.txt.
#

# Scan only current project
PROJECTS=(
    .
)

CWD=$(pwd)
BAD_DEPS=$(cat ./bad-deps.txt)

# Array to store dependencies that were found
FOUND_DEPS=()

for project in ${PROJECTS[@]}; do
    cd "$project"
    echo "=============================================="
    echo "Checking project: $project"
    echo "=============================================="

    FULL_LIST=$(npm list --all --silent)

    for dep in ${BAD_DEPS[@]}; do
        echo "🔍 Searching for: $dep"

        if echo "$FULL_LIST" | grep -q "$dep"; then
            echo "⚠️  Potential match found: $dep"
            echo "----------------------------------------------"
            npm list "$dep"
            echo "----------------------------------------------"

            # Add to found list
            FOUND_DEPS+=("$dep")
        else
            echo "✔️  Not found: $dep"
        fi

        echo ""
    done

    cd "$CWD"
done

echo "=============================================="
echo "📊 SUMMARY"
echo "=============================================="

if [ ${#FOUND_DEPS[@]} -eq 0 ]; then
    echo "✅ No suspicious dependencies found in any projects."
else
    echo "⚠️ The following dependencies were found and require further investigation:"
    for dep in "${FOUND_DEPS[@]}"; do
        echo " - $dep"
    done
fi

echo "=============================================="
echo "Scan complete."

