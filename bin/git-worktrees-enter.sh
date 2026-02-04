#!/bin/bash

worktrees=$(git worktree list | grep -v '\[master\]' | awk '{ print $1 }')

if [ -z "$worktrees" ]; then
    echo "no worktrees available... abort"
    exit 1 
fi

worktree=$(echo "$worktrees" | fzf -e)

if [ -z "$worktree" ]; then
    echo "worktree not selected... abort"
    exit 1 
fi

echo -e "\e[33m---\e[0m"
echo -e "\e[33m WORKTREE PATH: ${worktree}\e[0m"
echo -e "\e[33m---\e[0m"

cd "$worktree"

exec bash
