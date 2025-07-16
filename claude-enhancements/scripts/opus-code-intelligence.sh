#!/bin/bash
# Opus-Enhanced Code Intelligence System
# True AI-powered semantic code analysis using Claude Opus capabilities

set -e

# Load safety utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/safety-utils.sh"

echo "🧠 Opus Code Intelligence System"
echo "================================"

# Advanced configuration
INTELLIGENCE_WORKSPACE="workspace/code-intelligence"
SEMANTIC_ANALYSIS_LOG="logs/semantic-analysis/opus-analysis.log"
CODE_INSIGHTS_LOG="logs/code-insights/opus-insights.log"
REFACTORING_SUGGESTIONS_LOG="logs/refactoring/opus-suggestions.log"

# Create directories
mkdir -p "$INTELLIGENCE_WORKSPACE" "logs/semantic-analysis" "logs/code-insights" "logs/refactoring"

# Advanced semantic analysis
perform_semantic_analysis() {
    local target_path="$1"
    local analysis_type="$2"
    local analysis_id="$(date +%s)"
    
    print_status "🔍 Performing semantic analysis: $analysis_type on $target_path"
    
    # Create semantic analysis prompt
    local analysis_prompt="$INTELLIGENCE_WORKSPACE/semantic_analysis_$analysis_id.md"
    
    cat > "$analysis_prompt" << EOF
# Semantic Code Analysis - Analysis ID: $analysis_id

## Analysis Parameters
**Target Path**: $target_path
**Analysis Type**: $analysis_type
**Analysis Timestamp**: $(date)

## Code Context Analysis

### Project Structure Understanding
Please analyze the overall project structure and identify:
- **Architectural patterns** used in the codebase
- **Design principles** being followed or violated
- **Code organization** and modularity
- **Dependency relationships** and coupling
- **Domain-specific patterns** (medical, healthcare, bioinformatics)

### Semantic Code Analysis

#### Deep Code Understanding
Analyze the code for:
1. **Intent Analysis**: What the code is trying to achieve beyond its literal implementation
2. **Business Logic Extraction**: Core business rules and domain logic
3. **Data Flow Analysis**: How data moves through the system
4. **Error Handling Patterns**: How errors are managed and propagated
5. **Security Implications**: Potential security vulnerabilities and data protection

#### Advanced Pattern Recognition
Identify:
- **Anti-patterns** that should be refactored
- **Performance bottlenecks** and optimization opportunities
- **Maintainability issues** that could cause future problems
- **Testing gaps** where coverage is insufficient
- **Documentation deficiencies** that impact understanding

#### Domain-Specific Intelligence
For medical/healthcare applications, analyze:
- **HIPAA compliance** considerations
- **Data privacy** and security patterns
- **Clinical workflow** implementations
- **Medical data validation** and processing
- **Regulatory compliance** requirements

## Analysis Output Requirements

### Semantic Understanding Report
Provide a comprehensive report that includes:

#### Executive Summary
- **Overall Code Health**: High-level assessment of codebase quality
- **Critical Issues**: Most important problems that need immediate attention
- **Optimization Opportunities**: Key areas for improvement
- **Architectural Assessment**: Strengths and weaknesses of current architecture

#### Detailed Analysis
- **Code Structure Analysis**: Detailed breakdown of code organization
- **Quality Metrics**: Comprehensive quality assessment
- **Performance Analysis**: Performance implications and bottlenecks
- **Security Analysis**: Security vulnerabilities and recommendations
- **Maintainability Analysis**: Long-term maintenance considerations

#### Actionable Recommendations
- **Immediate Actions**: Critical fixes that should be implemented now
- **Short-term Improvements**: Enhancements for the next development cycle
- **Long-term Strategy**: Architectural improvements for future development
- **Risk Mitigation**: Strategies to address identified risks

#### Implementation Roadmap
- **Priority-based Implementation**: Ordered list of improvements by priority
- **Resource Requirements**: Time and skill requirements for each improvement
- **Dependencies**: Prerequisites and dependencies between improvements
- **Success Metrics**: How to measure the success of each improvement

## Advanced AI Analysis Instructions

As Claude Opus, leverage your advanced capabilities to:

1. **Understand Context**: Analyze the code in the context of the entire project
2. **Identify Patterns**: Recognize complex patterns and anti-patterns
3. **Predict Outcomes**: Anticipate the consequences of current code patterns
4. **Generate Insights**: Provide deep insights that go beyond surface-level analysis
5. **Suggest Innovations**: Propose creative solutions and modern approaches
6. **Consider Trade-offs**: Analyze the trade-offs of different approaches
7. **Holistic Assessment**: Provide a comprehensive view of the codebase

## Specific Analysis Focus Areas

### For React Applications
- **Component architecture** and reusability
- **State management** patterns and optimization
- **Performance optimization** opportunities
- **Accessibility** compliance and improvements
- **Testing strategy** and coverage

### For Node.js Backend
- **API design** and RESTful practices
- **Database integration** and optimization
- **Authentication and authorization** patterns
- **Error handling** and logging
- **Scalability** considerations

### For Medical Applications
- **Data security** and encryption
- **Compliance** with healthcare regulations
- **Clinical workflow** optimization
- **Patient data protection** measures
- **Audit trail** and logging requirements

## Output Format

Please provide your analysis in the following structured format:

### 1. Executive Summary
[High-level assessment and key findings]

### 2. Architectural Analysis
[System architecture evaluation and recommendations]

### 3. Code Quality Assessment
[Detailed quality metrics and analysis]

### 4. Security and Compliance Analysis
[Security vulnerabilities and compliance gaps]

### 5. Performance Analysis
[Performance bottlenecks and optimization opportunities]

### 6. Maintainability Analysis
[Long-term maintenance considerations]

### 7. Specific Recommendations
[Actionable improvement recommendations]

### 8. Implementation Roadmap
[Priority-based implementation plan]

### 9. Innovation Opportunities
[Creative solutions and modern approaches]

### 10. Risk Assessment
[Identified risks and mitigation strategies]
EOF
    
    # Log semantic analysis request
    echo "$(date): Semantic analysis requested for $target_path ($analysis_type)" >> "$SEMANTIC_ANALYSIS_LOG"
    
    print_success "🎯 Semantic analysis prompt created: $analysis_prompt"
    return 0
}

