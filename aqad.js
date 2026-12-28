(() => {
  "use strict";

  const script = document.currentScript;
  const base = new URL(".", script.src);
  const mode = script.dataset.mode || "today";
  const jlpt = Number(script.dataset.jlpt || 0);
  const kanjiURL = new URL("kanji-jlpt.json", base);
  const dataURL = new URL("aqad.json", base);

  const converterURL = new URL("js/rom2hil.js", base);

  function loadConverter() {
    if (typeof window.roman2hiragana === "function") {
      return Promise.resolve();
    }

    if (!window.__aqadConverterPromise) {
      window.__aqadConverterPromise = new Promise((resolve, reject) => {
        const s = document.createElement("script");

        s.src = converterURL.href;
        s.onload = resolve;
        s.onerror = reject;

        document.head.append(s);
      });
    }

    return window.__aqadConverterPromise;
  }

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
        font-size: 0.85em;
        color: #666;
      }

      .ja {
        font-size: 1.2em;
        margin: 16px 0 8px;
        line-height: 2;
      }

      .ja, .roman, .en {
        white-space: pre-line;
      }

      .roman {
        font-size: 0.95em;
        color: #666;
      }

      .en {
        font-size: 1em;
        margin-top: 8px;
      }

      .notes {
        border-top: 1px solid #ddd;
        margin-top: 16px;
        padding-top: 12px;
        font-size: 0.95em;
      }

      .footer {
        display: flex;
        justify-content: flex-start;
        align-items: center;
        gap: 8px;
        margin-top: 16px;
        font-size: 0.85em;
      }

      ruby rt {
        font-size: 0.55em;
        position: relative;
        top: -2px;
      }

      .spot {
        text-decoration: underline;
        text-underline-offset: 4px;
      }

      button {
        cursor: pointer;
        font-size: 1.2em;
        border: 0;
        background: transparent;
      }

      a {
        color: #35669a;
        text-decoration: none;
      }

.modes {
  display: flex;
  gap: 8px;
  margin-top: 12px;
}

.modes button {
  font-size: 0.85em;
  padding: 4px 12px;
  border: 1px solid #aaa;
  border-radius: 4px;
}

.quiz {
  margin-top: 16px;
}

.quiz-input {
  font-family: "Noto Sans Mono CJK JP", monospace;
  font-size: 16px;
  letter-spacing: 0;
  width: 100%;
  box-sizing: border-box;
  padding: 4px 8px;
  border: 0;
  border-bottom: 1px solid #aaa;
  background: transparent;
  color: inherit;
}

.quiz-input::placeholder {
  font-size: 0.8em;
}

.feedback {
  font-family: "Noto Sans Mono CJK JP", monospace;
  font-size: 16px;
  letter-spacing: 0;
  margin-top: 0;
  padding: 0 8px;
}

.feedback span:not(.ok) {
  display: inline-block;
  width: 1em;
  text-align: center;
}

.fbgreen {
  color: #287d45;
}

.fbblue {
  color: #35669a;
}

.choices {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.choice-item {
  font-size: 1.0em;
  padding: 6px 16px;
  border: 1px solid #aaa;
  border-radius: 4px;
  color: inherit;
}

.choice-item:disabled {
  cursor: default;
}

.ok {
  color: #287d45;
  font-weight: bold;
}

    </style>

    <div class="card">
      <div class="header">
        <span class="number"></span>
        <span class="date"></span>
      </div>
      <div class="modes">
        <button class="browse-button">Browse</button>
        <button class="type-button">Type</button>
        <button class="choice-button">Choice</button>
        <button class="speaker"
                aria-label="Play conversation">🔊</button>
      </div>

      <div class="ja"></div>
      <div class="roman"></div>
      <div class="en"></div>
      <div class="quiz"></div>
      <div class="feedback" aria-live="polite"></div>
      <div class="notes"></div>

      <div class="footer">
        <a href="${base.href}" target="_blank" rel="noopener">[AQAD/J]</a>
        <a class="html-link" target="_blank" rel="noopener">[html]</a>
        <a class="index-link" target="_blank" rel="noopener">[index]</a>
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

  async function filterJLPT(data) {
    if (jlpt === 0) {
      return data;
    }

    const response = await fetch(kanjiURL);

    if (!response.ok) {
      throw new Error(`HTTP ${response.status}`);
    }

    const kanji = await response.json();

    return data.filter((entry) => {
      const chars = Array.from(entry["word-ja"]).filter((c) => /\p{Script=Han}/u.test(c));

      return chars.length > 0 && chars.every((c) => kanji[c] >= jlpt);
    });
  }

  function selectEntry(data) {
    const debug = new URLSearchParams(location.search).get("debug");

    if (debug !== null) {
      const entry = data.find((entry) => entry.number === Number(debug));
      if (entry) return entry;
    }

    const date = today();
    const available = data.filter((entry) => entry.date <= date);

    if (mode === "random") {
      return available[Math.floor(Math.random() * available.length)];
    }

    return available.sort((a, b) => b.date.localeCompare(a.date))[0];
  }

  function renderText(target, text) {
    text = text.replace(/\s+([A-Z])(?=「|:)/g, "\n$1");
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
        renderText(span, match[3]);

        target.append(span);
      }

      pos = match.index + match[0].length;
    }

    target.append(document.createTextNode(text.slice(pos)));
  }

  function checkStrings(user, answer, target) {
    const u = Array.from(user);
    const a = Array.from(answer);
    const len = Math.max(u.length, a.length);
    const correct = user === answer;

    target.replaceChildren();

    for (let i = 0; i < len; i++) {
      const span = document.createElement("span");

      if (u[i] !== undefined && u[i] === a[i]) {
        span.className = "fbred";
        span.textContent = "○";
      } else if (u[i] !== undefined && a.includes(u[i])) {
        span.className = "fbgreen";
        span.textContent = "△";
      } else {
        span.className = "fbblue";
        span.textContent = "×";
      }

      target.append(span);
    }

    if (correct) {
      const span = document.createElement("span");

      span.className = "ok";
      span.textContent = " OK!";
      target.append(span);
    }

    return correct;
  }

  async function renderType(entry) {
    await loadConverter();

    const ja = root.querySelector(".ja");
    const roman = root.querySelector(".roman");
    const notes = root.querySelector(".notes");
    const feedback = root.querySelector(".feedback");

    renderText(ja, entry["example-ja"]);

    roman.hidden = true;
    notes.hidden = true;
    feedback.replaceChildren();

    const spot = ja.querySelector(".spot");

    if (!spot) {
      feedback.textContent = "No quiz spot found.";
      return;
    }

    let kanaType = "H";

    const input = document.createElement("input");

    input.type = "text";
    input.inputMode = "latin";
    input.lang = "en";
    input.style.imeMode = "disabled";
    input.className = "quiz-input";
    input.autocomplete = "off";
    input.autocapitalize = "off";
    input.spellcheck = false;
    input.placeholder = "Type in romaji and press Enter";
    input.style.flex = "1";
    input.style.minWidth = "0";

    const toggle = document.createElement("button");

    toggle.type = "button";
    toggle.textContent = "H";
    toggle.style.width = "2em";
    toggle.style.flex = "0 0 2em";
    toggle.style.padding = "0";
    toggle.style.textAlign = "center";
    toggle.style.fontWeight = "bold";
    toggle.style.color = "blue";
    toggle.style.cursor = "pointer";
    toggle.setAttribute("aria-label", "Toggle hiragana and katakana");

    function convertInput() {
      const pos = input.selectionStart;
      const before = window.roman2hiragana(input.value.slice(0, pos), kanaType);
      const after = window.roman2hiragana(input.value.slice(pos), kanaType);

      input.value = before + after;
      input.setSelectionRange(before.length, before.length);
    }

    function toggleKana() {
      if (input.readOnly) return;

      convertInput();

      const pos = input.selectionStart;

      if (input.value.slice(0, pos).endsWith("n")) {
        input.value = input.value.slice(0, pos - 1) + (kanaType === "H" ? "ん" : "ン") + input.value.slice(pos);
        input.setSelectionRange(pos, pos);
      }

      kanaType = kanaType === "H" ? "K" : "H";
      toggle.textContent = kanaType;
      toggle.style.color = kanaType === "H" ? "blue" : "red";

      input.focus();
    }

    toggle.addEventListener("click", toggleKana);

    const row = document.createElement("div");

    row.style.display = "flex";
    row.style.gap = "0.3em";
    row.style.alignItems = "stretch";
    row.append(toggle, input);

    spot.textContent = "＿＿＿＿";

    const hint = document.createElement("div");

    hint.textContent = "IME off. Space or H/K to switch kana.";

    hint.style.fontSize = "0.85rem";
    hint.style.color = "#666";

    root.querySelector(".quiz").replaceChildren(hint, row);
    feedback.style.marginLeft = `${toggle.getBoundingClientRect().width + parseFloat(getComputedStyle(row).columnGap)}px`;
    hint.style.marginLeft = feedback.style.marginLeft;
    hint.style.paddingLeft = "8px";

    input.addEventListener("input", () => {
      convertInput();
      feedback.replaceChildren();
    });

    input.addEventListener("keydown", (event) => {
      if (event.isComposing) return;

      if (event.key === " ") {
        event.preventDefault();

        if (!event.repeat) toggleKana();

        return;
      }

      if (event.key !== "Enter") return;

      event.preventDefault();

      input.value = window.roman2hiragana(input.value, kanaType).replace(/n$/, kanaType === "H" ? "ん" : "ン");

      const correct = checkStrings(input.value, entry["kana-ja"], feedback);

      if (correct) {
        input.readOnly = true;
        toggle.disabled = true;

        renderText(ja, entry["example-ja"]);

        roman.hidden = false;
        notes.hidden = false;
      }
    });

    input.focus();
  }

  function shuffle(array) {
    const result = [...array];

    for (let i = result.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));

      [result[i], result[j]] = [result[j], result[i]];
    }

    return result;
  }

  function renderChoice(entry) {
    const ja = root.querySelector(".ja");
    const roman = root.querySelector(".roman");
    const notes = root.querySelector(".notes");
    const quiz = root.querySelector(".quiz");
    const feedback = root.querySelector(".feedback");

    renderText(ja, entry["example-ja"]);

    roman.hidden = true;
    notes.hidden = true;

    quiz.replaceChildren();
    feedback.replaceChildren();
    feedback.style.marginLeft = "";

    const spot = ja.querySelector(".spot");

    if (!spot) {
      feedback.textContent = "No quiz spot found.";
      return;
    }

    spot.textContent = "＿＿＿＿";

    const answer = entry["example-ja"].match(/\*([^*]+)\*/)?.[1] ?? entry["word-ja"];

    const choices = shuffle([answer, ...entry["distractors"]]);

    const container = document.createElement("div");

    container.className = "choices";

    for (const word of choices) {
      const button = document.createElement("button");

      button.className = "choice-item";
      renderText(button, word);

      for (const rt of button.querySelectorAll("rt")) {
        rt.style.display = "none";
      }

      button.addEventListener("click", () => {
        feedback.replaceChildren();

        for (const rt of container.querySelectorAll("rt")) {
          rt.style.display = "";
        }

        const span = document.createElement("span");

        if (word === answer) {
          span.className = "ok";
          span.textContent = "○ OK!";

          renderText(ja, entry["example-ja"]);

          roman.hidden = false;
          notes.hidden = false;

          for (const b of container.querySelectorAll("button")) {
            b.disabled = true;
          }
        } else {
          span.className = "fbblue";
          span.textContent = "×";
        }

        feedback.append(span);
      });

      container.append(button);
    }

    quiz.append(container);
  }

  function render(entry) {
    root.querySelector(".number").textContent = `AQAD/J No.${entry.number}`;

    root.querySelector(".date").textContent = entry.date;
    const number = Number(entry.number);
    const first = Math.floor((number - 1) / 100) * 100 + 1;
    const last = first + 99;
    const pad = (n) => String(n).padStart(3, "0");

    root.querySelector(".html-link").href = new URL(`build/AQAD-${pad(first)}-${pad(last)}.html?number=${number}`, base).href;
    root.querySelector(".index-link").href = new URL("build/index.html", base).href;
    renderText(root.querySelector(".ja"), entry["example-ja"]);

    renderText(root.querySelector(".roman"), entry["example-roman"]);

    root.querySelector(".en").textContent = entry["example-en"].replace(/\s+([A-Z])(?=:)/g, "\n$1");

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

    root.querySelector(".browse-button").addEventListener("click", () => {
      renderText(root.querySelector(".ja"), entry["example-ja"]);

      root.querySelector(".roman").hidden = false;
      root.querySelector(".notes").hidden = false;
      root.querySelector(".quiz").replaceChildren();
      root.querySelector(".feedback").replaceChildren();
    });

    root.querySelector(".type-button").addEventListener("click", () => {
      renderType(entry).catch(console.error);
    });

    root.querySelector(".choice-button").addEventListener("click", () => {
      renderChoice(entry);
    });
  }

  fetch(dataURL)
    .then((response) => {
      if (!response.ok) {
        throw new Error(`HTTP ${response.status}`);
      }

      return response.json();
    })

    .then((data) => (new URLSearchParams(location.search).has("debug") ? data : filterJLPT(data)))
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
