#!/bin/bash
# Real-time Development Monitoring for GenomeMed
# Continuous monitoring of development metrics and performance

set -e

# Load safety utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/safety-utils.sh"

echo "📊 GenomeMed Real-time Development Monitor"
echo "=========================================="

# Monitoring configuration
MONITOR_INTERVAL=10  # seconds
LOG_RETENTION_DAYS=30
MAX_LOG_SIZE_MB=100
ALERT_THRESHOLD_CPU=80
ALERT_THRESHOLD_MEMORY=85
ALERT_THRESHOLD_DISK=90

# Create monitoring directories
mkdir -p logs/monitoring/metrics
mkdir -p logs/monitoring/alerts
mkdir -p logs/monitoring/performance

# Initialize monitoring state
MONITORING_PID=""
LAST_BUILD_TIME=0
LAST_TEST_TIME=0
ERROR_COUNT=0
WARNING_COUNT=0

# Function to log metrics
log_metric() {
    local metric_name="$1"
    local metric_value="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local metric_file="logs/monitoring/metrics/${metric_name}.log"
    
    echo "[$timestamp] $metric_value" >> "$metric_file"
    
    # Rotate log if too large
    if [[ -f "$metric_file" ]]; then
        local file_size=$(stat -c%s "$metric_file" 2>/dev/null || stat -f%z "$metric_file" 2>/dev/null || echo 0)
        if [[ $file_size -gt $((MAX_LOG_SIZE_MB * 1024 * 1024)) ]]; then
            mv "$metric_file" "${metric_file}.old"
            touch "$metric_file"
        fi
    fi
}

# Function to send alert
send_alert() {
    local alert_type="$1"
    local message="$2"
    local severity="$3"
    
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local alert_file="logs/monitoring/alerts/alerts.log"
    
    echo "[$timestamp] [$severity] [$alert_type] $message" >> "$alert_file"
    
    case "$severity" in
        "CRITICAL")
            print_error "🚨 CRITICAL ALERT: $message"
            ;;
        "WARNING")
            print_warning "⚠️ WARNING: $message"
            ((WARNING_COUNT++))
            ;;
        "INFO")
            print_status "ℹ️ INFO: $message"
            ;;
    esac
}

# Function to monitor system resources
monitor_system_resources() {
    # CPU usage
    local cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1 | cut -d',' -f1)
    if [[ -n "$cpu_usage" ]]; then
        log_metric "cpu_usage" "$cpu_usage"
        
        if (( $(echo "$cpu_usage > $ALERT_THRESHOLD_CPU" | bc -l) )); then
            send_alert "SYSTEM" "High CPU usage: ${cpu_usage}%" "WARNING"
        fi
    fi
    
    # Memory usage
    local memory_info=$(free | grep Mem:)
    local total_memory=$(echo "$memory_info" | awk '{print $2}')
    local used_memory=$(echo "$memory_info" | awk '{print $3}')
    local memory_percentage=$(echo "scale=2; $used_memory * 100 / $total_memory" | bc)
    
    log_metric "memory_usage" "$memory_percentage"
    
    if (( $(echo "$memory_percentage > $ALERT_THRESHOLD_MEMORY" | bc -l) )); then
        send_alert "SYSTEM" "High memory usage: ${memory_percentage}%" "WARNING"
    fi
    
    # Disk usage
    local disk_usage=$(df -h . | awk 'NR==2 {print $5}' | cut -d'%' -f1)
    log_metric "disk_usage" "$disk_usage"
    
    if [[ $disk_usage -gt $ALERT_THRESHOLD_DISK ]]; then
        send_alert "SYSTEM" "High disk usage: ${disk_usage}%" "WARNING"
    fi
}

# Function to monitor development server
monitor_dev_server() {
    # Check if development server is running
    local server_pid=$(ps aux | grep "react-scripts start" | grep -v grep | awk '{print $2}')
    
    if [[ -n "$server_pid" ]]; then
        log_metric "dev_server_status" "RUNNING"
        
        # Monitor server memory usage
        local server_memory=$(ps -p "$server_pid" -o rss= 2>/dev/null || echo 0)
        log_metric "dev_server_memory" "$server_memory"
        
        # Check server port accessibility
        if curl -s -o /dev/null -w "%{http_code}" "http://localhost:3000" | grep -q "200"; then
            log_metric "dev_server_response" "OK"
        else
            log_metric "dev_server_response" "ERROR"
            send_alert "DEV_SERVER" "Development server not responding on port 3000" "CRITICAL"
        fi
    else
        log_metric "dev_server_status" "STOPPED"
    fi
}

