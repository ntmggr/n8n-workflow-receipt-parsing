#!/bin/bash

# Setup script for pre-commit hooks
# This script installs and configures pre-commit for n8n workflow development

set -e

echo "🔧 Setting up pre-commit hooks for n8n workflow..."
echo ""

# Check if pre-commit is installed
if ! command -v pre-commit &> /dev/null; then
    echo "📦 Installing pre-commit..."

    # Try pip3 first, then pip
    if command -v pip3 &> /dev/null; then
        pip3 install pre-commit
    elif command -v pip &> /dev/null; then
        pip install pre-commit
    else
        echo "❌ Error: pip not found. Please install Python and pip first."
        exit 1
    fi

    echo "✅ pre-commit installed"
else
    echo "✅ pre-commit already installed"
fi

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Install pre-commit hooks
echo ""
echo "🔗 Installing pre-commit hooks..."
cd "$SCRIPT_DIR"
pre-commit install

echo ""
echo "✅ Pre-commit hooks installed successfully!"
echo ""
echo "📝 Usage:"
echo "  • Hooks run automatically on 'git commit'"
echo "  • Run manually: pre-commit run --all-files"
echo "  • Update hooks: pre-commit autoupdate"
echo "  • Skip hooks: git commit --no-verify"
echo ""
echo "🎯 What's included:"
echo "  ✓ JSON validation and formatting"
echo "  ✓ Workflow structure validation"
echo "  ✓ Sensitive data detection"
echo "  ✓ Best practices checker"
echo "  ✓ YAML/Markdown linting"
echo ""
echo "🧪 Test the hooks now?"
read -p "Run pre-commit on all files? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    pre-commit run --all-files
fi

echo ""
echo "🎉 Setup complete!"
