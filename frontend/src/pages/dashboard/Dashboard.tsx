import { useEffect, useState } from 'react';
import api from '../../services/api';
import { Shield, FileText, CheckCircle, AlertTriangle, Cpu, Terminal, Users, Database } from 'lucide-react';

interface DashboardStats {
  institutionName: string;
  overallScore: number;
  dpdpStatus: string;
  activeAssessments: number;
  openGaps: number;
  databaseStatus: string;
  aiServiceStatus: string;
}

export default function Dashboard() {
  const [stats, setStats] = useState<DashboardStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    api.get('/dashboard/stats')
      .then((res) => {
        setStats(res.data);
        setLoading(false);
      })
      .catch((err) => {
        console.error(err);
        setError('Unable to fetch live metrics from PostgreSQL database. Ensure the backend and database services are running.');
        setLoading(false);
      });
  }, []);

  return (
    <div style={{
      minHeight: '100vh',
      backgroundColor: '#0a0d14',
      backgroundImage: 'radial-gradient(circle at 50% 0%, #1e1b4b 0%, #0a0d14 70%)',
      padding: '2.5rem',
      boxSizing: 'border-box'
    }}>
      {/* Header */}
      <header style={{
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        borderBottom: '1px solid #1f2937',
        paddingBottom: '1.5rem',
        marginBottom: '2.5rem'
      }}>
        <div>
          <h1 style={{
            fontFamily: "'Outfit', sans-serif",
            fontSize: '2.2rem',
            fontWeight: 800,
            margin: 0,
            background: 'linear-gradient(to right, #a5b4fc, #6366f1)',
            WebkitBackgroundClip: 'text',
            WebkitTextFillColor: 'transparent'
          }}>ComplySense Dashboard</h1>
          <p style={{ color: '#9ca3af', fontSize: '0.95rem', marginTop: '0.4rem', margin: 0 }}>
            AI-Assisted Governance, Risk & Audit Readiness
          </p>
        </div>
        
        {/* Status Indicators */}
        <div style={{ display: 'flex', gap: '1.2rem' }}>
          <div style={{
            display: 'flex',
            alignItems: 'center',
            gap: '0.5rem',
            fontSize: '0.85rem',
            padding: '0.4rem 0.8rem',
            borderRadius: '9999px',
            backgroundColor: '#111827',
            border: '1px solid #1f2937'
          }}>
            <Database size={14} color={stats?.databaseStatus === 'CONNECTED' ? '#10b981' : '#ef4444'} />
            <span style={{ color: '#d1d5db' }}>DB:</span>
            <span style={{ color: stats?.databaseStatus === 'CONNECTED' ? '#10b981' : '#ef4444', fontWeight: 600 }}>
              {stats?.databaseStatus || 'DISCONNECTED'}
            </span>
          </div>

          <div style={{
            display: 'flex',
            alignItems: 'center',
            gap: '0.5rem',
            fontSize: '0.85rem',
            padding: '0.4rem 0.8rem',
            borderRadius: '9999px',
            backgroundColor: '#111827',
            border: '1px solid #1f2937'
          }}>
            <Cpu size={14} color={stats?.aiServiceStatus === 'ONLINE' ? '#a78bfa' : '#ef4444'} />
            <span style={{ color: '#d1d5db' }}>AI Service:</span>
            <span style={{ color: stats?.aiServiceStatus === 'ONLINE' ? '#a78bfa' : '#ef4444', fontWeight: 600 }}>
              {stats?.aiServiceStatus || 'OFFLINE'}
            </span>
          </div>
        </div>
      </header>

      {/* Main Content Area */}
      {loading ? (
        <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', height: '50vh' }}>
          <div style={{
            border: '3px solid #1e293b',
            borderTop: '3px solid #6366f1',
            borderRadius: '50%',
            width: '40px',
            height: '40px',
            animation: 'spin 1s linear infinite'
          }}></div>
          <style>{`@keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }`}</style>
        </div>
      ) : error ? (
        <div style={{
          backgroundColor: '#ef444415',
          border: '1px solid #ef444430',
          borderRadius: '12px',
          padding: '1.5rem',
          color: '#fca5a5',
          marginBottom: '2rem',
          display: 'flex',
          gap: '1rem',
          alignItems: 'center'
        }}>
          <AlertTriangle size={24} />
          <div>
            <h4 style={{ margin: 0, fontWeight: 700, fontSize: '1.05rem' }}>Database / System Connection Alert</h4>
            <p style={{ margin: '0.4rem 0 0 0', fontSize: '0.9rem', color: '#fca5a5bb' }}>{error}</p>
          </div>
        </div>
      ) : (
        <>
          {/* Main Institution Card */}
          <div style={{
            background: 'linear-gradient(135deg, #111827 0%, #1e1b4b10 100%)',
            border: '1px solid #1f2937',
            borderRadius: '16px',
            padding: '2rem',
            marginBottom: '2.5rem',
            boxShadow: '0 10px 15px -3px rgba(0,0,0,0.3)'
          }}>
            <h2 style={{ fontSize: '1.5rem', fontWeight: 700, margin: '0 0 0.5rem 0', color: '#f3f4f6' }}>
              Welcome, {stats?.institutionName}
            </h2>
            <p style={{ margin: 0, color: '#9ca3af', fontSize: '0.95rem' }}>
              Your continuous security governance index is currently active. Browse framework statuses, manage audit logs, and trigger policy generation below.
            </p>
          </div>

          {/* Stats Grid */}
          <div style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))',
            gap: '1.5rem',
            marginBottom: '3rem'
          }}>
            {/* Stat 1 */}
            <div style={{
              backgroundColor: '#111827',
              border: '1px solid #1f2937',
              borderRadius: '12px',
              padding: '1.5rem',
              position: 'relative',
              overflow: 'hidden'
            }}>
              <span style={{ color: '#9ca3af', fontSize: '0.85rem', fontWeight: 600 }}>OVERALL COMPLIANCE SCORE</span>
              <div style={{ fontSize: '2.2rem', fontWeight: 800, color: '#6366f1', marginTop: '0.5rem' }}>
                {stats?.overallScore}%
              </div>
              <div style={{
                position: 'absolute',
                right: '1rem',
                bottom: '1rem',
                opacity: 0.1,
                color: '#6366f1'
              }}><Shield size={60} /></div>
            </div>

            {/* Stat 2 */}
            <div style={{
              backgroundColor: '#111827',
              border: '1px solid #1f2937',
              borderRadius: '12px',
              padding: '1.5rem',
              position: 'relative',
              overflow: 'hidden'
            }}>
              <span style={{ color: '#9ca3af', fontSize: '0.85rem', fontWeight: 600 }}>DPDP 2023 COMPLIANCE</span>
              <div style={{ fontSize: '2.2rem', fontWeight: 800, color: '#10b981', marginTop: '0.5rem' }}>
                {stats?.dpdpStatus}
              </div>
              <div style={{
                position: 'absolute',
                right: '1rem',
                bottom: '1rem',
                opacity: 0.1,
                color: '#10b981'
              }}><CheckCircle size={60} /></div>
            </div>

            {/* Stat 3 */}
            <div style={{
              backgroundColor: '#111827',
              border: '1px solid #1f2937',
              borderRadius: '12px',
              padding: '1.5rem',
              position: 'relative',
              overflow: 'hidden'
            }}>
              <span style={{ color: '#9ca3af', fontSize: '0.85rem', fontWeight: 600 }}>ACTIVE ASSESSMENTS</span>
              <div style={{ fontSize: '2.2rem', fontWeight: 800, color: '#f59e0b', marginTop: '0.5rem' }}>
                {stats?.activeAssessments}
              </div>
              <div style={{
                position: 'absolute',
                right: '1rem',
                bottom: '1rem',
                opacity: 0.1,
                color: '#f59e0b'
              }}><FileText size={60} /></div>
            </div>

            {/* Stat 4 */}
            <div style={{
              backgroundColor: '#111827',
              border: '1px solid #1f2937',
              borderRadius: '12px',
              padding: '1.5rem',
              position: 'relative',
              overflow: 'hidden'
            }}>
              <span style={{ color: '#9ca3af', fontSize: '0.85rem', fontWeight: 600 }}>OPEN MITIGATION GAPS</span>
              <div style={{ fontSize: '2.2rem', fontWeight: 800, color: '#ef4444', marginTop: '0.5rem' }}>
                {stats?.openGaps}
              </div>
              <div style={{
                position: 'absolute',
                right: '1rem',
                bottom: '1rem',
                opacity: 0.1,
                color: '#ef4444'
              }}><AlertTriangle size={60} /></div>
            </div>
          </div>

          {/* Platforms/Features Grid */}
          <div style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fit, minmax(300px, 1fr))',
            gap: '2rem'
          }}>
            {/* Framework Mapping Card */}
            <div style={{
              backgroundColor: '#111827',
              border: '1px solid #1f2937',
              borderRadius: '16px',
              padding: '1.8rem',
              display: 'flex',
              flexDirection: 'column',
              justifyContent: 'space-between'
            }}>
              <div>
                <div style={{ display: 'flex', alignItems: 'center', gap: '0.8rem', marginBottom: '1rem' }}>
                  <div style={{ backgroundColor: '#1e1b4b', padding: '0.6rem', borderRadius: '8px', color: '#818cf8' }}>
                    <Shield size={20} />
                  </div>
                  <h3 style={{ margin: 0, fontSize: '1.2rem', fontWeight: 700 }}>Continuous Mapping Engine</h3>
                </div>
                <p style={{ margin: 0, color: '#9ca3af', fontSize: '0.9rem', lineHeight: '1.5' }}>
                  Evaluate one compliance control dynamically and map it across the DPDP Act 2023, ISO 27001, and NIST CSF. View domain status, evidence linkages, and generate compliance logs instantly.
                </p>
              </div>
              <button style={{
                backgroundColor: '#1e293b',
                border: '1px solid #334155',
                color: '#f8fafc',
                padding: '0.6rem 1.2rem',
                borderRadius: '8px',
                fontWeight: 600,
                fontSize: '0.85rem',
                marginTop: '1.5rem',
                cursor: 'pointer',
                transition: 'background-color 0.2s'
              }} onMouseOver={(e) => e.currentTarget.style.backgroundColor = '#334155'}
                 onMouseOut={(e) => e.currentTarget.style.backgroundColor = '#1e293b'}>
                View Framework Maps
              </button>
            </div>

            {/* AI Policy Generator Card */}
            <div style={{
              backgroundColor: '#111827',
              border: '1px solid #1f2937',
              borderRadius: '16px',
              padding: '1.8rem',
              display: 'flex',
              flexDirection: 'column',
              justifyContent: 'space-between'
            }}>
              <div>
                <div style={{ display: 'flex', alignItems: 'center', gap: '0.8rem', marginBottom: '1rem' }}>
                  <div style={{ backgroundColor: '#1e1b4b', padding: '0.6rem', borderRadius: '8px', color: '#c084fc' }}>
                    <Cpu size={20} />
                  </div>
                  <h3 style={{ margin: 0, fontSize: '1.2rem', fontWeight: 700 }}>AI Policy Copilot</h3>
                </div>
                <p style={{ margin: 0, color: '#9ca3af', fontSize: '0.9rem', lineHeight: '1.5' }}>
                  Draft custom policies matching local and international standards using localized models. ComplySense pulls parameters straight from active databases to feed context-aware generation.
                </p>
              </div>
              <button style={{
                backgroundColor: '#6366f1',
                border: 'none',
                color: '#ffffff',
                padding: '0.6rem 1.2rem',
                borderRadius: '8px',
                fontWeight: 600,
                fontSize: '0.85rem',
                marginTop: '1.5rem',
                cursor: 'pointer',
                transition: 'background-color 0.2s'
              }} onMouseOver={(e) => e.currentTarget.style.backgroundColor = '#4f46e5'}
                 onMouseOut={(e) => e.currentTarget.style.backgroundColor = '#6366f1'}>
                Draft Custom Policy
              </button>
            </div>
          </div>
        </>
      )}
    </div>
  );
}
