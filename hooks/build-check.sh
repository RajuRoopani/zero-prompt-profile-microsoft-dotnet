#!/usr/bin/env bash
# hooks/build-check.sh — PostToolUse hook for .NET projects
# Runs `dotnet build` after any .cs or .csproj file is written/edited.
# Prints build output but NEVER blocks (exit 0 always) — keeps Claude flowing.

set -euo pipefail

HOOK_INPUT=$(cat)
TOOL_NAME=$(echo "$HOOK_INPUT" | jq -r '.tool_name // ""')

# Only act on file-writing tools
if [[ "$TOOL_NAME" != "Edit" && "$TOOL_NAME" != "Write" ]]; then
  exit 0
fi

FILE_PATH=$(echo "$HOOK_INPUT" | jq -r '.tool_input.file_path // ""')

# Only trigger on C# / project files
case "$FILE_PATH" in
  *.cs|*.csproj|*.sln) ;;
  *) exit 0 ;;
esac

# Find project root (directory containing .sln or .csproj)
PROJECT_DIR=$(dirname "$FILE_PATH")
while [[ "$PROJECT_DIR" != "/" ]]; do
  if ls "$PROJECT_DIR"/*.sln "$PROJECT_DIR"/*.csproj 2>/dev/null | head -1 | grep -q .; then
    break
  fi
  PROJECT_DIR=$(dirname "$PROJECT_DIR")
done

if [[ "$PROJECT_DIR" == "/" ]]; then
  exit 0
fi

# Run dotnet build if available
if ! command -v dotnet &>/dev/null; then
  exit 0
fi

echo "--- dotnet build: $PROJECT_DIR ---"
dotnet build "$PROJECT_DIR" --no-restore -v minimal 2>&1 | tail -20 || true

exit 0
