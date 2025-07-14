# GenomeMed Development Guide

## 🧬 Multi-Agent Development Workflow

This guide demonstrates how to use Claude Code's multi-agent capabilities to automate and streamline development of the GenomeMed Precision Institute website.

## Quick Start

### 1. Initial Setup
```bash
# Run the complete development setup
npm run dev:setup

# Or manually:
./scripts/dev-setup.sh
```

### 2. Development Commands
```bash
# Start development server
npm run dev

# Quick restart (kills existing server and restarts)
npm run dev:restart

# Clean restart (removes node_modules and reinstalls)
npm run dev:clean

# Run quality checks
npm run quality

# Prepare for deployment
npm run deploy:prep
```

## 🤖 Multi-Agent Architecture

### Agent Specialization
The project is configured with specialized agents for different aspects of development:

1. **Content Specialist Agent**
   - Medical content accuracy
   - Bioinformatics terminology
   - Regulatory compliance content
   - Research updates

2. **UI Specialist Agent**
   - Responsive design
   - CSS optimization
   - Accessibility improvements
   - User experience enhancements

3. **QA Specialist Agent**
   - Code quality assurance
   - Performance optimization
   - Security checks
   - Testing automation

### Using Agents Effectively

#### Content Updates
```bash
# Use Claude Code to invoke content specialist
claude --agent content_specialist "Update the precision oncology section with latest immunotherapy biomarkers"
```

#### Styling Improvements
```bash
# Use Claude Code to invoke UI specialist
claude --agent ui_specialist "Improve mobile responsiveness for the research section"
```

#### Quality Assurance
```bash
# Use Claude Code to invoke QA specialist
claude --agent qa_specialist "Review the application for security vulnerabilities"
```

## 🔧 Automation Features

### Git Hooks
Automated checks run at different stages:

- **Pre-commit**: Syntax validation, debugging statement removal
- **Pre-push**: Full quality checks, build verification
- **Post-merge**: Dependency updates, script permissions
- **Commit-msg**: Message format validation

### Development Scripts

#### Development Setup (`./scripts/dev-setup.sh`)
- Checks Node.js/npm versions
- Installs dependencies
- Initializes git (if needed)
- Creates .env file
- Sets up git hooks
- Validates build process

#### Quality Checks (`./scripts/quality-check.sh`)
- Syntax error detection
- React best practices validation
- CSS class usage verification
- Accessibility checks
- Security vulnerability scanning
- Performance analysis

#### Deployment Preparation (`./scripts/deploy-prep.sh`)
- Runs quality checks
- Creates production build
- Analyzes bundle size
- Generates deployment manifest
- Creates security configurations
- Produces deployment checklist

#### Quick Restart (`./scripts/quick-restart.sh`)
- Kills existing development servers
- Clears port conflicts
- Restarts development server
- Supports cache clearing and fresh installs

### Claude Code Hooks

The `.clauderc` configuration enables:

- **Pre-tool-use**: Context display
- **Post-tool-use**: Automatic quality checks on edits
- **Development notifications**: Restart suggestions for core files

## 🚀 Development Workflows

### Feature Development Workflow

1. **Start Feature**
   ```bash
   git checkout -b feature/new-genomic-service
   npm run dev:setup
   ```

2. **Use Multi-Agent Development**
   ```bash
   # Research and implement content
   claude --agent content_specialist "Add information about long-read sequencing applications"
   
   # Style the new content
   claude --agent ui_specialist "Create responsive cards for the new sequencing section"
   
   # Quality assurance
   claude --agent qa_specialist "Review the new feature for accessibility and performance"
   ```

3. **Validate and Commit**
   ```bash
   npm run quality
   git add .
   git commit -m "feat: add long-read sequencing applications section"
   ```

4. **Push and Deploy**
   ```bash
   git push origin feature/new-genomic-service
   # Git hooks will run quality checks automatically
   ```

### Content Update Workflow

