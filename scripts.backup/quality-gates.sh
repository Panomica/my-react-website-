#!/bin/bash
# Quality Gates Framework for GenomeMed
# Enforces quality standards before code progression

set -e

# Load safety utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/safety-utils.sh"

echo "🚪 GenomeMed Quality Gates Framework"
echo "===================================="

# Quality gate results
QUALITY_GATES_PASSED=0
QUALITY_GATES_FAILED=0
QUALITY_GATES_TOTAL=0

# Create quality logs directory
mkdir -p logs/quality-gates

# Function to log quality gate results
log_quality_gate() {
    local gate_name="$1"
    local status="$2"
    local details="$3"
    local threshold="$4"
    
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local log_entry="[$timestamp] [$gate_name] $status"
    
    if [[ -n "$details" ]]; then
        log_entry="$log_entry | $details"
    fi
    
    if [[ -n "$threshold" ]]; then
        log_entry="$log_entry | Threshold: $threshold"
    fi
    
    echo "$log_entry" >> logs/quality-gates/quality-gates.log
    
    ((QUALITY_GATES_TOTAL++))
    
    case "$status" in
        "PASSED")
            ((QUALITY_GATES_PASSED++))
            print_success "✅ $gate_name: PASSED"
            if [[ -n "$details" ]]; then
                print_status "   $details"
            fi
            ;;
        "FAILED")
            ((QUALITY_GATES_FAILED++))
            print_error "❌ $gate_name: FAILED"
            if [[ -n "$details" ]]; then
                print_error "   $details"
            fi
            ;;
        "WARNING")
            print_warning "⚠️  $gate_name: WARNING"
            if [[ -n "$details" ]]; then
                print_warning "   $details"
            fi
            ;;
    esac
}

# Function to check test coverage
check_test_coverage() {
    print_status "📊 Checking test coverage..."
    
    local coverage_threshold=80
    local coverage_file="coverage/coverage-summary.json"
    
    # Run tests with coverage
    if ! npm test -- --coverage --watchAll=false --testResultsProcessor=jest-sonar-reporter &>/dev/null; then
        log_quality_gate "TEST_EXECUTION" "FAILED" "Test suite execution failed"
        return 1
    fi
    
    # Check if coverage report exists
    if [[ ! -f "$coverage_file" ]]; then
        log_quality_gate "TEST_COVERAGE" "FAILED" "Coverage report not found"
        return 1
    fi
    
    # Parse coverage results
    if command -v jq &> /dev/null; then
        local line_coverage=$(jq -r '.total.lines.pct' "$coverage_file" 2>/dev/null || echo "0")
        local branch_coverage=$(jq -r '.total.branches.pct' "$coverage_file" 2>/dev/null || echo "0")
        local function_coverage=$(jq -r '.total.functions.pct' "$coverage_file" 2>/dev/null || echo "0")
        local statement_coverage=$(jq -r '.total.statements.pct' "$coverage_file" 2>/dev/null || echo "0")
        
        # Calculate average coverage (using awk instead of bc for better compatibility)
        local avg_coverage=$(awk "BEGIN {printf \"%.2f\", ($line_coverage + $branch_coverage + $function_coverage + $statement_coverage) / 4}")
        
        if (( $(awk "BEGIN {print ($avg_coverage >= $coverage_threshold)}") )); then
            log_quality_gate "TEST_COVERAGE" "PASSED" "Coverage: ${avg_coverage}%" "${coverage_threshold}%"
            return 0
        else
            log_quality_gate "TEST_COVERAGE" "FAILED" "Coverage: ${avg_coverage}% (below ${coverage_threshold}%)" "${coverage_threshold}%"
            return 1
        fi
    else
        log_quality_gate "TEST_COVERAGE" "WARNING" "jq not available for coverage parsing"
        return 1
    fi
}

