#!/usr/bin/env bash
# deploy.sh — Git commit + push for agency project
# Usage:
#   ./deploy.sh "commit message"       # commit + push to GitHub
#   ./deploy.sh --status               # show git status only
#   ./deploy.sh                        # push without new commit

set -e

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
BRANCH="main"
MESSAGE=""
STATUS_ONLY=false

# Parse args
while [[ $# -gt 0 ]]; do
    case $1 in
        --status|-s)
            STATUS_ONLY=true
            shift
            ;;
        *)
            MESSAGE="$1"
            shift
            ;;
    esac
done

echo ""
echo "=== AGENCY — Deploy ==="
echo "Repo: $REPO_ROOT"
echo ""

# Step 1: Git status
echo "[1/3] Git status:"
git -C "$REPO_ROOT" status --short
echo ""

if $STATUS_ONLY; then
    echo "Status only mode. Done."
    exit 0
fi

# Step 2: Commit (if message provided)
if [ -n "$MESSAGE" ]; then
    echo "[2/3] Staging & committing..."
    git -C "$REPO_ROOT" add -A

    FULL_MESSAGE="$MESSAGE

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>"

    git -C "$REPO_ROOT" commit -m "$FULL_MESSAGE" || echo "  Nothing to commit."
else
    echo "[2/3] No commit message — skipping commit."
fi

# Step 3: Push
echo "[3/3] Pushing to origin/$BRANCH..."
git -C "$REPO_ROOT" push origin "$BRANCH" 2>&1

if [ $? -eq 0 ]; then
    echo ""
    echo "=== Push successful! ==="
    echo "https://github.com/yobigdaddycool/agency"
else
    echo "  Push failed. Try manually: git push origin $BRANCH"
fi

echo ""
echo "Quick reference:"
echo "  ./deploy.sh \"message\"    # commit + push"
echo "  ./deploy.sh --status     # git status only"
echo "  ./deploy.sh              # push only (no new commit)"
echo ""
