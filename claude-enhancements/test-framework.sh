#!/bin/bash
# Test script for Claude Code Enhancement Framework

set -e

echo "🧪 Testing Claude Code Enhancement Framework"
echo "==========================================="

# Test directory structure
echo "📁 Testing directory structure..."
REQUIRED_DIRS=("scripts" "configs" "templates" "docs")
for dir in "${REQUIRED_DIRS[@]}"; do
    if [[ -d "$dir" ]]; then
        echo "✅ $dir/ exists"
    else
        echo "❌ $dir/ missing"
        exit 1
    fi
done

# Test required files
echo "📄 Testing required files..."
REQUIRED_FILES=(
    "install.sh"
    "README.md"
    "scripts/safety-utils.sh"
    "scripts/security-scanner.sh"
    "scripts/quality-gates.sh"
    "scripts/spawn-team.sh"
    "configs/quality-config.json"
    "configs/safety-config.json"
    "templates/CLAUDE.md.template"
    "docs/SETUP.md"
    "docs/EXAMPLES.md"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [[ -f "$file" ]]; then
        echo "✅ $file exists"
    else
        echo "❌ $file missing"
        exit 1
    fi
done

# Test script executability
echo "🔧 Testing script executability..."
SCRIPTS=("install.sh" "scripts/safety-utils.sh" "scripts/security-scanner.sh" "scripts/quality-gates.sh")
for script in "${SCRIPTS[@]}"; do
    if [[ -x "$script" ]]; then
        echo "✅ $script is executable"
    else
        echo "❌ $script is not executable"
        chmod +x "$script"
        echo "🔧 Fixed: Made $script executable"
    fi
done

# Test JSON configuration files
echo "📋 Testing JSON configuration files..."
JSON_FILES=("configs/quality-config.json" "configs/safety-config.json")
for json_file in "${JSON_FILES[@]}"; do
    if command -v jq &> /dev/null; then
        if jq empty "$json_file" 2>/dev/null; then
            echo "✅ $json_file is valid JSON"
        else
            echo "❌ $json_file is invalid JSON"
            exit 1
        fi
    else
        echo "⚠️  jq not available, skipping JSON validation for $json_file"
    fi
done

# Test template files
echo "📝 Testing template files..."
TEMPLATES=("templates/CLAUDE.md.template" "templates/package.json.template" "templates/.clauderc.template")
for template in "${TEMPLATES[@]}"; do
    if [[ -f "$template" && -s "$template" ]]; then
        echo "✅ $template exists and has content"
    else
        echo "❌ $template missing or empty"
        exit 1
    fi
done

# Test documentation files
echo "📚 Testing documentation files..."
DOCS=("README.md" "docs/SETUP.md" "docs/EXAMPLES.md")
for doc in "${DOCS[@]}"; do
    if [[ -f "$doc" && -s "$doc" ]]; then
        echo "✅ $doc exists and has content"
    else
        echo "❌ $doc missing or empty"
        exit 1
    fi
done

echo ""
echo "🎉 All tests passed! Claude Code Enhancement Framework is ready for distribution."
echo ""
echo "📦 Package Contents:"
echo "   - Installation script: install.sh"
echo "   - Core scripts: $(ls scripts/ | wc -l) files"
echo "   - Configuration files: $(ls configs/ | wc -l) files"
echo "   - Templates: $(ls templates/ | wc -l) files"
echo "   - Documentation: $(ls docs/ | wc -l) files"
echo ""
echo "🚀 To use this framework in another project:"
echo "   1. Copy the entire claude-enhancements/ directory"
echo "   2. Run ./claude-enhancements/install.sh"
echo "   3. Follow the setup instructions in docs/SETUP.md"
echo ""
echo "✨ Framework is ready for distribution!"