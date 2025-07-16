import React from 'react';
import '../styles/Header.css';

const Header = ({ onLoginClick }) => {
  return (
    <header className="app-header">
      <div className="header-content">
        <h1>GenomeMed Precision Institute</h1>
        <p className="tagline">Advancing Healthcare Through Genomic Intelligence & Innovation</p>
        <nav className="main-nav">
          <a href="#home" className="nav-link">Home</a>
          <a href="#services" className="nav-link">Services</a>
          <a href="#research" className="nav-link">Research</a>
          <a href="#resources" className="nav-link">Resources</a>
          <a href="#team" className="nav-link">Team</a>
          <a href="#contact" className="nav-link">Contact</a>
          <button 
            className="nav-link login-button" 
            onClick={onLoginClick}
          >
            🔬 Data Portal
          </button>
        </nav>
      </div>
    </header>
  );
};

export default Header;