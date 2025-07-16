#!/bin/bash
# Code Generator - Creates boilerplate code from templates and specifications
# Generates full-stack applications with medical domain expertise

set -e

# Load safety utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/safety-utils.sh"

echo "🔧 GenomeMed Code Generator"
echo "=========================="

# Configuration
TEMPLATES_DIR="templates"
OUTPUT_DIR="generated"
LOG_DIR="logs/code-generation"

# Create directories
mkdir -p "$TEMPLATES_DIR"
mkdir -p "$OUTPUT_DIR"
mkdir -p "$LOG_DIR"

# Function to generate full-stack project
generate_fullstack_project() {
    local project_name="$1"
    local project_type="${2:-node-react}"
    local domain="${3:-medical}"
    
    print_status "🏗️ Generating full-stack project: $project_name"
    print_status "📦 Project type: $project_type"
    print_status "🏥 Domain: $domain"
    
    local project_dir="$OUTPUT_DIR/$project_name"
    
    # Safety check
    if [[ -d "$project_dir" ]]; then
        print_warning "Project directory already exists: $project_dir"
        read -p "Overwrite? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_status "Operation cancelled"
            return 1
        fi
        rm -rf "$project_dir"
    fi
    
    mkdir -p "$project_dir"
    
    case "$project_type" in
        "node-react")
            generate_node_react_project "$project_dir" "$project_name" "$domain"
            ;;
        "python-django")
            generate_python_django_project "$project_dir" "$project_name" "$domain"
            ;;
        "java-spring")
            generate_java_spring_project "$project_dir" "$project_name" "$domain"
            ;;
        *)
            print_error "Unknown project type: $project_type"
            return 1
            ;;
    esac
    
    print_success "🎉 Full-stack project generated: $project_dir"
    print_status "📋 Next steps:"
    echo "  1. cd $project_dir"
    echo "  2. Read README.md for setup instructions"
    echo "  3. Run setup scripts"
    echo "  4. Start development"
}

# Function to generate Node.js + React project
generate_node_react_project() {
    local project_dir="$1"
    local project_name="$2"
    local domain="$3"
    
    print_status "📦 Creating Node.js + React project structure..."
    
    # Create project structure
    mkdir -p "$project_dir"/{backend,frontend,shared,docs,scripts}
    mkdir -p "$project_dir/backend"/{src,tests,config}
    mkdir -p "$project_dir/backend/src"/{controllers,models,routes,middleware,services,utils}
    mkdir -p "$project_dir/frontend"/{src,public,tests}
    mkdir -p "$project_dir/frontend/src"/{components,pages,hooks,services,utils,types,styles}
    
    # Generate backend package.json
    cat > "$project_dir/backend/package.json" << EOF
{
  "name": "${project_name}-backend",
  "version": "1.0.0",
  "description": "Backend API for $project_name",
  "main": "src/app.js",
  "scripts": {
    "start": "node src/app.js",
    "dev": "nodemon src/app.js",
    "test": "jest",
    "test:watch": "jest --watch",
    "lint": "eslint src/",
    "security:scan": "../scripts/security-scanner.sh"
  },
  "dependencies": {
    "express": "^4.18.2",
    "cors": "^2.8.5",
    "helmet": "^6.1.5",
    "bcryptjs": "^2.4.3",
    "jsonwebtoken": "^9.0.0",
    "joi": "^17.9.2",
    "pg": "^8.11.0",
    "dotenv": "^16.1.4",
    "winston": "^3.9.0"
  },
  "devDependencies": {
    "nodemon": "^2.0.22",
    "jest": "^29.5.0",
    "supertest": "^6.3.3",
    "eslint": "^8.42.0"
  }
}
EOF

    # Generate frontend package.json
    cat > "$project_dir/frontend/package.json" << EOF
{
  "name": "${project_name}-frontend",
  "version": "1.0.0",
  "private": true,
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.11.2",
    "axios": "^1.4.0",
    "tailwindcss": "^3.3.2",
    "@tailwindcss/forms": "^0.5.3",
    "react-hook-form": "^7.44.3",
    "react-query": "^3.39.3"
  },
  "scripts": {
    "start": "react-scripts start",
    "build": "react-scripts build",
    "test": "react-scripts test",
    "eject": "react-scripts eject",
    "lint": "eslint src/",
    "security:scan": "../scripts/security-scanner.sh"
  },
  "devDependencies": {
    "react-scripts": "5.0.1",
    "@types/react": "^18.2.8",
    "@types/react-dom": "^18.2.4",
    "typescript": "^5.1.3"
  },
  "browserslist": {
    "production": [
      ">0.2%",
      "not dead",
      "not op_mini all"
    ],
    "development": [
      "last 1 chrome version",
      "last 1 firefox version",
      "last 1 safari version"
    ]
  }
}
EOF

    # Generate Express backend
    cat > "$project_dir/backend/src/app.js" << 'EOF'
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const winston = require('winston');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 5000;

