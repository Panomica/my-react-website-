import React, { useState, useEffect } from 'react';
import '../../styles/FileManager.css';

const FileManager = ({ user }) => {
  const [files, setFiles] = useState([]);
  const [selectedFiles, setSelectedFiles] = useState([]);
  const [currentPath, setCurrentPath] = useState('/');
  const [uploadProgress, setUploadProgress] = useState({});
  const [showUploadModal, setShowUploadModal] = useState(false);

  useEffect(() => {
    // Mock file data
    setFiles([
      {
        id: '1',
        name: 'WGS_Sample_001.fastq.gz',
        type: 'file',
        size: '2.1 GB',
        modified: '2024-01-15 14:30',
        path: '/raw_data/',
        format: 'FASTQ',
        owner: 'Dr. Johnson',
        samples: 1,
        status: 'processed'
      },
      {
        id: '2',
        name: 'WGS_Sample_002.fastq.gz',
        type: 'file',
        size: '1.9 GB',
        modified: '2024-01-15 14:32',
        path: '/raw_data/',
        format: 'FASTQ',
        owner: 'Dr. Johnson',
        samples: 1,
        status: 'processing'
      },
      {
        id: '3',
        name: 'cancer_panel_results.vcf',
        type: 'file',
        size: '45 MB',
        modified: '2024-01-15 16:45',
        path: '/results/',
        format: 'VCF',
        owner: 'Dr. Chen',
        samples: 24,
        status: 'completed'
      },
      {
        id: '4',
        name: 'aligned_reads.bam',
        type: 'file',
        size: '3.2 GB',
        modified: '2024-01-15 15:20',
        path: '/processed/',
        format: 'BAM',
        owner: 'Dr. Johnson',
        samples: 1,
        status: 'completed'
      },
      {
        id: '5',
        name: 'quality_reports',
        type: 'folder',
        size: '125 MB',
        modified: '2024-01-15 17:00',
        path: '/reports/',
        format: 'Folder',
        owner: 'System',
        samples: 12,
        status: 'completed'
      }
    ]);
  }, []);

  const handleFileSelect = (fileId) => {
    setSelectedFiles(prev => 
      prev.includes(fileId) 
        ? prev.filter(id => id !== fileId)
        : [...prev, fileId]
    );
  };

  const handleUpload = (uploadedFiles) => {
    const newFiles = Array.from(uploadedFiles).map((file, index) => ({
      id: `upload_${Date.now()}_${index}`,
      name: file.name,
      type: 'file',
      size: formatFileSize(file.size),
      modified: new Date().toLocaleString(),
      path: currentPath,
      format: getFileFormat(file.name),
      owner: user.name,
      samples: 1,
      status: 'uploading'
    }));
    
    setFiles(prev => [...prev, ...newFiles]);
    
    // Simulate upload progress
    newFiles.forEach(file => {
      simulateUploadProgress(file.id);
    });
    
    setShowUploadModal(false);
  };

  const simulateUploadProgress = (fileId) => {
    let progress = 0;
    const interval = setInterval(() => {
      progress += Math.random() * 15;
      if (progress >= 100) {
        progress = 100;
        clearInterval(interval);
        setFiles(prev => prev.map(file => 
          file.id === fileId ? { ...file, status: 'completed' } : file
        ));
        setUploadProgress(prev => {
          const newProgress = { ...prev };
          delete newProgress[fileId];
          return newProgress;
        });
      }
      setUploadProgress(prev => ({ ...prev, [fileId]: Math.round(progress) }));
    }, 500);
  };

  const getFileFormat = (filename) => {
    const extension = filename.split('.').pop().toLowerCase();
    const formatMap = {
      'fastq': 'FASTQ',
      'fq': 'FASTQ',
      'gz': 'Compressed',
      'bam': 'BAM',
      'sam': 'SAM',
      'vcf': 'VCF',
      'bed': 'BED',
      'gff': 'GFF',
      'gtf': 'GTF',
      'fa': 'FASTA',
      'fasta': 'FASTA'
    };
    return formatMap[extension] || 'Unknown';
  };

  const formatFileSize = (bytes) => {
    if (bytes < 1024) return bytes + ' B';
    if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + ' KB';
    if (bytes < 1024 * 1024 * 1024) return (bytes / (1024 * 1024)).toFixed(1) + ' MB';
    return (bytes / (1024 * 1024 * 1024)).toFixed(1) + ' GB';
  };

  const getFileIcon = (file) => {
    if (file.type === 'folder') return '📁';
    switch (file.format) {
      case 'FASTQ': return '🧬';
      case 'BAM': case 'SAM': return '📊';
      case 'VCF': return '🔍';
      case 'BED': return '📏';
      case 'FASTA': return '📜';
      default: return '📄';
    }
  };

  const getStatusColor = (status) => {
    switch (status) {
      case 'completed': return 'green';
      case 'processing': return 'orange';
      case 'uploading': return 'blue';
      case 'error': return 'red';
      default: return 'gray';
    }
  };

  return (
    <div className="file-manager">
      <div className="file-manager-header">
        <h2>File Management</h2>
        <div className="header-controls">
          <div className="path-breadcrumb">
            <span>📁 {currentPath}</span>
          </div>
          <div className="header-actions">
            <button 
              className="upload-btn"
              onClick={() => setShowUploadModal(true)}
            >
              📤 Upload Files
            </button>
            <button className="new-folder-btn">
              📁 New Folder
            </button>
          </div>
        </div>
      </div>

      <div className="file-stats">
        <div className="stat-card">
          <div className="stat-value">{files.length}</div>
          <div className="stat-label">Total Files</div>
        </div>
        <div className="stat-card">
          <div className="stat-value">
            {files.reduce((sum, file) => sum + (file.samples || 0), 0)}
          </div>
          <div className="stat-label">Total Samples</div>
        </div>
        <div className="stat-card">
          <div className="stat-value">
            {files.filter(f => f.status === 'processing').length}
          </div>
          <div className="stat-label">Processing</div>
        </div>
        <div className="stat-card">
          <div className="stat-value">2.1 TB</div>
          <div className="stat-label">Storage Used</div>
        </div>
      </div>

      <div className="file-toolbar">
        <div className="toolbar-left">
          <button 
            className="bulk-action-btn"
            disabled={selectedFiles.length === 0}
          >
            🗂️ Move ({selectedFiles.length})
          </button>
          <button 
            className="bulk-action-btn"
            disabled={selectedFiles.length === 0}
          >
            🗑️ Delete ({selectedFiles.length})
          </button>
          <button 
            className="bulk-action-btn"
            disabled={selectedFiles.length === 0}
          >
            📊 Analyze ({selectedFiles.length})
          </button>
        </div>
        <div className="toolbar-right">
          <select className="sort-select">
            <option>Sort by Name</option>
            <option>Sort by Date</option>
            <option>Sort by Size</option>
            <option>Sort by Type</option>
          </select>
          <button className="view-toggle-btn">⊞</button>
        </div>
      </div>

      <div className="files-table">
        <table>
          <thead>
            <tr>
              <th>
                <input 
                  type="checkbox"
                  onChange={(e) => {
                    if (e.target.checked) {
                      setSelectedFiles(files.map(f => f.id));
                    } else {
                      setSelectedFiles([]);
                    }
                  }}
                />
              </th>
              <th>Name</th>
              <th>Format</th>
              <th>Size</th>
              <th>Samples</th>
              <th>Owner</th>
              <th>Modified</th>
              <th>Status</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {files.map(file => (
              <tr key={file.id} className={selectedFiles.includes(file.id) ? 'selected' : ''}>
                <td>
                  <input 
                    type="checkbox"
                    checked={selectedFiles.includes(file.id)}
                    onChange={() => handleFileSelect(file.id)}
                  />
                </td>
                <td>
                  <div className="file-name-cell">
                    <span className="file-icon">{getFileIcon(file)}</span>
                    <span className="file-name">{file.name}</span>
                  </div>
                </td>
                <td>
                  <span className="format-badge">{file.format}</span>
                </td>
                <td>{file.size}</td>
                <td>{file.samples}</td>
                <td>{file.owner}</td>
                <td>{file.modified}</td>
                <td>
                  <div className="status-cell">
                    <span 
                      className="status-indicator"
                      style={{ backgroundColor: getStatusColor(file.status) }}
                    ></span>
                    {file.status === 'uploading' && uploadProgress[file.id] ? (
                      <div className="upload-progress">
                        <div className="progress-bar">
                          <div 
                            className="progress-fill"
                            style={{ width: `${uploadProgress[file.id]}%` }}
                          ></div>
                        </div>
                        <span className="progress-text">{uploadProgress[file.id]}%</span>
                      </div>
                    ) : (
                      <span className="status-text">{file.status}</span>
                    )}
                  </div>
                </td>
                <td>
                  <div className="file-actions">
                    <button className="action-btn" title="Download">⬇️</button>
                    <button className="action-btn" title="Preview">👁️</button>
                    <button className="action-btn" title="Share">🔗</button>
                    <button className="action-btn" title="More">⋮</button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {showUploadModal && (
        <div className="upload-modal">
          <div className="modal-content">
            <div className="modal-header">
              <h3>Upload Files</h3>
              <button className="close-btn" onClick={() => setShowUploadModal(false)}>×</button>
            </div>
            <div className="modal-body">
              <div className="upload-zone">
                <input
                  type="file"
                  multiple
                  accept=".fastq,.fq,.gz,.bam,.sam,.vcf,.bed,.gff,.gtf,.fa,.fasta"
                  onChange={(e) => handleUpload(e.target.files)}
                  style={{ display: 'none' }}
                  id="file-upload"
                />
                <label htmlFor="file-upload" className="upload-label">
                  <div className="upload-icon">📤</div>
                  <div className="upload-text">
                    <strong>Click to upload</strong> or drag and drop
                  </div>
                  <div className="upload-formats">
                    Supported formats: FASTQ, BAM, VCF, BED, FASTA
                  </div>
                </label>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default FileManager;