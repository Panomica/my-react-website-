#!/bin/bash
# Safety Manager Script
# Manages safety configurations and provides recovery capabilities

set -e

# Load safety utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/safety-utils.sh"

# Load configuration
CONFIG_FILE="$SCRIPT_DIR/safety-config.json"

# Function to display usage
show_usage() {
    echo "GenomeMed Safety Manager"
    echo "Usage: $0 [command] [options]"
    echo ""
    echo "Commands:"
    echo "  status                    Show current safety status"
    echo "  enable-interactive        Enable interactive mode"
    echo "  disable-interactive       Disable interactive mode"
    echo "  list-backups [operation]  List available backups"
    echo "  restore <backup_name>     Restore from backup"
    echo "  cleanup-backups           Clean up old backups"
    echo "  test-safety               Test safety mechanisms"
    echo "  emergency-recovery        Emergency recovery mode"
    echo "  validate-config           Validate safety configuration"
    echo "  show-config               Display current configuration"
    echo ""
    echo "Options:"
    echo "  --dry-run                 Show what would be done without executing"
    echo "  --verbose                 Enable verbose output"
    echo "  --force                   Force operation (use with caution)"
    echo ""
    echo "Examples:"
    echo "  $0 status"
    echo "  $0 list-backups fresh_install"
    echo "  $0 restore fresh_install_20250714_123456"
    echo "  $0 test-safety --dry-run"
}

# Function to show safety status
show_status() {
    print_status "GenomeMed Safety Status"
    echo "======================================="
    
    # Check if we're in the right directory
    if validate_working_directory; then
        print_success "✓ Valid project directory"
    else
        print_error "✗ Invalid project directory"
    fi
    
    # Check interactive mode
    if is_interactive_mode; then
        print_success "✓ Interactive mode enabled"
    else
        print_warning "⚠ Interactive mode disabled"
    fi
    
    # Check backup directory
    if [[ -d ".backups" ]]; then
        local backup_count=$(ls -1 .backups | wc -l)
        print_success "✓ Backup directory exists ($backup_count backups)"
    else
        print_warning "⚠ No backup directory found"
    fi
    
    # Check safety utilities
    if [[ -f "$SCRIPT_DIR/safety-utils.sh" ]]; then
        print_success "✓ Safety utilities loaded"
    else
        print_error "✗ Safety utilities missing"
    fi
    
    # Check configuration
    if [[ -f "$CONFIG_FILE" ]]; then
        print_success "✓ Safety configuration found"
    else
        print_warning "⚠ Safety configuration missing"
    fi
    
    # Check disk space
    local available_space=$(df -h . | awk 'NR==2 {print $4}')
    print_status "💾 Available disk space: $available_space"
    
    # Check running processes
    local react_processes=$(ps aux | grep -c "react-scripts start" || echo "0")
    print_status "🔄 Active React processes: $react_processes"
    
    # Check port usage
    if lsof -i :3000 > /dev/null 2>&1; then
        print_warning "⚠ Port 3000 is in use"
    else
        print_success "✓ Port 3000 is available"
    fi
    
    echo "======================================="
}

# Function to test safety mechanisms
test_safety() {
    local dry_run="${1:-false}"
    
    print_status "Testing GenomeMed Safety Mechanisms"
    echo "======================================="
    
    # Test 1: Directory validation
    print_status "Test 1: Directory validation"
    if validate_working_directory; then
        print_success "✓ Directory validation works"
    else
        print_error "✗ Directory validation failed"
    fi
    
    # Test 2: Forbidden directory protection
    print_status "Test 2: Forbidden directory protection"
    if [[ "$dry_run" == "true" ]]; then
        print_status "DRY RUN: Would test removal of forbidden directories"
        print_success "✓ Dry run protection works"
    else
        # Test removal of a forbidden directory (should fail)
        if safe_remove_directory "/" "test_forbidden" false 2>/dev/null; then
            print_error "✗ Forbidden directory protection failed"
        else
            print_success "✓ Forbidden directory protection works"
        fi
    fi
    
    # Test 3: Process killing safety
    print_status "Test 3: Process killing safety"
    if [[ "$dry_run" == "true" ]]; then
        print_status "DRY RUN: Would test process killing safety"
        print_success "✓ Dry run protection works"
    else
        # Test killing a forbidden process (should fail)
        if safe_kill_process "init" "test_forbidden" 2>/dev/null; then
            print_error "✗ Process killing safety failed"
        else
            print_success "✓ Process killing safety works"
        fi
    fi
    
    # Test 4: Port validation
    print_status "Test 4: Port validation"
    if [[ "$dry_run" == "true" ]]; then
        print_status "DRY RUN: Would test port validation"
        print_success "✓ Dry run protection works"
    else
        # Test invalid port (should fail)
        if safe_kill_port 22 "test_forbidden" 2>/dev/null; then
            print_error "✗ Port validation failed"
        else
            print_success "✓ Port validation works"
        fi
    fi
    
    # Test 5: Backup mechanism
    print_status "Test 5: Backup mechanism"
    if [[ -d "node_modules" ]]; then
        if create_backup "node_modules" "safety_test"; then
            print_success "✓ Backup creation works"
            # Clean up test backup
            rm -rf ".backups/safety_test_"*
        else
            print_error "✗ Backup creation failed"
        fi
    else
        print_warning "⚠ No node_modules to test backup"
    fi
    
    echo "======================================="
}