// Security middleware
app.use(helmet());
app.use(cors({
  origin: process.env.FRONTEND_URL || 'http://localhost:3000',
  credentials: true
}));

// Body parsing middleware
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Logging
const logger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.errors({ stack: true }),
    winston.format.json()
  ),
  transports: [
    new winston.transports.File({ filename: 'logs/error.log', level: 'error' }),
    new winston.transports.File({ filename: 'logs/combined.log' })
  ]
});

if (process.env.NODE_ENV !== 'production') {
  logger.add(new winston.transports.Console({
    format: winston.format.simple()
  }));
}

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ 
    status: 'healthy', 
    timestamp: new Date().toISOString(),
    version: '1.0.0'
  });
});

// API routes
app.use('/api/auth', require('./routes/auth'));
app.use('/api/users', require('./routes/users'));

// Error handling middleware
app.use((err, req, res, next) => {
  logger.error(err.stack);
  res.status(500).json({ 
    error: 'Something went wrong!',
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack })
  });
});

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({ error: 'Route not found' });
});

app.listen(PORT, () => {
  logger.info(`Server running on port ${PORT}`);
});

module.exports = app;
EOF

    # Generate authentication routes
    cat > "$project_dir/backend/src/routes/auth.js" << 'EOF'
const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const Joi = require('joi');
const router = express.Router();

// Validation schemas
const registerSchema = Joi.object({
  email: Joi.string().email().required(),
  password: Joi.string().min(8).required(),
  firstName: Joi.string().min(2).required(),
  lastName: Joi.string().min(2).required()
});

const loginSchema = Joi.object({
  email: Joi.string().email().required(),
  password: Joi.string().required()
});

// Register endpoint
router.post('/register', async (req, res) => {
  try {
    const { error, value } = registerSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { email, password, firstName, lastName } = value;
    
    // Hash password
    const saltRounds = 12;
    const hashedPassword = await bcrypt.hash(password, saltRounds);
    
    // TODO: Save user to database
    // const user = await User.create({ email, password: hashedPassword, firstName, lastName });
    
    res.status(201).json({ 
      message: 'User registered successfully',
      user: { email, firstName, lastName }
    });
  } catch (error) {
    res.status(500).json({ error: 'Registration failed' });
  }
});

// Login endpoint
router.post('/login', async (req, res) => {
  try {
    const { error, value } = loginSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { email, password } = value;
    
    // TODO: Verify user credentials with database
    // const user = await User.findByEmail(email);
    // const isValid = await bcrypt.compare(password, user.password);
    
    // For demo purposes
    const token = jwt.sign(
      { userId: 1, email },
      process.env.JWT_SECRET || 'your-secret-key',
      { expiresIn: '24h' }
    );
    
    res.json({ 
      message: 'Login successful',
      token,
      user: { email }
    });
  } catch (error) {
    res.status(500).json({ error: 'Login failed' });
  }
});

module.exports = router;
EOF

    # Generate React App component
    cat > "$project_dir/frontend/src/App.tsx" << 'EOF'
import React from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from 'react-query';
import './App.css';

// Components
import Navbar from './components/Navbar';
import Home from './pages/Home';
import Login from './pages/Login';
import Register from './pages/Register';
import Dashboard from './pages/Dashboard';

const queryClient = new QueryClient();