# Function to monitor file changes
monitor_file_changes() {
    if command -v inotifywait &> /dev/null; then
        # Monitor for file changes in src directory
        local changed_files=$(find src/ -name "*.js" -o -name "*.jsx" -o -name "*.css" -newer logs/monitoring/.last_check 2>/dev/null | wc -l)
        
        if [[ $changed_files -gt 0 ]]; then
            log_metric "file_changes" "$changed_files"
            send_alert "DEVELOPMENT" "$changed_files files changed" "INFO"
        fi
    fi
    
    # Update last check timestamp
    touch logs/monitoring/.last_check
}

# Function to monitor build performance
monitor_build_performance() {
    if [[ -f "logs/monitoring/last_build_time.txt" ]]; then
        local last_build=$(cat logs/monitoring/last_build_time.txt)
        local current_time=$(date +%s)
        
        # Check if build directory was updated recently
        if [[ -d "build" ]]; then
            local build_time=$(stat -c %Y build/ 2>/dev/null || stat -f %m build/ 2>/dev/null || echo 0)
            
            if [[ $build_time -gt $last_build ]]; then
                local build_duration=$((build_time - last_build))
                log_metric "build_duration" "$build_duration"
                
                if [[ $build_duration -gt 120 ]]; then  # 2 minutes
                    send_alert "BUILD" "Slow build detected: ${build_duration}s" "WARNING"
                fi
                
                echo "$build_time" > logs/monitoring/last_build_time.txt
            fi
        fi
    else
        echo "$(date +%s)" > logs/monitoring/last_build_time.txt
    fi
}

# Function to monitor code quality metrics
monitor_code_quality() {
    # Check for recent quality check results
    if [[ -f "logs/security/security-scan.log" ]]; then
        local recent_security_issues=$(tail -n 100 logs/security/security-scan.log | grep -c "CRITICAL\|HIGH" || echo 0)
        log_metric "security_issues" "$recent_security_issues"
        
        if [[ $recent_security_issues -gt 0 ]]; then
            send_alert "SECURITY" "$recent_security_issues security issues found" "WARNING"
        fi
    fi
    
    # Monitor AI analysis results
    if [[ -f "logs/ai-analysis/code-analysis.log" ]]; then
        local recent_ai_issues=$(tail -n 100 logs/ai-analysis/code-analysis.log | grep -c "HIGH\|MEDIUM" || echo 0)
        log_metric "ai_analysis_issues" "$recent_ai_issues"
        
        if [[ $recent_ai_issues -gt 10 ]]; then
            send_alert "CODE_QUALITY" "$recent_ai_issues code quality issues found" "WARNING"
        fi
    fi
}

# Function to monitor dependencies
monitor_dependencies() {
    # Check for outdated dependencies
    if command -v npm &> /dev/null; then
        local outdated_count=$(npm outdated --json 2>/dev/null | jq 'keys | length' 2>/dev/null || echo 0)
        log_metric "outdated_dependencies" "$outdated_count"
        
        if [[ $outdated_count -gt 5 ]]; then
            send_alert "DEPENDENCIES" "$outdated_count outdated dependencies found" "WARNING"
        fi
    fi
    
    # Check for vulnerability count
    if [[ -f "logs/security/npm-audit.json" ]]; then
        local vuln_count=$(jq '.metadata.vulnerabilities.total // 0' logs/security/npm-audit.json 2>/dev/null || echo 0)
        log_metric "dependency_vulnerabilities" "$vuln_count"
        
        if [[ $vuln_count -gt 0 ]]; then
            send_alert "VULNERABILITIES" "$vuln_count dependency vulnerabilities found" "WARNING"
        fi
    fi
}

