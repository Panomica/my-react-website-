#!/bin/bash
# Claude Code Enhancement Framework Installer
# Installs cutting-edge automation features for any repository

set -e

echo "🚀 Claude Code Enhancement Framework Installer"
echo "=============================================="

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

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

print_status "Installing Claude Code Enhancement Framework..."
print_status "Script directory: $SCRIPT_DIR"
print_status "Project root: $PROJECT_ROOT"

# Check if we're in a valid project directory
if [[ ! -f "$PROJECT_ROOT/package.json" && ! -f "$PROJECT_ROOT/requirements.txt" && ! -f "$PROJECT_ROOT/pom.xml" && ! -f "$PROJECT_ROOT/Cargo.toml" ]]; then
    print_warning "No package.json, requirements.txt, pom.xml, or Cargo.toml found."
    print_warning "This may not be a standard project directory."
    echo -n "Continue anyway? (y/N): "
    read -r response
    if [[ ! "$response" =~ ^[Yy]$ ]]; then
        print_error "Installation cancelled."
        exit 1
    fi
fi

# Create necessary directories
print_status "Creating directory structure..."
mkdir -p "$PROJECT_ROOT/scripts"
mkdir -p "$PROJECT_ROOT/logs"
mkdir -p "$PROJECT_ROOT/logs/security"
mkdir -p "$PROJECT_ROOT/logs/ai-analysis"
mkdir -p "$PROJECT_ROOT/logs/monitoring"
mkdir -p "$PROJECT_ROOT/logs/predictions"
mkdir -p "$PROJECT_ROOT/logs/quality-gates"
mkdir -p "$PROJECT_ROOT/logs/team-sessions"

# Copy scripts
print_status "Installing automation scripts..."
cp "$SCRIPT_DIR/scripts/"*.sh "$PROJECT_ROOT/scripts/" 2>/dev/null || {
    print_error "Failed to copy scripts. Make sure source scripts exist."
    exit 1
}

# Make scripts executable
chmod +x "$PROJECT_ROOT/scripts/"*.sh

# Copy configuration files
print_status "Installing configuration files..."
if [[ -d "$SCRIPT_DIR/configs" ]]; then
    mkdir -p "$PROJECT_ROOT/configs"
    cp "$SCRIPT_DIR/configs/"*.json "$PROJECT_ROOT/configs/" 2>/dev/null || true
fi

# Detect project type
print_status "Detecting project type..."
PROJECT_TYPE="generic"
if [[ -f "$PROJECT_ROOT/package.json" ]]; then
    PROJECT_TYPE="nodejs"
    print_success "Detected Node.js project"
elif [[ -f "$PROJECT_ROOT/requirements.txt" ]]; then
    PROJECT_TYPE="python"
    print_success "Detected Python project"
elif [[ -f "$PROJECT_ROOT/pom.xml" ]]; then
    PROJECT_TYPE="java"
    print_success "Detected Java project"
elif [[ -f "$PROJECT_ROOT/Cargo.toml" ]]; then
    PROJECT_TYPE="rust"
    print_success "Detected Rust project"
else
    print_warning "Generic project detected"
fi

# Install package.json scripts for Node.js projects
if [[ "$PROJECT_TYPE" == "nodejs" ]]; then
    print_status "Adding NPM scripts..."
    
    # Check if jq is available
    if command -v jq &> /dev/null; then
        # Backup original package.json
        cp "$PROJECT_ROOT/package.json" "$PROJECT_ROOT/package.json.backup"
        
        # Add scripts using jq
        jq '.scripts += {
            "security:scan": "./scripts/security-scanner.sh",
            "security:report": "./scripts/security-scanner.sh && cat logs/security/security-report.md",
            "ai:analyze": "./scripts/ai-code-analyzer.sh",
            "ai:report": "./scripts/ai-code-analyzer.sh && cat logs/ai-analysis/ai-analysis-report.md",
            "quality:gates": "./scripts/quality-gates.sh run",
            "quality:gates:essential": "./scripts/quality-gates.sh essential",
            "quality:gates:status": "./scripts/quality-gates.sh status",
            "quality:gates:report": "./scripts/quality-gates.sh report",
            "monitor:start": "./scripts/realtime-monitor.sh start",
            "monitor:stop": "./scripts/realtime-monitor.sh stop",
            "monitor:status": "./scripts/realtime-monitor.sh status",
            "monitor:dashboard": "./scripts/realtime-monitor.sh dashboard",
            "predict:collect": "./scripts/predictive-automation.sh collect",
            "predict:train": "./scripts/predictive-automation.sh train",
            "predict:analyze": "./scripts/predictive-automation.sh predict",
            "predict:optimize": "./scripts/predictive-automation.sh optimize",
            "predict:full": "./scripts/predictive-automation.sh full-cycle",
            "team:spawn": "./scripts/spawn-team.sh spawn",
            "team:list": "./scripts/spawn-team.sh list",
            "team:show": "./scripts/spawn-team.sh show",
            "automation:full": "npm run security:scan && npm run ai:analyze && npm run predict:full",
            "claude:setup": "echo '🚀 Claude Code Enhancement Framework Ready!'"
        }' "$PROJECT_ROOT/package.json" > "$PROJECT_ROOT/package.json.tmp"
        
        mv "$PROJECT_ROOT/package.json.tmp" "$PROJECT_ROOT/package.json"
        print_success "NPM scripts added successfully"
    else
        print_warning "jq not found. You'll need to manually add NPM scripts."
        print_status "See claude-enhancements/README.md for script examples."
    fi
