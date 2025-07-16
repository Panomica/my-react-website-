import React, { useState, useEffect } from 'react';
import '../../styles/DataVisualization.css';

const DataVisualization = ({ user }) => {
  const [activeVisualization, setActiveVisualization] = useState('genome_browser');
  const [sampleData, setSampleData] = useState({});
  const [loading, setLoading] = useState(false);

  const visualizations = {
    genome_browser: {
      title: 'Genome Browser',
      description: 'Interactive genome browser with variant visualization',
      icon: '🧬',
      component: GenomeBrowser
    },
    variant_analysis: {
      title: 'Variant Analysis',
      description: 'Comprehensive variant analysis and filtering',
      icon: '🔍',
      component: VariantAnalysis
    },
    quality_metrics: {
      title: 'Quality Metrics',
      description: 'Sequencing and analysis quality control plots',
      icon: '📊',
      component: QualityMetrics
    },
    phylogenetic: {
      title: 'Phylogenetic Analysis',
      description: 'Evolutionary relationship visualization',
      icon: '🌳',
      component: PhylogeneticAnalysis
    },
    pathway_analysis: {
      title: 'Pathway Analysis',
      description: 'Gene pathway and network analysis',
      icon: '🕸️',
      component: PathwayAnalysis
    },
    expression_heatmap: {
      title: 'Expression Heatmap',
      description: 'Gene expression heatmap visualization',
      icon: '🔥',
      component: ExpressionHeatmap
    }
  };

  const renderVisualization = () => {
    const VisualizationComponent = visualizations[activeVisualization].component;
    return <VisualizationComponent user={user} sampleData={sampleData} />;
  };

  return (
    <div className="data-visualization">
      <div className="visualization-header">
        <h2>Data Visualization</h2>
        <p>Interactive genomic data visualization and analysis tools</p>
      </div>

      <div className="visualization-nav">
        {Object.entries(visualizations).map(([key, viz]) => (
          <button
            key={key}
            className={`viz-nav-btn ${activeVisualization === key ? 'active' : ''}`}
            onClick={() => setActiveVisualization(key)}
          >
            <span className="viz-icon">{viz.icon}</span>
            <div className="viz-info">
              <span className="viz-title">{viz.title}</span>
              <span className="viz-description">{viz.description}</span>
            </div>
          </button>
        ))}
      </div>

      <div className="visualization-content">
        {renderVisualization()}
      </div>
    </div>
  );
};

// Genome Browser Component
const GenomeBrowser = ({ user, sampleData }) => {
  const [selectedRegion, setSelectedRegion] = useState('chr1:1000000-2000000');
  const [selectedTracks, setSelectedTracks] = useState(['variants', 'genes', 'repeats']);

  return (
    <div className="genome-browser">
      <div className="browser-controls">
        <div className="control-group">
          <label>Genomic Region:</label>
          <input
            type="text"
            value={selectedRegion}
            onChange={(e) => setSelectedRegion(e.target.value)}
            placeholder="chr1:1000000-2000000"
          />
          <button className="go-btn">Go</button>
        </div>
        
        <div className="control-group">
          <label>Tracks:</label>
          <div className="track-selector">
            {['variants', 'genes', 'repeats', 'conservation', 'annotations'].map(track => (
              <label key={track} className="track-option">
                <input
                  type="checkbox"
                  checked={selectedTracks.includes(track)}
                  onChange={(e) => {
                    if (e.target.checked) {
                      setSelectedTracks([...selectedTracks, track]);
                    } else {
                      setSelectedTracks(selectedTracks.filter(t => t !== track));
                    }
                  }}
                />
                {track}
              </label>
            ))}
          </div>
        </div>
      </div>

      <div className="browser-display">
        <div className="genome-view">
          <div className="coordinate-ruler">
            <span>chr1:1,000,000</span>
            <span>chr1:1,500,000</span>
            <span>chr1:2,000,000</span>
          </div>
          
          {selectedTracks.includes('genes') && (
            <div className="track genes-track">
              <div className="track-label">Genes</div>
              <div className="track-content">
                <div className="gene-feature" style={{left: '10%', width: '30%'}}>
                  <span>GENE1</span>
                </div>
                <div className="gene-feature" style={{left: '50%', width: '25%'}}>
                  <span>GENE2</span>
                </div>
              </div>
            </div>
          )}
          
          {selectedTracks.includes('variants') && (
            <div className="track variants-track">
              <div className="track-label">Variants</div>
              <div className="track-content">
                <div className="variant-marker snp" style={{left: '15%'}} title="SNP: A>G"></div>
                <div className="variant-marker indel" style={{left: '35%'}} title="Indel: -5bp"></div>
                <div className="variant-marker cnv" style={{left: '60%', width: '15%'}} title="CNV: Duplication"></div>
              </div>
            </div>
          )}
          
          {selectedTracks.includes('repeats') && (
            <div className="track repeats-track">
              <div className="track-label">Repeats</div>
              <div className="track-content">
                <div className="repeat-feature" style={{left: '20%', width: '10%'}}>Alu</div>
                <div className="repeat-feature" style={{left: '40%', width: '15%'}}>LINE</div>
              </div>
            </div>
          )}
        </div>

        <div className="variant-details">
          <h4>Variant Details</h4>
          <div className="variant-info">
            <p><strong>Position:</strong> chr1:1,234,567</p>
            <p><strong>Type:</strong> SNP</p>
            <p><strong>Change:</strong> A → G</p>
            <p><strong>Quality:</strong> 99.8</p>
            <p><strong>Depth:</strong> 45x</p>
            <p><strong>Frequency:</strong> 0.52</p>
            <p><strong>Annotation:</strong> Missense variant in GENE1</p>
          </div>
        </div>
      </div>
    </div>
  );
};

