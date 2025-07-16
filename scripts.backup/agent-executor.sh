#!/bin/bash
# Agent Executor - Spawns real Claude Code agents for development tasks
# Bridges the gap between agent definitions and actual execution

set -e

# Load safety utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/safety-utils.sh"

echo "🤖 GenomeMed Agent Executor"
echo "==========================="

# Configuration
AGENT_DEFINITIONS_FILE="$SCRIPT_DIR/agent-definitions.json"
WORKSPACE_DIR="workspace"
CONTEXT_FILE="CLAUDE.md"
LOG_DIR="logs/agent-execution"

# Create necessary directories
mkdir -p "$LOG_DIR"
mkdir -p "$WORKSPACE_DIR"

# Function to execute an agent with specific context
execute_agent() {
    local agent_type="$1"
    local task_description="$2"
    local session_id="$3"
    local output_dir="$4"
    
    print_status "🚀 Executing @$agent_type agent..."
    
    # Get agent configuration
    if [[ ! -f "$AGENT_DEFINITIONS_FILE" ]]; then
        print_error "Agent definitions file not found"
        return 1
    fi
    
    local agent_config=$(jq -r ".agents.$agent_type" "$AGENT_DEFINITIONS_FILE")
    if [[ "$agent_config" == "null" ]]; then
        print_error "Agent type '$agent_type' not found"
        return 1
    fi
    
    local agent_role=$(echo "$agent_config" | jq -r '.role')
    local agent_context=$(echo "$agent_config" | jq -r '.context')
    local specializations=$(echo "$agent_config" | jq -r '.specializations[]' | tr '\n' ', ')
    
    # Create agent workspace
    local agent_workspace="$output_dir/$agent_type"
    mkdir -p "$agent_workspace"
    
    # Generate agent prompt
    cat > "$agent_workspace/agent_prompt.md" << EOF
# $agent_role Agent - Task Execution

## Agent Configuration
- **Role**: $agent_role
- **Specializations**: $specializations
- **Context**: $agent_context

## Task Assignment
**Objective**: $task_description

## Project Context
$(cat "$CONTEXT_FILE" 2>/dev/null || echo "Project context not available")

## Instructions
You are the $agent_role for this GenomeMed project. Your task is:

$task_description

### Your Responsibilities:
$(echo "$agent_config" | jq -r '.capabilities[]' | sed 's/^/- /')

### Domain Expertise:
$(echo "$agent_config" | jq -r '.specializations[]' | sed 's/^/- /')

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
Save all your work in: $agent_workspace/

EOF

    # Log the agent execution
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] Executing @$agent_type: $task_description" >> "$LOG_DIR/execution.log"
    
    print_success "✅ @$agent_type agent prompt created: $agent_workspace/agent_prompt.md"
    print_status "📁 Agent workspace: $agent_workspace/"
    
    # Create a TODO file for the agent
    cat > "$agent_workspace/TODO.md" << EOF
# @$agent_type Agent TODO List

## Current Task
- [ ] $task_description

## Checklist
- [ ] Analyze requirements
- [ ] Design solution
- [ ] Implement code
- [ ] Write tests
- [ ] Add documentation
- [ ] Verify security compliance
- [ ] Performance optimization
- [ ] Code review

## Notes
_Add your implementation notes here_

EOF

    return 0
}

