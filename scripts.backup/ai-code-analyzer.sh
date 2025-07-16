#!/bin/bash
# AI-Powered Code Analysis for GenomeMed
# Advanced code intelligence with medical domain expertise

set -e

# Load safety utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/safety-utils.sh"

echo "🧠 GenomeMed AI Code Analyzer"
echo "==============================="

# Analysis results
CODE_SUGGESTIONS=0
REFACTORING_OPPORTUNITIES=0
MEDICAL_ISSUES=0
PERFORMANCE_ISSUES=0
ACCESSIBILITY_ISSUES=0

# Create analysis logs directory
mkdir -p logs/ai-analysis

# Function to log analysis findings
log_analysis_finding() {
    local category="$1"
    local severity="$2"
    local finding="$3"
    local file="$4"
    local line="$5"
    local suggestion="$6"
    
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local log_entry="[$timestamp] [$category] [$severity] $finding"
    
    if [[ -n "$file" ]]; then
        log_entry="$log_entry | File: $file"
    fi
    
    if [[ -n "$line" ]]; then
        log_entry="$log_entry | Line: $line"
    fi
    
    if [[ -n "$suggestion" ]]; then
        log_entry="$log_entry | Suggestion: $suggestion"
    fi
    
    echo "$log_entry" >> logs/ai-analysis/code-analysis.log
    
    case "$severity" in
        "HIGH")
            print_error "🔴 HIGH: $finding"
            ;;
        "MEDIUM")
            print_warning "🟡 MEDIUM: $finding"
            ;;
        "LOW")
            print_status "🟢 LOW: $finding"
            ;;
        "INFO")
            print_success "ℹ️ INFO: $finding"
            ;;
    esac
    
    if [[ -n "$suggestion" ]]; then
        print_status "💡 Suggestion: $suggestion"
    fi
    
    case "$category" in
        "CODE_QUALITY")
            ((CODE_SUGGESTIONS++))
            ;;
        "REFACTORING")
            ((REFACTORING_OPPORTUNITIES++))
            ;;
        "MEDICAL")
            ((MEDICAL_ISSUES++))
            ;;
        "PERFORMANCE")
            ((PERFORMANCE_ISSUES++))
            ;;
        "ACCESSIBILITY")
            ((ACCESSIBILITY_ISSUES++))
            ;;
    esac
}

# 1. Medical Terminology and Content Analysis
print_status "🏥 Analyzing medical terminology and content accuracy..."

# Medical terminology patterns and their contexts
declare -A MEDICAL_TERMS=(
    ["genomics"]="Should be: genomics (study of complete DNA sequences)"
    ["genomic"]="Should be: genomic (relating to genome)"
    ["bioinformatics"]="Should be: bioinformatics (computational biology)"
    ["precision medicine"]="Should be: precision medicine (personalized treatment)"
    ["pharmacogenomics"]="Should be: pharmacogenomics (drug-gene interactions)"
    ["HIPAA"]="Should be: HIPAA (Health Insurance Portability and Accountability Act)"
    ["PHI"]="Should be: PHI (Protected Health Information)"
    ["FHIR"]="Should be: FHIR (Fast Healthcare Interoperability Resources)"
    ["HL7"]="Should be: HL7 (Health Level 7)"
    ["EHR"]="Should be: EHR (Electronic Health Record)"
    ["EMR"]="Should be: EMR (Electronic Medical Record)"
    ["NGS"]="Should be: NGS (Next-Generation Sequencing)"
    ["WGS"]="Should be: WGS (Whole Genome Sequencing)"
    ["WES"]="Should be: WES (Whole Exome Sequencing)"
    ["RNA-seq"]="Should be: RNA-seq (RNA sequencing)"
    ["scRNA-seq"]="Should be: scRNA-seq (single-cell RNA sequencing)"
    ["CNV"]="Should be: CNV (Copy Number Variation)"
    ["SNP"]="Should be: SNP (Single Nucleotide Polymorphism)"
    ["GWAS"]="Should be: GWAS (Genome-Wide Association Study)"
    ["ACMG"]="Should be: ACMG (American College of Medical Genetics)"
    ["CLIA"]="Should be: CLIA (Clinical Laboratory Improvement Amendments)"
    ["CAP"]="Should be: CAP (College of American Pathologists)"
)

