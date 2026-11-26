// =========================================================================
// GLOBAL CONSTANTS — Update external links here
// =========================================================================
const DATA_JSON_URL =
  "https://raw.githubusercontent.com/iamwsumit/manit/refs/heads/main/data.json";

// Insert your Google Form link for students to submit Notes / PYPs / Books
const UPLOAD_CONTENT_FORM_URL =
  "https://forms.gle/Zzrpcy7f5z2AGcGS6";

const CONTACT_EMAIL_URL = "mailto:me@sumitkmr.com";
const TELEGRAM_URL = "https://t.me/imwsumit";

// =========================================================================
// SHARED HEADER & FOOTER TEMPLATES
// =========================================================================
const navbar = `<div class="container">
  <nav class="portal-navbar py-3">
    <div class="portal-nav-top">
      <a
        href="/"
        class="d-flex align-items-center text-decoration-none link-body-emphasis"
      >
        <img
          src="/assets/manit.png"
          alt="MANIT logo"
          height="40px"
          class="me-2 me-sm-3"
        />
        <span class="portal-brand-text">MANIT Study Portal</span>
      </a>

      <button
        type="button"
        id="nav-toggle-btn"
        class="nav-toggle-btn"
        aria-label="Toggle navigation menu"
        aria-expanded="false"
        aria-controls="portal-nav-menu"
      >
        <i class="fa-solid fa-bars"></i>
      </button>
    </div>

    <div id="portal-nav-menu" class="portal-nav-menu">
      <ul class="nav nav-pills portal-nav-list">
        <li id="home" class="nav-item">
          <a href="/" class="nav-link" aria-current="page">Home</a>
        </li>
        <li id="syllabus" class="nav-item">
          <a href="/syllabus.html" class="nav-link">Schemes &amp; Syllabus</a>
        </li>
        <li id="upload-content" class="nav-item">
          <a
            href="${UPLOAD_CONTENT_FORM_URL}"
            target="_blank"
            rel="noopener noreferrer"
            class="nav-link"
          >
            <i class="fa-solid fa-cloud-arrow-up me-1"></i>Upload Content
          </a>
        </li>
        <li id="contact" class="nav-item">
          <a href="${CONTACT_EMAIL_URL}" class="nav-link">Contact</a>
        </li>
        <li class="nav-item portal-nav-cta">
          <a
            href="/download/"
            class="btn btn-primary fw-semibold px-3 w-100"
            style="border-radius: 8px;"
          >
            <i class="fa-solid fa-download me-1"></i>Download App
          </a>
        </li>
      </ul>
    </div>
  </nav>
</div>`;

const footer = `<div class="container">
  <footer class="portal-footer my-3 py-2">
    <span class="text-body-secondary footer-credit">Made by Sumit Kumar (NITB'28)</span>

    <ul class="list-unstyled d-flex align-items-center justify-content-center m-0 gap-3 footer-socials">
      <li>
        <a
          class="text-body-secondary"
          href="${TELEGRAM_URL}"
          target="_blank"
          rel="noopener noreferrer"
          aria-label="Telegram"
          title="Telegram"
        >
          <i class="fa-brands fa-telegram"></i>
        </a>
      </li>
      <li>
        <a
          class="text-body-secondary"
          href="https://linkedin.com/in/iamwsumit"
          target="_blank"
          rel="noopener noreferrer"
          aria-label="LinkedIn"
          title="LinkedIn"
        >
          <i class="fa-brands fa-linkedin-in"></i>
        </a>
      </li>
      <li>
        <a
          class="text-body-secondary"
          href="${CONTACT_EMAIL_URL}"
          aria-label="Email"
          title="Email"
        >
          <i class="fa-regular fa-envelope"></i>
        </a>
      </li>
      <li>
        <a
          class="text-body-secondary"
          href="https://github.com/iamwsumit"
          target="_blank"
          rel="noopener noreferrer"
          aria-label="GitHub"
          title="GitHub"
        >
          <i class="fa-brands fa-github"></i>
        </a>
      </li>
    </ul>
  </footer>
</div>`;

