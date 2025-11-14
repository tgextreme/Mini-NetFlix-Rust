import { useState } from 'react';

function RegisterPage() {
  const [email, setEmail] = useState('');
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: any) => {
    e.preventDefault();
    setError('');
    if (password !== confirmPassword) {
      setError('Las contraseñas no coinciden');
      return;
    }
    setLoading(true);
    try {
      const response = await fetch('http://localhost:3000/api/auth/register', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email, username, password }),
      });
      const data = await response.json();
      if (response.ok) {
        localStorage.setItem('token', data.token);
        localStorage.setItem('user', JSON.stringify(data.user));
        window.location.href = '/';
      } else {
        setError(data.error || 'Error al registrar usuario');
      }
    } catch (err: any) {
      setError(err.message || 'Error al registrar usuario');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={{ minHeight: '100vh', background: 'linear-gradient(135deg, #1a1a1a 0%, #2d2d2d 100%)', display: 'flex', alignItems: 'center', justifyContent: 'center', padding: '20px' }}>
      <div style={{ maxWidth: '400px', width: '100%' }}>
        <div style={{ textAlign: 'center', marginBottom: '30px' }}>
          <h1 style={{ fontSize: '3rem', fontWeight: 'bold', color: '#dc2626', margin: 0 }}>RUSTFLIX</h1>
          <p style={{ color: '#999', margin: '10px 0 0 0' }}>Crea tu cuenta</p>
        </div>
        <form onSubmit={handleSubmit} style={{ background: '#333', padding: '30px', borderRadius: '10px' }}>
          {error && <div style={{ background: 'rgba(239, 68, 68, 0.1)', border: '1px solid #ef4444', color: '#ef4444', padding: '10px', borderRadius: '6px', marginBottom: '20px', fontSize: '14px' }}>{error}</div>}
          <div style={{ marginBottom: '20px' }}>
            <label style={{ display: 'block', color: 'white', fontWeight: 'bold', marginBottom: '5px' }}>Email</label>
            <input type="email" value={email} onChange={(e) => setEmail(e.target.value)} required style={{ width: '100%', padding: '12px', background: '#555', border: '1px solid #666', borderRadius: '6px', color: 'white', fontSize: '16px' }} />
          </div>
          <div style={{ marginBottom: '20px' }}>
            <label style={{ display: 'block', color: 'white', fontWeight: 'bold', marginBottom: '5px' }}>Usuario</label>
            <input type="text" value={username} onChange={(e) => setUsername(e.target.value)} required style={{ width: '100%', padding: '12px', background: '#555', border: '1px solid #666', borderRadius: '6px', color: 'white', fontSize: '16px' }} />
          </div>
          <div style={{ marginBottom: '20px' }}>
            <label style={{ display: 'block', color: 'white', fontWeight: 'bold', marginBottom: '5px' }}>Contraseña</label>
            <input type="password" value={password} onChange={(e) => setPassword(e.target.value)} required style={{ width: '100%', padding: '12px', background: '#555', border: '1px solid #666', borderRadius: '6px', color: 'white', fontSize: '16px' }} />
          </div>
          <div style={{ marginBottom: '25px' }}>
            <label style={{ display: 'block', color: 'white', fontWeight: 'bold', marginBottom: '5px' }}>Confirmar Contraseña</label>
            <input type="password" value={confirmPassword} onChange={(e) => setConfirmPassword(e.target.value)} required style={{ width: '100%', padding: '12px', background: '#555', border: '1px solid #666', borderRadius: '6px', color: 'white', fontSize: '16px' }} />
          </div>
          <button type="submit" disabled={loading} style={{ width: '100%', background: loading ? '#666' : '#dc2626', color: 'white', border: 'none', padding: '12px', borderRadius: '6px', fontSize: '16px', fontWeight: 'bold', cursor: loading ? 'not-allowed' : 'pointer', marginBottom: '20px' }}>
            {loading ? 'Registrando...' : 'Registrarse'}
          </button>
          <p style={{ textAlign: 'center', margin: 0, color: '#999' }}>
            ¿Ya tienes una cuenta? <a href="/login" style={{ color: '#dc2626', textDecoration: 'none', fontWeight: 'bold' }}>Inicia sesión</a>
          </p>
        </form>
      </div>
    </div>
  );
}

export default RegisterPage;