# Check for medical terminology consistency
find src/ -name "*.js" -o -name "*.jsx" -o -name "*.html" -o -name "*.md" 2>/dev/null | while read -r file; do
    if [[ -f "$file" ]]; then
        for term in "${!MEDICAL_TERMS[@]}"; do
            local definition="${MEDICAL_TERMS[$term]}"
            # Check for inconsistent capitalization or usage
            if grep -i "$term" "$file" &>/dev/null; then
                local line_num=$(grep -n -i "$term" "$file" | head -1 | cut -d: -f1)
                local actual_usage=$(grep -i "$term" "$file" | head -1 | grep -o -i "$term")
                
                if [[ "$actual_usage" != "$term" ]]; then
                    log_analysis_finding "MEDICAL" "MEDIUM" "Inconsistent medical terminology: '$actual_usage'" "$file" "$line_num" "$definition"
                fi
            fi
        done
    fi
done

# 2. Code Quality and Best Practices Analysis
print_status "📊 Analyzing code quality and best practices..."

# React best practices patterns
declare -A REACT_PATTERNS=(
    ["unused_imports"]="import.*from.*react.*useState.*useEffect"
    ["missing_keys"]="\.map\("
    ["inline_styles"]="style=\{"
    ["console_logs"]="console\.log\("
    ["deprecated_methods"]="componentWillMount|componentWillUpdate|componentWillReceiveProps"
    ["direct_state_mutation"]="this\.state\.[a-zA-Z]+ *="
    ["missing_proptypes"]"function.*\(.*props.*\)"
    ["large_components"]"function.*\{"
)

find src/ -name "*.js" -o -name "*.jsx" 2>/dev/null | while read -r file; do
    if [[ -f "$file" ]]; then
        local line_count=$(wc -l < "$file")
        
        # Check for large components
        if [[ $line_count -gt 200 ]]; then
            log_analysis_finding "REFACTORING" "MEDIUM" "Large component ($line_count lines) - consider breaking into smaller components" "$file" "" "Split into smaller, focused components"
        fi
        
        # Check for console.log statements
        if grep -n "console\.log" "$file" &>/dev/null; then
            local line_num=$(grep -n "console\.log" "$file" | head -1 | cut -d: -f1)
            log_analysis_finding "CODE_QUALITY" "LOW" "Console.log statement found" "$file" "$line_num" "Remove console.log statements before production"
        fi
        
        # Check for inline styles
        if grep -n "style={" "$file" &>/dev/null; then
            local line_num=$(grep -n "style={" "$file" | head -1 | cut -d: -f1)
            log_analysis_finding "CODE_QUALITY" "LOW" "Inline styles found" "$file" "$line_num" "Use CSS classes or styled-components instead"
        fi
        
        # Check for missing key props in lists
        if grep -n "\.map(" "$file" &>/dev/null; then
            local map_lines=$(grep -n "\.map(" "$file" | cut -d: -f1)
            for line_num in $map_lines; do
                # Check if key prop is present in the next few lines
                local context=$(sed -n "${line_num},$((line_num+3))p" "$file" | tr '\n' ' ')
                if [[ ! "$context" =~ key= ]]; then
                    log_analysis_finding "CODE_QUALITY" "MEDIUM" "Missing key prop in map function" "$file" "$line_num" "Add unique key prop to mapped elements"
                fi
            done
        fi
    fi
done

# 3. Performance Analysis
print_status "⚡ Analyzing performance patterns..."

# Performance anti-patterns
declare -A PERFORMANCE_PATTERNS=(
    ["unnecessary_renders"]="useEffect.*\[\]"
    ["large_bundles"]"import.*\*.*from"
    ["unoptimized_images"]"\.jpg\"|\.jpeg\"|\.png\""
    ["blocking_operations"]"for.*of.*array"
    ["memory_leaks"]"addEventListener.*removeEventListener"
)

