# Claude Code Enhancement Framework - Setup Guide

## 📋 Prerequisites

### Required Tools
- **Git** - Version control system
- **Node.js** - JavaScript runtime (for Node.js projects)
- **npm/yarn** - Package manager
- **jq** - JSON processor for configuration
- **curl** - HTTP client for API calls
- **awk** - Text processing tool

### Installation Commands

#### Ubuntu/Debian
```bash
sudo apt-get update
sudo apt-get install git nodejs npm jq curl gawk
```

#### macOS
```bash
brew install git node jq curl gawk
```

#### Windows (WSL)
```bash
sudo apt-get update
sudo apt-get install git nodejs npm jq curl gawk
```

## 🚀 Installation Methods

### Method 1: Automated Installation (Recommended)

```bash
# Navigate to your project directory
cd /path/to/your/project

# Copy the claude-enhancements directory
cp -r /path/to/claude-enhancements ./

# Run the installer
./claude-enhancements/install.sh
```

### Method 2: Manual Installation

1. **Copy Framework Files**
   ```bash
   cp -r /path/to/claude-enhancements ./
   ```

2. **Create Directory Structure**
   ```bash
   mkdir -p scripts logs configs
   mkdir -p logs/{security,ai-analysis,monitoring,predictions,quality-gates,team-sessions}
   ```

3. **Copy Scripts**
   ```bash
   cp claude-enhancements/scripts/*.sh scripts/
   chmod +x scripts/*.sh
   ```

4. **Copy Configurations**
   ```bash
   cp claude-enhancements/configs/*.json configs/
   ```

5. **Update package.json** (for Node.js projects)
   ```bash
   # Add the NPM scripts from templates/package.json.template
   ```

## 🔧 Project Type Configuration

### React/Vue/Angular Projects

```json
{
  "project_type": "frontend",
  "domain": "web",
  "features": {
    "bundle_analysis": true,
    "accessibility_checks": true,
    "performance_monitoring": true,
    "ui_testing": true
  }
}
```

### Node.js/Express Projects

```json
{
  "project_type": "backend",
  "domain": "api",
  "features": {
    "api_security": true,
    "database_monitoring": true,
    "performance_profiling": true,
    "load_testing": true
  }
}
```

### Full-Stack Applications

```json
{
  "project_type": "fullstack",
  "domain": "web",
  "features": {
    "end_to_end_testing": true,
    "cross_service_security": true,
    "performance_correlation": true,
    "deployment_orchestration": true
  }
}
```

### Python Projects

```json
{
  "project_type": "python",
  "domain": "data",
  "features": {
    "code_quality_analysis": true,
    "dependency_scanning": true,
    "performance_profiling": true,
    "documentation_generation": true
  }
}
```

## 📊 Domain-Specific Configurations

### Medical/Healthcare

```json
{
  "domain": "medical",
  "compliance": ["HIPAA", "HITECH", "FDA"],
  "security": {
    "phi_detection": true,
    "medical_terminology": true,
    "audit_logging": true
  }
}
```

### Financial Services

```json
{
  "domain": "financial",
  "compliance": ["PCI-DSS", "SOX", "GDPR"],
  "security": {
    "payment_security": true,
    "financial_data_protection": true,
    "transaction_monitoring": true
  }
}
```

### E-commerce

```json
{
  "domain": "ecommerce",
  "compliance": ["PCI-DSS", "GDPR", "CCPA"],
  "security": {
    "payment_processing": true,
    "customer_data_protection": true,
    "inventory_security": true
  }
}
```

## ⚙️ Configuration Files

### 1. .clauderc Configuration

```json
{
  "project_type": "your_project_type",
  "domain": "your_domain",
  "automation_level": "full",
  "features": {
    "security_scanning": true,
    "quality_gates": true,
    "ai_analysis": true,
    "monitoring": true,
    "predictive_automation": true,
    "multi_agent": true
  }
}
```

### 2. Quality Configuration

Edit `configs/quality-config.json`:
- Test coverage thresholds
- Security scan sensitivity
- Build optimization targets
- Documentation requirements

### 3. Safety Configuration

Edit `configs/safety-config.json`:
- Interactive mode settings
- Backup preferences
- Command restrictions
- Emergency procedures

### 4. Agent Definitions

Edit `configs/agent-definitions.json`:
- Agent roles and capabilities
- Domain-specific expertise
- Team compositions
- Workflow patterns

## 🧪 Testing Installation

### 1. Basic Functionality Test

```bash
# Test safety utilities
source scripts/safety-utils.sh

# Test security scanner
./scripts/security-scanner.sh

# Test quality gates
./scripts/quality-gates.sh essential
```

### 2. NPM Scripts Test (Node.js projects)

```bash
# Test Claude setup
npm run claude:setup

# Test security scan
npm run security:scan

# Test quality gates
npm run quality:gates:essential
```

### 3. Full Framework Test

```bash
# Run complete automation cycle
npm run automation:full

# Check logs
ls -la logs/
```

## 🎯 Post-Installation Steps

### 1. Customize CLAUDE.md

Edit `CLAUDE.md` to include:
- Your project description
- Specific architecture notes
- Custom development workflows
- Domain-specific requirements

### 2. Configure Quality Gates

Adjust thresholds in `configs/quality-config.json`:
- Test coverage requirements
- Security scan sensitivity
- Performance benchmarks
- Documentation standards

### 3. Set Up Monitoring

Configure monitoring settings:
- Alert thresholds
- Performance metrics
- Resource monitoring
- Log retention

### 4. Train Predictive Models

```bash
# Collect initial data
npm run predict:collect

# Train models (after some development cycles)
npm run predict:train
```

## 🔍 Troubleshooting

### Common Issues

#### Scripts Not Executable
```bash
chmod +x scripts/*.sh
```

#### Missing Dependencies
```bash
# Ubuntu/Debian
sudo apt-get install jq curl gawk

# macOS
brew install jq curl gawk
```

#### Permission Errors
```bash
# Fix directory permissions
chmod 755 scripts/ configs/ logs/

# Fix file permissions
chmod 644 configs/*.json
```

#### Quality Gates Failing
```bash
# Check detailed logs
cat logs/quality-gates/quality-gates.log

# Review quality report
cat logs/quality-gates/quality-report.md
```

### Framework Issues

#### AI Analysis Not Working
- Check internet connectivity
- Verify API endpoints
- Review logs in `logs/ai-analysis/`

#### Security Scanner Errors
- Ensure npm is available
- Check dependency tree
- Review security logs

#### Monitoring Issues
- Check system resources
- Verify port availability
- Review monitoring logs

## 📚 Next Steps

1. **Review Documentation**
   - Read the complete README.md
   - Check QUICK_START.md
   - Explore examples in docs/

2. **Customize Configuration**
   - Adjust quality thresholds
   - Configure domain settings
   - Set up monitoring alerts

3. **Start Development**
   - Run your first automation cycle
   - Experiment with team spawning
   - Monitor performance metrics

4. **Explore Advanced Features**
   - Try predictive automation
   - Set up continuous monitoring
   - Explore AI-powered analysis

## 🎉 Success!

Your Claude Code Enhancement Framework is now installed and ready to transform your development workflow with cutting-edge AI automation!

For support and advanced configuration, refer to the complete documentation or create an issue in the repository.

---
*Setup Guide for Claude Code Enhancement Framework v1.0*