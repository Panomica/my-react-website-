#!/bin/bash
# Quality Check Script
# Runs comprehensive code quality checks

set -e

echo "🔍 Running Quality Checks for GenomeMed..."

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

# Initialize counters
errors=0
warnings=0

# Check if we're in the right directory
if [ ! -f "package.json" ]; then
    print_error "package.json not found. Please run this script from the project root."
    exit 1
fi

# 1. Check for syntax errors
print_status "Checking for syntax errors..."
if npm run build > /dev/null 2>&1; then
    print_success "✓ No syntax errors found"
else
    print_error "✗ Syntax errors found in build"
    ((errors++))
fi

# 2. Check for common React issues
print_status "Checking React components..."

# Check for proper JSX syntax
if grep -r "class=" src/ > /dev/null 2>&1; then
    print_warning "⚠ Found HTML 'class' attributes. Should use 'className' in JSX"
    ((warnings++))
else
    print_success "✓ JSX className usage is correct"
fi

# Check for unescaped characters that could cause issues
if grep -r " > " src/App.js > /dev/null 2>&1; then
    print_warning "⚠ Found potential unescaped > characters in JSX"
    ((warnings++))
else
    print_success "✓ No unescaped characters found"
fi

# 3. Check CSS
print_status "Checking CSS..."

# Check for unused CSS selectors (basic check)
css_classes=$(grep -o "className=\"[^\"]*\"" src/App.js | sed 's/className="//g' | sed 's/"//g' | sort -u)
css_selectors=$(grep -o "\.[a-zA-Z-]*" src/App.css | sed 's/\.//g' | sort -u)

missing_classes=()
for class in $css_classes; do
    if ! echo "$css_selectors" | grep -q "^$class$"; then
        missing_classes+=("$class")
    fi
done

if [ ${#missing_classes[@]} -gt 0 ]; then
    print_warning "⚠ CSS classes used but not defined: ${missing_classes[*]}"
    ((warnings++))
else
    print_success "✓ All CSS classes are properly defined"
fi

# 4. Check for accessibility issues
print_status "Checking accessibility..."

# Check for images without alt text
if grep -r "<img" src/ | grep -v "alt=" > /dev/null 2>&1; then
    print_warning "⚠ Found images without alt attributes"
    ((warnings++))
else
    print_success "✓ All images have alt attributes"
fi

# Check for proper heading hierarchy
if grep -r "<h[1-6]" src/ > /dev/null 2>&1; then
    print_success "✓ Headings found in components"
else
    print_warning "⚠ No headings found - consider adding proper heading structure"
    ((warnings++))
fi

# 5. Check for security issues
print_status "Checking security..."

# Check for potential XSS issues
if grep -r "dangerouslySetInnerHTML" src/ > /dev/null 2>&1; then
    print_warning "⚠ Found dangerouslySetInnerHTML usage - review for XSS risks"
    ((warnings++))
else
    print_success "✓ No dangerouslySetInnerHTML usage found"
fi

# Check for hardcoded sensitive data
if grep -r "password\|secret\|key\|token" src/ --include="*.js" --include="*.jsx" > /dev/null 2>&1; then
    print_warning "⚠ Found potential sensitive data in source code"
    grep -r "password\|secret\|key\|token" src/ --include="*.js" --include="*.jsx" | head -5
    ((warnings++))
else
    print_success "✓ No obvious sensitive data found in source"
fi

# 6. Check file sizes
print_status "Checking file sizes..."

large_files=$(find src/ -name "*.js" -o -name "*.jsx" -o -name "*.css" | xargs wc -l | awk '$1 > 1000 {print $2 " (" $1 " lines)"}')
if [ -n "$large_files" ]; then
    print_warning "⚠ Large files found (>1000 lines):"
    echo "$large_files"
    ((warnings++))
else
    print_success "✓ All files are reasonably sized"
fi

# 7. Check for TODO/FIXME comments
print_status "Checking for TODO/FIXME comments..."

todos=$(grep -r "TODO\|FIXME\|XXX" src/ --include="*.js" --include="*.jsx" --include="*.css" 2>/dev/null | wc -l)
if [ "$todos" -gt 0 ]; then
    print_warning "⚠ Found $todos TODO/FIXME comments"
    grep -r "TODO\|FIXME\|XXX" src/ --include="*.js" --include="*.jsx" --include="*.css" 2>/dev/null | head -3
    ((warnings++))
else
    print_success "✓ No TODO/FIXME comments found"
fi

# 8. Check package.json
print_status "Checking package.json..."

if jq . package.json > /dev/null 2>&1; then
    print_success "✓ package.json is valid JSON"
else
    print_error "✗ package.json has invalid JSON syntax"
    ((errors++))
fi

# 9. Check for proper React version
print_status "Checking React version..."
react_version=$(npm list react --depth=0 2>/dev/null | grep react@ | cut -d'@' -f2 || echo "unknown")
print_success "✓ React version: $react_version"

# 10. Performance checks
print_status "Running performance checks..."

# Check bundle size
if npm run build > /dev/null 2>&1; then
    if [ -d "build/static/js" ]; then
        js_size=$(du -sh build/static/js/*.js 2>/dev/null | awk '{sum += $1} END {print sum}' || echo "0")
        css_size=$(du -sh build/static/css/*.css 2>/dev/null | awk '{sum += $1} END {print sum}' || echo "0")
        print_success "✓ Bundle sizes - JS: ~${js_size}K, CSS: ~${css_size}K"
    fi
else
    print_error "✗ Could not analyze bundle size"
    ((errors++))
fi

# Summary
echo ""
echo "========================================"
echo "🧬 GenomeMed Quality Check Summary"
echo "========================================"
echo ""

if [ $errors -eq 0 ] && [ $warnings -eq 0 ]; then
    print_success "🎉 All quality checks passed! Your code is ready for precision medicine."
    exit 0
elif [ $errors -eq 0 ]; then
    print_warning "⚠ $warnings warning(s) found. Consider addressing them."
    exit 0
else
    print_error "❌ $errors error(s) and $warnings warning(s) found. Please fix errors before proceeding."
    exit 1
fi