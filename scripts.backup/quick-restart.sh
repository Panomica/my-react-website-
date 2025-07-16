#!/bin/bash
# Quick Restart Script
# Quickly restarts the development server with safety checks

set -e

# Load safety utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/safety-utils.sh"

echo "🔄 Quick Restart for GenomeMed Development..."

# Enable interactive mode for destructive operations
if [[ "$1" == "--fresh" ]]; then
    enable_interactive_mode
fi

# Validate we're in the correct project directory
if ! validate_working_directory; then
    print_error "Script must be run from GenomeMed project root"
    exit 1
fi

# Kill any existing React development servers
print_status "Stopping existing development servers..."
safe_kill_process "react-scripts start" "restart_dev_server" || true
safe_kill_process "npm start" "restart_dev_server" || true

# Wait a moment for processes to terminate
sleep 2

# Check if port 3000 is free
if lsof -i :3000 > /dev/null 2>&1; then
    print_warning "Port 3000 is still in use. Attempting safe port cleanup..."
    safe_kill_port 3000 "restart_dev_server" || true
    sleep 1
fi

# Clear npm cache if requested
if [ "$1" = "--clear-cache" ]; then
    print_status "Clearing npm cache..."
    npm cache clean --force
    print_success "npm cache cleared"
fi

# Reinstall dependencies if requested
if [ "$1" = "--fresh" ]; then
    if confirm_destructive_action "Remove node_modules and package-lock.json" "This will delete all installed dependencies"; then
        print_status "Removing node_modules and reinstalling..."
        safe_remove_directory "node_modules" "fresh_install" true
        
        # Remove package-lock.json safely
        if [[ -f "package-lock.json" ]]; then
            print_status "Removing package-lock.json..."
            rm -f "package-lock.json"
        fi
        
        print_status "Reinstalling dependencies..."
        npm install
        print_success "Dependencies reinstalled"
    else
        print_warning "Fresh install cancelled by user"
    fi
fi

# Start development server
print_status "Starting development server..."
print_success "🚀 Development server starting at http://localhost:3000"
print_status "Press Ctrl+C to stop the server"

# Start the server
npm start