import './App.css';

function App() {
  return (
    <div className="App">
      <header className="App-header">
        <h1>GenomeMed Precision Institute</h1>
        <p className="tagline">Advancing Healthcare Through Genomic Intelligence & Innovation</p>
        <nav>
          <a href="#home" className="nav-link">Home</a>
          <a href="#services" className="nav-link">Services</a>
          <a href="#research" className="nav-link">Research</a>
          <a href="#resources" className="nav-link">Resources</a>
          <a href="#team" className="nav-link">Team</a>
          <a href="#contact" className="nav-link">Contact</a>
        </nav>
      </header>
      <main>
        <section id="home">
          <h2>Pioneering Precision Medicine</h2>
          <p>At GenomeMed Precision Institute, we harness the power of advanced bioinformatics and genomic analysis to revolutionize patient care. Our cutting-edge computational platforms and AI-driven insights enable personalized treatment strategies that improve outcomes and reduce adverse effects.</p>
          
          <div className="hero-features">
            <div className="feature">
              <h3>🧬 Genomic Analysis</h3>
              <p>Comprehensive whole genome, exome, and targeted sequencing analysis with clinical-grade interpretation</p>
            </div>
            <div className="feature">
              <h3>🤖 AI-Powered Insights</h3>
              <p>Machine learning algorithms for variant classification, drug response prediction, and disease risk assessment</p>
            </div>
            <div className="feature">
              <h3>📊 Precision Diagnostics</h3>
              <p>Multi-omics integration for accurate diagnosis and personalized treatment recommendations</p>
            </div>
          </div>
        </section>

        <section id="services">
          <h2>Our Services</h2>
          
          <div className="service-category">
            <h3>Clinical Genomics</h3>
            <ul>
              <li><strong>Whole Genome Sequencing (WGS)</strong> - Comprehensive analysis of all 3 billion base pairs</li>
              <li><strong>Whole Exome Sequencing (WES)</strong> - Focused analysis of protein-coding regions</li>
              <li><strong>Targeted Gene Panels</strong> - Disease-specific gene analysis for cancer, cardiology, neurology</li>
              <li><strong>Pharmacogenomics Testing</strong> - Personalized drug selection and dosing recommendations</li>
              <li><strong>Liquid Biopsy Analysis</strong> - Non-invasive cancer monitoring through circulating tumor DNA</li>
              <li><strong>Single-Cell Genomics</strong> - Advanced cellular resolution analysis including:
                <ul>
                  <li>Single-Cell RNA Sequencing (scRNA-seq) - Individual cell gene expression analysis</li>
                  <li>Single-Cell DNA Sequencing (scDNA-seq) - Clonal evolution and tumor heterogeneity analysis</li>
                  <li>Spatial Transcriptomics - Tissue architecture and cell-cell interaction mapping</li>
                  <li>Multi-modal Single-Cell Analysis - Combined RNA, protein, and chromatin profiling</li>
                </ul>
              </li>
            </ul>
          </div>

          <div className="service-category">
            <h3>Computational Biology</h3>
            <ul>
              <li><strong>Variant Annotation & Interpretation</strong> - Clinical-grade variant classification using ACMG guidelines</li>
              <li><strong>Structural Variation Analysis</strong> - Detection of CNVs, inversions, and complex rearrangements</li>
              <li><strong>RNA-Seq Analysis</strong> - Expression profiling and splice variant detection</li>
              <li><strong>Methylation Analysis</strong> - Epigenetic profiling for cancer and developmental disorders</li>
              <li><strong>Multi-omics Integration</strong> - Combining genomics, transcriptomics, and proteomics data</li>
            </ul>
          </div>

          <div className="service-category">
            <h3>Precision Oncology</h3>
            <ul>
              <li><strong>Tumor Profiling</strong> - Comprehensive genomic characterization of cancer samples</li>
              <li><strong>Immunotherapy Biomarkers</strong> - TMB, MSI, and neoantigen prediction</li>
              <li><strong>Resistance Mechanisms</strong> - Analysis of treatment resistance and alternative therapies</li>
              <li><strong>Minimal Residual Disease</strong> - Ultra-sensitive detection of cancer recurrence</li>
              <li><strong>Hereditary Cancer Screening</strong> - Germline variant analysis for cancer predisposition</li>
            </ul>
          </div>

          <div className="service-category">
            <h3>Rare Disease Diagnostics</h3>
            <ul>
              <li><strong>Undiagnosed Disease Programs</strong> - Comprehensive analysis for diagnostic odyssey cases</li>
              <li><strong>Pediatric Genomics</strong> - Specialized analysis for childhood genetic disorders</li>
              <li><strong>Mitochondrial Disease Testing</strong> - Nuclear and mitochondrial genome analysis</li>
              <li><strong>Neurogenetic Disorders</strong> - Focused analysis for neurological conditions</li>
              <li><strong>Trio Analysis</strong> - Family-based sequencing for de novo variant detection</li>
            </ul>
          </div>
        </section>

        <section id="research">
          <h2>Research & Technology</h2>
          
          <div className="research-area">
            <h3>Current Research Focus</h3>
            <p>Our research team is at the forefront of genomic medicine, developing novel computational methods and clinical applications.</p>
            
            <div className="research-projects">
              <div className="project">
                <h4>AI-Driven Variant Interpretation</h4>
                <p>Developing deep learning models for automated variant classification and pathogenicity prediction with &gt;95% accuracy.</p>
              </div>
              <div className="project">
                <h4>Polygenic Risk Scores</h4>
                <p>Creating population-specific risk models for complex diseases including diabetes, cardiovascular disease, and psychiatric disorders.</p>
              </div>
              <div className="project">
                <h4>Long-Read Sequencing Applications</h4>
                <p>Advancing PacBio and Oxford Nanopore technologies for comprehensive structural variant detection and phasing.</p>
              </div>
              <div className="project">
                <h4>Single-Cell Multi-omics</h4>
                <p>Integrating single-cell RNA-seq, ATAC-seq, and proteomics for disease mechanism discovery.</p>
              </div>
            </div>
          </div>

          <div className="technology-stack">
            <h3>Technology Platform</h3>
            <div className="tech-categories">
              <div className="tech-category">
                <h4>Sequencing Technologies</h4>
                <ul>
                  <li>Illumina NovaSeq 6000 & NextSeq 2000</li>
                  <li>PacBio Sequel IIe (HiFi long reads)</li>
                  <li>Oxford Nanopore PromethION</li>
                  <li>10x Genomics Chromium (single-cell)</li>
                </ul>
              </div>
              <div className="tech-category">
                <h4>Computational Infrastructure</h4>
                <ul>
                  <li>High-performance computing clusters</li>
                  <li>Cloud-based analysis pipelines (AWS, Google Cloud)</li>
                  <li>HIPAA-compliant data storage and security</li>
                  <li>Real-time analysis and reporting systems</li>
                </ul>
              </div>
              <div className="tech-category">
                <h4>Analysis Tools</h4>
                <ul>
                  <li>GATK, BWA, SAMtools, VCFtools</li>
                  <li>Annovar, VEP, ClinVar integration</li>
                  <li>R/Bioconductor, Python/BioPython</li>
                  <li>Custom machine learning frameworks</li>
                </ul>
              </div>
            </div>
          </div>
        </section>

        <section id="resources">
          <h2>Patient Resources</h2>
          
          <div className="resource-section">
            <h3>Understanding Genomic Testing</h3>
            <p>We believe in empowering patients with knowledge about genomic medicine and precision healthcare.</p>
            
            <div className="educational-content">
              <div className="resource-item">
                <h4>What is Precision Medicine?</h4>
                <p>Precision medicine uses your genetic information, lifestyle, and environment to guide prevention, diagnosis, and treatment decisions tailored specifically to you.</p>
              </div>
              <div className="resource-item">
                <h4>Genomic Testing Process</h4>
                <p>Learn about sample collection, laboratory analysis, bioinformatics processing, and clinical interpretation of your genomic data.</p>
              </div>
              <div className="resource-item">
                <h4>Privacy & Security</h4>
                <p>Your genomic data is protected by advanced encryption, secure storage systems, and strict privacy protocols compliant with HIPAA and GDPR.</p>
              </div>
              <div className="resource-item">
                <h4>Insurance Coverage</h4>
                <p>Many genomic tests are covered by insurance when medically necessary. Our team can help navigate coverage options and prior authorization.</p>
              </div>
            </div>
          </div>

          <div className="patient-portal">
            <h3>Patient Portal Features</h3>
            <ul>
              <li>Secure access to genomic reports and interpretations</li>
              <li>Interactive visualization of genetic variants</li>
              <li>Personalized treatment recommendations</li>
              <li>Family history and pedigree tools</li>
              <li>Educational resources and genetic counseling appointments</li>
              <li>Research participation opportunities</li>
            </ul>
          </div>
        </section>

        <section id="team">
          <h2>Our Expert Team</h2>
          
          <div className="team-intro">
            <p>Our multidisciplinary team combines clinical expertise, computational biology, and genomic medicine to deliver exceptional patient care.</p>
          </div>

          <div className="team-categories">
            <div className="team-category">
              <h3>Clinical Leadership</h3>
              <ul>
                <li><strong>Medical Geneticists</strong> - Board-certified specialists in genetic medicine</li>
                <li><strong>Genetic Counselors</strong> - Master's-trained professionals providing patient education and support</li>
                <li><strong>Oncologists</strong> - Specialists in precision cancer medicine</li>
                <li><strong>Pediatric Specialists</strong> - Experts in childhood genetic disorders</li>
              </ul>
            </div>

            <div className="team-category">
              <h3>Computational Biology</h3>
              <ul>
                <li><strong>Bioinformaticians</strong> - PhD-level experts in genomic data analysis</li>
                <li><strong>Machine Learning Engineers</strong> - AI/ML specialists for precision medicine</li>
                <li><strong>Software Developers</strong> - Custom bioinformatics tool development</li>
                <li><strong>Data Scientists</strong> - Statistical analysis and modeling experts</li>
              </ul>
            </div>

            <div className="team-category">
              <h3>Laboratory Operations</h3>
              <ul>
                <li><strong>Laboratory Directors</strong> - CLIA-certified molecular pathologists</li>
                <li><strong>Molecular Technologists</strong> - Skilled in NGS and molecular techniques</li>
                <li><strong>Quality Assurance</strong> - Ensuring highest standards of accuracy</li>
                <li><strong>Biobank Specialists</strong> - Sample management and preservation</li>
              </ul>
            </div>
          </div>

          <div className="certifications">
            <h3>Certifications & Accreditations</h3>
            <ul>
              <li>CLIA-certified high-complexity laboratory</li>
              <li>CAP (College of American Pathologists) accredited</li>
              <li>HIPAA compliant data handling and security</li>
              <li>FDA breakthrough device designations</li>
              <li>ISO 15189 medical laboratory accreditation</li>
            </ul>
          </div>
        </section>

        <section id="contact">
          <h2>Contact & Consultation</h2>
          
          <div className="contact-info">
            <div className="contact-section">
              <h3>Schedule a Consultation</h3>
              <p>Our genetic counselors and medical geneticists are available for consultations to discuss your genomic testing options and results.</p>
              <ul>
                <li>📞 Phone: (555) 123-GENE (4363)</li>
                <li>📧 Email: consultations@genomemed.org</li>
                <li>🕒 Hours: Monday-Friday, 8:00 AM - 6:00 PM PST</li>
                <li>🏥 Location: 1234 Genomics Drive, San Francisco, CA 94158</li>
              </ul>
            </div>

            <div className="contact-section">
              <h3>For Healthcare Providers</h3>
              <p>Clinician-to-clinician consultations and test ordering support available.</p>
              <ul>
                <li>📞 Provider Hotline: (555) 123-DOCS (3627)</li>
                <li>📧 Email: providers@genomemed.org</li>
                <li>📋 Online Test Ordering Portal</li>
                <li>📚 Clinical Decision Support Tools</li>
              </ul>
            </div>

            <div className="contact-section">
              <h3>Research Collaborations</h3>
              <p>Interested in collaborating on genomic research projects or clinical studies?</p>
              <ul>
                <li>📞 Research Line: (555) 123-LABS (5227)</li>
                <li>📧 Email: research@genomemed.org</li>
                <li>🤝 Partnership Opportunities</li>
                <li>📊 Data Sharing Agreements</li>
              </ul>
            </div>
          </div>

          <div className="emergency-contact">
            <h3>24/7 Critical Results Hotline</h3>
            <p>For urgent clinical results requiring immediate attention: <strong>(555) 123-STAT (7828)</strong></p>
          </div>
        </section>
      </main>
    </div>
  );
}

export default App;
