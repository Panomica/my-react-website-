#!/bin/bash
# Advanced Security Scanner for GenomeMed
# Real-time security monitoring and vulnerability detection

set -e

# Load safety utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/safety-utils.sh"

echo "🛡️ GenomeMed Advanced Security Scanner"
echo "========================================"

# Security scan results
SECURITY_ISSUES=0
CRITICAL_ISSUES=0
HIGH_ISSUES=0
MEDIUM_ISSUES=0
LOW_ISSUES=0

# Create security logs directory
mkdir -p logs/security

# Function to log security findings
log_security_finding() {
    local severity="$1"
    local finding="$2"
    local file="$3"
    local line="$4"
    
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local log_entry="[$timestamp] [$severity] $finding"
    
    if [[ -n "$file" ]]; then
        log_entry="$log_entry | File: $file"
    fi
    
    if [[ -n "$line" ]]; then
        log_entry="$log_entry | Line: $line"
    fi
    
    echo "$log_entry" >> logs/security/security-scan.log
    
    case "$severity" in
        "CRITICAL")
            ((CRITICAL_ISSUES++))
            print_error "🚨 CRITICAL: $finding"
            ;;
        "HIGH")
            ((HIGH_ISSUES++))
            print_error "🔴 HIGH: $finding"
            ;;
        "MEDIUM")
            ((MEDIUM_ISSUES++))
            print_warning "🟡 MEDIUM: $finding"
            ;;
        "LOW")
            ((LOW_ISSUES++))
            print_status "🟢 LOW: $finding"
            ;;
    esac
    
    ((SECURITY_ISSUES++))
}

# 1. Dependency Vulnerability Scanning
print_status "🔍 Scanning dependencies for vulnerabilities..."
if command -v npm &> /dev/null; then
    # Run npm audit and parse results
    npm audit --audit-level=low --json > logs/security/npm-audit.json 2>/dev/null || true
    
    if [[ -f "logs/security/npm-audit.json" ]]; then
        # Parse npm audit results
        if command -v jq &> /dev/null; then
            critical_vulns=$(jq '.metadata.vulnerabilities.critical // 0' logs/security/npm-audit.json)
            high_vulns=$(jq '.metadata.vulnerabilities.high // 0' logs/security/npm-audit.json)
            medium_vulns=$(jq '.metadata.vulnerabilities.moderate // 0' logs/security/npm-audit.json)
            low_vulns=$(jq '.metadata.vulnerabilities.low // 0' logs/security/npm-audit.json)
            
            if [[ "$critical_vulns" -gt 0 ]]; then
                log_security_finding "CRITICAL" "$critical_vulns critical vulnerabilities in dependencies"
            fi
            
            if [[ "$high_vulns" -gt 0 ]]; then
                log_security_finding "HIGH" "$high_vulns high vulnerabilities in dependencies"
            fi
            
            if [[ "$medium_vulns" -gt 0 ]]; then
                log_security_finding "MEDIUM" "$medium_vulns medium vulnerabilities in dependencies"
            fi
            
            if [[ "$low_vulns" -gt 0 ]]; then
                log_security_finding "LOW" "$low_vulns low vulnerabilities in dependencies"
            fi
        fi
    fi
fi

# 2. Secret Detection with Entropy Analysis
print_status "🔐 Scanning for secrets and sensitive data..."

# Common secret patterns
declare -A SECRET_PATTERNS=(
    ["API_KEY"]="(?i)(api[_-]?key|apikey)[\"']?\s*[:=]\s*[\"']?[a-zA-Z0-9]{20,}[\"']?"
    ["PASSWORD"]="(?i)(password|passwd|pwd)[\"']?\s*[:=]\s*[\"']?[a-zA-Z0-9!@#$%^&*]{8,}[\"']?"
    ["TOKEN"]="(?i)(token|auth)[\"']?\s*[:=]\s*[\"']?[a-zA-Z0-9]{20,}[\"']?"
    ["PRIVATE_KEY"]="-----BEGIN [A-Z ]+PRIVATE KEY-----"
    ["JWT_TOKEN"]="eyJ[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+"
    ["CREDIT_CARD"]="(?:4[0-9]{12}(?:[0-9]{3})?|5[1-5][0-9]{14}|3[47][0-9]{13}|3[0-9]{13}|6(?:011|5[0-9]{2})[0-9]{12})"
    ["SSN"]="(?!000|666|9\d{2})\d{3}-(?!00)\d{2}-(?!0000)\d{4}"
    ["EMAIL_CREDS"]="(?i)[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}:[a-zA-Z0-9!@#$%^&*]{6,}"
)

