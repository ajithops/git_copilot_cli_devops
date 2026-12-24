#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Ep 03: GitHub Copilot CLI - Real-World Ops Examples & Guardrails
# ==============================================================================
# Usage:
#   chmod +x test_scripts.sh
#   ./test_scripts.sh
#
# Safety note:
# - Run Copilot CLI from a scoped workspace directory (never $HOME or /).
# - In interactive mode, press Shift+Tab for Plan Mode and run
#   `/sandbox enable` to restrict local filesystem and network access.
# ==============================================================================

if ! command -v copilot >/dev/null 2>&1; then
    echo "Error: 'copilot' CLI is not installed. Run: npm install -g @github/copilot" >&2
    exit 1
fi

echo "=== 1. Read-Only Resource & Memory Audit (--allow-tool) ==="
# Whitelist only safe, read-only utilities so Copilot runs without prompting.
copilot -p "Show current memory usage in percentage and list the top 10 memory-consuming processes with PID, name, and %MEM" \
    --allow-tool='shell(free)' \
    --allow-tool='shell(ps)'

echo
echo "=== 2. Disk & Log Hygiene Check (--allow-tool) ==="
copilot -p "List mounted filesystems over 80% disk or inode usage" \
    --allow-tool='shell(df)'

# Example for scanning large old logs (uncomment to run on /var/log):
# copilot -p "Find log files in /var/log older than 7 days exceeding 100MB and sort by size" \
#     --allow-tool='shell(find)'

echo
echo "=== 3. Piping Command Output into Copilot (stdin | copilot -p) ==="
# Feed live command output directly into Copilot for fast triage.
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git log -n 15 --oneline |
        copilot -p "Group these recent commits into Features, Bug Fixes, and Ops/Maintenance changes"
else
    echo "Skipping git log example (not inside a git repository)."
fi

# Example: Pipe kernel/auth errors for quick root-cause summarization.
# dmesg -T --level=err,warn | copilot -p "Summarize any disk I/O or kernel warnings from this stream"
# tail -n 200 /var/log/auth.log | copilot -p "Identify the top IP addresses with failed SSH login attempts"

echo
echo "=== 4. Interactive Troubleshooting & Local Sandboxing (Manual Reference) ==="
# In interactive mode, use Plan Mode and `/sandbox enable` to constrain access.
cat &lt;&lt;'EOF'
For live, multi-step investigations, launch interactive mode in a scoped folder:
$ copilot

Inside the session:
1\. Enable local sandboxing to restrict filesystem &amp; network access:
   &gt; /sandbox enable
2\. Press Shift + Tab to switch to Plan Mode before making any changes.
3\. Ask Copilot to investigate, then review each approval prompt carefully:
   [7] Yes (this time only)
   [8] Yes, and approve TOOL for the rest of the session (use carefully!)
   [9] No, and tell Copilot what to do differently (Esc)
EOF