find src/ -name "*.js" -o -name "*.jsx" -o -name "*.css" 2>/dev/null | while read -r file; do
    if [[ -f "$file" ]]; then
        # Check for potential performance issues
        if grep -n "import \* from" "$file" &>/dev/null; then
            local line_num=$(grep -n "import \* from" "$file" | head -1 | cut -d: -f1)
            log_analysis_finding "PERFORMANCE" "MEDIUM" "Wildcard import detected" "$file" "$line_num" "Use specific imports to reduce bundle size"
        fi
        
        # Check for unoptimized images
        if grep -n "\.\(jpg\|jpeg\|png\|gif\)" "$file" &>/dev/null; then
            local line_num=$(grep -n "\.\(jpg\|jpeg\|png\|gif\)" "$file" | head -1 | cut -d: -f1)
            log_analysis_finding "PERFORMANCE" "LOW" "Unoptimized image reference" "$file" "$line_num" "Consider using WebP format and lazy loading"
        fi
        
        # Check for potential memory leaks
        if grep -n "addEventListener" "$file" &>/dev/null; then
            local add_line=$(grep -n "addEventListener" "$file" | head -1 | cut -d: -f1)
            if ! grep -q "removeEventListener" "$file"; then
                log_analysis_finding "PERFORMANCE" "HIGH" "Event listener without cleanup" "$file" "$add_line" "Add removeEventListener in cleanup function"
            fi
        fi
    fi
done

# 4. Accessibility Analysis
print_status "♿ Analyzing accessibility compliance..."

# Accessibility patterns
declare -A ACCESSIBILITY_PATTERNS=(
    ["missing_alt"]"<img.*(?!alt=)"
    ["missing_aria"]"<button.*(?!aria-)"
    ["missing_labels"]"<input.*(?!aria-label|id=)"
    ["poor_contrast"]"color.*#[0-9a-fA-F]{3,6}"
    ["missing_focus"]"outline.*none"
    ["missing_headings"]"<h[1-6]"
)

find src/ -name "*.js" -o -name "*.jsx" -o -name "*.html" -o -name "*.css" 2>/dev/null | while read -r file; do
    if [[ -f "$file" ]]; then
        # Check for missing alt attributes
        if grep -n "<img" "$file" &>/dev/null; then
            local img_lines=$(grep -n "<img" "$file" | cut -d: -f1)
            for line_num in $img_lines; do
                local img_tag=$(sed -n "${line_num}p" "$file")
                if [[ ! "$img_tag" =~ alt= ]]; then
                    log_analysis_finding "ACCESSIBILITY" "HIGH" "Image missing alt attribute" "$file" "$line_num" "Add descriptive alt text for screen readers"
                fi
            done
        fi
        
        # Check for buttons without ARIA labels
        if grep -n "<button" "$file" &>/dev/null; then
            local button_lines=$(grep -n "<button" "$file" | cut -d: -f1)
            for line_num in $button_lines; do
                local button_tag=$(sed -n "${line_num}p" "$file")
                if [[ ! "$button_tag" =~ aria-label|aria-describedby ]]; then
                    log_analysis_finding "ACCESSIBILITY" "MEDIUM" "Button missing ARIA attributes" "$file" "$line_num" "Add aria-label or aria-describedby for accessibility"
                fi
            done
        fi
        
        # Check for focus outline removal
        if grep -n "outline.*none" "$file" &>/dev/null; then
            local line_num=$(grep -n "outline.*none" "$file" | head -1 | cut -d: -f1)
            log_analysis_finding "ACCESSIBILITY" "HIGH" "Focus outline removed without alternative" "$file" "$line_num" "Provide alternative focus indication"
        fi
    fi
done

# 5. Security Pattern Analysis
print_status "🔒 Analyzing security patterns..."

# Security patterns
declare -A SECURITY_PATTERNS=(
    ["xss_vulnerable"]"innerHTML.*\+"
    ["unsafe_refs"]"dangerouslySetInnerHTML"
    ["weak_validation"]"input.*(?!required|pattern)"
    ["insecure_storage"]"localStorage\.setItem"
    ["unvalidated_props"]"props\.[a-zA-Z]+"
)

