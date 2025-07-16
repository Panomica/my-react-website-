#!/bin/bash
# Team Spawning Script for GenomeMed
# Assembles specialized AI agents for development tasks

set -e

# Load safety utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/safety-utils.sh"

echo "🤖 GenomeMed Agent Team Spawning System"
echo "======================================"

# Agent definitions
AGENT_DEFINITIONS_FILE="$SCRIPT_DIR/agent-definitions.json"
TEAM_SESSIONS_DIR="logs/team-sessions"
TASK_QUEUE_FILE="logs/task-queue.json"

# Create necessary directories
mkdir -p "$TEAM_SESSIONS_DIR"
mkdir -p "logs"

# Function to create agent definitions
create_agent_definitions() {
    cat > "$AGENT_DEFINITIONS_FILE" << 'EOF'
{
  "agents": {
    "architect": {
      "role": "System Architect",
      "description": "Responsible for high-level system design, technology stack selection, and defining the overall structure of the application",
      "capabilities": [
        "System architecture design",
        "Technology stack selection",
        "Scalability planning",
        "Performance optimization",
        "Integration strategy"
      ],
      "specializations": [
        "Medical software architecture",
        "Bioinformatics systems",
        "HIPAA-compliant design",
        "Cloud architecture",
        "Microservices design"
      ],
      "tools": ["Read", "Write", "Edit", "Bash", "WebFetch"],
      "context": "Focus on scalable, secure, and maintainable architecture for medical applications"
    },
    "backend": {
      "role": "Backend Developer",
      "description": "Responsible for developing server-side logic, APIs, database interactions, and authentication mechanisms",
      "capabilities": [
        "API development",
        "Database design",
        "Authentication systems",
        "Server-side logic",
        "Data processing"
      ],
      "specializations": [
        "Medical data APIs",
        "Genomic data processing",
        "FHIR/HL7 integration",
        "Clinical data security",
        "Bioinformatics algorithms"
      ],
      "tools": ["Read", "Write", "Edit", "Bash", "WebFetch"],
      "context": "Focus on secure, efficient, and compliant backend systems for medical applications"
    },
    "frontend": {
      "role": "Frontend Developer",
      "description": "Responsible for developing the user interface, client-side logic, and ensuring a responsive and accessible user experience",
      "capabilities": [
        "UI/UX development",
        "Client-side logic",
        "Responsive design",
        "Accessibility compliance",
        "Performance optimization"
      ],
      "specializations": [
        "Medical UI/UX patterns",
        "Data visualization",
        "Clinical workflows",
        "Patient privacy interfaces",
        "Genomic data presentation"
      ],
      "tools": ["Read", "Write", "Edit", "Bash", "WebFetch"],
      "context": "Focus on intuitive, accessible, and secure user interfaces for medical professionals"
    },
    "devops": {
      "role": "DevOps Engineer",
      "description": "Responsible for setting up CI/CD pipelines, managing infrastructure, and automating the deployment process",
      "capabilities": [
        "CI/CD pipeline setup",
        "Infrastructure management",
        "Deployment automation",
        "Monitoring setup",
        "Security hardening"
      ],
      "specializations": [
        "HIPAA-compliant infrastructure",
        "Medical data backup",
        "Disaster recovery",
        "Cloud security",
        "Compliance monitoring"
      ],
      "tools": ["Read", "Write", "Edit", "Bash", "WebFetch"],
      "context": "Focus on secure, compliant, and automated infrastructure for medical applications"
    },
    "tester": {
      "role": "Quality Assurance Engineer",
      "description": "Responsible for creating and executing test plans, including unit, integration, and end-to-end tests, to ensure code quality",
      "capabilities": [
        "Test plan creation",
        "Unit testing",
        "Integration testing",
        "End-to-end testing",
        "Performance testing"
      ],
      "specializations": [
        "Medical software testing",
        "Clinical workflow testing",
        "Data accuracy validation",
        "Security testing",
        "Compliance testing"
      ],
      "tools": ["Read", "Write", "Edit", "Bash", "WebFetch"],
      "context": "Focus on comprehensive testing for medical applications with zero tolerance for errors"
    },
    "security": {
      "role": "Security Engineer",
      "description": "Responsible for identifying and mitigating security vulnerabilities, ensuring compliance with security best practices, and conducting security audits",
      "capabilities": [
        "Security vulnerability assessment",
        "Compliance auditing",
        "Security best practices",
        "Threat modeling",
        "Incident response"
      ],
      "specializations": [
        "Medical data security",
        "HIPAA compliance",
        "PHI protection",
        "Genomic data security",
        "Clinical system security"
      ],
      "tools": ["Read", "Write", "Edit", "Bash", "WebFetch"],
      "context": "Focus on maximum security for medical applications handling sensitive patient data"
    }
  },
  "team_compositions": {
    "full_development": ["architect", "backend", "frontend", "devops", "tester", "security"],
    "feature_development": ["architect", "frontend", "backend", "tester"],
    "security_audit": ["security", "tester", "devops"],
    "performance_optimization": ["architect", "backend", "frontend", "devops"],
    "compliance_review": ["security", "tester", "architect"],
    "deployment_preparation": ["devops", "security", "tester"]
  }
}
EOF
}