// Variant Analysis Component
const VariantAnalysis = ({ user, sampleData }) => {
  const [filterSettings, setFilterSettings] = useState({
    quality: 30,
    depth: 10,
    frequency: 0.01,
    impact: 'all'
  });

  const mockVariants = [
    {
      id: 'var1',
      position: 'chr1:1234567',
      type: 'SNP',
      change: 'A>G',
      quality: 99.8,
      depth: 45,
      frequency: 0.52,
      impact: 'HIGH',
      gene: 'BRCA1',
      consequence: 'missense_variant',
      clinvar: 'Pathogenic'
    },
    {
      id: 'var2',
      position: 'chr2:2345678',
      type: 'INDEL',
      change: 'ATCG>A',
      quality: 87.3,
      depth: 32,
      frequency: 0.48,
      impact: 'MODERATE',
      gene: 'TP53',
      consequence: 'frameshift_variant',
      clinvar: 'Likely Pathogenic'
    }
  ];

  return (
    <div className="variant-analysis">
      <div className="analysis-controls">
        <h3>Variant Filtering</h3>
        <div className="filter-controls">
          <div className="filter-group">
            <label>Quality Score ≥ {filterSettings.quality}</label>
            <input
              type="range"
              min="0"
              max="100"
              value={filterSettings.quality}
              onChange={(e) => setFilterSettings({...filterSettings, quality: e.target.value})}
            />
          </div>
          <div className="filter-group">
            <label>Read Depth ≥ {filterSettings.depth}</label>
            <input
              type="range"
              min="1"
              max="100"
              value={filterSettings.depth}
              onChange={(e) => setFilterSettings({...filterSettings, depth: e.target.value})}
            />
          </div>
          <div className="filter-group">
            <label>Allele Frequency ≥ {filterSettings.frequency}</label>
            <input
              type="range"
              min="0"
              max="1"
              step="0.01"
              value={filterSettings.frequency}
              onChange={(e) => setFilterSettings({...filterSettings, frequency: e.target.value})}
            />
          </div>
          <div className="filter-group">
            <label>Impact Level</label>
            <select
              value={filterSettings.impact}
              onChange={(e) => setFilterSettings({...filterSettings, impact: e.target.value})}
            >
              <option value="all">All</option>
              <option value="HIGH">High</option>
              <option value="MODERATE">Moderate</option>
              <option value="LOW">Low</option>
            </select>
          </div>
        </div>
      </div>

      <div className="variants-table">
        <h3>Filtered Variants</h3>
        <table>
          <thead>
            <tr>
              <th>Position</th>
              <th>Type</th>
              <th>Change</th>
              <th>Quality</th>
              <th>Depth</th>
              <th>Frequency</th>
              <th>Impact</th>
              <th>Gene</th>
              <th>Consequence</th>
              <th>ClinVar</th>
            </tr>
          </thead>
          <tbody>
            {mockVariants.map(variant => (
              <tr key={variant.id}>
                <td>{variant.position}</td>
                <td>{variant.type}</td>
                <td>{variant.change}</td>
                <td>{variant.quality}</td>
                <td>{variant.depth}</td>
                <td>{variant.frequency}</td>
                <td><span className={`impact-badge ${variant.impact.toLowerCase()}`}>{variant.impact}</span></td>
                <td>{variant.gene}</td>
                <td>{variant.consequence}</td>
                <td><span className={`clinvar-badge ${variant.clinvar.toLowerCase().replace(' ', '-')}`}>{variant.clinvar}</span></td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
};

// Quality Metrics Component
const QualityMetrics = ({ user, sampleData }) => {
  return (
    <div className="quality-metrics">
      <h3>Quality Control Metrics</h3>
      <div className="metrics-grid">
        <div className="metric-card">
          <h4>Sequencing Quality</h4>
          <div className="metric-chart">
            <div className="quality-score-distribution">
              <div className="score-bar" style={{height: '60%'}}></div>
              <div className="score-bar" style={{height: '80%'}}></div>
              <div className="score-bar" style={{height: '90%'}}></div>
              <div className="score-bar" style={{height: '95%'}}></div>
              <div className="score-bar" style={{height: '85%'}}></div>
            </div>
            <p>Average Quality Score: 38.5</p>
          </div>
        </div>
        
        <div className="metric-card">
          <h4>Coverage Distribution</h4>
          <div className="coverage-stats">
            <div className="stat-item">
              <span className="stat-label">Mean Coverage:</span>
              <span className="stat-value">45.2x</span>
            </div>
            <div className="stat-item">
              <span className="stat-label">≥10x Coverage:</span>
              <span className="stat-value">95.8%</span>
            </div>
            <div className="stat-item">
              <span className="stat-label">≥20x Coverage:</span>
              <span className="stat-value">89.3%</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

// Placeholder components for other visualizations
const PhylogeneticAnalysis = () => <div>Phylogenetic Analysis Component</div>;
const PathwayAnalysis = () => <div>Pathway Analysis Component</div>;
const ExpressionHeatmap = () => <div>Expression Heatmap Component</div>;

export default DataVisualization;