# Function to monitor performance metrics
monitor_performance() {
    # Check bundle size if build exists
    if [[ -d "build/static/js" ]]; then
        local bundle_size=$(du -s build/static/js/ | cut -f1)
        log_metric "bundle_size" "$bundle_size"
        
        # Alert if bundle is too large (> 500KB)
        if [[ $bundle_size -gt 500000 ]]; then
            send_alert "PERFORMANCE" "Large bundle size: ${bundle_size}KB" "WARNING"
        fi
    fi
    
    # Monitor node_modules size
    if [[ -d "node_modules" ]]; then
        local node_modules_size=$(du -s node_modules/ | cut -f1)
        log_metric "node_modules_size" "$node_modules_size"
        
        # Alert if node_modules is extremely large (> 1GB)
        if [[ $node_modules_size -gt 1000000 ]]; then
            send_alert "PERFORMANCE" "Large node_modules: ${node_modules_size}KB" "WARNING"
        fi
    fi
}

# Function to generate monitoring dashboard
generate_dashboard() {
    local dashboard_file="logs/monitoring/dashboard.html"
    
    cat > "$dashboard_file" << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>GenomeMed Development Monitor</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background: #f5f5f5; }
        .dashboard { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 20px; }
        .card { background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .metric { display: flex; justify-content: space-between; margin: 10px 0; }
        .metric-name { font-weight: bold; }
        .metric-value { color: #333; }
        .status-ok { color: #28a745; }
        .status-warning { color: #ffc107; }
        .status-error { color: #dc3545; }
        .header { text-align: center; margin-bottom: 30px; }
        .last-updated { text-align: center; color: #666; font-size: 0.9em; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🧬 GenomeMed Development Monitor</h1>
        <p>Real-time Development Metrics Dashboard</p>
    </div>
    
    <div class="dashboard">
        <div class="card">
            <h3>System Resources</h3>
            <div class="metric">
                <span class="metric-name">CPU Usage:</span>
                <span class="metric-value" id="cpu-usage">Loading...</span>
            </div>
            <div class="metric">
                <span class="metric-name">Memory Usage:</span>
                <span class="metric-value" id="memory-usage">Loading...</span>
            </div>
            <div class="metric">
                <span class="metric-name">Disk Usage:</span>
                <span class="metric-value" id="disk-usage">Loading...</span>
            </div>
        </div>
        
        <div class="card">
            <h3>Development Server</h3>
            <div class="metric">
                <span class="metric-name">Status:</span>
                <span class="metric-value" id="server-status">Loading...</span>
            </div>
            <div class="metric">
                <span class="metric-name">Response:</span>
                <span class="metric-value" id="server-response">Loading...</span>
            </div>
            <div class="metric">
                <span class="metric-name">Memory:</span>
                <span class="metric-value" id="server-memory">Loading...</span>
            </div>
        </div>
        
        <div class="card">
            <h3>Code Quality</h3>
            <div class="metric">
                <span class="metric-name">Security Issues:</span>
                <span class="metric-value" id="security-issues">Loading...</span>
            </div>
            <div class="metric">
                <span class="metric-name">AI Analysis Issues:</span>
                <span class="metric-value" id="ai-issues">Loading...</span>
            </div>
            <div class="metric">
                <span class="metric-name">File Changes:</span>
                <span class="metric-value" id="file-changes">Loading...</span>
            </div>
        </div>
        
        <div class="card">
            <h3>Dependencies</h3>
            <div class="metric">
                <span class="metric-name">Outdated Packages:</span>
                <span class="metric-value" id="outdated-deps">Loading...</span>
            </div>
            <div class="metric">
                <span class="metric-name">Vulnerabilities:</span>
                <span class="metric-value" id="vulnerabilities">Loading...</span>
            </div>
        </div>
        
        <div class="card">
            <h3>Performance</h3>
            <div class="metric">
                <span class="metric-name">Bundle Size:</span>
                <span class="metric-value" id="bundle-size">Loading...</span>
            </div>
            <div class="metric">
                <span class="metric-name">Build Duration:</span>
                <span class="metric-value" id="build-duration">Loading...</span>
            </div>
        </div>
        
        <div class="card">
            <h3>Recent Alerts</h3>
            <div id="recent-alerts">Loading...</div>
        </div>
    </div>
    
    <div class="last-updated">
        Last updated: <span id="last-updated">Loading...</span>
    </div>
    
    <script>
        // Simple dashboard update mechanism
        function updateDashboard() {
            document.getElementById('last-updated').textContent = new Date().toLocaleString();
            
            // In a real implementation, this would fetch data from monitoring APIs
            // For now, this is a static template
        }
        
        // Update dashboard every 30 seconds
        setInterval(updateDashboard, 30000);
        updateDashboard();
    </script>
</body>
</html>
EOF

    print_status "📊 Dashboard generated: $dashboard_file"
}

# Function to cleanup old logs
cleanup_old_logs() {
    # Remove logs older than retention period
    find logs/monitoring -name "*.log" -mtime +$LOG_RETENTION_DAYS -delete 2>/dev/null || true
    
    # Compress old logs
    find logs/monitoring -name "*.log" -mtime +7 -exec gzip {} \; 2>/dev/null || true
}

# Function to stop monitoring
stop_monitoring() {
    if [[ -n "$MONITORING_PID" ]]; then
        kill "$MONITORING_PID" 2>/dev/null || true
        print_status "🛑 Monitoring stopped"
    fi
    
    # Clean up
    rm -f logs/monitoring/.monitoring_pid
    exit 0
}

# Trap signals to stop monitoring gracefully
trap stop_monitoring SIGTERM SIGINT

# Main monitoring loop
start_monitoring() {
    print_status "🚀 Starting real-time monitoring..."
    print_status "📊 Monitor interval: ${MONITOR_INTERVAL}s"
    print_status "💾 Log retention: ${LOG_RETENTION_DAYS} days"
    
    # Store monitoring PID
    echo $$ > logs/monitoring/.monitoring_pid
    
    # Generate initial dashboard
    generate_dashboard
    
    while true; do
        print_status "🔄 Running monitoring cycle..."
        
        # Run all monitoring functions
        monitor_system_resources
        monitor_dev_server
        monitor_file_changes
        monitor_build_performance
        monitor_code_quality
        monitor_dependencies
        monitor_performance
        
        # Update dashboard
        generate_dashboard
        
        # Cleanup old logs periodically
        if [[ $(($(date +%s) % 3600)) -eq 0 ]]; then  # Every hour
            cleanup_old_logs
        fi
        
        print_status "✅ Monitoring cycle complete (Errors: $ERROR_COUNT, Warnings: $WARNING_COUNT)"
        
        # Sleep until next cycle
        sleep "$MONITOR_INTERVAL"
    done
}

# Command line interface
case "${1:-start}" in
    "start")
        start_monitoring
        ;;
    "stop")
        if [[ -f "logs/monitoring/.monitoring_pid" ]]; then
            local pid=$(cat logs/monitoring/.monitoring_pid)
            kill "$pid" 2>/dev/null || true
            rm -f logs/monitoring/.monitoring_pid
            print_success "🛑 Monitoring stopped"
        else
            print_warning "⚠️ No monitoring process found"
        fi
        ;;
    "status")
        if [[ -f "logs/monitoring/.monitoring_pid" ]]; then
            local pid=$(cat logs/monitoring/.monitoring_pid)
            if ps -p "$pid" > /dev/null 2>&1; then
                print_success "✅ Monitoring is running (PID: $pid)"
            else
                print_error "❌ Monitoring process not found"
                rm -f logs/monitoring/.monitoring_pid
            fi
        else
            print_warning "⚠️ Monitoring is not running"
        fi
        ;;
    "dashboard")
        generate_dashboard
        print_success "📊 Dashboard generated: logs/monitoring/dashboard.html"
        ;;
    "logs")
        print_status "📋 Recent monitoring logs:"
        echo "==================="
        tail -n 20 logs/monitoring/alerts/alerts.log 2>/dev/null || echo "No alerts found"
        ;;
    "cleanup")
        cleanup_old_logs
        print_success "🧹 Old logs cleaned up"
        ;;
    *)
        echo "Usage: $0 {start|stop|status|dashboard|logs|cleanup}"
        echo ""
        echo "Commands:"
        echo "  start      - Start real-time monitoring"
        echo "  stop       - Stop monitoring"
        echo "  status     - Check monitoring status"
        echo "  dashboard  - Generate monitoring dashboard"
        echo "  logs       - Show recent monitoring logs"
        echo "  cleanup    - Clean up old logs"
        exit 1
        ;;
esac