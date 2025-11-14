#!/bin/bash

# Test pre-commit hooks without committing
# Useful for validating changes before commit

set -e

echo "🧪 Testing pre-commit hooks..."
echo ""

# Check if pre-commit is installed
if ! command -v pre-commit &> /dev/null; then
    echo "❌ pre-commit not installed. Run ./setup-pre-commit.sh first"
    exit 1
fi

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "📁 Working directory: $SCRIPT_DIR"
echo ""

# Run all hooks
echo "🔍 Running all pre-commit hooks..."
echo ""

pre-commit run --all-files

EXIT_CODE=$?

echo ""
if [ $EXIT_CODE -eq 0 ]; then
    echo "✅ All hooks passed!"
else
    echo "⚠️  Some hooks failed or made changes"
    echo ""
    echo "💡 Tip: Review the changes and run again"
fi

exit $EXIT_CODE
