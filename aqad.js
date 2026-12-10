(() => {
  "use strict";

  const script = document.currentScript;
  const base = new URL(".", script.src);
  const mode = script.dataset.mode || "today";
  const dataURL = new URL("aqad.json", base);

  const host = document.createElement("div");
  script.after(host);

  const root = host.attachShadow({ mode: "open" });

  root.innerHTML = `
    <style>
      :host {
        display: block;
        font-family: sans-serif;
        color: #222;
      }

      .card {
        max-width: 480px;
        padding: 16px;
        border: 1px solid #ccc;
        border-radius: 8px;
        background: #fff;
        line-height: 1.6;
      }

      .header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        font-size: 0.85rem;
        color: #666;
      }

      .ja {
        font-size: 1.4rem;
        margin: 16px 0 8px;
        line-height: 2;
      }

      .roman {
        font-size: 0.95rem;
        color: #666;
      }

      .en {
        font-size: 1rem;
        margin-top: 8px;
      }

      .notes {
        border-top: 1px solid #ddd;
        margin-top: 16px;
        padding-top: 12px;
        font-size: 0.95rem;
      }

      .footer {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-top: 16px;
        font-size: 0.85rem;
      }

      ruby rt {
        font-size: 0.55em;
      }

      .spot {
        text-decoration: underline;
        text-underline-offset: 4px;
      }

      button {
        cursor: pointer;
        font-size: 1.2rem;
        border: 0;
        background: transparent;
      }

      a {
        color: #35669a;
        text-decoration: none;
      }
    </style>

    <div class="card">
      <div class="header">
        <span class="number"></span>
        <span class="date"></span>
      </div>

      <div class="ja"></div>
      <div class="roman"></div>
      <div class="en"></div>
      <div class="notes"></div>

      <div class="footer">
        <a href="${base.href}"
           target="_blank"
           rel="noopener">[AQAD/J]</a>

        <button class="speaker"
                aria-label="Play conversation">🔊</button>
      </div>
    </div>
  `;

  function today() {
    return new Intl.DateTimeFormat("ja-JP", {
      timeZone: "Asia/Tokyo",
      year: "numeric",
      month: "2-digit",
      day: "2-digit",
    })
      .format(new Date())
      .replace(/\//g, ".");
  }

  function selectEntry(data) {
    if (mode === "random") {
      return data[Math.floor(Math.random() * data.length)];
    }

    const date = today();

    return data.filter((entry) => entry.date <= date).sort((a, b) => b.date.localeCompare(a.date))[0];
  }

  function renderText(target, text) {
    const pattern = /\(([^():]+):([^()]+)\)|\*([^*]+)\*/g;

    let pos = 0;

    target.replaceChildren();

    for (const match of text.matchAll(pattern)) {
      target.append(document.createTextNode(text.slice(pos, match.index)));

      if (match[1] !== undefined) {
        const ruby = document.createElement("ruby");
        const rt = document.createElement("rt");

        ruby.append(document.createTextNode(match[1]));
        rt.textContent = match[2];
        ruby.append(rt);

        target.append(ruby);
      } else {
        const span = document.createElement("span");

        span.className = "spot";
        span.textContent = match[3];

        target.append(span);
      }

      pos = match.index + match[0].length;
    }

    target.append(document.createTextNode(text.slice(pos)));
  }

  function render(entry) {
    root.querySelector(".number").textContent = `AQAD/J No.${entry.number}`;

    root.querySelector(".date").textContent = entry.date;

    renderText(root.querySelector(".ja"), entry["example-ja"]);

    renderText(root.querySelector(".roman"), entry["example-roman"]);

    root.querySelector(".en").textContent = entry["example-en"];

    root.querySelector(".notes").textContent = entry["notes-en"];

    const speaker = root.querySelector(".speaker");

    if (entry["example-mp3"]) {
      const audio = new Audio(new URL(entry["example-mp3"], base).href);

      speaker.addEventListener("click", () => {
        audio.currentTime = 0;

        audio.play().catch((error) => {
          console.error("AQAD audio:", error);
        });
      });
    } else {
      speaker.hidden = true;
    }
  }

  fetch(dataURL)
    .then((response) => {
      if (!response.ok) {
        throw new Error(`HTTP ${response.status}`);
      }

      return response.json();
    })
    .then((data) => {
      const entry = selectEntry(data);

      if (!entry) {
        throw new Error("No available entry");
      }

      render(entry);
    })
    .catch((error) => {
      console.error("AQAD:", error);

      root.querySelector(".card").textContent = "AQAD/J is currently unavailable.";
    });
})();
