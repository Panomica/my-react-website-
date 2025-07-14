#!/bin/bash
# Deploy Preparation Script
# Prepares the application for deployment

set -e

echo "🚀 Preparing GenomeMed for Deployment..."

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

# Check if we're in the right directory
if [ ! -f "package.json" ]; then
    print_error "package.json not found. Please run this script from the project root."
    exit 1
fi

# 1. Run quality checks first
print_status "Running quality checks..."
if ./scripts/quality-check.sh; then
    print_success "Quality checks passed"
else
    print_error "Quality checks failed. Please fix issues before deployment."
    exit 1
fi

# 2. Update dependencies
print_status "Checking for dependency updates..."
npm audit fix --production
print_success "Dependencies updated"

# 3. Clean previous builds
print_status "Cleaning previous builds..."
rm -rf build/
print_success "Previous builds cleaned"

# 4. Create production build
print_status "Creating production build..."
npm run build
print_success "Production build created"

# 5. Analyze bundle size
print_status "Analyzing bundle size..."
if [ -d "build/static/js" ]; then
    js_files=$(find build/static/js -name "*.js" | head -5)
    css_files=$(find build/static/css -name "*.css" | head -5)
    
    echo ""
    echo "📊 Bundle Analysis:"
    echo "=================="
    
    for file in $js_files; do
        size=$(du -h "$file" | cut -f1)
        filename=$(basename "$file")
        echo "  JS: $filename - $size"
    done
    
    for file in $css_files; do
        size=$(du -h "$file" | cut -f1)
        filename=$(basename "$file")
        echo "  CSS: $filename - $size"
    done
    
    total_size=$(du -sh build/ | cut -f1)
    echo "  Total build size: $total_size"
    echo ""
fi

# 6. Test production build locally
print_status "Testing production build..."
if command -v serve &> /dev/null; then
    print_success "You can test the production build with: npx serve -s build"
else
    print_status "Installing serve for local testing..."
    npm install -g serve
    print_success "You can test the production build with: serve -s build"
fi

# 7. Create deployment manifest
print_status "Creating deployment manifest..."
cat > build/deployment-manifest.json << EOF
{
  "project": "GenomeMed Precision Institute",
  "version": "1.0.0",
  "buildDate": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "nodeVersion": "$(node --version)",
  "npmVersion": "$(npm --version)",
  "environment": "production",
  "features": [
    "Clinical Genomics Services",
    "Precision Medicine Platform",
    "Research & Technology Showcase",
    "Patient Resources",
    "Professional Medical Design"
  ],
  "technologies": [
    "React",
    "CSS Grid",
    "Responsive Design",
    "Medical Color Scheme"
  ]
}
EOF
print_success "Deployment manifest created"

# 8. Create .htaccess for SPA routing (if needed)
print_status "Creating .htaccess for SPA routing..."
cat > build/.htaccess << EOF
Options -MultiViews
RewriteEngine On
RewriteCond %{REQUEST_FILENAME} !-f
RewriteRule ^ index.html [QSA,L]

# Security headers
Header always set X-Frame-Options DENY
Header always set X-Content-Type-Options nosniff
Header always set X-XSS-Protection "1; mode=block"
Header always set Strict-Transport-Security "max-age=31536000; includeSubDomains"

# Cache control
<FilesMatch "\.(css|js|png|jpg|jpeg|gif|svg|woff|woff2|eot|ttf|otf)$">
    Header set Cache-Control "public, max-age=31536000"
</FilesMatch>

<FilesMatch "\.(html|json)$">
    Header set Cache-Control "no-cache, no-store, must-revalidate"
</FilesMatch>
EOF
print_success ".htaccess created for SPA routing and security"

# 9. Generate deployment checklist
print_status "Generating deployment checklist..."
cat > DEPLOYMENT_CHECKLIST.md << EOF
# GenomeMed Deployment Checklist

## Pre-Deployment
- [ ] Quality checks passed
- [ ] Production build created successfully
- [ ] Bundle size analyzed and acceptable
- [ ] Local testing completed
- [ ] Security headers configured
- [ ] Performance optimizations applied

## Domain & Hosting
- [ ] Domain configured (e.g., genomemed.org)
- [ ] SSL certificate installed
- [ ] CDN configured (if applicable)
- [ ] DNS settings updated

## Security & Compliance
- [ ] HTTPS enforced
- [ ] Security headers implemented
- [ ] No sensitive data in client code
- [ ] HIPAA compliance considerations reviewed
- [ ] Privacy policy updated

## Performance
- [ ] Bundle size optimized
- [ ] Images compressed
- [ ] Caching strategies implemented
- [ ] Mobile performance tested
- [ ] Loading times verified

## Content Review
- [ ] Medical terminology accuracy verified
- [ ] Contact information updated
- [ ] Service descriptions current
- [ ] Research information up-to-date
- [ ] Team information accurate

## Testing
- [ ] Cross-browser compatibility
- [ ] Mobile responsiveness
- [ ] Accessibility compliance
- [ ] Form functionality (if applicable)
- [ ] Navigation and links working

## Post-Deployment
- [ ] Analytics configured
- [ ] Monitoring set up
- [ ] Backup strategy implemented
- [ ] Update procedures documented
- [ ] Team access configured

## Emergency Contacts
- Technical Support: [Your contact]
- Medical Content Review: [Medical team contact]
- Compliance Officer: [Compliance contact]

Build Date: $(date)
Version: 1.0.0
EOF
print_success "Deployment checklist created"

# 10. Final summary
echo ""
echo "========================================"
echo "🧬 GenomeMed Deployment Summary"
echo "========================================"
echo ""
print_success "✅ Production build ready for deployment"
print_success "✅ Bundle analysis completed"
print_success "✅ Security configurations applied"
print_success "✅ Deployment checklist created"
echo ""
print_status "📁 Build location: ./build/"
print_status "📋 Checklist: ./DEPLOYMENT_CHECKLIST.md"
print_status "📊 Manifest: ./build/deployment-manifest.json"
echo ""
print_status "🚀 Next steps:"
echo "  1. Review DEPLOYMENT_CHECKLIST.md"
echo "  2. Test locally with: npx serve -s build"
echo "  3. Deploy build/ directory to your hosting provider"
echo "  4. Configure domain and SSL"
echo "  5. Verify all functionality post-deployment"
echo ""
print_success "GenomeMed is ready for precision medicine deployment! 🧬"