fi

# Create or update CLAUDE.md
print_status "Setting up CLAUDE.md..."
if [[ -f "$SCRIPT_DIR/templates/CLAUDE.md.template" ]]; then
    if [[ ! -f "$PROJECT_ROOT/CLAUDE.md" ]]; then
        cp "$SCRIPT_DIR/templates/CLAUDE.md.template" "$PROJECT_ROOT/CLAUDE.md"
        print_success "CLAUDE.md created from template"
    else
        print_warning "CLAUDE.md already exists. Backup created as CLAUDE.md.backup"
        cp "$PROJECT_ROOT/CLAUDE.md" "$PROJECT_ROOT/CLAUDE.md.backup"
        print_status "Review and merge changes from template manually"
    fi
else
    print_warning "CLAUDE.md template not found. Creating basic version..."
    cat > "$PROJECT_ROOT/CLAUDE.md" << 'EOF'
# Project Development Context

## Project Overview
This project uses the Claude Code Enhancement Framework for intelligent automation.

## Development Commands

### Core Framework Commands
- **Security Scan**: `npm run security:scan`
- **AI Analysis**: `npm run ai:analyze`
- **Quality Gates**: `npm run quality:gates`
- **Real-time Monitoring**: `npm run monitor:start`
- **Predictive Automation**: `npm run predict:full`
- **Team Spawning**: `npm run team:spawn`
- **Full Automation**: `npm run automation:full`

### Full-Stack Development Commands
- **Generate Project**: `npm run generate:fullstack <name> <type> <domain>`
- **Spawn AI Team**: `npm run agent:team "<description>"`
- **Execute Agent**: `npm run agent:execute <agent> "<task>"`
- **Complete Workflow**: `npm run fullstack:complete`

## Development Workflow
1. Make code changes
2. Run quality gates: `npm run quality:gates:essential`
3. Run security scan: `npm run security:scan`
4. Commit changes
5. Deploy with confidence

## Framework Features
- 🧠 AI-powered code analysis
- 🛡️ Enterprise-grade security scanning
- 📊 Quality gates framework
- 📈 Real-time monitoring
- 🔮 Predictive automation
- 🤖 Multi-agent orchestration
- 🏗️ Full-stack project generation
- 🔧 Executable agent system
- 🏥 Medical domain expertise

EOF
    print_success "Basic CLAUDE.md created"
fi

# Create .clauderc if it doesn't exist
if [[ ! -f "$PROJECT_ROOT/.clauderc" ]]; then
    print_status "Creating .clauderc configuration..."
    cat > "$PROJECT_ROOT/.clauderc" << 'EOF'
{
  "project_type": "enhanced",
  "automation_level": "full",
  "security_scanning": true,
  "quality_gates": true,
  "ai_analysis": true,
  "monitoring": true,
  "predictive_automation": true,
  "multi_agent": true
}
EOF
    print_success ".clauderc created"
fi

# Check dependencies
print_status "Checking dependencies..."
MISSING_DEPS=()

if ! command -v jq &> /dev/null; then
    MISSING_DEPS+=("jq")
fi

if ! command -v curl &> /dev/null; then
    MISSING_DEPS+=("curl")
fi

if ! command -v awk &> /dev/null; then
    MISSING_DEPS+=("awk")
fi