# Function to execute a full development team
execute_development_team() {
    local project_description="$1"
    local session_id=$(date +%Y%m%d_%H%M%S)
    local team_workspace="$WORKSPACE_DIR/team_$session_id"
    
    print_status "🏗️ Spawning full development team for: $project_description"
    print_status "🆔 Session ID: $session_id"
    
    mkdir -p "$team_workspace"
    
    # Create project brief
    cat > "$team_workspace/PROJECT_BRIEF.md" << EOF
# Full-Stack Development Project

**Project**: $project_description
**Session ID**: $session_id
**Created**: $(date)

## Project Scope
$project_description

## Team Composition
- **Architect**: System design and technology decisions
- **Backend**: Server-side logic, APIs, database
- **Frontend**: User interface and client-side logic
- **DevOps**: Infrastructure, deployment, monitoring
- **Security**: Security audit and compliance
- **Tester**: Quality assurance and testing

## Development Phases

### Phase 1: Planning & Architecture
1. **Architect** defines system architecture
2. **Security** reviews security requirements
3. **DevOps** plans infrastructure needs

### Phase 2: Backend Development
1. **Backend** implements APIs and database
2. **Security** reviews data handling
3. **Tester** creates backend tests

### Phase 3: Frontend Development
1. **Frontend** builds user interface
2. **Tester** creates frontend tests
3. **Security** reviews client-side security

### Phase 4: Integration & Deployment
1. **DevOps** sets up deployment pipeline
2. **Tester** runs end-to-end tests
3. **Security** performs final audit

## Next Steps
1. Execute each agent in sequence
2. Coordinate between agents
3. Integrate deliverables
4. Deploy final solution

EOF

    # Execute agents in logical order
    local agents=("architect" "backend" "frontend" "devops" "security" "tester")
    
    for agent in "${agents[@]}"; do
        execute_agent "$agent" "$project_description" "$session_id" "$team_workspace"
    done
    
    # Create coordination guide
    cat > "$team_workspace/COORDINATION_GUIDE.md" << EOF
# Agent Coordination Guide

## Execution Order
Execute agents in this order for best results:

1. **@architect** - Creates system design and tech stack decisions
2. **@backend** - Implements server-side components based on architecture
3. **@frontend** - Builds UI components that consume backend APIs
4. **@devops** - Sets up deployment and monitoring for the full system
5. **@security** - Reviews all components for security compliance
6. **@tester** - Creates comprehensive test suite for the entire system

## Inter-Agent Dependencies
- Frontend depends on Backend API specifications
- DevOps depends on Backend deployment requirements
- Security reviews all components
- Tester creates tests for all components

## Communication
- Each agent documents their decisions in their workspace
- Review other agents' work before starting your own
- Update shared documentation as you work

EOF

    print_success "🎉 Development team spawned successfully!"
    print_status "📁 Team workspace: $team_workspace/"
    print_status "📋 Project brief: $team_workspace/PROJECT_BRIEF.md"
    print_status "🤝 Coordination guide: $team_workspace/COORDINATION_GUIDE.md"
    
    # Show next steps
    echo ""
    print_status "🚀 Next Steps:"
    echo "1. cd $team_workspace/"
    echo "2. Review PROJECT_BRIEF.md"
    echo "3. Execute agents using Claude Code:"
    echo ""
    for agent in "${agents[@]}"; do
        echo "   claude --file $agent/agent_prompt.md"
    done
    echo ""
    
    return 0
}

# Function to create code generation templates
create_code_templates() {
    print_status "📝 Creating code generation templates..."
    
    local templates_dir="$WORKSPACE_DIR/templates"
    mkdir -p "$templates_dir"
    
    # Full-stack project template
    cat > "$templates_dir/fullstack_nodejs_react.md" << 'EOF'
# Full-Stack Node.js + React Template

## Architecture
- **Backend**: Node.js + Express + PostgreSQL
- **Frontend**: React + TypeScript + Tailwind CSS
- **Authentication**: JWT tokens
- **API**: RESTful with OpenAPI documentation

## Backend Structure
```
backend/
├── src/
│   ├── controllers/     # Route handlers
│   ├── models/         # Database models
│   ├── routes/         # API routes
│   ├── middleware/     # Custom middleware
│   ├── services/       # Business logic
│   ├── utils/          # Helper functions
│   └── app.js          # Express app
├── tests/              # Backend tests
├── package.json
└── .env.example

```

## Frontend Structure
```
frontend/
├── src/
│   ├── components/     # Reusable components
│   ├── pages/          # Page components
│   ├── hooks/          # Custom React hooks
│   ├── services/       # API calls
│   ├── utils/          # Helper functions
│   ├── types/          # TypeScript types
│   └── App.tsx         # Main app component
├── public/
├── package.json
└── tailwind.config.js
```

## Implementation Checklist
- [ ] Set up Node.js backend with Express
- [ ] Configure PostgreSQL database
- [ ] Implement user authentication
- [ ] Create API endpoints
- [ ] Set up React frontend
- [ ] Implement user interface
- [ ] Add API integration
- [ ] Write comprehensive tests
- [ ] Add error handling
- [ ] Implement logging
- [ ] Set up deployment

EOF

    print_success "✅ Code templates created in $templates_dir/"
}

# Main command handling
case "${1:-help}" in
    "execute"|"run")
        if [[ -z "$2" ]]; then
            print_error "Agent type required"
            echo "Usage: $0 execute <agent_type> \"<task>\""
            exit 1
        fi
        execute_agent "$2" "$3" "$(date +%Y%m%d_%H%M%S)" "$WORKSPACE_DIR"
        ;;
    "team"|"fullstack")
        if [[ -z "$2" ]]; then
            print_error "Project description required"
            echo "Usage: $0 team \"<project description>\""
            exit 1
        fi
        execute_development_team "$2"
        ;;
    "templates")
        create_code_templates
        ;;
    *)
        echo "GenomeMed Agent Executor"
        echo "Usage: $0 {execute|team|templates}"
        echo ""
        echo "Commands:"
        echo "  execute <agent> \"<task>\"     - Execute single agent"
        echo "  team \"<project>\"             - Spawn full development team"
        echo "  templates                     - Create code generation templates"
        echo ""
        echo "Examples:"
        echo "  $0 execute backend \"Create user authentication API\""
        echo "  $0 team \"Build a patient portal with appointment scheduling\""
        echo "  $0 templates"
        exit 1
        ;;
esac