function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <Router>
        <div className="App">
          <Navbar />
          <main className="container mx-auto px-4 py-8">
            <Routes>
              <Route path="/" element={<Home />} />
              <Route path="/login" element={<Login />} />
              <Route path="/register" element={<Register />} />
              <Route path="/dashboard" element={<Dashboard />} />
            </Routes>
          </main>
        </div>
      </Router>
    </QueryClientProvider>
  );
}

export default App;
EOF

    # Generate domain-specific content based on type
    if [[ "$domain" == "medical" ]]; then
        generate_medical_content "$project_dir" "$project_name"
    fi
    
    # Generate project README
    cat > "$project_dir/README.md" << EOF
# $project_name

A full-stack application built with Node.js, Express, React, and TypeScript.

## Project Structure

\`\`\`
$project_name/
├── backend/           # Node.js + Express API
├── frontend/          # React + TypeScript frontend  
├── shared/            # Shared types and utilities
├── docs/              # Project documentation
└── scripts/           # Build and deployment scripts
\`\`\`

## Getting Started

### Prerequisites
- Node.js 18+
- PostgreSQL 13+
- npm or yarn

### Installation

1. **Clone and navigate to the project**
   \`\`\`bash
   cd $project_name
   \`\`\`

2. **Install backend dependencies**
   \`\`\`bash
   cd backend
   npm install
   \`\`\`

3. **Install frontend dependencies**
   \`\`\`bash
   cd ../frontend
   npm install
   \`\`\`

4. **Set up environment variables**
   \`\`\`bash
   cd ../backend
   cp .env.example .env
   # Edit .env with your database credentials
   \`\`\`

5. **Start development servers**
   \`\`\`bash
   # Terminal 1: Backend
   cd backend && npm run dev
   
   # Terminal 2: Frontend  
   cd frontend && npm start
   \`\`\`

## Development

### Backend API
- **URL**: http://localhost:5000
- **Health Check**: http://localhost:5000/health
- **API Docs**: http://localhost:5000/api-docs

### Frontend App
- **URL**: http://localhost:3000
- **Hot Reload**: Enabled

### Testing
\`\`\`bash
# Backend tests
cd backend && npm test

# Frontend tests
cd frontend && npm test
\`\`\`

### Security Scanning
\`\`\`bash
# Run security scans
npm run security:scan
\`\`\`

## Deployment

1. **Build for production**
   \`\`\`bash
   cd frontend && npm run build
   cd ../backend && npm run build
   \`\`\`

2. **Deploy using provided scripts**
   \`\`\`bash
   ./scripts/deploy.sh
   \`\`\`

## Technology Stack

### Backend
- **Runtime**: Node.js
- **Framework**: Express.js
- **Database**: PostgreSQL
- **Authentication**: JWT
- **Validation**: Joi
- **Security**: Helmet, CORS
- **Logging**: Winston

### Frontend
- **Framework**: React 18
- **Language**: TypeScript
- **Styling**: Tailwind CSS
- **Routing**: React Router
- **State Management**: React Query
- **Forms**: React Hook Form
- **HTTP Client**: Axios

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Run security scans
6. Submit a pull request

## License

MIT License
EOF

    # Generate environment file template
    cat > "$project_dir/backend/.env.example" << EOF
# Server Configuration
NODE_ENV=development
PORT=5000
FRONTEND_URL=http://localhost:3000

# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_NAME=${project_name}_dev
DB_USER=your_username
DB_PASS=your_password

# Authentication
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production

# Security
BCRYPT_ROUNDS=12

# Logging
LOG_LEVEL=info
EOF

    print_success "✅ Node.js + React project structure created"
}

# Function to generate medical domain content
generate_medical_content() {
    local project_dir="$1"
    local project_name="$2"
    
    print_status "🏥 Adding medical domain content..."
    
    # Add medical-specific components
    cat > "$project_dir/frontend/src/components/PatientCard.tsx" << 'EOF'
import React from 'react';

interface Patient {
  id: string;
  firstName: string;
  lastName: string;
  dateOfBirth: string;
  mrn: string; // Medical Record Number
}

interface PatientCardProps {
  patient: Patient;
  onSelect?: (patient: Patient) => void;
}

const PatientCard: React.FC<PatientCardProps> = ({ patient, onSelect }) => {
  return (
    <div 
      className="bg-white rounded-lg shadow-md p-6 hover:shadow-lg transition-shadow cursor-pointer"
      onClick={() => onSelect?.(patient)}
    >
      <div className="flex justify-between items-start">
        <div>
          <h3 className="text-lg font-semibold text-gray-900">
            {patient.firstName} {patient.lastName}
          </h3>
          <p className="text-sm text-gray-600">MRN: {patient.mrn}</p>
          <p className="text-sm text-gray-600">DOB: {patient.dateOfBirth}</p>
        </div>
        <div className="flex space-x-2">
          <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
            Active
          </span>
        </div>
      </div>
    </div>
  );
};

export default PatientCard;
EOF

    # Add HIPAA compliance utilities
    cat > "$project_dir/backend/src/utils/hipaa.js" << 'EOF'
/**
 * HIPAA Compliance Utilities
 * Provides functions for handling Protected Health Information (PHI)
 */

const crypto = require('crypto');

class HIPAAUtils {
  /**
   * Encrypt PHI data using AES-256
   */
  static encryptPHI(data, key) {
    const algorithm = 'aes-256-gcm';
    const iv = crypto.randomBytes(16);
    const cipher = crypto.createCipher(algorithm, key, iv);
    
    let encrypted = cipher.update(JSON.stringify(data), 'utf8', 'hex');
    encrypted += cipher.final('hex');
    
    const authTag = cipher.getAuthTag();
    
    return {
      encrypted,
      iv: iv.toString('hex'),
      authTag: authTag.toString('hex')
    };
  }

  /**
   * Decrypt PHI data
   */
  static decryptPHI(encryptedData, key) {
    const algorithm = 'aes-256-gcm';
    const decipher = crypto.createDecipher(
      algorithm, 
      key, 
      Buffer.from(encryptedData.iv, 'hex')
    );
    
    decipher.setAuthTag(Buffer.from(encryptedData.authTag, 'hex'));
    
    let decrypted = decipher.update(encryptedData.encrypted, 'hex', 'utf8');
    decrypted += decipher.final('utf8');
    
    return JSON.parse(decrypted);
  }

  /**
   * Audit log for PHI access
   */
  static logPHIAccess(userId, patientId, action, ipAddress) {
    const auditEntry = {
      timestamp: new Date().toISOString(),
      userId,
      patientId,
      action,
      ipAddress,
      id: crypto.randomUUID()
    };
    
    // TODO: Store in secure audit database
    console.log('PHI Access Audit:', auditEntry);
    
    return auditEntry;
  }

  /**
   * Validate user permissions for PHI access
   */
  static validatePHIAccess(user, patientId, requestedAction) {
    // TODO: Implement role-based access control
    const allowedRoles = ['physician', 'nurse', 'admin'];
    
    if (!allowedRoles.includes(user.role)) {
      throw new Error('Insufficient permissions to access PHI');
    }
    
    return true;
  }
}

module.exports = HIPAAUtils;
EOF

    print_success "✅ Medical domain content added"
}

# Main command handling
case "${1:-help}" in
    "fullstack"|"generate")
        if [[ -z "$2" ]]; then
            print_error "Project name required"
            echo "Usage: $0 fullstack <project_name> [project_type] [domain]"
            exit 1
        fi
        generate_fullstack_project "$2" "$3" "$4"
        ;;
    "templates")
        print_status "📝 Available templates:"
        echo "  - node-react: Node.js + React + TypeScript"
        echo "  - python-django: Python + Django + React"
        echo "  - java-spring: Java + Spring Boot + React"
        echo ""
        echo "Domains:"
        echo "  - medical: Healthcare/medical applications"
        echo "  - finance: Financial applications"
        echo "  - ecommerce: E-commerce applications"
        echo "  - general: General purpose applications"
        ;;
    *)
        echo "GenomeMed Code Generator"
        echo "Usage: $0 {fullstack|templates}"
        echo ""
        echo "Commands:"
        echo "  fullstack <name> [type] [domain]  - Generate full-stack project"
        echo "  templates                         - List available templates"
        echo ""
        echo "Examples:"
        echo "  $0 fullstack patient-portal node-react medical"
        echo "  $0 fullstack inventory-system python-django general"
        echo "  $0 templates"
        exit 1
        ;;
esac