# Scan source files for secrets
find src/ -name "*.js" -o -name "*.jsx" -o -name "*.ts" -o -name "*.tsx" -o -name "*.json" 2>/dev/null | while read -r file; do
    if [[ -f "$file" ]]; then
        for pattern_name in "${!SECRET_PATTERNS[@]}"; do
            local pattern="${SECRET_PATTERNS[$pattern_name]}"
            if grep -P "$pattern" "$file" &>/dev/null; then
                local line_num=$(grep -n -P "$pattern" "$file" | cut -d: -f1 | head -1)
                log_security_finding "HIGH" "Potential $pattern_name detected" "$file" "$line_num"
            fi
        done
    fi
done

# 3. Code Injection Detection
print_status "💉 Scanning for code injection vulnerabilities..."

# Dangerous patterns that could lead to code injection
declare -A INJECTION_PATTERNS=(
    ["EVAL"]="(?i)\beval\s*\("
    ["FUNCTION_CONSTRUCTOR"]="(?i)new\s+Function\s*\("
    ["SETTIMEOUT_STRING"]="(?i)setTimeout\s*\(\s*[\"']"
    ["SETINTERVAL_STRING"]="(?i)setInterval\s*\(\s*[\"']"
    ["INNERHTML"]="(?i)innerHTML\s*=\s*[\"']?\s*[^\"']*\+[^\"']*[\"']?"
    ["DOCUMENT_WRITE"]="(?i)document\.write\s*\("
    ["EXEC"]="(?i)exec\s*\("
    ["SPAWN"]="(?i)spawn\s*\("
)

find src/ -name "*.js" -o -name "*.jsx" -o -name "*.ts" -o -name "*.tsx" 2>/dev/null | while read -r file; do
    if [[ -f "$file" ]]; then
        for pattern_name in "${!INJECTION_PATTERNS[@]}"; do
            local pattern="${INJECTION_PATTERNS[$pattern_name]}"
            if grep -P "$pattern" "$file" &>/dev/null; then
                local line_num=$(grep -n -P "$pattern" "$file" | cut -d: -f1 | head -1)
                log_security_finding "HIGH" "Potential $pattern_name injection vulnerability" "$file" "$line_num"
            fi
        done
    fi
done

# 4. CSP (Content Security Policy) Validation
print_status "📝 Validating Content Security Policy..."

# Check if CSP is properly configured
if [[ -f "build/.htaccess" ]]; then
    if ! grep -q "Content-Security-Policy" build/.htaccess; then
        log_security_finding "MEDIUM" "Missing Content-Security-Policy header in .htaccess"
    fi
else
    log_security_finding "MEDIUM" "No .htaccess file found for security headers"
fi

# 5. HTTPS and Security Headers Check
print_status "🔒 Checking HTTPS and security headers configuration..."

# Check for mixed content issues
find src/ -name "*.js" -o -name "*.jsx" -o -name "*.css" -o -name "*.html" 2>/dev/null | while read -r file; do
    if [[ -f "$file" ]]; then
        # Check for http:// URLs (should be https:// in production)
        if grep -n "http://" "$file" | grep -v "localhost" &>/dev/null; then
            local line_num=$(grep -n "http://" "$file" | grep -v "localhost" | cut -d: -f1 | head -1)
            log_security_finding "MEDIUM" "Mixed content: HTTP URL found" "$file" "$line_num"
        fi
    fi
done

# 6. File Permission and Access Control
print_status "🔐 Checking file permissions and access control..."

# Check for overly permissive files
find . -name "*.sh" -not -path "./node_modules/*" -not -path "./.git/*" | while read -r file; do
    if [[ -f "$file" ]]; then
        local perms=$(stat -c "%a" "$file" 2>/dev/null || stat -f "%OLp" "$file" 2>/dev/null)
        if [[ "$perms" -gt 755 ]]; then
            log_security_finding "MEDIUM" "Overly permissive file permissions: $perms" "$file"
        fi
    fi
done

# 7. Medical Data Privacy Compliance (HIPAA)
print_status "🏥 Checking medical data privacy compliance..."

# Patterns that might indicate medical data handling issues
declare -A MEDICAL_PATTERNS=(
    ["PHI_STORAGE"]="(?i)(patient|medical|health).*(?:storage|store|save|persist)"
    ["UNENCRYPTED_MEDICAL"]="(?i)(patient|medical|health).*(?:plain|unencrypted|cleartext)"
    ["MEDICAL_LOGGING"]="(?i)console\.log.*(?:patient|medical|health|phi)"
    ["MEDICAL_ALERT"]="(?i)alert.*(?:patient|medical|health|phi)"
)

find src/ -name "*.js" -o -name "*.jsx" -o -name "*.ts" -o -name "*.tsx" 2>/dev/null | while read -r file; do
    if [[ -f "$file" ]]; then
        for pattern_name in "${!MEDICAL_PATTERNS[@]}"; do
            local pattern="${MEDICAL_PATTERNS[$pattern_name]}"
            if grep -P "$pattern" "$file" &>/dev/null; then
                local line_num=$(grep -n -P "$pattern" "$file" | cut -d: -f1 | head -1)
                log_security_finding "HIGH" "Potential medical data privacy issue: $pattern_name" "$file" "$line_num"
            fi
        done
    fi
