<a name="readme-top"></a>

<div align="center">
  <img src="public/brand/ajrass-logo-3d.svg" alt="Ajrass Brand Logo" width="120" />
  <h1>Health Clinic API</h1>
  <p><strong>Rails 7.2 REST API &bull; PostgreSQL &bull; Interactive OpenAPI 3.0 Swagger &bull; Real Medical APIs (OpenFDA &amp; NIH) &bull; Trilingual AI Care Navigator</strong></p>
</div>

---

# 📗 Table of Contents

- [📖 About the Project](#about-project)
  - [🛠 Built With](#built-with)
    - [Tech Stack](#tech-stack)
    - [Key Features](#key-features)
  - [🚀 Live Demo](#live-demo)
  - [Kanban Board](#kanban-board)
- [💻 Getting Started](#getting-started)
  - [Setup](#setup)
  - [Prerequisites](#prerequisites)
  - [Install](#install)
  - [Usage](#usage)
  - [Run tests](#run-tests)
  - [Front-end Project](#front-end)
- [👥 Authors](#authors)
- [🔭 Future Features](#future-features)
- [🤝 Contributing](#contributing)
- [⭐️ Show your support](#support)
- [🙏 Acknowledgements](#acknowledgements)
- [📝 License](#license)

# 📖 Health Clinic API <a name="about-project"></a>

**Health Clinic API** is the Ruby on Rails 7.2 + PostgreSQL back-end API for the **Health Clinic** medical appointments platform. It powers JWT authentication (including 1-click demo patient access), a trilingual (`EN`/`FR`/`AR`) specialist directory with clinic coordinates, double-booking-protected reservations with live slot availability and `.ics` calendar exports, verified patient reviews, real-time public medical reference proxies (**OpenFDA** & **NIH ClinicalTables**), a trilingual **AI Care Navigator**, a branded API portal at `/`, and interactive **Swagger UI** documentation at `/api-docs`.

## 🛠 Built With <a name="built-with"></a>

### Tech Stack <a name="tech-stack"></a>

- **Ruby 3.4.9 & Ruby on Rails 7.2 (API Mode)**
- **PostgreSQL**
- **JWT + bcrypt**
- **RSpec + rswag (OpenAPI 3.0 / Swagger UI)**
- **OpenFDA Drug Label API & NIH ClinicalTables API**

### Key Features <a name="key-features"></a>

- **Authentication & 1-Click Demo Login:** `POST /api/v1/login`, `POST /api/v1/signup`, `POST /api/v1/demo_login`.
- **Trilingual Doctor Directory & Reviews:** Filterable search (including `en`/`fr`/`ar` JSONB translations), live availability slots, soft-delete management, and automatic average rating recalculation from patient reviews.
- **Smart Reservations & Calendar Export:** Double-booking prevention on `(doctor_id, date, time_slot)`, reschedule/cancel updates, and downloadable `.ics` iCalendar invites.
- **Real Medical Reference Proxy:** Cached server-side lookups against **OpenFDA** (`/api/v1/health_reference/medications`) and **NIH ClinicalTables** (`/api/v1/health_reference/conditions`) with safe fallbacks.
- **AI Care Navigator:** `POST /api/v1/ai_triage` powered by Gemini (`GEMINI_API_KEY`) with a trilingual deterministic clinical fallback engine.
- **Interactive Swagger UI (`/api-docs`) & API Portal (`/`):** Try every endpoint live in the browser.

## 🚀 Live Demo <a name="live-demo"></a>

- [Live API Portal](https://medical-appointments-booking-wizard.onrender.com/)
- [Interactive Swagger Docs (`/api-docs`)](https://medical-appointments-booking-wizard.onrender.com/api-docs)

## Kanban Board <a name="kanban-board"></a>

- Kanban board [Link](https://github.com/users/tajemouti/projects/2/).
- Kanban board initial state [screenshots](https://drive.google.com/drive/folders/11Uh-CsI_r65uAamgyMZMkqwdepEgTCUx?usp=sharing).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## 💻 Getting Started <a name="getting-started"></a>

### Setup <a name="setup"></a>

Clone this repository:

```bash
git clone https://github.com/tajemouti/medical-appointments-back-end.git
cd medical-appointments-back-end
```

You can also clone the front-end project:

```bash
git clone https://github.com/tajemouti/medical-appointments-front-end.git
```

### Prerequisites <a name="prerequisites"></a>

- Ruby 3.4.9
- PostgreSQL 14+
- Bundler

### Install <a name="install"></a>

```bash
cp .env.example .env
bundle install
bin/rails db:prepare
```

### Usage <a name="usage"></a>

```bash
bin/rails server
```

Visit `http://localhost:3000` for the API Portal or `http://localhost:3000/api-docs` for Interactive Swagger UI.

### Run tests <a name="run-tests"></a>

```bash
bundle exec rspec
bundle exec rubocop
bundle exec rake rswag:specs:swaggerize
```

### Front-end Project <a name="front-end"></a>

Front-end project [link](https://github.com/tajemouti/medical-appointments-front-end).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## 👥 Authors <a name="authors"></a>

- GitHub: [@Shah](https://github.com/shahzaman900)
- GitHub: [@Wonde](https://github.com/wacoo)
- GitHub: [@Enoch](https://github.com/Bettenoch)
- GitHub: [@Ajrass](https://github.com/tajemouti) — Portfolio: [ajrass.vercel.app](https://ajrass.vercel.app)

## 🔭 Future Features <a name="future-features"></a>

- **Automated Email & SMS Appointment Reminders**
- **Telehealth WebRTC Video Rooms**
- **Clinic Analytics & Exportable Reports**

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## 🤝 Contributing <a name="contributing"></a>

Contributions, issues, and feature requests are welcome!

Feel free to check the [issues page](../../issues/).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## ⭐️ Show your support <a name="support"></a>

Kindly give this project a star if you like it.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## 🙏 Acknowledgments <a name="acknowledgements"></a>

We would like to thank **Microverse**.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## 📝 License <a name="license"></a>

This project is [MIT](/LICENSE) licensed.

<p align="right">(<a href="#readme-top">back to top</a>)</p>
