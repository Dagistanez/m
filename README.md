# Repo Setup Helper

This project contains a small script to initialize a Git repository, create common files, set local author info, add a remote and optionally push to GitHub.

Usage:

1. Make the script executable:

   chmod +x scripts/create_repo_and_push.sh

2. Run the script from your project root:

   ./scripts/create_repo_and_push.sh

The script will prompt for the remote URL, local author name/email, and whether to push.

Note: the script sets `user.name` and `user.email` in the local repository only (it doesn't change global Git config). Use ethically.