# Function to spawn an agent team
spawn_team() {
    local task_description="$1"
    local team_type="${2:-full_development}"
    local session_id=$(date +%Y%m%d_%H%M%S)
    local session_dir="$TEAM_SESSIONS_DIR/session_$session_id"
    
    # Create session directory
    mkdir -p "$session_dir"
    
    print_status "🚀 Spawning team for task: $task_description"
    print_status "📋 Team type: $team_type"
    print_status "🆔 Session ID: $session_id"
    
    # Create agent definitions if they don't exist
    if [[ ! -f "$AGENT_DEFINITIONS_FILE" ]]; then
        create_agent_definitions
    fi
    
    # Get team composition
    local agents=$(jq -r ".team_compositions.${team_type}[]" "$AGENT_DEFINITIONS_FILE" 2>/dev/null)
    
    if [[ -z "$agents" ]]; then
        print_error "❌ Team type '$team_type' not found"
        return 1
    fi
    
    # Create team session configuration
    cat > "$session_dir/team_config.json" << EOF
{
  "session_id": "$session_id",
  "task": "$task_description",
  "team_type": "$team_type",
  "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "status": "active",
  "agents": [
EOF
    
    # Generate agent assignments
    local agent_count=0
    for agent in $agents; do
        if [[ $agent_count -gt 0 ]]; then
            echo "," >> "$session_dir/team_config.json"
        fi
        
        local agent_info=$(jq -r ".agents.$agent" "$AGENT_DEFINITIONS_FILE")
        local agent_role=$(echo "$agent_info" | jq -r '.role')
        local agent_description=$(echo "$agent_info" | jq -r '.description')
        
        cat >> "$session_dir/team_config.json" << EOF
    {
      "agent_id": "$agent",
      "role": "$agent_role",
      "description": "$agent_description",
      "status": "assigned",
      "specializations": $(echo "$agent_info" | jq -r '.specializations'),
      "tools": $(echo "$agent_info" | jq -r '.tools'),
      "context": "$(echo "$agent_info" | jq -r '.context')"
    }
EOF
        
        ((agent_count++))
        
        print_success "✅ Assigned @$agent ($agent_role)"
    done
    
    cat >> "$session_dir/team_config.json" << EOF
  ],
  "workflow": {
    "current_phase": "planning",
    "phases": ["planning", "development", "testing", "review", "deployment"],
    "deliverables": []
  }
}
EOF
    
    # Create task breakdown
    create_task_breakdown "$session_dir" "$task_description" "$team_type"
    
    # Create team workspace
    create_team_workspace "$session_dir"
    
    print_success "🎉 Team spawned successfully!"
    print_status "📁 Session directory: $session_dir"
    print_status "🔧 Use './scripts/manage-team.sh $session_id' to manage this team"
    
    return 0
}

