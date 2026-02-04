#!/bin/bash

for wt in $(git worktree list --porcelain | grep '^worktree ' | awk '{print $2}'); do
    branch=$(git -C "$wt" rev-parse --abbrev-ref HEAD)
    if [ "$branch" != "master" ] && [ "$branch" != "main" ]; then

        echo "Merge branch '$branch'???"
        if [ -z "$(git -C "$wt" status --porcelain)" ]; then
            echo -e "\nINFO: nothing uncommited on this worktree ...\n"
            echo -e "INFO: ignoring repo ...\n"
            continue
        else
            echo -e "\nALERT: [!] UNCOMMITED FILES DETECTED ON THIS BRANCH [!]"
            echo -e "Uncommited Files:"
            git -C "$wt" status --porcelain
            echo -e "ALERT: [!] UNCOMMITED FILES DETECTED ON THIS BRANCH [!]"
        fi

        read -p "Commit via AI? [y/N]: "
        if [[ ! "$REPLY" =~ [yY] ]]; then
            continue
        fi

        echo "Entering dir: '$wt'"
        cd "$wt"

        git-commit-ai.sh
    fi
done
