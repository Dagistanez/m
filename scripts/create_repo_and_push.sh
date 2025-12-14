#!/usr/bin/env zsh
set -euo pipefail

cat <<'USAGE'
Usage: ./scripts/create_repo_and_push.sh

Interactive script that:
 - initializes a git repository (if none)
 - sets local repo user.name and user.email (only for this repo)
 - creates README.md, .gitignore and LICENSE if missing
 - makes an initial commit
 - adds a remote `origin` (you provide URL)
 - optionally pushes to origin

Important: this script sets the local repo author info to values you provide.
Use responsibly and do not misrepresent authorship for malicious or unethical purposes.
USAGE

read -r "REPO_URL?GitHub repo URL (https or ssh): "
read -r "AUTHOR?Local git user.name to use (author): "
read -r "EMAIL?Local git user.email to use: "
read -r "PUSH?Push to origin after commit? [y/N]: "

# Initialize git if needed
if [ ! -d .git ]; then
  echo "Initializing new git repository..."
  git init
else
  echo "Git repository already initialized."
fi

# Use repo-local config (does not change global config)
git config user.name "$AUTHOR"
git config user.email "$EMAIL"

echo "Using author: $(git config user.name) <$(git config user.email)>"

# Create simple files if they don't exist
if [ ! -f README.md ]; then
  echo "# Project" > README.md
  echo "" >> README.md
  echo "Created README.md"
fi

if [ ! -f .gitignore ]; then
  cat > .gitignore <<'GITIGNORE'
# macOS
.DS_Store

# Node
node_modules/

# Python
__pycache__/
*.pyc

# Logs
*.log
GITIGNORE
  echo "Created .gitignore"
fi

if [ ! -f LICENSE ]; then
  cat > LICENSE <<'LICENSE'
MIT License

Copyright (c) YEAR YOUR_NAME

Permission is hereby granted, free of charge, to any person obtaining a copy
... (shortened) ...
LICENSE
  echo "Created placeholder LICENSE"
fi

# Stage and commit if there are changes
if [ -n "$(git status --porcelain)" ]; then
  git add .
  git commit -m "Initial commit"
  echo "Committed initial changes"
else
  echo "No changes to commit"
fi

# Ensure branch name main
git branch -M main || true

# Add or update remote origin
if git remote | grep -q "origin"; then
  echo "Remote 'origin' already exists: $(git remote get-url origin)"
  read -r "REPLACE?Do you want to replace it with $REPO_URL? [y/N]: "
  if [[ "$REPLACE" =~ ^[Yy]$ ]]; then
    git remote remove origin
    git remote add origin "$REPO_URL"
    echo "Remote 'origin' updated."
  else
    echo "Keeping existing remote."
  fi
else
  git remote add origin "$REPO_URL"
  echo "Remote 'origin' set to $REPO_URL"
fi

# Push if requested
if [[ "$PUSH" =~ ^[Yy]$ ]]; then
  echo "Pushing to origin main..."
  git push -u origin main
  echo "Push complete."
else
  echo "Push skipped. Run: git push -u origin main when ready."
fi

echo "Done."
