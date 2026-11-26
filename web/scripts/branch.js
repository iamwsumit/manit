let rawData = null;
let currentDeptId = "first_year";

const DEPT_CONFIG = {
  first_year: {
    name: "First Year (Common to All Branches)",
    desc: "Core foundational engineering subjects for Semesters 1 & 2 across all departments.",
    schemes: [
      {
        title: "First Year Scheme & Syllabus (2025–26 Onwards)",
        badge: "2025–26 Onwards",
        desc: "Complete scheme and syllabus for all sections (A–J)",
        link: "https://www.manit.ac.in/sites/default/files/documents/BTech_Syllabus_2026_all_Updated.pdf",
      },
      {
        title: "First Year Scheme (2024 Admitted Batch)",
        badge: "2024 Batch",
        desc: "Scheme for 2024 admitted batch (Pages 1–2)",
        link: "https://www.manit.ac.in/sites/default/files/documents/B.Tech%20CSE%20Scheme%202024%20%281%29.pdf",
      },
    ],
  },
  me: {
    name: "Mechanical Engineering (ME)",
    desc: "Subjects listed sequentially across Year 2 and Year 3 with subject codes.",
    schemes: [
      {
        title: "ME Scheme (2025–26 Onwards)",
        badge: "2025–26 Batch",
        desc: "Department scheme for 2025–26 admitted batch onwards",
        link: "https://www.manit.ac.in/sites/default/files/documents/ME%20_UG_Scheme_2025-26.pdf",
      },
      {
        title: "ME Scheme (2024 Admitted Batch)",
        badge: "2024 Batch",
        desc: "Department scheme & electives for 2024 admitted batch",
        link: "https://www.manit.ac.in/sites/default/files/documents/MECH%20BTech%20Scheme%202024.pdf",
      },
      {
        title: "ME Complete Syllabus (2024 Onwards)",
        badge: "Syllabus",
        desc: "Detailed Mechanical Engineering course syllabus",
        link: "https://www.manit.ac.in/sites/default/files/documents/BTech%20Mechanical%202024%20Syllabus.pdf",
      },
    ],
  },
};

function getDeptParam() {
  const urlParams = new URLSearchParams(window.location.search);
  return urlParams.get("dept") || "first_year";
}

async function loadBranchData() {
  currentDeptId = getDeptParam();
  const deptMeta = DEPT_CONFIG[currentDeptId];

  if (!deptMeta) {
    document.getElementById("branch-content").innerHTML = `
      <div class="py-5 text-center">
        <span class="badge bg-secondary mb-2">COMING SOON</span>
        <h2 class="fw-bold">Department Resources Coming Soon</h2>
        <p class="text-secondary">Currently the study portal supports First Year and Mechanical Engineering (ME).</p>
        <div class="d-flex justify-content-center gap-2 mt-3">
          <a href="/" class="btn btn-primary">Go to Home</a>
          <a href="syllabus.html" class="btn btn-outline-primary">View All Schemes &amp; Syllabus</a>
        </div>
      </div>
    `;
    return;
  }

  try {
    rawData = await window.PortalComponents.loadData();
    renderBranchView(deptMeta);
  } catch (err) {
    console.error("Failed to load branch data:", err);
    document.getElementById("subjects-grid").innerHTML = `
      <div class="alert alert-danger my-4" style="grid-column: 1 / -1;">Failed to load subject data. Please check your internet connection.</div>
    `;
  }
}

function renderBranchView(deptMeta) {
  document.title = `${deptMeta.name} - MANIT Study Portal`;
  document.getElementById("dept-breadcrumb").innerText = deptMeta.name;
  document.getElementById("dept-title").innerText = deptMeta.name;
  document.getElementById("dept-desc").innerText = deptMeta.desc;

  // Reuse scheme card renderer
  document.getElementById("syllabus-list").innerHTML = deptMeta.schemes
    .map((s) => window.PortalComponents.renderSchemeCard(s))
    .join("");

  renderSubjects();
  setupBranchSearch();
}

function renderSubjects(filterQuery = "") {
  const container = document.getElementById("subjects-grid");
  if (!rawData) return;

  const matched = [];
  for (const [id, s] of Object.entries(rawData)) {
    if (s.dep !== currentDeptId) continue;
    const name = (s.name || "").toLowerCase();
    const code = (s.code || "").toLowerCase();
    if (!filterQuery || name.includes(filterQuery) || code.includes(filterQuery)) {
      matched.push({ id, ...s });
    }
  }

  document.getElementById("subject-count-badge").innerText = `${matched.length} Subjects`;

  if (matched.length === 0) {
    container.innerHTML = `
      <div class="col-12 py-5 text-center text-muted" style="grid-column: 1 / -1;">
        <i class="fa-solid fa-folder-open mb-2" style="font-size: 2rem; color: #94a3b8;"></i>
        <p class="m-0">No subjects found${filterQuery ? ` matching "${filterQuery}"` : ""}.</p>
      </div>
    `;
    return;
  }

  container.innerHTML = matched
    .map((s) => window.PortalComponents.renderSubjectCard(s.id, s))
    .join("");
}

function setupBranchSearch() {
  const searchInput = document.getElementById("branch-subject-search");
  if (!searchInput) return;

  searchInput.addEventListener("input", (e) => {
    const q = e.target.value.toLowerCase().trim();
    renderSubjects(q);
  });
}

document.addEventListener("DOMContentLoaded", loadBranchData);
