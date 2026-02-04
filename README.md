# aiworktree-cli

Git worktree management tool for AI-assisted development workflows. Work on multiple parallel features in isolated branches with AI coding assistants.

## Requirements

- Git (with worktree support)
- `fzf` for interactive selection
- `bwrap` (bubblewrap) for sandboxing
- Bash
- AI coder (separate installation - see configuration) - the aicoder used is available in https://github.com/elblah/v3 although it could work with any other AI agent with some changes

## Installation

```bash
# Clone the repository
git clone <repo-url> aiworktree-cli
cd aiworktree-cli

# Make scripts executable
chmod +x bin/*.sh
chmod +x bin/aiworktree

# Add to PATH (add to ~/.bashrc or ~/.zshrc)
export PATH="$PATH:/path/to/aiworktree-cli/bin"
```

## Setup

### 1. Create your AI coder wrapper

Copy and customize the example:

```bash
cp example/aicoder-custom ~/bin/aicoder-custom
chmod +x ~/bin/aicoder-custom
```

Edit `~/bin/aicoder-custom` to configure your AI provider:

```bash
export API_MODEL=your-model-name
export API_BASE_URL=https://your-api-endpoint/v1
export API_KEY="your-api-key"

export YOLO_MODE=1
export MAX_RETRIES=99999
export CONTEXT_SIZE=200000

exec aicoder-start
```

### 2. Configure the aicoder-start script

Copy and customize if needed:

```bash
cp example/aicoder-start ~/bin/aicoder-start
chmod +x ~/bin/aicoder-start
```

Adjust paths in `aicoder-start`:
- `WORKTREE_STORAGE` - Where worktree directories are stored
- `AICODER_CMD` - Path to your AI coder executable
- Shared directories (modify `share_dir` calls as needed)

## Usage

### Basic Workflow

#### 1. Start a new worktree

```bash
aiworktree aicoder-custom
```

You'll be prompted for a worktree name (defaults to `feat_`). A new git worktree is created with timestamped branch name.

#### 2. Work with AI

The AI coder will launch in the worktree directory. Make your changes and use the AI assistant as usual.

#### 3. Commit with AI

When ready to commit:

```bash
git-commit-ai.sh
```

The AI will analyze `git status` and `git diff` to generate an appropriate commit message.

#### 4. Merge back to main

```bash
git-worktrees-merge
```

Select one or more worktrees to merge. The script will:
- Show the last commit log
- Check for uncommitted files (warns if present)
- Check for merge conflicts
- Perform the merge
- Optionally remove the worktree and branch

### Resume existing worktree

```bash
aiworktree aicoder-custom --resume
```

Select an existing worktree using fzf to continue work.

### Enter any worktree

```bash
git-worktrees-enter.sh
```

Select and enter any worktree directory (without launching AI).

### Remove worktrees

```bash
git-worktrees-remove.sh
```

Select worktrees to remove. Shows last commit and uncommitted files before removal.

### Batch AI commit across worktrees

```bash
git-worktrees-commit-ai.sh
```

Iterates through all non-master/main worktrees and offers to commit changes via AI.

## Environment Variables

### Set by `aiworktree`

| Variable | Default | Description |
|----------|---------|-------------|
| `SANDBOX` | 1 | Enable bubblewrap sandbox |
| `MINI_SANDBOX` | 0 | Disable minimal sandbox |
| `YOLO_MODE` | 1 | Aggressive AI behavior |
| `MAX_RETRIES` | 0 | Unlimited retry attempts |

### Configurable in `aicoder-custom`

| Variable | Description |
|----------|-------------|
| `API_MODEL` | AI model name |
| `API_BASE_URL` | API endpoint URL |
| `API_KEY` | Authentication key |
| `CONTEXT_SIZE` | Context window size |

### Sandbox controls

| Variable | Description |
|----------|-------------|
| `SANDBOX=0` | Disable sandbox entirely |
| `ALLOW_X11=1` | Allow X11 forwarding |
| `ALLOW_PID=1` | Share process namespace |
| `ALLOW_TMP=1` | Share real /tmp directory |

## Directory Structure

```
aiworktree-cli/
├── bin/
│   ├── aiworktree                    # Main entry point
│   ├── git-worktrees-merge.sh        # Merge worktrees
│   ├── git-worktrees-enter.sh        # Enter worktree
│   ├── git-worktrees-remove.sh       # Remove worktrees
│   ├── git-commit-ai.sh              # AI git commit
│   └── git-worktrees-commit-ai.sh    # Batch AI commit
└── example/
    ├── aicoder-custom                # AI provider config template
    └── aicoder-start                 # Launcher script template
```

## Worktree Naming

- New worktrees are named: `<prefix>__<timestamp>`
- Example: `feat_login_page__20250204_194843`
- The prefix is sanitized (non-alphanumeric characters replaced with `_`)

## Troubleshooting

### Worktree creation fails

Check that `WORKTREE_STORAGE` directory exists and is writable in `aicoder-start`.

### Sandbox issues

Try `SANDBOX=0 aiworktree aicoder-custom` to disable sandboxing temporarily.

### fzf not working

Ensure fzf is installed: `sudo apt install fzf` (Debian/Ubuntu)

### git worktree commands fail

Run from a git repository root (checks for `.git` directory).

## License

See LICENSE file.
