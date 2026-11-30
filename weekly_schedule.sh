#!/bin/bash

set -euo pipefail

# Configuration
START_DATE="2026-12-01"
END_DATE="2027-12-01"
MIN_COMMITS=4
MAX_COMMITS=6
COMMIT_MSG="Development update"
BRANCH="main"
REMOTE="origin"

# Verify repository
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    echo "Error: Not inside a Git repository."
    exit 1
}

# Verify branch
[[ "$(git branch --show-current)" == "$BRANCH" ]] || {
    echo "Please switch to $BRANCH first."
    exit 1
}

# Verify remote
git remote get-url "$REMOTE" >/dev/null 2>&1 || {
    echo "Remote origin not configured."
    exit 1
}

echo "Weekly commit scheduler"
echo "Start: $START_DATE"
echo "End: $END_DATE"
echo "Weekly commits: $MIN_COMMITS-$MAX_COMMITS"
echo ""

# Generate randomized weekly schedule
CURRENT_DATE="$START_DATE"

while [[ "$CURRENT_DATE" < "$END_DATE" ]]; do

    WEEK_START="$CURRENT_DATE"
    WEEK_DAYS=()

    # Collect dates for this Monday-Sunday week,
    # bounded by the configured date range.
    for ((i=0; i<7; i++)); do

        CHECK_DATE=$(date -j -v+"${i}"d \
            -f "%Y-%m-%d" "$WEEK_START" "+%Y-%m-%d")

        [[ "$CHECK_DATE" < "$END_DATE" ]] || break

        WEEK_DAYS+=("$CHECK_DATE")
    done

    # Only schedule 4-6 commits when enough genuine
    # development work is available.
    AVAILABLE=${#WEEK_DAYS[@]}

    if (( AVAILABLE >= MIN_COMMITS )); then

        TARGET=$(( RANDOM % (MAX_COMMITS - MIN_COMMITS + 1) + MIN_COMMITS ))

        (( TARGET > AVAILABLE )) && TARGET=$AVAILABLE

        # Shuffle dates
        SHUFFLED=("${WEEK_DAYS[@]}")

        for ((i=AVAILABLE-1; i>0; i--)); do
            j=$(( RANDOM % (i+1) ))
            TEMP="${SHUFFLED[i]}"
            SHUFFLED[i]="${SHUFFLED[j]}"
            SHUFFLED[j]="$TEMP"
        done

        echo "Week starting $WEEK_START"
        echo "Selected $TARGET dates:"

        for ((i=0; i<TARGET; i++)); do
            echo "  ${SHUFFLED[i]}"
        done

        echo "Use these dates for genuine development commits."
        echo ""
    else
        echo "Partial week: $WEEK_START ($AVAILABLE days)"
    fi

    # Move to next week
    CURRENT_DATE=$(date -j -v+7d \
        -f "%Y-%m-%d" "$WEEK_START" "+%Y-%m-%d")
done

echo "Schedule generated."
echo "No commits were fabricated or pushed."