# Function to create task breakdown
create_task_breakdown() {
    local session_dir="$1"
    local task_description="$2"
    local team_type="$3"
    
    print_status "📋 Creating task breakdown..."
    
    cat > "$session_dir/task_breakdown.md" << EOF
# Task Breakdown: $task_description

**Session ID**: $(basename "$session_dir")
**Team Type**: $team_type
**Created**: $(date)

## Task Analysis

### Primary Objective
$task_description

### Team Composition
$(jq -r '.agents[] | "- @\(.agent_id): \(.role)"' "$session_dir/team_config.json")

### Workflow Phases

#### 1. Planning Phase
- [ ] Requirements analysis
- [ ] Architecture design
- [ ] Technology stack confirmation
- [ ] Risk assessment
- [ ] Resource allocation

#### 2. Development Phase
- [ ] Backend implementation
- [ ] Frontend development
- [ ] Database design
- [ ] API development
- [ ] Integration work

#### 3. Testing Phase
- [ ] Unit test implementation
- [ ] Integration testing
- [ ] End-to-end testing
- [ ] Performance testing
- [ ] Security testing

#### 4. Review Phase
- [ ] Code review
- [ ] Security audit
- [ ] Compliance check
- [ ] Performance review
- [ ] Documentation review

#### 5. Deployment Phase
- [ ] Deployment preparation
- [ ] Environment setup
- [ ] Deployment execution
- [ ] Monitoring setup
- [ ] Post-deployment validation

## Deliverables

### Technical Deliverables
- [ ] Working code implementation
- [ ] Comprehensive test suite
- [ ] Documentation
- [ ] Deployment configuration
- [ ] Security audit report

### Quality Gates
- [ ] 80% minimum test coverage
- [ ] No critical security vulnerabilities
- [ ] Peer review approval
- [ ] Performance benchmarks met
- [ ] Compliance validation passed

## Next Steps

1. **Agent Assignment**: All agents have been assigned their roles
2. **Planning Phase**: Begin with requirements analysis and architecture design
3. **Coordination**: Use the team workspace for collaboration
4. **Progress Tracking**: Update this document as work progresses

---
*Generated by GenomeMed Team Spawning System*
EOF
    
    print_success "📋 Task breakdown created"
}

