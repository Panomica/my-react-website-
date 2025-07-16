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