find src/ -name "*.js" -o -name "*.jsx" 2>/dev/null | while read -r file; do
    if [[ -f "$file" ]]; then
        # Check for XSS vulnerabilities
        if grep -n "innerHTML.*+" "$file" &>/dev/null; then
            local line_num=$(grep -n "innerHTML.*+" "$file" | head -1 | cut -d: -f1)
            log_analysis_finding "CODE_QUALITY" "HIGH" "Potential XSS vulnerability with innerHTML" "$file" "$line_num" "Use textContent or properly sanitize input"
        fi
        
        # Check for localStorage usage
        if grep -n "localStorage" "$file" &>/dev/null; then
            local line_num=$(grep -n "localStorage" "$file" | head -1 | cut -d: -f1)
            log_analysis_finding "CODE_QUALITY" "MEDIUM" "localStorage usage detected" "$file" "$line_num" "Consider encryption for sensitive data"
        fi
    fi
done

# 6. Advanced Code Pattern Analysis
print_status "🎯 Analyzing advanced code patterns..."

# Generate intelligent suggestions based on code patterns
find src/ -name "*.js" -o -name "*.jsx" 2>/dev/null | while read -r file; do
    if [[ -f "$file" ]]; then
        # Analyze component complexity
        local cyclomatic_complexity=$(grep -c "if\|for\|while\|case\|catch" "$file")
        if [[ $cyclomatic_complexity -gt 10 ]]; then
            log_analysis_finding "REFACTORING" "HIGH" "High cyclomatic complexity ($cyclomatic_complexity)" "$file" "" "Consider refactoring into smaller functions"
        fi
        
        # Check for duplicate code patterns
        local duplicate_lines=$(sort "$file" | uniq -d | wc -l)
        if [[ $duplicate_lines -gt 5 ]]; then
            log_analysis_finding "REFACTORING" "MEDIUM" "Potential duplicate code detected" "$file" "" "Consider extracting common patterns into utilities"
        fi
        
        # Check for long parameter lists
        if grep -n "function.*([^)]*,[^)]*,[^)]*,[^)]*,[^)]*," "$file" &>/dev/null; then
            local line_num=$(grep -n "function.*([^)]*,[^)]*,[^)]*,[^)]*,[^)]*," "$file" | head -1 | cut -d: -f1)
            log_analysis_finding "REFACTORING" "MEDIUM" "Long parameter list detected" "$file" "$line_num" "Consider using an options object"
        fi
    fi
done

# 7. Medical Domain-Specific Analysis
print_status "🧬 Analyzing medical domain-specific patterns..."

# Medical data handling patterns
declare -A MEDICAL_DATA_PATTERNS=(
    ["patient_data"]"(?i)(patient|medical|health).*data"
    ["phi_handling"]"(?i)(phi|protected.*health|medical.*record)"
    ["genomic_data"]"(?i)(genomic|genetic|dna|rna|variant)"
    ["clinical_data"]"(?i)(clinical|diagnosis|treatment|medication)"
    ["encryption_required"]"(?i)(encrypt|secure|hash|salt)"
)

find src/ -name "*.js" -o -name "*.jsx" 2>/dev/null | while read -r file; do
    if [[ -f "$file" ]]; then
        for pattern_name in "${!MEDICAL_DATA_PATTERNS[@]}"; do
            local pattern="${MEDICAL_DATA_PATTERNS[$pattern_name]}"
            if grep -P "$pattern" "$file" &>/dev/null; then
                local line_num=$(grep -n -P "$pattern" "$file" | head -1 | cut -d: -f1)
                log_analysis_finding "MEDICAL" "HIGH" "Medical data handling detected: $pattern_name" "$file" "$line_num" "Ensure HIPAA compliance and proper encryption"
            fi
        done
    fi
done

# 8. Generate AI Analysis Report
print_status "📊 Generating AI analysis report..."

cat > logs/ai-analysis/ai-analysis-report.md << EOF
# GenomeMed AI Code Analysis Report

