# patient-portal

A full-stack application built with Node.js, Express, React, and TypeScript.

## Project Structure

```
patient-portal/
├── backend/           # Node.js + Express API
├── frontend/          # React + TypeScript frontend  
├── shared/            # Shared types and utilities
├── docs/              # Project documentation
└── scripts/           # Build and deployment scripts
```

## Getting Started

### Prerequisites
- Node.js 18+
- PostgreSQL 13+
- npm or yarn

### Installation

1. **Clone and navigate to the project**
   ```bash
   cd patient-portal
   ```

2. **Install backend dependencies**
   ```bash
   cd backend
   npm install
   ```

3. **Install frontend dependencies**
   ```bash
   cd ../frontend
   npm install
   ```

4. **Set up environment variables**
   ```bash
   cd ../backend
   cp .env.example .env
   # Edit .env with your database credentials
   ```

5. **Start development servers**
   ```bash
   # Terminal 1: Backend
   cd backend && npm run dev
   
   # Terminal 2: Frontend  
   cd frontend && npm start
   ```

## Development

### Backend API
- **URL**: http://localhost:5000
- **Health Check**: http://localhost:5000/health
- **API Docs**: http://localhost:5000/api-docs

### Frontend App
- **URL**: http://localhost:3000
- **Hot Reload**: Enabled

### Testing
```bash
# Backend tests
cd backend && npm test

# Frontend tests
cd frontend && npm test
```

### Security Scanning
```bash
# Run security scans
npm run security:scan
```

## Deployment

1. **Build for production**
   ```bash
   cd frontend && npm run build
   cd ../backend && npm run build
   ```

2. **Deploy using provided scripts**
   ```bash
   ./scripts/deploy.sh
   ```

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