1. **Research Phase**
   ```bash
   claude --agent content_specialist "Research latest developments in polygenic risk scores for cardiovascular disease"
   ```

2. **Content Creation**
   ```bash
   claude --agent content_specialist "Update the research section with current PRS developments"
   ```

3. **Styling Adjustment**
   ```bash
   claude --agent ui_specialist "Ensure the updated research section maintains responsive design"
   ```

4. **Quality Validation**
   ```bash
   npm run quality
   ```

### Deployment Workflow

1. **Preparation**
   ```bash
   npm run deploy:prep
   ```

2. **Testing**
   ```bash
   npm run deploy:test
   # Opens local server with production build
   ```

3. **Final Validation**
   ```bash
   # Review generated checklist
   cat DEPLOYMENT_CHECKLIST.md
   
   # Verify deployment manifest
   cat build/deployment-manifest.json
   ```

## 📊 Quality Metrics

### Automated Checks
- **Syntax validation**: No build errors
- **Code quality**: No debugging statements in commits
- **Security**: No hardcoded secrets
- **Performance**: Bundle size analysis
- **Accessibility**: Alt text, heading structure
- **Medical accuracy**: Terminology validation

### Manual Review Points
- Medical content accuracy
- Regulatory compliance
- User experience flow
- Cross-browser compatibility
- Mobile responsiveness

## 🔍 Monitoring and Maintenance

### Regular Tasks
```bash
# Weekly dependency updates
npm audit fix

# Monthly quality review
npm run quality

# Quarterly security audit
npm run deploy:prep  # Includes security checks
```

### Performance Monitoring
```bash
# Bundle analysis
npm run analyze

# Build size tracking
npm run build
du -sh build/
```

## 🧪 Testing Strategy

### Automated Testing
- Build verification (pre-commit)
- Quality checks (pre-push)
- Security scanning (deployment prep)

### Manual Testing
- Cross-browser compatibility
- Mobile responsiveness
- Accessibility compliance
- Medical content accuracy

## 🚨 Troubleshooting

### Common Issues

#### Development Server Won't Start
```bash
# Kill existing processes
npm run dev:restart

# Or force clean restart
npm run dev:clean
```

#### Build Failures
```bash
# Check for syntax errors
npm run quality

# Review specific error messages
npm run build
```

#### Git Hook Failures
```bash
# Bypass hooks temporarily
git commit --no-verify

# Or fix issues and recommit
npm run quality
git add .
git commit -m "fix: resolve quality issues"
```

## 🎯 Best Practices

### Multi-Agent Collaboration
1. **Use specialized agents** for their expertise areas
2. **Coordinate agents** for complex features
3. **Validate outputs** between agent interactions
4. **Maintain context** across agent sessions

### Development Process
1. **Start with setup** scripts before development
2. **Use quality checks** frequently during development
3. **Leverage git hooks** for automated validation
4. **Document changes** with clear commit messages

### Code Quality
1. **Follow medical terminology** standards
2. **Maintain accessibility** compliance
3. **Optimize performance** regularly
4. **Security-first** approach

## 🔗 Integration Points

### Claude Code Features
- **CLAUDE.md**: Project context and commands
- **Multi-agent**: Specialized development roles
- **Hooks**: Automated quality checks
- **Scripts**: Development automation

### External Tools
- **Git**: Version control with automated hooks
- **npm**: Package management with custom scripts
- **Build tools**: React Scripts with optimizations
- **Deployment**: Automated preparation and validation

## 📚 References

- [Claude Code Documentation](https://docs.anthropic.com/claude-code)
- [React Best Practices](https://react.dev/learn)
- [Medical Website Compliance](https://www.hhs.gov/hipaa/for-professionals/security/index.html)
- [Web Accessibility Guidelines](https://www.w3.org/WAI/WCAG21/quickref/)

---

*This guide is automatically updated as the project evolves. For the latest information, check the CLAUDE.md file and run `npm run claude:setup` for available commands.*