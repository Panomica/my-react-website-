import React, { useState } from 'react';
import '../../styles/LoginForm.css';

const LoginForm = ({ onLogin, onClose }) => {
  const [formData, setFormData] = useState({
    email: '',
    password: '',
    role: 'data_scientist'
  });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setError('');

    try {
      // Simulate authentication API call
      await new Promise(resolve => setTimeout(resolve, 1000));
      
      // Mock successful login
      const userData = {
        id: '1',
        email: formData.email,
        role: formData.role,
        name: 'Dr. Sarah Johnson',
        permissions: ['genomic_analysis', 'variant_calling', 'data_visualization', 'pipeline_access'],
        institution: 'GenomeMed Precision Institute',
        department: 'Computational Biology'
      };
      
      localStorage.setItem('genomemed_user', JSON.stringify(userData));
      onLogin(userData);
      onClose();
    } catch (err) {
      setError('Authentication failed. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  const handleChange = (e) => {
    setFormData({
      ...formData,
      [e.target.name]: e.target.value
    });
  };

  return (
    <div className="login-overlay">
      <div className="login-form">
        <div className="login-header">
          <h2>🧬 GenomeMed Data Portal</h2>
          <button className="close-btn" onClick={onClose}>×</button>
        </div>
        
        <form onSubmit={handleSubmit}>
          <div className="form-group">
            <label>Email Address</label>
            <input
              type="email"
              name="email"
              value={formData.email}
              onChange={handleChange}
              required
              placeholder="scientist@genomemed.org"
            />
          </div>
          
          <div className="form-group">
            <label>Password</label>
            <input
              type="password"
              name="password"
              value={formData.password}
              onChange={handleChange}
              required
              placeholder="Enter your secure password"
            />
          </div>
          
          <div className="form-group">
            <label>Role</label>
            <select
              name="role"
              value={formData.role}
              onChange={handleChange}
              required
            >
              <option value="data_scientist">Data Scientist</option>
              <option value="bioinformatician">Bioinformatician</option>
              <option value="researcher">Researcher</option>
              <option value="clinician">Clinician</option>
              <option value="admin">Administrator</option>
            </select>
          </div>
          
          {error && <div className="error-message">{error}</div>}
          
          <button 
            type="submit" 
            className={`login-btn ${loading ? 'loading' : ''}`}
            disabled={loading}
          >
            {loading ? 'Authenticating...' : 'Access Data Portal'}
          </button>
        </form>
        
        <div className="login-footer">
          <p>🔒 HIPAA Compliant • 256-bit Encryption • Multi-Factor Authentication</p>
        </div>
      </div>
    </div>
  );
};

export default LoginForm;