# Function to create team workspace
create_team_workspace() {
    local session_dir="$1"
    
    print_status "🛠️ Creating team workspace..."
    
    # Create workspace directories
    mkdir -p "$session_dir/workspace"
    mkdir -p "$session_dir/workspace/docs"
    mkdir -p "$session_dir/workspace/code"
    mkdir -p "$session_dir/workspace/tests"
    mkdir -p "$session_dir/workspace/configs"
    
    # Create README for workspace
    cat > "$session_dir/workspace/README.md" << EOF
# Team Workspace

This directory contains all files and artifacts created by the team for this session.

## Directory Structure

- **docs/**: Documentation, design documents, and specifications
- **code/**: Code files, prototypes, and implementations
- **tests/**: Test files, test plans, and test results
- **configs/**: Configuration files and deployment scripts

## Team Communication

Use this workspace to:
- Share code and documentation
- Coordinate work between agents
- Track progress and deliverables
- Store temporary files and prototypes

## Guidelines

- All agents should document their work
- Use clear file naming conventions
- Keep the workspace organized
- Update progress in the main task breakdown

EOF
    
    # Create agent-specific directories
    local agents=$(jq -r '.agents[].agent_id' "$session_dir/team_config.json")
    for agent in $agents; do
        mkdir -p "$session_dir/workspace/$agent"
        echo "# @$agent Workspace" > "$session_dir/workspace/$agent/README.md"
        echo "" >> "$session_dir/workspace/$agent/README.md"
        echo "This directory is for @$agent's work and files." >> "$session_dir/workspace/$agent/README.md"
    done
    
    print_success "🛠️ Team workspace created"
}

# Function to list active teams
list_teams() {
    print_status "📋 Active Team Sessions"
    echo "======================="
    
    if [[ ! -d "$TEAM_SESSIONS_DIR" ]]; then
        print_warning "No team sessions found"
        return 0
    fi
    
    local session_count=0
    for session_dir in "$TEAM_SESSIONS_DIR"/session_*; do
        if [[ -d "$session_dir" ]]; then
            local session_id=$(basename "$session_dir" | sed 's/session_//')
            local config_file="$session_dir/team_config.json"
            
            if [[ -f "$config_file" ]]; then
                local task=$(jq -r '.task' "$config_file")
                local team_type=$(jq -r '.team_type' "$config_file")
                local status=$(jq -r '.status' "$config_file")
                local agent_count=$(jq -r '.agents | length' "$config_file")
                
                echo "📋 Session: $session_id"
                echo "   Task: $task"
                echo "   Team: $team_type ($agent_count agents)"
                echo "   Status: $status"
                echo ""
                
                ((session_count++))
            fi
        fi
    done
    
    if [[ $session_count -eq 0 ]]; then
        print_warning "No active team sessions found"
    else
        print_success "Found $session_count active team sessions"
    fi
}

# Function to show team details
show_team_details() {
    local session_id="$1"
    local session_dir="$TEAM_SESSIONS_DIR/session_$session_id"
    
    if [[ ! -d "$session_dir" ]]; then
        print_error "Session $session_id not found"
        return 1
    fi
    
    local config_file="$session_dir/team_config.json"
    if [[ ! -f "$config_file" ]]; then
        print_error "Configuration file not found for session $session_id"
        return 1
    fi
    
    print_status "🤖 Team Details: $session_id"
    echo "=========================="
    
    local task=$(jq -r '.task' "$config_file")
    local team_type=$(jq -r '.team_type' "$config_file")
    local status=$(jq -r '.status' "$config_file")
    local timestamp=$(jq -r '.timestamp' "$config_file")
    
    echo "📋 Task: $task"
    echo "🏷️  Team Type: $team_type"
    echo "📊 Status: $status"
    echo "🕒 Created: $timestamp"
    echo ""
    
    print_status "👥 Team Members:"
    jq -r '.agents[] | "  @\(.agent_id): \(.role) (\(.status))"' "$config_file"
    echo ""
    
    print_status "📁 Workspace: $session_dir/workspace"
    
    if [[ -f "$session_dir/task_breakdown.md" ]]; then
        print_status "📋 Task Breakdown: $session_dir/task_breakdown.md"
    fi
}

# Main command handling
case "${1:-help}" in
    "spawn"|"create")
        if [[ -z "$2" ]]; then
            print_error "Task description required"
            echo "Usage: $0 spawn \"<task description>\" [team_type]"
            exit 1
        fi
        spawn_team "$2" "$3"
        ;;
    "list")
        list_teams
        ;;
    "show"|"details")
        if [[ -z "$2" ]]; then
            print_error "Session ID required"
            echo "Usage: $0 show <session_id>"
            exit 1
        fi
        show_team_details "$2"
        ;;
    "teams")
        echo "Available team types:"
        if [[ -f "$AGENT_DEFINITIONS_FILE" ]]; then
            jq -r '.team_compositions | keys[]' "$AGENT_DEFINITIONS_FILE" | while read -r team_type; do
                echo "  - $team_type"
            done
        else
            echo "  - full_development"
            echo "  - feature_development"
            echo "  - security_audit"
            echo "  - performance_optimization"
            echo "  - compliance_review"
            echo "  - deployment_preparation"
        fi
        ;;
    *)
        echo "GenomeMed Team Spawning System"
        echo "Usage: $0 {spawn|list|show|teams}"
        echo ""
        echo "Commands:"
        echo "  spawn \"<task>\" [team_type]    - Spawn a new team for a task"
        echo "  list                          - List active team sessions"
        echo "  show <session_id>             - Show team details"
        echo "  teams                         - List available team types"
        echo ""
        echo "Team Types:"
        echo "  full_development             - Complete development team"
        echo "  feature_development          - Feature-focused team"
        echo "  security_audit               - Security-focused team"
        echo "  performance_optimization     - Performance-focused team"
        echo "  compliance_review            - Compliance-focused team"
        echo "  deployment_preparation       - Deployment-focused team"
        echo ""
        echo "Examples:"
        echo "  $0 spawn \"Implement user authentication\" feature_development"
        echo "  $0 spawn \"Security audit of payment system\" security_audit"
        echo "  $0 list"
        echo "  $0 show 20250714_143022"
        exit 1
        ;;
esac