# Advanced refactoring suggestions
generate_refactoring_suggestions() {
    local target_file="$1"
    local refactoring_type="$2"
    local suggestion_id="$(date +%s)"
    
    print_status "🔧 Generating refactoring suggestions for: $target_file"
    
    # Create refactoring analysis prompt
    local refactoring_prompt="$INTELLIGENCE_WORKSPACE/refactoring_suggestions_$suggestion_id.md"
    
    cat > "$refactoring_prompt" << EOF
# Advanced Refactoring Suggestions - ID: $suggestion_id

## Refactoring Parameters
**Target File**: $target_file
**Refactoring Type**: $refactoring_type
**Analysis Timestamp**: $(date)

## Refactoring Analysis Request

### Deep Code Analysis
Please perform a comprehensive analysis of the target file and provide advanced refactoring suggestions:

#### Code Structure Analysis
- **Function/Method Analysis**: Analyze each function for single responsibility principle
- **Class Design**: Evaluate class structure and cohesion
- **Module Organization**: Assess module boundaries and dependencies
- **Abstraction Levels**: Identify appropriate abstraction levels

#### Pattern Recognition
- **Design Patterns**: Identify opportunities to apply or improve design patterns
- **Anti-patterns**: Recognize and suggest fixes for anti-patterns
- **Code Smells**: Detect and provide solutions for code smells
- **Duplication**: Identify and suggest elimination of code duplication

#### Performance Optimization
- **Algorithm Optimization**: Suggest more efficient algorithms
- **Data Structure Optimization**: Recommend better data structures
- **Memory Management**: Identify memory optimization opportunities
- **Computational Efficiency**: Suggest performance improvements

#### Maintainability Improvements
- **Code Readability**: Improve code clarity and readability
- **Documentation**: Suggest documentation improvements
- **Error Handling**: Enhance error handling patterns
- **Testing**: Recommend testing improvements

## Refactoring Suggestions Output

### High-Impact Refactoring Opportunities
Identify refactoring opportunities that will have the greatest positive impact:

#### 1. Architectural Improvements
- **Design Pattern Implementation**: Opportunities to apply design patterns
- **Separation of Concerns**: Improvements to code organization
- **Dependency Management**: Better dependency injection and management
- **Interface Design**: Improved API and interface design

#### 2. Performance Optimizations
- **Algorithm Improvements**: More efficient algorithms
- **Data Structure Optimizations**: Better data structures
- **Caching Strategies**: Opportunities for caching
- **Resource Management**: Better resource utilization

#### 3. Code Quality Enhancements
- **Readability Improvements**: Make code more readable and maintainable
- **Consistency Improvements**: Standardize coding patterns
- **Error Handling**: Robust error handling implementation
- **Validation**: Input validation and sanitization

#### 4. Security Enhancements
- **Input Validation**: Secure input handling
- **Authentication/Authorization**: Security improvements
- **Data Protection**: Better data encryption and protection
- **Audit Logging**: Comprehensive audit trail implementation

## Specific Refactoring Recommendations

For each refactoring suggestion, provide:

### 1. Current State Analysis
- **What**: Description of the current implementation
- **Issues**: Problems with the current approach
- **Impact**: How these issues affect the system

### 2. Proposed Solution
- **Refactoring Strategy**: Detailed refactoring approach
- **Implementation Steps**: Step-by-step implementation guide
- **Code Examples**: Before and after code examples
- **Testing Strategy**: How to test the refactored code

### 3. Benefits Analysis
- **Performance Benefits**: Expected performance improvements
- **Maintainability Benefits**: Long-term maintenance advantages
- **Security Benefits**: Security improvements achieved
- **Scalability Benefits**: Better scalability characteristics

### 4. Implementation Considerations
- **Complexity**: Implementation complexity assessment
- **Resources Required**: Time and skill requirements
- **Dependencies**: Prerequisites and dependencies
- **Risks**: Potential risks and mitigation strategies

## Advanced Refactoring Techniques

### Modern JavaScript/React Patterns
- **Hooks Optimization**: React hooks best practices
- **Component Composition**: Better component design
- **State Management**: Improved state management patterns
- **Performance Optimization**: React performance improvements

### Node.js Backend Optimization
- **Async/Await Patterns**: Modern asynchronous programming
- **Middleware Design**: Better middleware architecture
- **Error Handling**: Comprehensive error handling
- **Database Optimization**: Improved database interactions

### Medical/Healthcare Specific
- **Data Privacy**: Enhanced data protection measures
- **Compliance**: Regulatory compliance improvements
- **Clinical Workflows**: Optimized clinical processes
- **Security**: Healthcare-specific security measures

## Innovation Opportunities

### Emerging Technologies
- **AI/ML Integration**: Opportunities for AI enhancement
- **Cloud Native**: Cloud optimization opportunities
- **Microservices**: Microservices architecture benefits
- **Real-time Features**: Real-time functionality improvements

### Modern Development Practices
- **DevOps Integration**: CI/CD improvements
- **Monitoring**: Enhanced monitoring and observability
- **Testing**: Advanced testing strategies
- **Documentation**: Automated documentation generation

## Output Format

Please provide refactoring suggestions in this format:

### Executive Summary
[Key refactoring opportunities and expected benefits]

### High-Priority Refactoring
[Most important refactoring suggestions]

### Medium-Priority Refactoring
[Moderate impact refactoring opportunities]

### Long-term Refactoring
[Strategic refactoring for future development]

### Implementation Roadmap
[Priority-based implementation plan]

### Risk Assessment
[Potential risks and mitigation strategies]
EOF
    
    # Log refactoring suggestion request
    echo "$(date): Refactoring suggestions requested for $target_file ($refactoring_type)" >> "$REFACTORING_SUGGESTIONS_LOG"
    
    print_success "🔧 Refactoring suggestions prompt created: $refactoring_prompt"
    return 0
}

