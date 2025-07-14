#!/bin/bash
# Quick Restart Script
# Quickly restarts the development server

set -e

echo "🔄 Quick Restart for GenomeMed Development..."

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

# Check if we're in the right directory
if [ ! -f "package.json" ]; then
    print_error "package.json not found. Please run this script from the project root."
    exit 1
fi

# Kill any existing React development servers
print_status "Stopping existing development servers..."
pkill -f "react-scripts start" || true
pkill -f "npm start" || true

# Wait a moment for processes to terminate
sleep 2

# Check if port 3000 is free
if lsof -i :3000 > /dev/null 2>&1; then
    print_warning "Port 3000 is still in use. Force killing..."
    kill -9 $(lsof -t -i :3000) || true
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
    print_status "Removing node_modules and reinstalling..."
    rm -rf node_modules package-lock.json
    npm install
    print_success "Dependencies reinstalled"
fi

# Start development server
print_status "Starting development server..."
print_success "🚀 Development server starting at http://localhost:3000"
print_status "Press Ctrl+C to stop the server"

# Start the server
npm start