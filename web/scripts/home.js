let appData = null;

async function initHomeSearch() {
  try {
    appData = await window.PortalComponents.loadData();
    setupSearch();
  } catch (err) {
    console.error("Failed to load portal data:", err);
  }
}

function setupSearch() {
  const searchInput = document.getElementById("global-search");
  const resultsDropdown = document.getElementById("search-results");
  if (!searchInput || !resultsDropdown || !appData) return;

  searchInput.addEventListener("input", (e) => {
    const query = e.target.value.toLowerCase().trim();
    if (!query) {
      resultsDropdown.style.display = "none";
      resultsDropdown.innerHTML = "";
      return;
    }

    const matches = [];
    for (const [id, subj] of Object.entries(appData)) {
      const name = (subj.name || "").toLowerCase();
      const code = (subj.code || "").toLowerCase();
      if (name.includes(query) || code.includes(query)) {
        matches.push({ id, ...subj });
      }
    }

    if (matches.length === 0) {
      resultsDropdown.innerHTML = `<div class="p-3 text-muted text-center" style="font-size: 0.9rem;">No matching subjects found for "${e.target.value}"</div>`;
      resultsDropdown.style.display = "block";
      return;
    }

    resultsDropdown.innerHTML = matches
      .slice(0, 10)
      .map((m) => {
        const depLabel = m.dep === "first_year" ? "1st Year" : (m.dep || "").toUpperCase();
        return `
      <a href="subjects.html?subj=${m.id}" class="search-result-item">
        <div>
          <div style="font-weight: 600; font-size: 0.95rem;">${m.name}</div>
          <div class="mt-1 d-flex align-items-center gap-2">
            ${window.PortalComponents.renderCodeBadge(m.code, "font-size: 0.72rem; padding: 1px 6px;")}
            <span style="font-size: 0.78rem; color: #64748b;">${depLabel}</span>
          </div>
        </div>
        <span class="card-btn" style="flex: 0 0 auto; font-size: 0.8rem; padding: 4px 12px; border-radius: 7px;">Open →</span>
      </a>
    `;
      })
      .join("");
    resultsDropdown.style.display = "block";
  });

  document.addEventListener("click", (e) => {
    if (!searchInput.contains(e.target) && !resultsDropdown.contains(e.target)) {
      resultsDropdown.style.display = "none";
    }
  });
}

document.addEventListener("DOMContentLoaded", initHomeSearch);
