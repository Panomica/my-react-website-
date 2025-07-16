import React, { useState } from 'react';
import '../../styles/PipelineInterface.css';

const PipelineInterface = ({ user }) => {
  const [selectedPipeline, setSelectedPipeline] = useState(null);
  const [activeCategory, setActiveCategory] = useState('genomics');

  const pipelineCategories = {
    genomics: {
      title: 'Genomic Analysis',
      icon: '🧬',
      pipelines: [
        {
          id: 'wgs_pipeline',
          name: 'Whole Genome Sequencing',
          description: 'Complete WGS analysis from raw reads to variant calls',
          tools: ['BWA-MEM2', 'GATK4', 'Picard', 'samtools'],
          inputTypes: ['FASTQ', 'BAM'],
          outputTypes: ['VCF', 'BAM', 'QC Reports'],
          estimatedTime: '4-8 hours',
          computeReq: 'High CPU, 64GB RAM',
          version: 'v2.1'
        },
        {
          id: 'wes_pipeline',
          name: 'Whole Exome Sequencing',
          description: 'Targeted exome analysis with clinical interpretation',
          tools: ['BWA-MEM2', 'GATK4', 'ANNOVAR', 'ClinVar'],
          inputTypes: ['FASTQ', 'BAM'],
          outputTypes: ['Annotated VCF', 'Clinical Report'],
          estimatedTime: '2-4 hours',
          computeReq: 'Medium CPU, 32GB RAM',
          version: 'v1.8'
        },
        {
          id: 'targeted_panels',
          name: 'Targeted Gene Panels',
          description: 'Disease-specific gene panel analysis',
          tools: ['BWA-MEM2', 'GATK4', 'VEP', 'Custom Filters'],
          inputTypes: ['FASTQ', 'BAM'],
          outputTypes: ['Filtered VCF', 'Gene Report'],
          estimatedTime: '1-2 hours',
          computeReq: 'Low CPU, 16GB RAM',
          version: 'v1.5'
        }
      ]
    },
    variant_calling: {
      title: 'Variant Calling',
      icon: '🔍',
      pipelines: [
        {
          id: 'gatk_haplotypecaller',
          name: 'GATK HaplotypeCaller',
          description: 'Gold standard germline variant calling',
          tools: ['GATK4 HaplotypeCaller', 'VQSR', 'GenotypeGVCFs'],
          inputTypes: ['BAM', 'CRAM'],
          outputTypes: ['GVCF', 'VCF', 'Quality Metrics'],
          estimatedTime: '2-6 hours',
          computeReq: 'High CPU, 32GB RAM',
          version: 'v4.5'
        },
        {
          id: 'mutect2',
          name: 'MuTect2 Somatic Calling',
          description: 'Somatic variant detection for cancer samples',
          tools: ['MuTect2', 'Contamination', 'Orientation Bias'],
          inputTypes: ['Tumor BAM', 'Normal BAM'],
          outputTypes: ['Somatic VCF', 'Contamination Report'],
          estimatedTime: '3-8 hours',
          computeReq: 'High CPU, 48GB RAM',
          version: 'v4.5'
        },
        {
          id: 'strelka2',
          name: 'Strelka2 Variant Caller',
          description: 'Fast and accurate small variant caller',
          tools: ['Strelka2', 'Manta', 'Post-processing'],
          inputTypes: ['BAM', 'CRAM'],
          outputTypes: ['SNV VCF', 'Indel VCF', 'Stats'],
          estimatedTime: '1-3 hours',
          computeReq: 'Medium CPU, 16GB RAM',
          version: 'v2.9'
        }
      ]
    },
    alignment: {
      title: 'Alignment & QC',
      icon: '📏',
      pipelines: [
        {
          id: 'bwa_alignment',
          name: 'BWA-MEM2 Alignment',
          description: 'Fast and accurate read alignment',
          tools: ['BWA-MEM2', 'samtools', 'Picard MarkDuplicates'],
          inputTypes: ['FASTQ'],
          outputTypes: ['Sorted BAM', 'BAM Index', 'Alignment Stats'],
          estimatedTime: '2-4 hours',
          computeReq: 'High CPU, 32GB RAM',
          version: 'v2.2'
        },
        {
          id: 'star_alignment',
          name: 'STAR RNA-Seq Alignment',
          description: 'Splice-aware RNA-seq alignment',
          tools: ['STAR', 'samtools', 'RSeQC'],
          inputTypes: ['RNA-seq FASTQ'],
          outputTypes: ['BAM', 'Gene Counts', 'QC Metrics'],
          estimatedTime: '1-2 hours',
          computeReq: 'High CPU, 64GB RAM',
          version: 'v2.7'
        },
        {
          id: 'quality_control',
          name: 'Comprehensive QC',
          description: 'Multi-tool quality control analysis',
          tools: ['FastQC', 'MultiQC', 'Qualimap', 'Picard'],
          inputTypes: ['FASTQ', 'BAM'],
          outputTypes: ['QC Report', 'MultiQC Dashboard'],
          estimatedTime: '30 minutes',
          computeReq: 'Low CPU, 8GB RAM',
          version: 'v1.3'
        }
      ]
    },
    annotation: {
      title: 'Annotation & Interpretation',
      icon: '📝',
      pipelines: [
        {
          id: 'vep_annotation',
          name: 'VEP Annotation',
          description: 'Comprehensive variant effect prediction',
          tools: ['VEP', 'ClinVar', 'COSMIC', 'dbSNP'],
          inputTypes: ['VCF'],
          outputTypes: ['Annotated VCF', 'HTML Report', 'Stats'],
          estimatedTime: '30 minutes - 2 hours',
          computeReq: 'Medium CPU, 16GB RAM',
          version: 'v110'
        },
        {
          id: 'annovar_annotation',
          name: 'ANNOVAR Annotation',
          description: 'Functional annotation of genetic variants',
          tools: ['ANNOVAR', 'RefSeq', 'gnomAD', 'ClinVar'],
          inputTypes: ['VCF', 'ANNOVAR input'],
          outputTypes: ['Annotated Table', 'Excel Report'],
          estimatedTime: '15 minutes - 1 hour',
          computeReq: 'Low CPU, 8GB RAM',
          version: 'v2023'
        },
        {
          id: 'clinical_interpretation',
          name: 'Clinical Interpretation',
          description: 'ACMG/AMP guidelines-based variant classification',
          tools: ['InterVar', 'ClinVar', 'HGMD', 'Custom Rules'],
          inputTypes: ['Annotated VCF'],
          outputTypes: ['Clinical Report', 'ACMG Classification'],
          estimatedTime: '1-3 hours',
          computeReq: 'Low CPU, 8GB RAM',
          version: 'v1.2'
        }
      ]
    }
  };

  const handlePipelineSelect = (pipeline) => {
    setSelectedPipeline(pipeline);
  };

  const handleRunPipeline = () => {
    // Pipeline execution logic would go here
  };

  return (
    <div className="pipeline-interface">
      <div className="pipeline-header">
        <h2>Analysis Pipelines</h2>
        <p>Select and configure bioinformatics pipelines for your genomic analysis</p>
      </div>

      <div className="pipeline-categories">
        {Object.entries(pipelineCategories).map(([key, category]) => (
          <button
            key={key}
            className={`category-btn ${activeCategory === key ? 'active' : ''}`}
            onClick={() => setActiveCategory(key)}
          >
            <span className="category-icon">{category.icon}</span>
            {category.title}
          </button>
        ))}
      </div>

      <div className="pipeline-grid">
        {pipelineCategories[activeCategory].pipelines.map(pipeline => (
          <div
            key={pipeline.id}
            className={`pipeline-card ${selectedPipeline?.id === pipeline.id ? 'selected' : ''}`}
            onClick={() => handlePipelineSelect(pipeline)}
          >
            <div className="pipeline-header-card">
              <h3>{pipeline.name}</h3>
              <span className="pipeline-version">{pipeline.version}</span>
            </div>
            
            <p className="pipeline-description">{pipeline.description}</p>
            
            <div className="pipeline-details">
              <div className="detail-section">
                <strong>Tools:</strong>
                <div className="tools-list">
                  {pipeline.tools.map(tool => (
                    <span key={tool} className="tool-tag">{tool}</span>
                  ))}
                </div>
              </div>
              
              <div className="detail-section">
                <strong>Input Types:</strong>
                <span className="input-types">{pipeline.inputTypes.join(', ')}</span>
              </div>
              
              <div className="detail-section">
                <strong>Output Types:</strong>
                <span className="output-types">{pipeline.outputTypes.join(', ')}</span>
              </div>
              
              <div className="pipeline-specs">
                <div className="spec-item">
                  <span className="spec-label">⏱️ Time:</span>
                  <span className="spec-value">{pipeline.estimatedTime}</span>
                </div>
                <div className="spec-item">
                  <span className="spec-label">💻 Compute:</span>
                  <span className="spec-value">{pipeline.computeReq}</span>
                </div>
              </div>
            </div>
            
            <div className="pipeline-actions">
              <button 
                className="configure-btn"
                onClick={(e) => {
                  e.stopPropagation();
                  // Open configuration modal
                }}
              >
                Configure
              </button>
              <button 
                className="run-btn"
                onClick={(e) => {
                  e.stopPropagation();
                  handleRunPipeline(pipeline);
                }}
              >
                Run Pipeline
              </button>
            </div>
          </div>
        ))}
      </div>

      {selectedPipeline && (
        <div className="pipeline-config">
          <h3>Configure {selectedPipeline.name}</h3>
          <div className="config-form">
            <div className="form-group">
              <label>Analysis Name</label>
              <input type="text" placeholder="Enter analysis name" />
            </div>
            <div className="form-group">
              <label>Input Files</label>
              <div className="file-upload">
                <button className="upload-btn">Select Files</button>
                <span>Accepted formats: {selectedPipeline.inputTypes.join(', ')}</span>
              </div>
            </div>
            <div className="form-group">
              <label>Reference Genome</label>
              <select>
                <option>GRCh38/hg38</option>
                <option>GRCh37/hg19</option>
                <option>T2T-CHM13</option>
              </select>
            </div>
            <div className="form-group">
              <label>Priority</label>
              <select>
                <option>Standard</option>
                <option>High</option>
                <option>Critical</option>
              </select>
            </div>
            <div className="form-group">
              <label>Notification</label>
              <div className="checkbox-group">
                <label><input type="checkbox" /> Email on completion</label>
                <label><input type="checkbox" /> Slack notification</label>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default PipelineInterface;