# Function to run security scan
check_security_scan() {
    print_status "🛡️ Running security scan..."
    
    # Run security scanner
    if [[ -f "$SCRIPT_DIR/security-scanner.sh" ]]; then
        "$SCRIPT_DIR/security-scanner.sh" &>/dev/null
        local exit_code=$?
        
        case $exit_code in
            0)
                log_quality_gate "SECURITY_SCAN" "PASSED" "No critical or high security issues found"
                return 0
                ;;
            1)
                log_quality_gate "SECURITY_SCAN" "FAILED" "High security issues detected"
                return 1
                ;;
            2)
                log_quality_gate "SECURITY_SCAN" "FAILED" "Critical security issues detected"
                return 1
                ;;
            *)
                log_quality_gate "SECURITY_SCAN" "FAILED" "Security scan failed to run"
                return 1
                ;;
        esac
    else
        log_quality_gate "SECURITY_SCAN" "FAILED" "Security scanner not available"
        return 1
    fi
}

# Function to check build quality
check_build_quality() {
    print_status "🏗️ Checking build quality..."
    
    # Clean build
    if ! npm run build &>/dev/null; then
        log_quality_gate "BUILD_QUALITY" "FAILED" "Build failed"
        return 1
    fi
    
    # Check build artifacts
    local build_dir="build"
    if [[ ! -d "$build_dir" ]]; then
        log_quality_gate "BUILD_QUALITY" "FAILED" "Build directory not found"
        return 1
    fi
    
    # Check for essential build files
    local required_files=("$build_dir/index.html" "$build_dir/static/js" "$build_dir/static/css")
    
    for file in "${required_files[@]}"; do
        if [[ ! -e "$file" ]]; then
            log_quality_gate "BUILD_QUALITY" "FAILED" "Missing required build file: $file"
            return 1
        fi
    done
    
    # Check bundle size
    local bundle_size_limit=2000000  # 2MB limit
    local main_js_file=$(find "$build_dir/static/js" -name "main.*.js" | head -1)
    
    if [[ -f "$main_js_file" ]]; then
        local bundle_size=$(stat -c%s "$main_js_file" 2>/dev/null || stat -f%z "$main_js_file" 2>/dev/null)
        local bundle_size_mb=$(awk "BEGIN {printf \"%.2f\", $bundle_size / 1024 / 1024}")
        
        if [[ $bundle_size -gt $bundle_size_limit ]]; then
            log_quality_gate "BUILD_QUALITY" "WARNING" "Bundle size: ${bundle_size_mb}MB (above 2MB threshold)"
        else
            log_quality_gate "BUILD_QUALITY" "PASSED" "Bundle size: ${bundle_size_mb}MB"
        fi
    else
        log_quality_gate "BUILD_QUALITY" "WARNING" "Main JS bundle not found for size check"
    fi
    
    return 0
}

# Function to check code quality
check_code_quality() {
    print_status "📝 Checking code quality..."
    
    # Check for linting if available
    if command -v npx &> /dev/null && [[ -f "package.json" ]]; then
        # Check if ESLint is configured
        if jq -e '.eslintConfig' package.json &>/dev/null; then
            if ! npx eslint src/ --max-warnings 0 &>/dev/null; then
                log_quality_gate "CODE_QUALITY" "FAILED" "ESLint warnings/errors detected"
                return 1
            fi
        fi
    fi
    
    # Check for common anti-patterns
    local antipatterns_found=0
    
    # Check for console.log in production code
    if find src/ -name "*.js" -o -name "*.jsx" -o -name "*.ts" -o -name "*.tsx" | xargs grep -l "console\.log" &>/dev/null; then
        log_quality_gate "CODE_QUALITY" "WARNING" "console.log statements found in code"
        ((antipatterns_found++))
    fi
    
    # Check for TODO comments
    if find src/ -name "*.js" -o -name "*.jsx" -o -name "*.ts" -o -name "*.tsx" | xargs grep -l "TODO\|FIXME\|HACK" &>/dev/null; then
        log_quality_gate "CODE_QUALITY" "WARNING" "TODO/FIXME comments found"
        ((antipatterns_found++))
    fi
    
    # Check for hardcoded URLs
    if find src/ -name "*.js" -o -name "*.jsx" -o -name "*.ts" -o -name "*.tsx" | xargs grep -l "http://\|https://" &>/dev/null; then
        log_quality_gate "CODE_QUALITY" "WARNING" "Hardcoded URLs found"
        ((antipatterns_found++))
    fi
    
    if [[ $antipatterns_found -eq 0 ]]; then
        log_quality_gate "CODE_QUALITY" "PASSED" "No major code quality issues detected"
        return 0
    else
        log_quality_gate "CODE_QUALITY" "WARNING" "$antipatterns_found code quality issues detected"
        return 1
    fi
}

