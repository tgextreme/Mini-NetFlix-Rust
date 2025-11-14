function HomePage() {
  const handleLogout = () => {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    window.location.href = '/login';
  };

  return (
    <div style={{ 
      minHeight: '100vh', 
      background: 'linear-gradient(135deg, #1a1a1a 0%, #2d2d2d 100%)',
      color: 'white',
      fontFamily: 'Arial, sans-serif'
    }}>
      <nav style={{
        background: 'rgba(0,0,0,0.5)',
        borderBottom: '1px solid #333',
        padding: '0 20px'
      }}>
        <div style={{
          maxWidth: '1200px',
          margin: '0 auto',
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
          height: '64px'
        }}>
          <h1 style={{ color: '#dc2626', fontSize: '2rem', fontWeight: 'bold', margin: 0 }}>
            RUSTFLIX
          </h1>
          <div style={{ display: 'flex', alignItems: 'center', gap: '15px' }}>
            <span style={{ color: '#ccc' }}>¡Bienvenido!</span>
            <button onClick={handleLogout} style={{ background: '#dc2626', color: 'white', border: 'none', padding: '8px 16px', borderRadius: '6px', cursor: 'pointer', fontWeight: 'bold' }}>
              Cerrar Sesión
            </button>
          </div>
        </div>
      </nav>
      <div style={{ maxWidth: '1200px', margin: '0 auto', padding: '50px 20px', textAlign: 'center' }}>
        <h2 style={{ fontSize: '3rem', fontWeight: 'bold', color: 'white', marginBottom: '20px' }}>
          Bienvenido a RustFlix 🦀
        </h2>
        <div style={{ background: '#333', borderRadius: '10px', padding: '40px', maxWidth: '600px', margin: '0 auto' }}>
          <h3 style={{ color: 'white', fontSize: '1.5rem', marginBottom: '20px' }}>¡Autenticación Exitosa!</h3>
          <div style={{ background: 'rgba(34, 197, 94, 0.1)', border: '1px solid #22c55e', borderRadius: '10px', padding: '20px' }}>
            <p style={{ color: '#22c55e', fontWeight: 'bold', margin: 0 }}>
              🎉 Proyecto RustFlix funcionando correctamente
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}

export default HomePage;
