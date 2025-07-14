#!/bin/bash
# Git Hooks Setup Script
# Sets up automated git hooks for development

set -e

echo "⚙️ Setting up Git Hooks for GenomeMed..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if git is initialized
if [ ! -d ".git" ]; then
    print_error "Git repository not found. Please initialize git first."
    exit 1
fi

# Create hooks directory if it doesn't exist
mkdir -p .git/hooks

# Pre-commit hook
print_status "Setting up pre-commit hook..."
cat > .git/hooks/pre-commit << 'EOF'
#!/bin/bash
# Pre-commit hook for GenomeMed

echo "🔍 Running pre-commit checks..."

# Check for syntax errors
if ! npm run build > /dev/null 2>&1; then
    echo "❌ Build failed. Please fix syntax errors before committing."
    exit 1
fi

# Check for debugging statements
if grep -r "console.log\|debugger\|alert(" src/ --include="*.js" --include="*.jsx" > /dev/null 2>&1; then
    echo "⚠️  Found debugging statements in code:"
    grep -r "console.log\|debugger\|alert(" src/ --include="*.js" --include="*.jsx" | head -3
    echo "Please remove debugging statements before committing."
    echo "To skip this check, use: git commit --no-verify"
    exit 1
fi

# Check for TODO comments in staged files
staged_files=$(git diff --cached --name-only --diff-filter=ACM | grep -E '\.(js|jsx|css)$' || true)
if [ -n "$staged_files" ]; then
    if echo "$staged_files" | xargs grep -l "TODO\|FIXME\|XXX" > /dev/null 2>&1; then
        echo "⚠️  Found TODO/FIXME comments in staged files:"
        echo "$staged_files" | xargs grep -n "TODO\|FIXME\|XXX" | head -3
        echo "Consider resolving these before committing."
        echo "To skip this check, use: git commit --no-verify"
        read -p "Continue anyway? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
fi

echo "✅ Pre-commit checks passed"
EOF

chmod +x .git/hooks/pre-commit
print_success "Pre-commit hook installed"

# Pre-push hook
print_status "Setting up pre-push hook..."
cat > .git/hooks/pre-push << 'EOF'
#!/bin/bash
# Pre-push hook for GenomeMed

echo "🚀 Running pre-push checks..."

# Run quality checks
if [ -f "./scripts/quality-check.sh" ]; then
    if ! ./scripts/quality-check.sh; then
        echo "❌ Quality checks failed. Please fix issues before pushing."
        exit 1
    fi
else
    echo "⚠️  Quality check script not found. Running basic checks..."
    
    # Basic build check
    if ! npm run build > /dev/null 2>&1; then
        echo "❌ Build failed. Please fix before pushing."
        exit 1
    fi
fi

echo "✅ Pre-push checks passed"
EOF

chmod +x .git/hooks/pre-push
print_success "Pre-push hook installed"

# Post-merge hook
print_status "Setting up post-merge hook..."
cat > .git/hooks/post-merge << 'EOF'
#!/bin/bash
# Post-merge hook for GenomeMed

echo "🔄 Running post-merge tasks..."

# Check if package.json was updated
if git diff HEAD@{1} --name-only | grep -q "package.json"; then
    echo "📦 package.json updated. Running npm install..."
    npm install
    echo "✅ Dependencies updated"
fi

# Check if scripts were updated
if git diff HEAD@{1} --name-only | grep -q "scripts/"; then
    echo "🔧 Scripts updated. Making them executable..."
    chmod +x scripts/*.sh
    echo "✅ Scripts permissions updated"
fi

echo "✅ Post-merge tasks completed"
EOF

chmod +x .git/hooks/post-merge
print_success "Post-merge hook installed"

# Prepare-commit-msg hook
print_status "Setting up prepare-commit-msg hook..."
cat > .git/hooks/prepare-commit-msg << 'EOF'
#!/bin/bash
# Prepare-commit-msg hook for GenomeMed

# Add project context to commit messages
if [ -z "$2" ]; then
    # Get the current branch name
    branch=$(git rev-parse --abbrev-ref HEAD)
    
    # Only add context for feature branches
    if [[ $branch != "main" && $branch != "master" ]]; then
        # Add branch context
        echo "" >> "$1"
        echo "Branch: $branch" >> "$1"
        echo "Project: GenomeMed Precision Institute" >> "$1"
    fi
fi
EOF

chmod +x .git/hooks/prepare-commit-msg
print_success "Prepare-commit-msg hook installed"

# Commit-msg hook
print_status "Setting up commit-msg hook..."
cat > .git/hooks/commit-msg << 'EOF'
#!/bin/bash
# Commit-msg hook for GenomeMed

# Read the commit message
commit_message=$(cat "$1")

# Check commit message format
if [[ ${#commit_message} -lt 10 ]]; then
    echo "❌ Commit message too short. Please provide a more descriptive message."
    exit 1
fi

# Check for conventional commit format (optional)
if [[ ! $commit_message =~ ^(feat|fix|docs|style|refactor|test|chore|perf|ci|build)(\(.+\))?: .+ ]]; then
    echo "💡 Consider using conventional commit format:"
    echo "   feat: add new feature"
    echo "   fix: fix bug"
    echo "   docs: update documentation"
    echo "   style: formatting changes"
    echo "   refactor: code refactoring"
    echo "   test: add tests"
    echo "   chore: maintenance tasks"
    echo ""
    echo "Current message: $commit_message"
    echo ""
    read -p "Continue with current message? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo "✅ Commit message approved"
EOF

chmod +x .git/hooks/commit-msg
print_success "Commit-msg hook installed"

print_success "🎉 All git hooks installed successfully!"
print_status "Hooks installed:"
echo "  • pre-commit: Syntax and debugging checks"
echo "  • pre-push: Quality checks and build verification"
echo "  • post-merge: Dependency updates and script permissions"
echo "  • prepare-commit-msg: Branch context addition"
echo "  • commit-msg: Message format validation"
echo ""
print_status "To bypass hooks temporarily, use: git commit --no-verify"