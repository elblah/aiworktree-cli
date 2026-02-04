#!/bin/bash

if [ ! -e .git ]; then
    echo "no .git dir..."
    exit 1
fi

export YOLO_MODE=1

echo "
Please commit the changes in the current dir to git with a proper git
commit message that properly describes what was changed...

IMPORTANT: do not create new files since you are only responsible for commit what is already present
Only execute the git commit with the proper commit message

**This is \`git status\` stdout:**
$(git status 2>&1)

**This is \`git diff\` stdout:**
$(git diff 2>&1)

" | aicoder-custom

echo -e "\nElap: $SECONDS"