// =========================================================================
// REUSABLE PORTAL COMPONENTS & HELPERS
// =========================================================================
window.PortalComponents = {
  /**
   * Fetches data.json (checks relative ../data.json first for local root preview,
   * then falls back to raw GitHub CDN).
   */
  async loadData() {
    const timestamp = new Date().getTime();
    let res = await fetch(`../data.json?_=${timestamp}`).catch(() => null);
    if (!res || !res.ok) {
      res = await fetch(`${DATA_JSON_URL}?_=${timestamp}`);
    }
    if (!res.ok) {
      throw new Error(`HTTP ${res.status}`);
    }
    return await res.json();
  },

  /**
   * Renders a reusable subject code badge.
   */
  renderCodeBadge(code, extraStyle = "") {
    if (!code) return "";
    return `<span class="subject-code-badge" style="${extraStyle}">${code}</span>`;
  },

  /**
   * Renders a clean, reusable subject card with single-row stats.
   */
  renderSubjectCard(id, subject) {
    const dataObj = subject.data || {};
    const notesCount = (dataObj["Notes"] || dataObj["notes"] || []).length;
    const pyqCount = (dataObj["PYPs"] || dataObj["pyq"] || []).length;
    const assignCount = (dataObj["Assignments"] || dataObj["assignments"] || []).length;
    const booksCount = (dataObj["Books"] || dataObj["books"] || []).length;
    const totalCount = Object.values(dataObj).reduce(
      (sum, arr) => sum + (Array.isArray(arr) ? arr.length : 0),
      0
    );

    const chips = [];
    if (notesCount > 0) chips.push(`<span class="stat-chip"><i class="fa-regular fa-file-lines"></i><strong>${notesCount}</strong> Notes</span>`);
    if (pyqCount > 0) chips.push(`<span class="stat-chip"><i class="fa-regular fa-clipboard"></i><strong>${pyqCount}</strong> PYPs</span>`);
    if (assignCount > 0) chips.push(`<span class="stat-chip"><strong>${assignCount}</strong> Assign.</span>`);
    if (booksCount > 0) chips.push(`<span class="stat-chip"><strong>${booksCount}</strong> Books</span>`);

    const statsHtml =
      totalCount > 0
        ? `<div class="subject-stats">${chips.join("")}</div>`
        : `<div class="subject-stats"><span class="stat-empty"><i class="fa-regular fa-clock me-1"></i>Resources coming soon</span></div>`;

    return `
      <div class="subject-card">
        <div class="subject-card-body">
          <div class="subject-card-top">
            ${this.renderCodeBadge(subject.code || id.toUpperCase())}
            ${subject.year ? `<span class="subject-year-pill">Year ${subject.year}</span>` : ""}
          </div>
          <h4 class="subject-card-title">${subject.name}</h4>
          ${statsHtml}
        </div>

        <a href="subjects.html?subj=${id}" class="card-btn w-100">
          View Resources <i class="fa-solid fa-arrow-right"></i>
        </a>
      </div>
    `;
  },

  /**
   * Renders a reusable scheme/syllabus card.
   */
  renderSchemeCard(scheme) {
    return `
      <div class="syllabus-card">
        <div class="mb-2">
          <div class="d-flex align-items-center justify-content-between mb-2">
            <span class="badge bg-light text-dark border font-monospace" style="font-size: 0.72rem;">${scheme.badge}</span>
          </div>
          <h5 style="font-size: 1.05rem; font-weight: 700; color: #1e293b; margin: 0 0 4px 0;">${scheme.title}</h5>
          <p style="font-size: 0.85rem; color: #64748b; margin: 0;">${scheme.desc}</p>
        </div>
        <div class="d-flex align-items-center gap-2 mt-3 pt-2" style="border-top: 1px solid rgba(0,0,0,0.06);">
          <a href="${scheme.link}" target="_blank" rel="noopener noreferrer" class="card-btn" style="flex: 0 0 auto; font-size: 0.85rem; padding: 7px 14px;">
            <i class="fa-regular fa-file-pdf"></i> Open PDF ↗
          </a>
        </div>
      </div>
    `;
  },

  /**
   * Renders a reusable banner inviting students to upload study materials via Google Form.
   */
  renderContributeBanner(containerSelector) {
    const el = document.querySelector(containerSelector);
    if (!el) return;
    el.innerHTML = `
      <div class="contribute-banner">
        <div class="d-flex align-items-center gap-3">
          <div class="contribute-icon">
            <i class="fa-solid fa-cloud-arrow-up"></i>
          </div>
          <div>
            <div class="fw-bold" style="color: #1f2937; font-size: 0.98rem;">Have Notes, PYPs, or Assignments?</div>
            <div class="text-secondary" style="font-size: 0.85rem;">Share them via our Google Form to help fellow MANIT students.</div>
          </div>
        </div>
        <a
          href="${UPLOAD_CONTENT_FORM_URL}"
          target="_blank"
          rel="noopener noreferrer"
          class="card-btn"
          style="flex: 0 0 auto; font-size: 0.9rem; padding: 8px 16px;"
        >
          <i class="fa-solid fa-paper-plane"></i> Upload Content
        </a>
      </div>
    `;
  },
};

document.addEventListener("DOMContentLoaded", function () {
  const url = window.document.location.href;
  const headerEl = document.querySelector("#header-container");
  if (headerEl) {
    headerEl.innerHTML = navbar;

    if (url.includes("syllabus")) {
      document.querySelector("#syllabus a")?.classList.add("active");
    } else if (!url.includes("download") && !url.includes("subjects") && !url.includes("branch")) {
      document.querySelector("#home a")?.classList.add("active");
    }

    // Responsive hamburger toggle
    const toggleBtn = document.getElementById("nav-toggle-btn");
    const navMenu = document.getElementById("portal-nav-menu");
    if (toggleBtn && navMenu) {
      toggleBtn.addEventListener("click", () => {
        const isOpen = navMenu.classList.toggle("open");
        toggleBtn.setAttribute("aria-expanded", String(isOpen));
        toggleBtn.innerHTML = isOpen
          ? '<i class="fa-solid fa-xmark"></i>'
          : '<i class="fa-solid fa-bars"></i>';
      });
    }
  }

  const footerEl = document.querySelector("#footer-container");
  if (footerEl) {
    footerEl.innerHTML = footer;
  }

  window.PortalComponents.renderContributeBanner("#contribute-container");
});
