#!/bin/sh
# Vercel uses 0 to skip the build and 1 to continue.
[ "$VERCEL_ENV" = production ] && [ "$VERCEL_GIT_PROVIDER" = github ] || exit 1

previous=$VERCEL_GIT_PREVIOUS_SHA
current=$VERCEL_GIT_COMMIT_SHA
[ -n "$previous" ] && [ -n "$current" ] && [ "$previous" != "$current" ] || exit 1
git merge-base --is-ancestor "$previous" "$current" || exit 1

# Keep everything outside the contributor docs and roadmap in scope.
git diff --quiet --no-ext-diff --no-textconv --no-renames "$previous" "$current" -- \
  ':(top,exclude,glob)docs/**/*.md' \
  ':(top,exclude,literal)README.md' \
  ':(top,exclude,literal)AGENTS.md' \
  ':(top,exclude,literal)roadmap/roadmap.json' \
  ':(top,exclude,literal)roadmap/completed.json' \
  ':(top,exclude,literal)roadmap/cancelled.json' || exit 1

echo 'Skipping build because only contributor documentation or the roadmap changed.'
