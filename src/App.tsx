import './App.css'

// 👇 STEG 1: Bytt ut med DITT eget navn, så bygg og deploy (se README.md)
const DITT_NAVN = 'Ola Nordmann'

function App() {
  return (
    <div className="page">
      <header className="topbar">
        <span className="logo">Bekk</span>
        <span className="tagline">Faggruppe · Sky sommer 25</span>
      </header>

      <main className="hero">
        <p className="eyebrow">Hei, jeg heter</p>
        <h1 className="name">{DITT_NAVN}</h1>
        <p className="lead">
          …og dette er min helt egen nettside, kjørende i en Docker-container på
          Azure Container Apps 🚀
        </p>

        <div className="badges">
          <span className="badge">Vite</span>
          <span className="badge">React</span>
          <span className="badge">Docker</span>
          <span className="badge badge--accent">Azure</span>
        </div>
      </main>

      <section className="cards">
        <article className="card">
          <h2>1 · Endre koden</h2>
          <p>
            Skriv navnet ditt i <code>DITT_NAVN</code> øverst i{' '}
            <code>src/App.tsx</code>.
          </p>
        </article>
        <article className="card">
          <h2>2 · Bygg image</h2>
          <p>
            Pakk appen inn i et Docker-image med den ferdige{' '}
            <code>Dockerfile</code>.
          </p>
        </article>
        <article className="card">
          <h2>3 · Push til ACR</h2>
          <p>Last opp imaget til Azure Container Registry.</p>
        </article>
        <article className="card card--accent">
          <h2>4 · Se den live</h2>
          <p>Lag en Container App og åpne din egen URL.</p>
        </article>
      </section>

      <footer className="footer">
        <span>Laget av {DITT_NAVN} · Bekk</span>
      </footer>
    </div>
  )
}

export default App