if [[ ${#MISSING_DEPS[@]} -gt 0 ]]; then
    print_warning "Missing dependencies: ${MISSING_DEPS[*]}"
    print_status "Install with: sudo apt-get install ${MISSING_DEPS[*]} (Ubuntu/Debian)"
    print_status "Or: brew install ${MISSING_DEPS[*]} (macOS)"
else
    print_success "All dependencies satisfied"
fi

# Create quick start guide
print_status "Creating quick start guide..."
cat > "$PROJECT_ROOT/QUICK_START.md" << 'EOF'
# Claude Code Enhancement Framework - Quick Start

## 🚀 Get Started

### 1. Basic Usage
```bash
# Run security scan
npm run security:scan

# Run AI analysis
npm run ai:analyze

# Run quality gates
npm run quality:gates:essential

# Full automation
npm run automation:full
```

### 2. Team Spawning
```bash
# Spawn a team for feature development
npm run team:spawn "Implement user authentication" feature_development

# List active teams
npm run team:list

# Show team details
npm run team:show <session_id>
```

### 3. Monitoring
```bash
# Start monitoring
npm run monitor:start

# Check status
npm run monitor:status

# View dashboard
npm run monitor:dashboard
```

### 4. Predictive Automation
```bash
# Collect data and make predictions
npm run predict:full

# Train ML models
npm run predict:train

# Get optimization suggestions
npm run predict:optimize
```

### 5. Full-Stack Development
```bash
# Generate complete full-stack project
npm run generate:fullstack my-app node-react medical

# Spawn AI development team
npm run agent:team "Build patient portal with appointment scheduling"

# Execute individual agents
npm run agent:execute backend "Create user authentication API"

# Complete full-stack workflow
npm run fullstack:complete
```

## 📊 Reports and Logs

All reports are stored in the `logs/` directory:
- `logs/security/` - Security scan results
- `logs/ai-analysis/` - AI analysis reports
- `logs/quality-gates/` - Quality gate results
- `logs/monitoring/` - Real-time monitoring data
- `logs/predictions/` - Predictive model outputs
- `logs/team-sessions/` - Team collaboration data

## 🎯 Next Steps

1. **Configure for your domain** - Edit configuration files in `configs/`
2. **Customize quality gates** - Adjust thresholds in quality gate settings
3. **Set up monitoring** - Configure alerts and thresholds
4. **Train predictive models** - Run data collection and training cycles
5. **Explore team spawning** - Try different team compositions

## 📚 Documentation

- **README.md** - Complete framework documentation
- **CLAUDE.md** - Project-specific context and commands
- **configs/** - Configuration files and settings

---
*Get the most out of your Claude Code Enhancement Framework!*
EOF

print_success "Quick start guide created"

# Test installation
print_status "Testing installation..."
if [[ -f "$PROJECT_ROOT/scripts/safety-utils.sh" ]]; then
    if source "$PROJECT_ROOT/scripts/safety-utils.sh" 2>/dev/null; then
        print_success "Safety utilities loaded successfully"
    else
        print_error "Failed to load safety utilities"
    fi
else
    print_error "Safety utilities not found"
fi

# Final summary
echo ""
echo "=============================================="
print_success "Claude Code Enhancement Framework Installed!"
echo "=============================================="
echo ""
print_status "📁 Project Type: $PROJECT_TYPE"
print_status "📍 Installation Path: $PROJECT_ROOT"
print_status "🔧 Scripts Location: $PROJECT_ROOT/scripts/"
print_status "📊 Logs Location: $PROJECT_ROOT/logs/"
print_status "⚙️  Configuration: $PROJECT_ROOT/configs/"
echo ""
print_status "🚀 Quick Start:"
if [[ "$PROJECT_TYPE" == "nodejs" ]]; then
    echo "   npm run claude:setup"
    echo "   npm run automation:full"
else
    echo "   ./scripts/security-scanner.sh"
    echo "   ./scripts/ai-code-analyzer.sh"
fi
echo ""
print_status "📚 Documentation:"
echo "   - README.md - Complete framework guide"
echo "   - QUICK_START.md - Get started quickly"
echo "   - CLAUDE.md - Project context"
echo ""
print_status "🎯 Next Steps:"
echo "   1. Review and customize CLAUDE.md for your project"
echo "   2. Configure domain-specific settings in configs/"
echo "   3. Run your first automation cycle"
echo "   4. Explore team spawning and monitoring features"
echo ""
print_success "Happy coding with Claude Code Enhancement Framework! 🚀"