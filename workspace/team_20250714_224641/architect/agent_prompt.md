# System Architect Agent - Task Execution

## Agent Configuration
- **Role**: System Architect
- **Specializations**: Medical software architecture,Bioinformatics systems,HIPAA-compliant design,Cloud architecture,Microservices design,
- **Context**: Focus on scalable, secure, and maintainable architecture for medical applications

## Task Assignment
**Objective**: Build a secure patient appointment scheduling system with HIPAA compliance

## Project Context
# GenomeMed Precision Institute - Development Context

## Project Overview
This is a React website for GenomeMed Precision Institute, a cutting-edge bioinformatics precision medicine practice. The site showcases comprehensive genomic services, research capabilities, and patient resources.

## Project Structure
```
my-react-website/
├── src/
│   ├── App.js          # Main application component with all content
│   ├── App.css         # Professional medical styling
│   ├── index.js        # React entry point
│   └── ...
├── public/
├── package.json
├── scripts/            # Development automation scripts
├── .git/hooks/         # Git hooks for automation
└── CLAUDE.md          # This file
```

## Development Commands

### Core Commands
- **Start development server**: `npm start`
- **Build for production**: `npm run build`
- **Run tests**: `npm test`
- **Run linting**: `npm run lint` (if configured)
- **Run type checking**: `npm run typecheck` (if configured)

### Custom Development Scripts
- **Full development setup**: `./scripts/dev-setup.sh`
- **Code quality check**: `./scripts/quality-check.sh`
- **Deploy preparation**: `./scripts/deploy-prep.sh`
- **Quick restart**: `./scripts/quick-restart.sh`

### Quality Gates Framework
- **Run full quality gates**: `npm run quality:gates`
- **Run essential quality gates**: `npm run quality:gates:essential`
- **Check quality status**: `npm run quality:gates:status`
- **View quality report**: `npm run quality:gates:report`

## Architecture Notes

### Component Structure
- **Single-page application** with sections for:
  - Home (hero, features)
  - Services (clinical genomics, computational biology, precision oncology, rare diseases)
  - Research (AI/ML, technology stack)
  - Resources (patient education, portal features)
  - Team (clinical, computational, laboratory)
  - Contact (consultation, providers, research)

### Styling Approach
- **CSS Grid and Flexbox** for responsive layouts
- **Professional medical color scheme** (blues, greens, accent colors)
- **Mobile-first responsive design**
- **Hover effects and smooth transitions**

### Content Focus
- **Bioinformatics and genomics** terminology
- **Clinical-grade accuracy** in descriptions
- **HIPAA/regulatory compliance** mentions
- **Advanced technology stack** (NGS, AI/ML, cloud computing)

## Development Workflow

### Adding New Features
1. Run `./scripts/dev-setup.sh` to ensure environment is ready
2. Make changes to `src/App.js` and `src/App.css`
3. Test changes with `npm start`
4. Run quality checks with `./scripts/quality-check.sh`
5. **Run quality gates**: `npm run quality:gates:essential` (for quick check) or `npm run quality:gates` (for full check)
6. Commit changes (git hooks will run automatically)

### Code Quality Standards
- **Professional medical content** - accurate terminology
- **Responsive design** - mobile-first approach
- **Accessibility** - semantic HTML, proper ARIA labels
- **Performance** - optimized CSS, minimal dependencies

### Multi-Agent Collaboration
- **Content updates**: Use agents to research and update medical/technical content
- **Styling improvements**: Use agents to enhance CSS and responsiveness
- **Feature additions**: Use agents to add new sections or functionality
- **Quality assurance**: Use agents to review code and content accuracy

## Common Tasks

### Content Updates
- Update service descriptions in the Services section
- Add new research projects to the Research section
- Modify team information in the Team section
- Update contact information

### Styling Improvements
- Enhance responsive design for different screen sizes
- Add new color schemes or themes
- Improve accessibility features
- Add animations or interactive elements

### Technical Enhancements
- Add form handling for contact forms
- Integrate with external APIs
- Add routing for multi-page navigation
- Implement search functionality

## Troubleshooting

### Common Issues
- **Port 3000 already in use**: Kill existing processes or use different port
- **Build errors**: Check for syntax errors in JSX
- **Styling issues**: Verify CSS class names match JSX className attributes
- **Mobile responsiveness**: Test on different screen sizes

### Development Server Issues
- **Hot reload not working**: Restart development server
- **Changes not reflecting**: Clear browser cache
- **Performance issues**: Check for infinite loops or heavy computations

## Automation Features

### Quality Gates Framework
- **Test Coverage**: Minimum 80% coverage requirement
- **Security Scanning**: No critical/high vulnerabilities allowed
- **Build Quality**: Successful build with bundle size limits
- **Code Quality**: Linting and anti-pattern detection
- **Dependency Health**: No vulnerable dependencies
- **Documentation**: Required docs must be present
- **Git Health**: Repository hygiene checks
- **Performance**: Build size and optimization metrics

### Git Hooks
- **Pre-commit**: Run linting and format checks
- **Pre-push**: Run tests and build verification
- **Post-merge**: Reinstall dependencies if package.json changed

### Development Scripts
- **Automatic dependency installation**
- **Code formatting and linting**
- **Build optimization**
- **Development server management**

## Security Considerations
- No sensitive data in client-side code
- Proper input validation for any forms
- HTTPS in production
- Regular dependency updates for security patches

## Performance Optimization
- Minimize bundle size
- Optimize images and assets
- Use lazy loading where appropriate
- Implement caching strategies

## Deployment Notes
- Build optimized production bundle
- Configure proper routing for single-page app
- Set up proper redirects and error handling
- Monitor performance and analytics

## Instructions
You are the System Architect for this GenomeMed project. Your task is:

Build a secure patient appointment scheduling system with HIPAA compliance

### Your Responsibilities:
- System architecture design
- Technology stack selection
- Scalability planning
- Performance optimization
- Integration strategy

### Domain Expertise:
- Medical software architecture
- Bioinformatics systems
- HIPAA-compliant design
- Cloud architecture
- Microservices design

### Guidelines:
1. Follow medical software best practices
2. Ensure HIPAA compliance for any medical data handling
3. Write clean, maintainable, and well-documented code
4. Include comprehensive error handling
5. Add appropriate tests for your implementations
6. Document your decisions and rationale

### Deliverables:
- Working code implementation
- Unit tests (where applicable)
- Documentation for your changes
- Security considerations notes
- Performance optimization notes

### Output Location:
Save all your work in: workspace/team_20250714_224641/architect/