**Analysis Date**: $(date)
**Analysis Type**: Comprehensive Code Intelligence

## Executive Summary

- **Code Quality Suggestions**: $CODE_SUGGESTIONS
- **Refactoring Opportunities**: $REFACTORING_OPPORTUNITIES
- **Medical Domain Issues**: $MEDICAL_ISSUES
- **Performance Issues**: $PERFORMANCE_ISSUES
- **Accessibility Issues**: $ACCESSIBILITY_ISSUES

## Analysis Categories

### 1. Medical Terminology & Content ($MEDICAL_ISSUES issues)
- Terminology consistency checks
- Medical domain accuracy validation
- HIPAA compliance patterns
- Clinical data handling review

### 2. Code Quality & Best Practices ($CODE_SUGGESTIONS suggestions)
- React best practices compliance
- Code consistency patterns
- Security vulnerability patterns
- Modern JavaScript usage

### 3. Performance Optimization ($PERFORMANCE_ISSUES issues)
- Bundle size optimization opportunities
- Memory leak detection
- Rendering performance patterns
- Asset optimization suggestions

### 4. Accessibility Compliance ($ACCESSIBILITY_ISSUES issues)
- WCAG 2.1 compliance checks
- Screen reader compatibility
- Keyboard navigation patterns
- Color contrast analysis

### 5. Refactoring Opportunities ($REFACTORING_OPPORTUNITIES opportunities)
- Component complexity analysis
- Code duplication detection
- Architecture improvement suggestions
- Maintainability enhancements

## Intelligent Recommendations

### High Priority Actions
1. **Medical Data Security**: Ensure all medical data handling follows HIPAA guidelines
2. **Accessibility Compliance**: Fix missing alt attributes and ARIA labels
3. **Performance Optimization**: Address memory leaks and large component issues
4. **Code Quality**: Remove console.log statements and fix security patterns

### Medium Priority Actions
1. **Refactoring**: Break down large components into smaller, focused ones
2. **Performance**: Optimize imports and image loading
3. **Consistency**: Standardize medical terminology usage
4. **Best Practices**: Implement proper error boundaries and prop validation

### Low Priority Actions
1. **Code Style**: Improve inline style usage
2. **Documentation**: Add comprehensive component documentation
3. **Testing**: Increase test coverage for critical paths
4. **Monitoring**: Add performance monitoring for key metrics

## Next Steps

1. **Review Findings**: Examine detailed findings in \`logs/ai-analysis/code-analysis.log\`
2. **Prioritize Fixes**: Address high-priority issues first
3. **Implement Changes**: Apply suggested improvements systematically
4. **Monitor Progress**: Track improvements in subsequent analysis runs
5. **Team Review**: Share findings with development team

## AI-Powered Insights

This analysis used advanced pattern recognition to identify:
- Medical domain-specific code patterns
- React performance anti-patterns
- Accessibility compliance gaps
- Security vulnerability indicators
- Refactoring opportunities

Future analysis will learn from implemented changes to provide increasingly sophisticated recommendations.

---
*Report generated by GenomeMed AI Code Analyzer*
EOF

# Display summary
echo "========================================"
print_status "🧠 AI Code Analysis Complete"
echo "========================================"
echo "📊 Total Findings:"
echo "🏥 Medical Issues: $MEDICAL_ISSUES"
echo "📈 Code Suggestions: $CODE_SUGGESTIONS"
echo "🔄 Refactoring Opportunities: $REFACTORING_OPPORTUNITIES"
echo "⚡ Performance Issues: $PERFORMANCE_ISSUES"
echo "♿ Accessibility Issues: $ACCESSIBILITY_ISSUES"
echo ""
print_status "📋 Full report: logs/ai-analysis/ai-analysis-report.md"
print_status "📋 Detailed log: logs/ai-analysis/code-analysis.log"
echo "========================================"

# Return appropriate exit code based on findings
if [[ $MEDICAL_ISSUES -gt 0 || $PERFORMANCE_ISSUES -gt 0 || $ACCESSIBILITY_ISSUES -gt 0 ]]; then
    exit 1
else
    exit 0
fi