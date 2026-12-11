class PortalController < ActionController::Base
  def index
    @doctors_count = safe_count { Doctor.active.count }
    @specialties_count = safe_count { Doctor.active.distinct.count(:specialization) }
    @reservations_count = safe_count { Appointment.where.not(status: 'cancelled').count }
    render html: portal_html.html_safe, layout: false
  end

  private

  def safe_count
    yield
  rescue StandardError
    0
  end

  def portal_html
    <<~HTML
      <!DOCTYPE html>
      <html lang="en">
      <head>
        <meta charset="UTF-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1.0" />
        <link rel="icon" type="image/svg+xml" href="/favicon.svg" />
        <title>Health Clinic API — Rails 7.2 &amp; OpenAPI 3.0</title>
        <style>
          :root {
            --bg: #F6FAFA; --surface: #FFFFFF; --border: #DCE7E7;
            --ink: #0F172A; --muted: #475569; --teal: #0D9488;
            --teal-dark: #0F766E; --mint: #CCFBF1; --coral: #F43F5E;
          }
          * { box-sizing: border-box; }
          body {
            margin: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background: var(--bg); color: var(--ink); line-height: 1.6;
          }
          .wrap { max-width: 960px; margin: 0 auto; padding: 48px 24px 64px; }
          .badge {
            display: inline-flex; align-items: center; gap: 8px;
            background: var(--mint); color: var(--teal-dark); font-weight: 700;
            font-size: 13px; padding: 6px 14px; border-radius: 999px;
          }
          .dot { width: 8px; height: 8px; border-radius: 50%; background: var(--teal); }
          h1 { font-size: clamp(2rem, 4vw, 2.75rem); margin: 18px 0 10px; letter-spacing: -0.02em; }
          .lead { color: var(--muted); font-size: 1.08rem; max-width: 680px; margin: 0 0 28px; }
          .actions { display: flex; flex-wrap: wrap; gap: 12px; margin-bottom: 36px; }
          .btn {
            display: inline-flex; align-items: center; gap: 8px; text-decoration: none;
            font-weight: 600; padding: 12px 22px; border-radius: 12px; transition: all 0.2s;
          }
          .btn-primary { background: var(--teal); color: #fff; }
          .btn-primary:hover { background: var(--teal-dark); }
          .btn-secondary { background: var(--surface); color: var(--ink); border: 1px solid var(--border); }
          .btn-secondary:hover { border-color: var(--teal); color: var(--teal-dark); }
          .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 16px; margin-bottom: 32px; }
          .card { background: var(--surface); border: 1px solid var(--border); border-radius: 16px; padding: 20px; }
          .metric { font-size: 2rem; font-weight: 800; color: var(--teal-dark); line-height: 1.1; }
          .label { font-size: 0.875rem; color: var(--muted); margin-top: 6px; }
          .endpoints { background: var(--surface); border: 1px solid var(--border); border-radius: 16px; padding: 24px; }
          .endpoints h2 { margin-top: 0; font-size: 1.2rem; }
          .ep { display: flex; flex-wrap: wrap; align-items: center; gap: 10px; padding: 10px 0; border-bottom: 1px solid var(--border); font-size: 0.92rem; }
          .ep:last-child { border-bottom: none; }
          .method { font-family: ui-monospace, monospace; font-weight: 700; font-size: 0.78rem; padding: 3px 8px; border-radius: 6px; }
          .get { background: #CCFBF1; color: #0F766E; }
          .post { background: #E0F2FE; color: #0369A1; }
          .patch { background: #FEF3C7; color: #B45309; }
          code { font-family: ui-monospace, SFMono-Regular, monospace; font-size: 0.88rem; }
          footer { margin-top: 40px; padding-top: 20px; border-top: 1px solid var(--border); color: var(--muted); font-size: 0.9rem; display: flex; justify-content: space-between; flex-wrap: wrap; gap: 12px; }
          footer a { color: var(--teal-dark); text-decoration: none; font-weight: 600; }
        </style>
      </head>
      <body>
        <main class="wrap">
          <span class="badge"><span class="dot"></span> API Online &bull; Rails 7.2 + PostgreSQL</span>
          <h1>Health Clinic REST API</h1>
          <p class="lead">
            Clinical appointment booking, trilingual specialist directory, live slot availability,
            iCalendar exports, real OpenFDA &amp; NIH medical references, and AI Care Navigation.
          </p>
          <div class="actions">
            <a class="btn btn-primary" href="/api-docs">Open Interactive Swagger Docs (/api-docs)</a>
            <a class="btn btn-secondary" href="/up">Health Check (/up)</a>
            <a class="btn btn-secondary" href="/api/v1/stats">Live Clinic Stats JSON</a>
          </div>
          <section class="grid">
            <div class="card"><div class="metric">#{@doctors_count}</div><div class="label">Active Specialists</div></div>
            <div class="card"><div class="metric">#{@specialties_count}</div><div class="label">Medical Specialties</div></div>
            <div class="card"><div class="metric">#{@reservations_count}</div><div class="label">Active Reservations</div></div>
          </section>
          <section class="endpoints">
            <h2>Quick Endpoint Reference (/api/v1)</h2>
            <div class="ep"><span class="method post">POST</span><code>/api/v1/demo_login</code><span>1-Click Demo Patient JWT Auth</span></div>
            <div class="ep"><span class="method get">GET</span><code>/api/v1/doctors</code><span>Filterable, trilingual specialist directory</span></div>
            <div class="ep"><span class="method get">GET</span><code>/api/v1/doctors/:id/availability?date=YYYY-MM-DD</code><span>Live bookable time slots</span></div>
            <div class="ep"><span class="method post">POST</span><code>/api/v1/reservations</code><span>Create appointment (double-booking protected)</span></div>
            <div class="ep"><span class="method get">GET</span><code>/api/v1/reservations/:id/calendar.ics</code><span>Downloadable iCalendar invite</span></div>
            <div class="ep"><span class="method get">GET</span><code>/api/v1/health_reference/medications?q=ibuprofen</code><span>OpenFDA Drug Label proxy</span></div>
            <div class="ep"><span class="method get">GET</span><code>/api/v1/health_reference/conditions?q=migraine</code><span>NIH ClinicalTables proxy</span></div>
            <div class="ep"><span class="method post">POST</span><code>/api/v1/ai_triage</code><span>Trilingual AI Care Navigator</span></div>
          </section>
          <footer>
            <span>Health Clinic API &bull; OpenAPI 3.0</span>
            <span>Designed &amp; Built by <a href="https://ajrass.vercel.app" target="_blank" rel="noopener">Ajrass Tajemouti</a></span>
          </footer>
        </main>
      </body>
      </html>
    HTML
  end
end
