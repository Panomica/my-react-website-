import React from 'react';
import '../styles/HeroSection.css';

const HeroSection = () => {
  return (
    <section id="home" className="hero-section">
      <div className="hero-content">
        <h2>Pioneering Precision Medicine</h2>
        <p className="hero-description">
          At GenomeMed Precision Institute, we harness the power of advanced bioinformatics 
          and genomic analysis to revolutionize patient care. Our cutting-edge computational 
          platforms and AI-driven insights enable personalized treatment strategies that 
          improve outcomes and reduce adverse effects.
        </p>
        
        <div className="hero-features">
          <div className="feature-card">
            <div className="feature-icon">🧬</div>
            <h3>Genomic Analysis</h3>
            <p>Comprehensive whole genome, exome, and targeted sequencing analysis with clinical-grade interpretation</p>
          </div>
          <div className="feature-card">
            <div className="feature-icon">🤖</div>
            <h3>AI-Powered Insights</h3>
            <p>Machine learning algorithms for variant classification, drug response prediction, and disease risk assessment</p>
          </div>
          <div className="feature-card">
            <div className="feature-icon">📊</div>
            <h3>Precision Diagnostics</h3>
            <p>Multi-omics integration for accurate diagnosis and personalized treatment recommendations</p>
          </div>
        </div>
      </div>
    </section>
  );
};

export default HeroSection;