# Function to check dependency health
check_dependency_health() {
    print_status "📦 Checking dependency health..."
    
    # Check for package.json
    if [[ ! -f "package.json" ]]; then
        log_quality_gate "DEPENDENCY_HEALTH" "FAILED" "package.json not found"
        return 1
    fi
    
    # Check for package-lock.json
    if [[ ! -f "package-lock.json" ]]; then
        log_quality_gate "DEPENDENCY_HEALTH" "WARNING" "package-lock.json not found"
    fi
    
    # Run npm audit
    if command -v npm &> /dev/null; then
        if npm audit --audit-level=high &>/dev/null; then
            log_quality_gate "DEPENDENCY_HEALTH" "PASSED" "No high/critical dependency vulnerabilities"
            return 0
        else
            log_quality_gate "DEPENDENCY_HEALTH" "FAILED" "High/critical dependency vulnerabilities detected"
            return 1
        fi
    else
        log_quality_gate "DEPENDENCY_HEALTH" "WARNING" "npm not available for dependency check"
        return 1
    fi
}

# Function to check documentation quality
check_documentation_quality() {
    print_status "📚 Checking documentation quality..."
    
    local required_docs=("README.md" "CLAUDE.md")
    local docs_found=0
    
    for doc in "${required_docs[@]}"; do
        if [[ -f "$doc" ]]; then
            ((docs_found++))
            
            # Check if file has content
            if [[ -s "$doc" ]]; then
                continue
            else
                log_quality_gate "DOCUMENTATION_QUALITY" "WARNING" "$doc is empty"
            fi
        else
            log_quality_gate "DOCUMENTATION_QUALITY" "WARNING" "$doc not found"
        fi
    done
    
    if [[ $docs_found -eq ${#required_docs[@]} ]]; then
        log_quality_gate "DOCUMENTATION_QUALITY" "PASSED" "All required documentation present"
        return 0
    else
        log_quality_gate "DOCUMENTATION_QUALITY" "WARNING" "$docs_found/${#required_docs[@]} required documents found"
        return 1
    fi
}

# Function to check git repository health
check_git_health() {
    print_status "🔄 Checking git repository health..."
    
    # Check if we're in a git repository
    if ! git rev-parse --git-dir &>/dev/null; then
        log_quality_gate "GIT_HEALTH" "WARNING" "Not a git repository"
        return 1
    fi
    
    # Check for uncommitted changes
    if ! git diff --quiet; then
        log_quality_gate "GIT_HEALTH" "WARNING" "Uncommitted changes detected"
    fi
    
    # Check for untracked files
    if [[ -n "$(git ls-files --others --exclude-standard)" ]]; then
        log_quality_gate "GIT_HEALTH" "WARNING" "Untracked files detected"
    fi
    
    # Check for proper .gitignore
    if [[ -f ".gitignore" ]]; then
        # Check if common patterns are ignored
        local required_patterns=("node_modules" "build" "coverage" ".env")
        local patterns_found=0
        
        for pattern in "${required_patterns[@]}"; do
            if grep -q "$pattern" .gitignore; then
                ((patterns_found++))
            fi
        done
        
        if [[ $patterns_found -eq ${#required_patterns[@]} ]]; then
            log_quality_gate "GIT_HEALTH" "PASSED" "Git repository properly configured"
            return 0
        else
            log_quality_gate "GIT_HEALTH" "WARNING" "$patterns_found/${#required_patterns[@]} required .gitignore patterns found"
            return 1
        fi
    else
        log_quality_gate "GIT_HEALTH" "WARNING" ".gitignore not found"
        return 1
    fi
}

# Function to check performance metrics
check_performance_metrics() {
    print_status "⚡ Checking performance metrics..."
    
    # Check if build exists
    if [[ ! -d "build" ]]; then
        log_quality_gate "PERFORMANCE_METRICS" "FAILED" "Build directory not found"
        return 1
    fi
    
    # Check total build size
    local build_size=$(du -sh build/ 2>/dev/null | cut -f1)
    local build_size_bytes=$(du -s build/ 2>/dev/null | cut -f1)
    local build_size_limit=10240  # 10MB limit in KB
    
    if [[ $build_size_bytes -gt $build_size_limit ]]; then
        log_quality_gate "PERFORMANCE_METRICS" "WARNING" "Build size: $build_size (above 10MB threshold)"
    else
        log_quality_gate "PERFORMANCE_METRICS" "PASSED" "Build size: $build_size"
    fi
    
    # Check for source maps in production
    if find build/ -name "*.map" | head -1 &>/dev/null; then
        log_quality_gate "PERFORMANCE_METRICS" "WARNING" "Source maps found in build (should be removed for production)"
    fi
    
    return 0
}

# Function to run all quality gates
run_quality_gates() {
    local mode="${1:-full}"
    
    print_status "🚪 Running quality gates in $mode mode..."
    
    # Initialize results
    QUALITY_GATES_PASSED=0
    QUALITY_GATES_FAILED=0
    QUALITY_GATES_TOTAL=0
    
    # Clear previous log
    > logs/quality-gates/quality-gates.log
    
    case "$mode" in
        "essential")
            # Essential gates for quick checks
            check_build_quality
            check_security_scan
            check_dependency_health
            ;;
        "full")
            # All quality gates
            check_build_quality
            check_test_coverage
            check_security_scan
            check_code_quality
            check_dependency_health
            check_documentation_quality
            check_git_health
            check_performance_metrics
            ;;
        *)
            print_error "Unknown mode: $mode"
            return 1
            ;;
    esac
    
    # Generate summary
    generate_quality_report
    
    # Return appropriate exit code
    if [[ $QUALITY_GATES_FAILED -gt 0 ]]; then
        return 1
    else
        return 0
    fi
}

# Function to generate quality report
generate_quality_report() {
    print_status "📊 Generating quality report..."
    
    local pass_rate=$(awk "BEGIN {printf \"%.2f\", ($QUALITY_GATES_PASSED * 100) / $QUALITY_GATES_TOTAL}")
    
    cat > logs/quality-gates/quality-report.md << EOF
# GenomeMed Quality Gates Report

**Report Date**: $(date)
**Total Gates**: $QUALITY_GATES_TOTAL
**Passed**: $QUALITY_GATES_PASSED
**Failed**: $QUALITY_GATES_FAILED
**Pass Rate**: ${pass_rate}%

## Quality Assessment

$(if [[ $QUALITY_GATES_FAILED -eq 0 ]]; then
    echo "🟢 **ALL QUALITY GATES PASSED** - Ready for deployment"
elif (( $(awk "BEGIN {print ($pass_rate >= 80)}") )); then
    echo "🟡 **MOSTLY PASSING** - Minor issues to address"
else
    echo "🔴 **QUALITY ISSUES DETECTED** - Requires attention before deployment"
fi)

## Gate Results

$(cat logs/quality-gates/quality-gates.log | while read -r line; do
    echo "- $line"
done)

## Recommendations

### Immediate Actions Required
$(if [[ $QUALITY_GATES_FAILED -gt 0 ]]; then
    echo "1. **Address Failed Gates**: Focus on the $QUALITY_GATES_FAILED failed quality gates"
    echo "2. **Review Logs**: Check detailed logs for specific issues"
    echo "3. **Fix and Rerun**: Implement fixes and rerun quality gates"
else
    echo "1. **Maintain Standards**: Continue following current quality practices"
    echo "2. **Monitor Trends**: Track quality metrics over time"
    echo "3. **Regular Reviews**: Schedule periodic quality assessments"
fi)

### Quality Improvement Suggestions
1. **Increase Test Coverage**: Aim for >90% test coverage
2. **Automate Quality Checks**: Integrate with CI/CD pipeline
3. **Regular Security Audits**: Schedule weekly security scans
4. **Performance Monitoring**: Track build and bundle size trends
5. **Documentation Updates**: Keep documentation current and comprehensive

## Quality Metrics History

| Date | Pass Rate | Critical Issues | Notes |
|------|-----------|-----------------|-------|
| $(date '+%Y-%m-%d') | ${pass_rate}% | $QUALITY_GATES_FAILED | $(if [[ $QUALITY_GATES_FAILED -eq 0 ]]; then echo "All gates passed"; else echo "Quality issues detected"; fi) |

## Next Steps

1. **Review Failed Gates**: Address any failed quality gates
2. **Implement Fixes**: Make necessary code changes
3. **Rerun Assessment**: Verify fixes with another quality gate run
4. **Deploy When Ready**: Proceed with deployment once all gates pass

---
*Quality Report generated by GenomeMed Quality Gates Framework*
EOF
    
    print_success "📋 Quality report generated: logs/quality-gates/quality-report.md"
}

# Function to show quality gate status
show_quality_status() {
    print_status "📊 Quality Gates Status"
    echo "======================="
    
    if [[ -f "logs/quality-gates/quality-gates.log" ]]; then
        echo "📋 Recent Quality Gate Results:"
        tail -20 logs/quality-gates/quality-gates.log
        echo ""
    fi
    
    if [[ -f "logs/quality-gates/quality-report.md" ]]; then
        print_status "📋 Latest Quality Report:"
        head -20 logs/quality-gates/quality-report.md
        echo ""
        print_status "📋 Full report: logs/quality-gates/quality-report.md"
    else
        print_warning "No quality report found. Run quality gates first."
    fi
}

# Main command handling
case "${1:-help}" in
    "run"|"check")
        mode="${2:-full}"
        if run_quality_gates "$mode"; then
            print_success "🎉 Quality gates passed!"
            exit 0
        else
            print_error "❌ Quality gates failed!"
            exit 1
        fi
        ;;
    "status"|"report")
        show_quality_status
        ;;
    "essential")
        if run_quality_gates "essential"; then
            print_success "🎉 Essential quality gates passed!"
            exit 0
        else
            print_error "❌ Essential quality gates failed!"
            exit 1
        fi
        ;;
    *)
        echo "GenomeMed Quality Gates Framework"
        echo "Usage: $0 {run|check|status|report|essential}"
        echo ""
        echo "Commands:"
        echo "  run [mode]     - Run quality gates (modes: full, essential)"
        echo "  check [mode]   - Alias for run"
        echo "  status         - Show current quality gate status"
        echo "  report         - Display latest quality report"
        echo "  essential      - Run essential quality gates only"
        echo ""
        echo "Quality Gates:"
        echo "  📊 Test Coverage        - Minimum 80% coverage required"
        echo "  🛡️  Security Scan        - No critical/high vulnerabilities"
        echo "  🏗️  Build Quality        - Successful build with size limits"
        echo "  📝 Code Quality         - Linting and anti-pattern checks"
        echo "  📦 Dependency Health    - No vulnerable dependencies"
        echo "  📚 Documentation        - Required docs present"
        echo "  🔄 Git Health           - Repository hygiene"
        echo "  ⚡ Performance Metrics  - Build size and optimization"
        echo ""
        echo "Examples:"
        echo "  $0 run full            - Run all quality gates"
        echo "  $0 essential           - Run essential gates only"
        echo "  $0 status              - Show current status"
        exit 1
        ;;
esac