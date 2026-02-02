#!/bin/bash
set -e

UPSTREAM_URL="https://github.com/grafana/grafana.git"
REMOTE_NAME="upstream"

# Ensure we are in git repo
if [ ! -d ".git" ]; then
    echo "Error: Not a git repository or not in root."
    exit 1
fi

# Add remote if not exists
if ! git remote | grep -q "^${REMOTE_NAME}$"; then
    echo "Adding upstream remote (${UPSTREAM_URL})..."
    git remote add ${REMOTE_NAME} ${UPSTREAM_URL}
else
    echo "Upstream remote already configured."
fi

echo "Fetching upstream..."
git fetch ${REMOTE_NAME}

echo "---------------------------------------------------"
echo "Sync complete."
echo "Current Branch: $(git branch --show-current)"
echo "Latest Upstream: ${REMOTE_NAME}/main"
echo ""
echo "To merge updates, run:"
echo "  git merge ${REMOTE_NAME}/main"
echo "---------------------------------------------------"