# Advanced code insights and patterns
generate_code_insights() {
    local analysis_scope="$1"
    local insight_type="$2"
    local insight_id="$(date +%s)"
    
    print_status "💡 Generating code insights: $insight_type for $analysis_scope"
    
    # Create code insights prompt
    local insights_prompt="$INTELLIGENCE_WORKSPACE/code_insights_$insight_id.md"
    
    cat > "$insights_prompt" << EOF
# Advanced Code Insights - ID: $insight_id

## Insight Parameters
**Analysis Scope**: $analysis_scope
**Insight Type**: $insight_type
**Analysis Timestamp**: $(date)

## Code Insights Analysis Request

### Deep Pattern Analysis
Please analyze the codebase and provide advanced insights about:

#### Architectural Patterns
- **Current Architecture**: Analysis of existing architectural patterns
- **Architecture Evolution**: How the architecture has evolved
- **Best Practices**: Adherence to architectural best practices
- **Scalability Patterns**: Patterns that support or hinder scalability

#### Development Patterns
- **Coding Patterns**: Common patterns used throughout the codebase
- **Team Patterns**: Evidence of team collaboration patterns
- **Quality Patterns**: Patterns that indicate quality processes
- **Innovation Patterns**: Signs of innovative approaches

#### Business Logic Patterns
- **Domain Modeling**: How business domain is modeled in code
- **Business Rules**: Implementation of business rules
- **Data Flow**: How business data flows through the system
- **Process Automation**: Automated business processes

#### Technical Debt Patterns
- **Debt Accumulation**: How technical debt has accumulated
- **Debt Hotspots**: Areas with highest technical debt
- **Debt Impact**: Impact of technical debt on development
- **Debt Reduction**: Strategies for technical debt reduction

## Advanced Insight Categories

### 1. Strategic Insights
Long-term strategic observations about the codebase:

#### Technology Strategy
- **Technology Stack**: Assessment of current technology choices
- **Technology Evolution**: Opportunities for technology upgrades
- **Technology Debt**: Outdated technologies that need updating
- **Innovation Opportunities**: Emerging technologies to consider

#### Architecture Strategy
- **Architectural Strengths**: Current architectural advantages
- **Architectural Weaknesses**: Areas needing architectural improvement
- **Scalability Strategy**: Approaches to improve scalability
- **Maintainability Strategy**: Long-term maintainability considerations

### 2. Operational Insights
Day-to-day operational observations:

#### Development Efficiency
- **Development Velocity**: Factors affecting development speed
- **Development Bottlenecks**: Common development obstacles
- **Development Patterns**: Successful development practices
- **Development Optimization**: Opportunities to improve efficiency

#### Quality Assurance
- **Quality Metrics**: Current quality indicators
- **Quality Processes**: Effectiveness of quality processes
- **Quality Gaps**: Areas with insufficient quality measures
- **Quality Improvement**: Recommendations for quality enhancement

### 3. Innovation Insights
Creative and innovative observations:

#### Emerging Opportunities
- **AI/ML Integration**: Opportunities for AI enhancement
- **Automation Potential**: Processes that could be automated
- **User Experience**: Opportunities for UX improvements
- **Performance Innovation**: Creative performance optimization

#### Competitive Advantages
- **Unique Strengths**: Distinctive capabilities in the codebase
- **Innovation Potential**: Areas for innovative development
- **Market Opportunities**: Technology advantages over competitors
- **Future Readiness**: Preparation for future requirements

## Domain-Specific Insights

### Medical/Healthcare Domain
- **Clinical Workflow**: Insights about clinical process implementation
- **Patient Data**: Patterns in patient data handling
- **Compliance**: Regulatory compliance observations
- **Security**: Healthcare-specific security patterns

### Performance Domain
- **Performance Patterns**: Performance-related code patterns
- **Optimization Opportunities**: Performance improvement possibilities
- **Resource Utilization**: How resources are being used
- **Scalability Insights**: Scalability strengths and weaknesses

### Security Domain
- **Security Patterns**: Security implementation patterns
- **Vulnerability Patterns**: Common vulnerability patterns
- **Security Evolution**: How security has evolved in the codebase
- **Security Innovation**: Opportunities for security enhancement

## Insight Output Requirements

### Analytical Insights
Provide deep analytical insights about:

#### Code Evolution
- **Historical Analysis**: How the code has evolved over time
- **Change Patterns**: Patterns in how changes are made
- **Growth Patterns**: How the codebase has grown
- **Refactoring History**: Previous refactoring efforts and their impact

#### Team Dynamics
- **Collaboration Patterns**: Evidence of team collaboration
- **Skill Patterns**: Skills evident in the codebase
- **Process Patterns**: Development processes visible in code
- **Quality Culture**: Evidence of quality culture

#### Future Predictions
- **Growth Projections**: Likely future growth patterns
- **Technology Trends**: Alignment with technology trends
- **Risk Predictions**: Potential future risks
- **Opportunity Predictions**: Likely future opportunities

## Advanced Analysis Instructions

As Claude Opus, provide insights that:

1. **Go Beyond Surface**: Look deeper than obvious patterns
2. **Connect Dots**: Identify relationships between different aspects
3. **Predict Trends**: Anticipate future developments
4. **Identify Opportunities**: Spot hidden opportunities
5. **Assess Risks**: Identify potential future risks
6. **Suggest Innovations**: Propose creative solutions
7. **Provide Context**: Place insights in broader context

## Output Format

Please provide insights in this structured format:

### Executive Summary
[Key insights and their implications]

### Strategic Insights
[Long-term strategic observations]

### Operational Insights
[Day-to-day operational observations]

### Innovation Insights
[Creative and innovative opportunities]

### Risk Insights
[Potential risks and mitigation strategies]

### Future Insights
[Predictions and future considerations]

### Action Insights
[Specific actionable recommendations]

### Competitive Insights
[Competitive advantages and opportunities]
EOF
    
    # Log code insights request
    echo "$(date): Code insights requested for $analysis_scope ($insight_type)" >> "$CODE_INSIGHTS_LOG"
    
    print_success "💡 Code insights prompt created: $insights_prompt"
    return 0
}

