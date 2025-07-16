#!/bin/bash
# Safety Utilities for GenomeMed Development Scripts
# Provides safety checks and backup mechanisms for destructive operations

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[SAFETY]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SAFETY]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[SAFETY]${NC} $1"
}

print_error() {
    echo -e "${RED}[SAFETY]${NC} $1"
}

# Current working directory validation
validate_working_directory() {
    local required_files=("package.json" "src/App.js" "src/App.css")
    local project_name="GenomeMed"
    
    # Check if we're in the right directory
    if [[ ! "$(pwd)" == *"my-react-website"* ]]; then
        print_error "Not in GenomeMed project directory. Current: $(pwd)"
        return 1
    fi
    
    # Check for required files
    for file in "${required_files[@]}"; do
        if [[ ! -f "$file" ]]; then
            print_error "Required file not found: $file"
            return 1
        fi
    done
    
    # Check package.json contains our project
    if ! grep -q "my-react-website" package.json; then
        print_error "package.json doesn't match GenomeMed project"
        return 1
    fi
    
    print_success "Working directory validated: $(pwd)"
    return 0
}

# Safe directory removal with multiple safeguards
safe_remove_directory() {
    local dir_path="$1"
    local operation_name="$2"
    local backup_enabled="${3:-true}"
    
    print_status "Attempting to safely remove directory: $dir_path"
    
    # Validation checks
    if [[ -z "$dir_path" ]]; then
        print_error "Directory path cannot be empty"
        return 1
    fi
    
    # Prevent removal of critical system directories
    local forbidden_dirs=("/" "/usr" "/var" "/etc" "/home" "/root" "/bin" "/sbin" "/lib" "/opt" "/boot" "/dev" "/proc" "/sys" "/tmp" "/mnt" "/media")
    for forbidden in "${forbidden_dirs[@]}"; do
        if [[ "$dir_path" == "$forbidden" ]] || [[ "$dir_path" == "$forbidden"/* ]]; then
            print_error "FORBIDDEN: Cannot remove system directory: $dir_path"
            return 1
        fi
    done
    
    # Prevent removal of parent directories
    if [[ "$dir_path" == ".." ]] || [[ "$dir_path" == "../"* ]]; then
        print_error "FORBIDDEN: Cannot remove parent directories: $dir_path"
        return 1
    fi
    
    # Must be relative path within project
    if [[ "$dir_path" == "/"* ]]; then
        print_error "FORBIDDEN: Only relative paths allowed: $dir_path"
        return 1
    fi
    
    # Check if directory exists
    if [[ ! -d "$dir_path" ]]; then
        print_warning "Directory doesn't exist: $dir_path"
        return 0
    fi
    
    # Validate we're in the right project directory
    if ! validate_working_directory; then
        print_error "Failed directory validation - aborting removal"
        return 1
    fi
    
    # Create backup if enabled
    if [[ "$backup_enabled" == "true" ]]; then
        create_backup "$dir_path" "$operation_name"
    fi
    
    # Get directory size for logging
    local dir_size=$(du -sh "$dir_path" 2>/dev/null | cut -f1)
    
    # Final confirmation for large directories
    if [[ -n "$dir_size" ]]; then
        print_status "Directory size: $dir_size"
        if [[ "$dir_size" =~ [0-9]+G ]]; then
            print_warning "Large directory detected (>1GB). Please confirm removal."
            read -p "Continue with removal? (y/N): " -n 1 -r
            echo
            if [[ ! $REPLY =~ ^[Yy]$ ]]; then
                print_status "Directory removal cancelled by user"
                return 1
            fi
        fi
    fi
    
    # Perform the removal
    print_status "Removing directory: $dir_path"
    if rm -rf "$dir_path"; then
        print_success "Successfully removed: $dir_path"
        return 0
    else
        print_error "Failed to remove directory: $dir_path"
        return 1
    fi
}

# Create backup before destructive operations
create_backup() {
    local source_path="$1"
    local operation_name="$2"
    local timestamp=$(date +%Y%m%d_%H%M%S)
    local backup_dir=".backups"
    local backup_name="${operation_name}_${timestamp}"
    
    # Create backup directory if it doesn't exist
    mkdir -p "$backup_dir"
    
    # Add to .gitignore if not already there
    if [[ -f ".gitignore" ]] && ! grep -q "^\.backups/" .gitignore; then
        echo ".backups/" >> .gitignore
    fi
    
    print_status "Creating backup: $backup_name"
    
    if [[ -d "$source_path" ]]; then
        if cp -r "$source_path" "$backup_dir/$backup_name"; then
            print_success "Backup created: $backup_dir/$backup_name"
            
            # Clean old backups (keep last 5)
            cleanup_old_backups "$backup_dir" "$operation_name" 5
            return 0
        else
            print_error "Failed to create backup of: $source_path"
            return 1
        fi
    else
        print_warning "Source path doesn't exist for backup: $source_path"
        return 0
    fi
}

# Clean up old backups
cleanup_old_backups() {
    local backup_dir="$1"
    local operation_name="$2"
    local keep_count="$3"
    
    local backups=($(ls -t "$backup_dir" | grep "^${operation_name}_" | head -n +$((keep_count + 1))))
    
    if [[ ${#backups[@]} -gt $keep_count ]]; then
        print_status "Cleaning up old backups (keeping $keep_count)"
        for ((i=$keep_count; i<${#backups[@]}; i++)); do
            local old_backup="$backup_dir/${backups[$i]}"
            if [[ -d "$old_backup" ]]; then
                print_status "Removing old backup: ${backups[$i]}"
                rm -rf "$old_backup"
            fi
        done
    fi
}

# Safe process killing with validation
safe_kill_process() {
    local process_pattern="$1"
    local operation_name="$2"
    
    print_status "Attempting to safely kill processes matching: $process_pattern"
    
    # Validation checks
    if [[ -z "$process_pattern" ]]; then
        print_error "Process pattern cannot be empty"
        return 1
    fi
    
    # Forbidden patterns that could affect critical system processes
    local forbidden_patterns=("init" "kernel" "systemd" "bash" "ssh" "sudo" "root")
    for forbidden in "${forbidden_patterns[@]}"; do
        if [[ "$process_pattern" == *"$forbidden"* ]]; then
            print_error "FORBIDDEN: Cannot kill processes matching: $forbidden"
            return 1
        fi
    done
    
    # Find matching processes
    local processes=$(ps aux | grep "$process_pattern" | grep -v grep)
    
    if [[ -z "$processes" ]]; then
        print_status "No processes found matching: $process_pattern"
        return 0
    fi
    
    print_status "Found processes:"
    echo "$processes" | while read line; do
        echo "  $line"
    done
    
    # Kill processes with confirmation
    print_status "Killing processes matching: $process_pattern"
    if pkill -f "$process_pattern"; then
        print_success "Successfully killed processes matching: $process_pattern"
        return 0
    else
        print_warning "No processes were killed (may not exist)"
        return 0
    fi
}

# Safe port killing with validation
safe_kill_port() {
    local port="$1"
    local operation_name="$2"
    
    print_status "Attempting to safely kill processes on port: $port"
    
    # Validation checks
    if [[ -z "$port" ]]; then
        print_error "Port cannot be empty"
        return 1
    fi
    
    # Validate port range (1024-65535 for non-privileged ports)
    if [[ ! "$port" =~ ^[0-9]+$ ]] || [[ "$port" -lt 1024 ]] || [[ "$port" -gt 65535 ]]; then
        print_error "Invalid port number: $port (must be 1024-65535)"
        return 1
    fi
    
    # Find processes using the port
    local processes=$(lsof -t -i :$port 2>/dev/null)
    
    if [[ -z "$processes" ]]; then
        print_status "No processes found on port: $port"
        return 0
    fi
    
    print_status "Found processes on port $port:"
    lsof -i :$port | while read line; do
        echo "  $line"
    done
    
    # Kill processes on port
    print_status "Killing processes on port: $port"
    if kill -9 $processes 2>/dev/null; then
        print_success "Successfully killed processes on port: $port"
        return 0
    else
        print_warning "Failed to kill some processes on port: $port"
        return 1
    fi
}

# Restore from backup
restore_from_backup() {
    local backup_name="$1"
    local restore_path="$2"
    local backup_dir=".backups"
    
    if [[ ! -d "$backup_dir/$backup_name" ]]; then
        print_error "Backup not found: $backup_name"
        return 1
    fi
    
    print_status "Restoring from backup: $backup_name to $restore_path"
    
    # Remove existing directory if it exists
    if [[ -d "$restore_path" ]]; then
        print_warning "Removing existing directory: $restore_path"
        rm -rf "$restore_path"
    fi
    
    # Restore from backup
    if cp -r "$backup_dir/$backup_name" "$restore_path"; then
        print_success "Successfully restored from backup: $backup_name"
        return 0
    else
        print_error "Failed to restore from backup: $backup_name"
        return 1
    fi
}

# List available backups
list_backups() {
    local backup_dir=".backups"
    local operation_name="$1"
    
    if [[ ! -d "$backup_dir" ]]; then
        print_status "No backups directory found"
        return 0
    fi
    
    print_status "Available backups:"
    if [[ -n "$operation_name" ]]; then
        ls -la "$backup_dir" | grep "$operation_name" | while read line; do
            echo "  $line"
        done
    else
        ls -la "$backup_dir" | while read line; do
            echo "  $line"
        done
    fi
}

# Interactive safety mode
enable_interactive_mode() {
    export GENOMEMED_INTERACTIVE_MODE=true
    print_success "Interactive safety mode enabled"
}

disable_interactive_mode() {
    export GENOMEMED_INTERACTIVE_MODE=false
    print_success "Interactive safety mode disabled"
}

# Check if interactive mode is enabled
is_interactive_mode() {
    [[ "$GENOMEMED_INTERACTIVE_MODE" == "true" ]]
}

# Confirm destructive action
confirm_destructive_action() {
    local action="$1"
    local details="$2"
    
    if is_interactive_mode; then
        print_warning "DESTRUCTIVE ACTION: $action"
        if [[ -n "$details" ]]; then
            print_status "Details: $details"
        fi
        read -p "Continue? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_status "Action cancelled by user"
            return 1
        fi
    fi
    
    return 0
}

# Emergency stop function
emergency_stop() {
    print_error "EMERGENCY STOP: All operations halted"
    exit 1
}

# Trap signals for emergency stop
trap emergency_stop SIGTERM SIGINT

print_success "GenomeMed Safety Utilities loaded successfully"