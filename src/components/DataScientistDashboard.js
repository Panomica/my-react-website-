import React, { useState, useEffect } from 'react';
import PipelineInterface from './pipelines/PipelineInterface';
import DataVisualization from './visualization/DataVisualization';
import FileManager from './data/FileManager';
import '../styles/DataScientistDashboard.css';

const DataScientistDashboard = ({ user, onLogout }) => {
  const [activeTab, setActiveTab] = useState('pipelines');
  const [recentAnalyses, setRecentAnalyses] = useState([]);
  const [systemStatus, setSystemStatus] = useState({
    pipelines: 'operational',
    storage: 'healthy',
    compute: 'available'
  });

  useEffect(() => {
    // Load recent analyses
    setRecentAnalyses([
      {
        id: '1',
        name: 'Whole Genome Sequencing Analysis',
        status: 'completed',
        progress: 100,
        startTime: '2024-01-15 14:30',
        samples: 24,
        pipeline: 'WGS_Pipeline_v2.1'
      },
      {
        id: '2',
        name: 'Variant Calling - Cancer Samples',
        status: 'running',
        progress: 67,
        startTime: '2024-01-15 16:45',
        samples: 12,
        pipeline: 'GATK_HaplotypeCaller'
      },
      {
        id: '3',
        name: 'RNA-Seq Differential Expression',
        status: 'queued',
        progress: 0,
        startTime: null,
        samples: 48,
        pipeline: 'STAR_DESeq2'
      }
    ]);
  }, []);

  const tabItems = [
    { id: 'pipelines', label: 'Analysis Pipelines', icon: '⚙️' },
    { id: 'visualization', label: 'Data Visualization', icon: '📊' },
    { id: 'files', label: 'File Management', icon: '📁' },
    { id: 'results', label: 'Results & Reports', icon: '📋' },
    { id: 'collaboration', label: 'Collaboration', icon: '👥' }
  ];

  const renderTabContent = () => {
    switch (activeTab) {
      case 'pipelines':
        return <PipelineInterface user={user} />;
      case 'visualization':
        return <DataVisualization user={user} />;
      case 'files':
        return <FileManager user={user} />;
      case 'results':
        return <ResultsPanel user={user} />;
      case 'collaboration':
        return <CollaborationPanel user={user} />;
      default:
        return <PipelineInterface user={user} />;
    }
  };

  return (
    <div className="dashboard">
      <div className="dashboard-header">
        <div className="header-left">
          <h1>🧬 GenomeMed Data Portal</h1>
          <span className="user-info">Welcome, {user.name}</span>
        </div>
        <div className="header-right">
          <div className="system-status">
            <div className={`status-indicator ${systemStatus.pipelines}`}>
              <span className="status-dot"></span>
              Pipelines {systemStatus.pipelines}
            </div>
            <div className={`status-indicator ${systemStatus.storage}`}>
              <span className="status-dot"></span>
              Storage {systemStatus.storage}
            </div>
            <div className={`status-indicator ${systemStatus.compute}`}>
              <span className="status-dot"></span>
              Compute {systemStatus.compute}
            </div>
          </div>
          <button className="logout-btn" onClick={onLogout}>
            Logout
          </button>
        </div>
      </div>

      <div className="dashboard-content">
        <div className="sidebar">
          <div className="recent-analyses">
            <h3>Recent Analyses</h3>
            {recentAnalyses.map(analysis => (
              <div key={analysis.id} className="analysis-item">
                <div className="analysis-header">
                  <span className="analysis-name">{analysis.name}</span>
                  <span className={`analysis-status ${analysis.status}`}>
                    {analysis.status}
                  </span>
                </div>
                <div className="analysis-details">
                  <div className="progress-bar">
                    <div 
                      className="progress-fill" 
                      style={{ width: `${analysis.progress}%` }}
                    ></div>
                  </div>
                  <div className="analysis-meta">
                    <span>{analysis.samples} samples</span>
                    <span>{analysis.pipeline}</span>
                  </div>
                </div>
              </div>
            ))}
          </div>

          <div className="quick-actions">
            <h3>Quick Actions</h3>
            <button className="quick-action-btn">
              🚀 Launch New Analysis
            </button>
            <button className="quick-action-btn">
              📊 View Results
            </button>
            <button className="quick-action-btn">
              📁 Upload Data
            </button>
          </div>
        </div>

        <div className="main-content">
          <div className="tab-navigation">
            {tabItems.map(tab => (
              <button
                key={tab.id}
                className={`tab-btn ${activeTab === tab.id ? 'active' : ''}`}
                onClick={() => setActiveTab(tab.id)}
              >
                <span className="tab-icon">{tab.icon}</span>
                {tab.label}
              </button>
            ))}
          </div>

          <div className="tab-content">
            {renderTabContent()}
          </div>
        </div>
      </div>
    </div>
  );
};

// Placeholder components for other tabs
const ResultsPanel = ({ user }) => (
  <div className="results-panel">
    <h2>Analysis Results & Reports</h2>
    <p>View and download completed analysis results, generate reports, and export data.</p>
  </div>
);

const CollaborationPanel = ({ user }) => (
  <div className="collaboration-panel">
    <h2>Team Collaboration</h2>
    <p>Share analyses, collaborate on projects, and manage team permissions.</p>
  </div>
);

export default DataScientistDashboard;