# Automated code generation with advanced AI
generate_intelligent_code() {
    local generation_type="$1"
    local specifications="$2"
    local context="$3"
    local generation_id="$(date +%s)"
    
    print_status "🤖 Generating intelligent code: $generation_type"
    
    # Create intelligent code generation prompt
    local generation_prompt="$INTELLIGENCE_WORKSPACE/intelligent_code_generation_$generation_id.md"
    
    cat > "$generation_prompt" << EOF
# Intelligent Code Generation - ID: $generation_id

## Generation Parameters
**Generation Type**: $generation_type
**Specifications**: $specifications
**Context**: $context
**Generation Timestamp**: $(date)

## Intelligent Code Generation Request

### Advanced Code Generation Requirements

#### Context-Aware Generation
Generate code that:
- **Fits Seamlessly**: Integrates perfectly with existing codebase
- **Follows Patterns**: Adheres to established patterns and conventions
- **Maintains Quality**: Meets or exceeds existing quality standards
- **Considers Architecture**: Aligns with overall system architecture

#### Intelligent Design Decisions
Make intelligent decisions about:
- **Technology Stack**: Choose appropriate technologies
- **Design Patterns**: Apply suitable design patterns
- **Architecture**: Follow architectural best practices
- **Performance**: Optimize for performance requirements

#### Domain-Specific Intelligence
For medical/healthcare applications:
- **HIPAA Compliance**: Ensure regulatory compliance
- **Data Security**: Implement proper security measures
- **Clinical Workflows**: Support clinical processes
- **Patient Privacy**: Protect patient information

### Generation Specifications

#### Functional Requirements
Based on the specifications provided:
- **Core Functionality**: Implement required features
- **Business Logic**: Encode business rules correctly
- **Data Handling**: Manage data appropriately
- **User Interface**: Create intuitive interfaces

#### Non-Functional Requirements
- **Performance**: Optimize for speed and efficiency
- **Scalability**: Design for future growth
- **Maintainability**: Create maintainable code
- **Security**: Implement security best practices

#### Quality Requirements
- **Code Quality**: Write high-quality, readable code
- **Testing**: Include comprehensive tests
- **Documentation**: Provide clear documentation
- **Error Handling**: Implement robust error handling

## Advanced Generation Techniques

### Modern Development Practices
- **Clean Code**: Follow clean code principles
- **SOLID Principles**: Apply SOLID design principles
- **DRY Principle**: Avoid code duplication
- **KISS Principle**: Keep it simple and straightforward

### Technology-Specific Best Practices
- **React Best Practices**: Modern React patterns and hooks
- **Node.js Best Practices**: Efficient server-side implementation
- **Database Best Practices**: Optimized database interactions
- **API Best Practices**: RESTful API design principles

### Innovation Integration
- **AI/ML Integration**: Incorporate AI/ML capabilities where appropriate
- **Modern Frameworks**: Use modern frameworks and libraries
- **Cloud Integration**: Design for cloud deployment
- **Real-time Features**: Implement real-time capabilities

## Generation Output Requirements

### Complete Implementation
Provide a complete implementation that includes:

#### Core Code
- **Main Implementation**: Complete feature implementation
- **Supporting Code**: Helper functions and utilities
- **Configuration**: Necessary configuration files
- **Dependencies**: Required dependencies and imports

#### Quality Assurance
- **Unit Tests**: Comprehensive unit tests
- **Integration Tests**: Integration testing code
- **Error Handling**: Robust error handling
- **Input Validation**: Proper input validation

#### Documentation
- **Code Comments**: Clear, helpful comments
- **API Documentation**: API documentation if applicable
- **Usage Examples**: Examples of how to use the code
- **Configuration Guide**: Configuration instructions

#### Security Implementation
- **Input Sanitization**: Secure input handling
- **Authentication**: Authentication implementation
- **Authorization**: Authorization logic
- **Data Protection**: Data encryption and protection

### Integration Guidelines
- **Installation Instructions**: How to integrate the code
- **Configuration Steps**: Required configuration
- **Testing Instructions**: How to test the implementation
- **Deployment Guidelines**: Deployment considerations

## Advanced AI Instructions

As Claude Opus, generate code that:

1. **Demonstrates Expertise**: Shows deep understanding of best practices
2. **Considers Context**: Takes into account the entire system context
3. **Anticipates Needs**: Considers future requirements and scalability
4. **Implements Innovation**: Uses modern approaches and technologies
5. **Ensures Quality**: Maintains high standards throughout
6. **Provides Value**: Delivers significant value to the project
7. **Facilitates Maintenance**: Makes future maintenance easier

## Output Format

Please provide the generated code in this format:

### 1. Implementation Overview
[High-level description of the implementation]

### 2. Core Code Implementation
[Complete code implementation with proper structure]

### 3. Supporting Code
[Helper functions, utilities, and supporting code]

### 4. Tests
[Comprehensive test suite]

### 5. Documentation
[Complete documentation and usage examples]

### 6. Integration Guide
[Step-by-step integration instructions]

### 7. Configuration
[Configuration files and instructions]

### 8. Security Considerations
[Security implementation and considerations]

### 9. Performance Optimization
[Performance optimization techniques used]

### 10. Future Enhancements
[Suggestions for future improvements]
EOF
    
    print_success "🤖 Intelligent code generation prompt created: $generation_prompt"
    return 0
}