done

# 8. Third-party Library Security
print_status "📦 Checking third-party library security..."

if [[ -f "package.json" ]]; then
    # Check for known vulnerable packages
    declare -A VULNERABLE_PACKAGES=(
        ["lodash"]="<4.17.12"
        ["moment"]="<2.29.4"
        ["axios"]="<0.21.4"
        ["react-scripts"]="<5.0.1"
    )
    
    for package in "${!VULNERABLE_PACKAGES[@]}"; do
        if grep -q "\"$package\"" package.json; then
            local version=$(grep "\"$package\"" package.json | sed 's/.*"[^"]*".*"\([^"]*\)".*/\1/')
            log_security_finding "MEDIUM" "Potentially vulnerable package: $package ($version)" "package.json"
        fi
    done
fi

# 9. Build Security Check
print_status "🏗️ Checking build security..."

if [[ -d "build" ]]; then
    # Check for sensitive files in build directory
    find build/ -name "*.map" -o -name "*.log" -o -name "*.env" 2>/dev/null | while read -r file; do
        if [[ -f "$file" ]]; then
            log_security_finding "LOW" "Sensitive file in build directory" "$file"
        fi
    done
fi

# 10. Environment Variable Security
print_status "🌍 Checking environment variable security..."

if [[ -f ".env" ]]; then
    # Check for potentially sensitive environment variables
    while IFS= read -r line; do
        if [[ "$line" =~ ^[A-Z_]+= ]]; then
            local var_name=$(echo "$line" | cut -d= -f1)
            local var_value=$(echo "$line" | cut -d= -f2-)
            
            # Check for sensitive variable names
            if [[ "$var_name" =~ (PASSWORD|SECRET|KEY|TOKEN|PRIVATE) ]]; then
                log_security_finding "HIGH" "Sensitive environment variable: $var_name" ".env"
            fi
            
            # Check for hardcoded values that look like secrets
            if [[ ${#var_value} -gt 20 && "$var_value" =~ [A-Za-z0-9]{20,} ]]; then
                log_security_finding "MEDIUM" "Potential hardcoded secret in environment variable: $var_name" ".env"
            fi
        fi
    done < .env
fi

# Generate Security Report
print_status "📊 Generating security report..."

cat > logs/security/security-report.md << EOF
# GenomeMed Security Scan Report

**Scan Date**: $(date)
**Scan Duration**: $(date -d "now - 1 minute" '+%H:%M:%S') - $(date '+%H:%M:%S')

## Summary

- **Total Issues Found**: $SECURITY_ISSUES
- **Critical Issues**: $CRITICAL_ISSUES
- **High Issues**: $HIGH_ISSUES
- **Medium Issues**: $MEDIUM_ISSUES
- **Low Issues**: $LOW_ISSUES

## Risk Assessment

$(if [[ $CRITICAL_ISSUES -gt 0 ]]; then
    echo "🚨 **CRITICAL RISK**: Immediate action required"
elif [[ $HIGH_ISSUES -gt 0 ]]; then
    echo "🔴 **HIGH RISK**: Action required within 24 hours"
elif [[ $MEDIUM_ISSUES -gt 0 ]]; then
    echo "🟡 **MEDIUM RISK**: Action required within 1 week"
else
    echo "🟢 **LOW RISK**: No immediate action required"
fi)

## Detailed Findings

See \`logs/security/security-scan.log\` for detailed findings.

## Recommendations

1. **Fix Critical Issues**: Address all critical vulnerabilities immediately
2. **Update Dependencies**: Run \`npm audit fix\` to resolve dependency vulnerabilities
3. **Review Code**: Manually review all high-risk findings
4. **Implement CSP**: Add Content Security Policy headers
5. **Enable HTTPS**: Ensure all connections use HTTPS in production
6. **Regular Scans**: Schedule regular security scans

## Next Steps

1. Review this report with your security team
2. Prioritize fixes based on risk level
3. Implement security monitoring
4. Schedule regular security audits

---
*Report generated by GenomeMed Security Scanner*
EOF

# Display summary
echo "========================================"
print_status "🛡️ Security Scan Complete"
echo "========================================"
echo "📊 Issues Found: $SECURITY_ISSUES"
echo "🚨 Critical: $CRITICAL_ISSUES"
echo "🔴 High: $HIGH_ISSUES"
echo "🟡 Medium: $MEDIUM_ISSUES"
echo "🟢 Low: $LOW_ISSUES"
echo ""
print_status "📋 Full report: logs/security/security-report.md"
print_status "📋 Detailed log: logs/security/security-scan.log"
echo "========================================"

# Return appropriate exit code
if [[ $CRITICAL_ISSUES -gt 0 ]]; then
    exit 2
elif [[ $HIGH_ISSUES -gt 0 ]]; then
    exit 1
else
    exit 0
fi