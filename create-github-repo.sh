#!/usr/bin/env bash
# create-github-repo.sh
# Turns a local project folder (e.g. your Lovable site's source code) into a
# GitHub repository and pushes it, ready to import into Vercel.
#
# Usage:
#   1. Put your project's source files in a folder (the one with package.json).
#   2. cd into that folder.
#   3. Run:  bash create-github-repo.sh midnight-travel-companions [public|private]
#
# Requirements: git, and the GitHub CLI (https://cli.github.com) logged in via `gh auth login`.

set -euo pipefail

REPO_NAME="${1:-midnight-travel-companions}"
VISIBILITY="${2:-private}"

if [[ "$VISIBILITY" != "public" && "$VISIBILITY" != "private" ]]; then
  echo "Visibility must be 'public' or 'private'."
  exit 1
fi

if ! command -v git >/dev/null 2>&1; then
  echo "git is not installed. Install it from https://git-scm.com and try again."
  exit 1
fi

if [[ ! -f package.json ]]; then
  echo "No package.json found here. cd into your project's root folder first."
  exit 1
fi

# Create a .gitignore if the project doesn't have one
if [[ ! -f .gitignore ]]; then
  cat > .gitignore <<'EOF'
node_modules
dist
.output
.vercel
.env
.env.local
.DS_Store
*.log
EOF
  echo "Created .gitignore"
fi

# Initialise git if needed
if [[ ! -d .git ]]; then
  git init -b main
fi

git add .
git commit -m "Initial commit" || echo "Nothing new to commit."

if command -v gh >/dev/null 2>&1; then
  if ! gh auth status >/dev/null 2>&1; then
    echo "Not logged in to GitHub CLI. Running 'gh auth login'..."
    gh auth login
  fi
  gh repo create "$REPO_NAME" "--$VISIBILITY" --source=. --remote=origin --push
  echo
  echo "Done! Your repo is live. Next: import it at https://vercel.com/new"
else
  echo
  echo "GitHub CLI (gh) not found. Do this manually instead:"
  echo "  1. Create an empty repo named '$REPO_NAME' at https://github.com/new"
  echo "  2. Then run:"
  echo "       git remote add origin https://github.com/<your-username>/$REPO_NAME.git"
  echo "       git push -u origin main"
  echo "  3. Import it at https://vercel.com/new"
fi
