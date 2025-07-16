import React, { useState, useEffect } from 'react';
import Header from './components/Header';
import HeroSection from './components/HeroSection';
import LoginForm from './components/auth/LoginForm';
import DataScientistDashboard from './components/DataScientistDashboard';
import './App.css';

function App() {
  const [user, setUser] = useState(null);
  const [showLogin, setShowLogin] = useState(false);

  useEffect(() => {
    // Check for saved user session
    const savedUser = localStorage.getItem('genomemed_user');
    if (savedUser) {
      setUser(JSON.parse(savedUser));
    }
  }, []);

  const handleLogin = (userData) => {
    setUser(userData);
  };

  const handleLogout = () => {
    setUser(null);
    localStorage.removeItem('genomemed_user');
  };

  // If user is logged in, show dashboard
  if (user) {
    return <DataScientistDashboard user={user} onLogout={handleLogout} />;
  }

  // Otherwise show main website
  return (
    <div className="App">
      <Header onLoginClick={() => setShowLogin(true)} />
      <main>
        <HeroSection />
        
        <section id="services" className="services-section">
          <div className="container">
            <h2 className="section-title">Our Services</h2>
            
            <div className="services-grid">
              <div className="service-card">
                <div className="service-icon">🧬</div>
                <h3>Clinical Genomics</h3>
                <ul>
                  <li><strong>Whole Genome Sequencing (WGS)</strong> - Comprehensive analysis of all 3 billion base pairs</li>
                  <li><strong>Whole Exome Sequencing (WES)</strong> - Focused analysis of protein-coding regions</li>
                  <li><strong>Targeted Gene Panels</strong> - Disease-specific gene analysis for cancer, cardiology, neurology</li>
                  <li><strong>Pharmacogenomics Testing</strong> - Personalized drug selection and dosing recommendations</li>
                  <li><strong>Liquid Biopsy Analysis</strong> - Non-invasive cancer monitoring through circulating tumor DNA</li>
                </ul>
              </div>

              <div className="service-card">
                <div className="service-icon">💻</div>
                <h3>Computational Biology</h3>
                <ul>
                  <li><strong>Variant Annotation & Interpretation</strong> - Clinical-grade variant classification using ACMG guidelines</li>
                  <li><strong>Structural Variation Analysis</strong> - Detection of CNVs, inversions, and complex rearrangements</li>
                  <li><strong>RNA-Seq Analysis</strong> - Expression profiling and splice variant detection</li>
                  <li><strong>Methylation Analysis</strong> - Epigenetic profiling for cancer and developmental disorders</li>
                  <li><strong>Multi-omics Integration</strong> - Combining genomics, transcriptomics, and proteomics data</li>
                </ul>
              </div>

              <div className="service-card">
                <div className="service-icon">🎯</div>
                <h3>Precision Oncology</h3>
                <ul>
                  <li><strong>Tumor Profiling</strong> - Comprehensive genomic characterization of cancer samples</li>
                  <li><strong>Immunotherapy Biomarkers</strong> - TMB, MSI, and neoantigen prediction</li>
                  <li><strong>Resistance Mechanisms</strong> - Analysis of treatment resistance and alternative therapies</li>
                  <li><strong>Minimal Residual Disease</strong> - Ultra-sensitive detection of cancer recurrence</li>
                  <li><strong>Hereditary Cancer Screening</strong> - Germline variant analysis for cancer predisposition</li>
                </ul>
              </div>

              <div className="service-card">
                <div className="service-icon">🔬</div>
                <h3>Rare Disease Diagnostics</h3>
                <ul>
                  <li><strong>Undiagnosed Disease Programs</strong> - Comprehensive analysis for diagnostic odyssey cases</li>
                  <li><strong>Pediatric Genomics</strong> - Specialized analysis for childhood genetic disorders</li>
                  <li><strong>Mitochondrial Disease Testing</strong> - Nuclear and mitochondrial genome analysis</li>
                  <li><strong>Neurogenetic Disorders</strong> - Focused analysis for neurological conditions</li>
                  <li><strong>Trio Analysis</strong> - Family-based sequencing for de novo variant detection</li>
                </ul>
              </div>
            </div>
          </div>
        </section>

        <section id="research" className="research-section">
          <div className="container">
            <h2 className="section-title">Research & Technology</h2>
            
            <div className="research-content">
              <div className="research-intro">
                <h3>Current Research Focus</h3>
                <p>Our research team is at the forefront of genomic medicine, developing novel computational methods and clinical applications.</p>
              </div>
              
              <div className="research-grid">
                <div className="research-card">
                  <h4>AI-Driven Variant Interpretation</h4>
                  <p>Developing deep learning models for automated variant classification and pathogenicity prediction with >95% accuracy.</p>
                </div>
                <div className="research-card">
                  <h4>Polygenic Risk Scores</h4>
                  <p>Creating population-specific risk models for complex diseases including diabetes, cardiovascular disease, and psychiatric disorders.</p>
                </div>
                <div className="research-card">
                  <h4>Long-Read Sequencing Applications</h4>
                  <p>Advancing PacBio and Oxford Nanopore technologies for comprehensive structural variant detection and phasing.</p>
                </div>
                <div className="research-card">
                  <h4>Single-Cell Multi-omics</h4>
                  <p>Integrating single-cell RNA-seq, ATAC-seq, and proteomics for disease mechanism discovery.</p>
                </div>
              </div>
            </div>
          </div>
        </section>

        <section id="resources" className="resources-section">
          <div className="container">
            <h2 className="section-title">Patient Resources</h2>
            
            <div className="resources-grid">
              <div className="resource-card">
                <div className="resource-icon">📚</div>
                <h3>Understanding Genomic Testing</h3>
                <p>We believe in empowering patients with knowledge about genomic medicine and precision healthcare.</p>
              </div>
              
              <div className="resource-card">
                <div className="resource-icon">🔒</div>
                <h3>Privacy & Security</h3>
                <p>Your genomic data is protected by advanced encryption, secure storage systems, and strict privacy protocols compliant with HIPAA and GDPR.</p>
              </div>
              
              <div className="resource-card">
                <div className="resource-icon">💳</div>
                <h3>Insurance Coverage</h3>
                <p>Many genomic tests are covered by insurance when medically necessary. Our team can help navigate coverage options and prior authorization.</p>
              </div>
              
              <div className="resource-card">
                <div className="resource-icon">📱</div>
                <h3>Patient Portal</h3>
                <p>Secure access to genomic reports, interactive visualizations, personalized recommendations, and educational resources.</p>
              </div>
            </div>
          </div>
        </section>

        <section id="team" className="team-section">
          <div className="container">
            <h2 className="section-title">Our Expert Team</h2>
            
            <div className="team-intro">
              <p>Our multidisciplinary team combines clinical expertise, computational biology, and genomic medicine to deliver exceptional patient care.</p>
            </div>

            <div className="team-grid">
              <div className="team-card">
                <h3>Clinical Leadership</h3>
                <ul>
                  <li><strong>Medical Geneticists</strong> - Board-certified specialists in genetic medicine</li>
                  <li><strong>Genetic Counselors</strong> - Master's-trained professionals providing patient education and support</li>
                  <li><strong>Oncologists</strong> - Specialists in precision cancer medicine</li>
                  <li><strong>Pediatric Specialists</strong> - Experts in childhood genetic disorders</li>
                </ul>
              </div>

              <div className="team-card">
                <h3>Computational Biology</h3>
                <ul>
                  <li><strong>Bioinformaticians</strong> - PhD-level experts in genomic data analysis</li>
                  <li><strong>Machine Learning Engineers</strong> - AI/ML specialists for precision medicine</li>
                  <li><strong>Software Developers</strong> - Custom bioinformatics tool development</li>
                  <li><strong>Data Scientists</strong> - Statistical analysis and modeling experts</li>
                </ul>
              </div>

              <div className="team-card">
                <h3>Laboratory Operations</h3>
                <ul>
                  <li><strong>Laboratory Directors</strong> - CLIA-certified molecular pathologists</li>
                  <li><strong>Molecular Technologists</strong> - Skilled in NGS and molecular techniques</li>
                  <li><strong>Quality Assurance</strong> - Ensuring highest standards of accuracy</li>
                  <li><strong>Biobank Specialists</strong> - Sample management and preservation</li>
                </ul>
              </div>
            </div>
          </div>
        </section>

        <section id="contact" className="contact-section">
          <div className="container">
            <h2 className="section-title">Contact & Consultation</h2>
            
            <div className="contact-grid">
              <div className="contact-card">
                <h3>Schedule a Consultation</h3>
                <p>Our genetic counselors and medical geneticists are available for consultations to discuss your genomic testing options and results.</p>
                <div className="contact-info">
                  <p>📞 <strong>Phone:</strong> (555) 123-GENE (4363)</p>
                  <p>📧 <strong>Email:</strong> consultations@genomemed.org</p>
                  <p>🕒 <strong>Hours:</strong> Monday-Friday, 8:00 AM - 6:00 PM PST</p>
                  <p>🏥 <strong>Location:</strong> 1234 Genomics Drive, San Francisco, CA 94158</p>
                </div>
              </div>

              <div className="contact-card">
                <h3>For Healthcare Providers</h3>
                <p>Clinician-to-clinician consultations and test ordering support available.</p>
                <div className="contact-info">
                  <p>📞 <strong>Provider Hotline:</strong> (555) 123-DOCS (3627)</p>
                  <p>📧 <strong>Email:</strong> providers@genomemed.org</p>
                  <p>📋 <strong>Online Test Ordering Portal</strong></p>
                  <p>📚 <strong>Clinical Decision Support Tools</strong></p>
                </div>
              </div>

              <div className="contact-card">
                <h3>Research Collaborations</h3>
                <p>Interested in collaborating on genomic research projects or clinical studies?</p>
                <div className="contact-info">
                  <p>📞 <strong>Research Line:</strong> (555) 123-LABS (5227)</p>
                  <p>📧 <strong>Email:</strong> research@genomemed.org</p>
                  <p>🤝 <strong>Partnership Opportunities</strong></p>
                  <p>📊 <strong>Data Sharing Agreements</strong></p>
                </div>
              </div>
            </div>

            <div className="emergency-contact">
              <h3>24/7 Critical Results Hotline</h3>
              <p>For urgent clinical results requiring immediate attention: <strong>(555) 123-STAT (7828)</strong></p>
            </div>
          </div>
        </section>
      </main>
      
      <footer className="app-footer">
        <div className="container">
          <p>&copy; 2024 GenomeMed Precision Institute. All rights reserved.</p>
          <p>Advancing Healthcare Through Genomic Intelligence & Innovation</p>
        </div>
      </footer>
      
      {showLogin && (
        <LoginForm 
          onLogin={handleLogin} 
          onClose={() => setShowLogin(false)} 
        />
      )}
    </div>
  );
}

export default App;