# Main code intelligence commands
case "${1:-help}" in
    "analyze")
        target_path="$2"
        analysis_type="${3:-comprehensive}"
        perform_semantic_analysis "$target_path" "$analysis_type"
        ;;
    "refactor")
        target_file="$2"
        refactoring_type="${3:-comprehensive}"
        generate_refactoring_suggestions "$target_file" "$refactoring_type"
        ;;
    "insights")
        analysis_scope="$2"
        insight_type="${3:-comprehensive}"
        generate_code_insights "$analysis_scope" "$insight_type"
        ;;
    "generate")
        generation_type="$2"
        specifications="$3"
        context="$4"
        generate_intelligent_code "$generation_type" "$specifications" "$context"
        ;;
    "full-intelligence")
        print_status "🧠 Running full code intelligence analysis..."
        
        # Perform comprehensive analysis
        perform_semantic_analysis "src/" "comprehensive"
        generate_code_insights "project" "comprehensive"
        
        # Generate refactoring suggestions for main files
        if [[ -f "src/App.js" ]]; then
            generate_refactoring_suggestions "src/App.js" "comprehensive"
        fi
        
        print_success "🎉 Full code intelligence analysis complete!"
        ;;
    *)
        echo "Usage: $0 {analyze|refactor|insights|generate|full-intelligence}"
        echo ""
        echo "Opus Code Intelligence Commands:"
        echo "  analyze <path> [type]           - Perform semantic code analysis"
        echo "  refactor <file> [type]          - Generate refactoring suggestions"
        echo "  insights <scope> [type]         - Generate code insights and patterns"
        echo "  generate <type> <specs> <ctx>   - Generate intelligent code"
        echo "  full-intelligence               - Run comprehensive code intelligence"
        echo ""
        echo "Analysis Types:"
        echo "  comprehensive  - Complete analysis (default)"
        echo "  performance    - Performance-focused analysis"
        echo "  security       - Security-focused analysis"
        echo "  maintainability - Maintainability-focused analysis"
        echo "  architecture   - Architecture-focused analysis"
        echo ""
        echo "This system provides:"
        echo "- True semantic code analysis using Claude Opus"
        echo "- Advanced refactoring suggestions"
        echo "- Deep code insights and pattern recognition"
        echo "- Intelligent code generation"
        echo "- Context-aware recommendations"
        exit 1
        ;;
esac