# Function for emergency recovery
emergency_recovery() {
    print_error "🚨 EMERGENCY RECOVERY MODE ACTIVATED"
    echo "======================================="
    
    # Stop all processes
    print_status "Stopping all development processes..."
    safe_kill_process "react-scripts" "emergency_recovery" || true
    safe_kill_process "npm start" "emergency_recovery" || true
    safe_kill_port 3000 "emergency_recovery" || true
    
    # List available backups
    print_status "Available backups for recovery:"
    list_backups
    
    # Prompt for recovery action
    echo ""
    print_warning "Recovery options:"
    echo "1. Restore from backup"
    echo "2. Reinstall dependencies"
    echo "3. Reset to git HEAD"
    echo "4. Exit emergency mode"
    echo ""
    read -p "Choose recovery option (1-4): " choice
    
    case $choice in
        1)
            read -p "Enter backup name to restore: " backup_name
            if restore_from_backup "$backup_name" "node_modules"; then
                print_success "Recovery from backup completed"
            else
                print_error "Recovery from backup failed"
            fi
            ;;
        2)
            print_status "Reinstalling dependencies..."
            if [[ -f "package-lock.json" ]]; then
                rm -f "package-lock.json"
            fi
            npm install
            print_success "Dependencies reinstalled"
            ;;
        3)
            print_status "Resetting to git HEAD..."
            git reset --hard HEAD
            print_success "Reset to git HEAD completed"
            ;;
        4)
            print_status "Exiting emergency mode"
            ;;
        *)
            print_error "Invalid choice"
            ;;
    esac
    
    echo "======================================="
    print_status "Emergency recovery completed"
}

# Function to validate configuration
validate_config() {
    print_status "Validating safety configuration..."
    
    if [[ ! -f "$CONFIG_FILE" ]]; then
        print_error "Configuration file not found: $CONFIG_FILE"
        return 1
    fi
    
    # Check JSON syntax
    if ! jq . "$CONFIG_FILE" > /dev/null 2>&1; then
        print_error "Invalid JSON in configuration file"
        return 1
    fi
    
    # Check required fields
    local required_fields=("project_name" "project_identifier" "safety_settings" "allowed_operations" "forbidden_operations")
    for field in "${required_fields[@]}"; do
        if ! jq -e ".$field" "$CONFIG_FILE" > /dev/null 2>&1; then
            print_error "Missing required field: $field"
            return 1
        fi
    done
    
    print_success "Configuration validation passed"
    return 0
}

# Function to show configuration
show_config() {
    print_status "Current Safety Configuration"
    echo "======================================="
    
    if [[ -f "$CONFIG_FILE" ]]; then
        jq . "$CONFIG_FILE"
    else
        print_error "Configuration file not found: $CONFIG_FILE"
    fi
    
    echo "======================================="
}

# Function to cleanup old backups
cleanup_backups() {
    print_status "Cleaning up old backups..."
    
    if [[ ! -d ".backups" ]]; then
        print_warning "No backup directory found"
        return 0
    fi
    
    # Get backup retention from config (default 7 days)
    local retention_days=7
    if [[ -f "$CONFIG_FILE" ]]; then
        retention_days=$(jq -r '.backup_settings.backup_retention_days // 7' "$CONFIG_FILE")
    fi
    
    print_status "Removing backups older than $retention_days days..."
    
    # Find and remove old backups
    local removed_count=0
    while IFS= read -r -d '' backup; do
        rm -rf "$backup"
        ((removed_count++))
        print_status "Removed: $(basename "$backup")"
    done < <(find .backups -type d -mtime +$retention_days -print0 2>/dev/null)
    
    print_success "Cleanup completed. Removed $removed_count old backups"
}

# Main command handling
case "${1:-help}" in
    "help"|"--help"|"-h")
        show_usage
        ;;
    "status")
        show_status
        ;;
    "enable-interactive")
        enable_interactive_mode
        ;;
    "disable-interactive")
        disable_interactive_mode
        ;;
    "list-backups")
        list_backups "$2"
        ;;
    "restore")
        if [[ -z "$2" ]]; then
            print_error "Backup name required"
            exit 1
        fi
        restore_from_backup "$2" "node_modules"
        ;;
    "cleanup-backups")
        cleanup_backups
        ;;
    "test-safety")
        test_safety "$([[ "$2" == "--dry-run" ]] && echo "true" || echo "false")"
        ;;
    "emergency-recovery")
        emergency_recovery
        ;;
    "validate-config")
        validate_config
        ;;
    "show-config")
        show_config
        ;;
    *)
        print_error "Unknown command: $1"
        show_usage
        exit 1
        ;;
esac