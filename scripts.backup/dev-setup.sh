#!/bin/bash
# Development Setup Script
# Sets up the complete development environment

set -e

echo "🚀 Starting GenomeMed Development Setup..."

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

# Check Node.js version
print_status "Checking Node.js version..."
node_version=$(node --version)
print_success "Node.js version: $node_version"

# Check npm version
print_status "Checking npm version..."
npm_version=$(npm --version)
print_success "npm version: $npm_version"

# Install dependencies
print_status "Installing dependencies..."
npm install
print_success "Dependencies installed"

# Check for common development tools
print_status "Checking development tools..."

# Check if git is initialized
if [ ! -d ".git" ]; then
    print_warning "Git not initialized. Initializing git repository..."
    git init
    git add .
    git commit -m "Initial commit - GenomeMed Precision Institute website"
    print_success "Git repository initialized"
else
    print_success "Git repository found"
fi

# Create .env file if it doesn't exist
if [ ! -f ".env" ]; then
    print_status "Creating .env file..."
    cat > .env << EOF
# Development environment variables
REACT_APP_ENV=development
REACT_APP_API_URL=http://localhost:3001
REACT_APP_VERSION=1.0.0
GENERATE_SOURCEMAP=true
EOF
    print_success ".env file created"
else
    print_success ".env file already exists"
fi

# Set up git hooks
print_status "Setting up git hooks..."
./scripts/setup-git-hooks.sh
print_success "Git hooks configured"

# Check if port 3000 is available
print_status "Checking if port 3000 is available..."
if lsof -i :3000 > /dev/null 2>&1; then
    print_warning "Port 3000 is already in use. You may need to kill existing processes."
    print_status "Processes using port 3000:"
    lsof -i :3000
else
    print_success "Port 3000 is available"
fi

# Run quick health check
print_status "Running health check..."
if npm run build > /dev/null 2>&1; then
    print_success "Build test passed"
else
    print_error "Build test failed. Please check for errors."
    exit 1
fi

print_success "🎉 Development setup complete!"
print_status "Next steps:"
echo "  1. Run 'npm start' to start the development server"
echo "  2. Open http://localhost:3000 in your browser"
echo "  3. Happy coding! 🧬"