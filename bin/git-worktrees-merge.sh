#!/bin/bash

worktrees=$(git worktree list | grep -v '\[master\]' | awk '{ print $1 }')

if [[ -z "$worktrees" ]]; then
    echo "No worktrees to merge... abort..."
    exit 1
fi

worktrees=$(echo "$worktrees" | fzf -e -m)

for wt in $worktrees; do
    branch=$(git -C "$wt" rev-parse --abbrev-ref HEAD)
    if [ "$branch" != "master" ] && [ "$branch" != "main" ]; then

        echo -e "\nBranch: $branch\nLast git log:"
        git -C "$wt" log -1

        echo "Merge branch '$branch'???"
        if [ -z "$(git -C "$wt" status --porcelain)" ]; then
            echo -e "\nINFO: nothing uncommited on this worktree ...\n"
        else
            echo -e "\nALERT: [!] UNCOMMITED FILES DETECTED ON THIS BRANCH [!]"
            echo -e "Uncommited Files:"
            git -C "$wt" status --porcelain
            echo -e "ALERT: [!] UNCOMMITED FILES DETECTED ON THIS BRANCH [!]"
        fi
        read -p "Merge '$branch'? [y/N]: "
        if [[ ! "$REPLY" =~ [yY] ]]; then
            continue
        fi

        echo "Pulling changes..."
        git pull

        # Detect changes / conflicts without changing the worktree
        # The command below shows the entire diff without like --dry-run
        if git merge-tree $(git merge-base HEAD "$branch") HEAD "$branch" \
                | grep -qE '^(<<<<<<<|=======|>>>>>>>)'; then
            echo -e "\n\nWARNING: Conflicts detected!"
            read -p "Continue merge '$branch'? [y/N]: "
            if [[ ! "$REPLY" =~ [yY] ]]; then
                continue
            fi
        else
            echo "No conflicts detected..."
        fi

        #git merge --no-commit --no-ff "$branch" # merge but dont commit
        echo -e "\nMerging branch '$branch'"
        if ! git merge "$branch"; then
            echo -e "\n... could not merge worktree... abort..."
            exit 1
        fi

        read -p "Remove worktree and branch '$branch'? [y/N]: "
        if [[ ! "$REPLY" =~ [yY] ]]; then
            continue
        fi

        echo -e "\nRemoving worktree '$wt' and branch '$branch'"
        echo -e "Removing worktree '$wt'"
        if ! git worktree remove "$wt"; then
            echo -e "\n... could not remove worktree... abort..."
            read -p "Force Remove worktree? [y/N]: "
            if [[ "$REPLY" =~ [yY] ]]; then
                if ! git worktree remove -f "$wt"; then
                    echo "... could not force remove worktree ..."
                fi
            fi
        fi

        echo -e "\nRemoving branch '$branch'"
        if ! git branch -d "$branch"; then
            echo -e \n"... could not remove branch ..."
            read -p "Force Remove branch? [y/N]: "
            if [[ "$REPLY" =~ [yY] ]]; then
                if ! git branch -D "$branch"; then
                    echo "... could not force remove branch ..."
                fi
            fi
        fi

    fi
done
