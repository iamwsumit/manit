let data = {};

async function loadData() {
  try {
    data = await window.PortalComponents.loadData();
    onPageLoad();
  } catch (error) {
    console.error("Error loading data:", error);
    alert("Error loading subject data");
  }
}

var lastLayoutId = "";

function onPageLoad() {
  const subjValue = getSubjParam();

  if (subjValue) {
    const subject = data[subjValue];

    if (subject) {
      const subjName = subject["name"];
      const subjCode = subject["code"];
      document.title = `${subjName} - MANIT Study Portal`;
      document.querySelector("h1").innerText = subjName;

      const codeWrap = document.getElementById("subject-code-header");
      if (codeWrap && subjCode) {
        codeWrap.innerHTML = window.PortalComponents.renderCodeBadge(
          subjCode,
          "font-size: 0.9rem; padding: 4px 10px;"
        );
      }

      const subjData = subject["data"] || {};
      const list = Object.keys(subjData);
      const selectComp = document.querySelector("select");

      if (list.length === 0) {
        selectComp.style.display = "none";
        document.querySelector("#whole-container").innerHTML = `
          <div class="container py-5 text-center text-muted">
            <p>No resources uploaded yet for this subject.</p>
          </div>
        `;
        return;
      }

      list.forEach((e) => {
        let option = document.createElement("option");
        option.value = e;
        option.innerText = e;
        selectComp.appendChild(option);

        buildTabData(e, subjData[e]);
      });

      selectComp.addEventListener("change", (e) => {
        document.querySelector(`#${e.target.value}`).style.display = "grid";
        document.getElementById(lastLayoutId).style.display = "none";
        lastLayoutId = e.target.value;
      });

      const defaultTab =
        list.find((e) => Array.isArray(subjData[e]) && subjData[e].length > 0) ||
        list[0];
      selectComp.value = defaultTab;
      document.getElementById(defaultTab).style.display = "grid";
      lastLayoutId = defaultTab;
    } else {
      alert("Subject not found");
    }
  } else {
    alert("Subject parameter is missing");
  }
}

function buildTabData(tab, items) {
  const container = document.createElement("div");
  container.className = "container item-container";
  container.setAttribute("id", tab);

  if (!items || items.length === 0) {
    container.innerHTML = `
      <div class="py-5 text-center text-muted" style="grid-column: 1 / -1;">
        <p class="m-0">No ${tab} uploaded yet. Help your batchmates by submitting via the Upload Content form!</p>
      </div>
    `;
  } else {
    items.forEach((e) => {
      let title = e["title"];
      let body = e["desc"];
      let link = e["link"];
      let card = document.createElement("div");
      card.className = "item-card";
      card.innerHTML = `<div class="card-content">
          <h2 class="card-title">${title}</h2>
          <p class="card-description">${body}</p>
          <div class="button-row">
          <button class="card-btn" id="view">View PDF</button>
          <button class="card-btn" id="download">Download</button>
          </div>
          </div>`;
      container.appendChild(card);
      card.querySelector("#download").addEventListener("click", () => {
        document.location.href = link;
      });
      card.querySelector("#view").addEventListener("click", () => {
        const googleDocsUrl = `https://mozilla.github.io/pdf.js/web/viewer.html?file=${encodeURIComponent(
          link
        )}`;
        window.open(googleDocsUrl, "_blank");
      });
    });
  }

  document.querySelector("#whole-container").appendChild(container);
  container.style.display = "none";
}

function getSubjParam() {
  const urlParams = new URLSearchParams(window.location.search);
  return urlParams.get("subj");
}
