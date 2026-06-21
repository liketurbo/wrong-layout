(() => {
  "use strict";

  const INDICATOR_ID = "password-layout-indicator-root";
  const extensionRuntime = globalThis.browser?.runtime ?? globalThis.chrome?.runtime;
  const LETTER_PATTERNS = [
    { pattern: /\p{Script=Cyrillic}/u, label: "Russian", flag: "ru" },
    { pattern: /\p{Script=Latin}/u, label: "English", flag: "us" },
    { pattern: /\p{Script=Greek}/u, label: "Greek", flag: "gr" },
    { pattern: /\p{Script=Arabic}/u, label: "Arabic", flag: "ae" },
    { pattern: /\p{Script=Hebrew}/u, label: "Hebrew", flag: "il" },
    { pattern: /\p{Script=Devanagari}/u, label: "Hindi", flag: "in" },
    { pattern: /\p{Script=Hangul}/u, label: "Korean", flag: "kr" },
    {
      pattern: /[\p{Script=Hiragana}\p{Script=Katakana}]/u,
      label: "Japanese",
      flag: "jp"
    },
    { pattern: /\p{Script=Han}/u, label: "Chinese", flag: "cn" }
  ];

  let activeField = null;
  let root = null;
  let flagBadge = null;
  let inferredLayout = null;
  let frameRequest = 0;

  function isPasswordField(element) {
    return (
      element instanceof HTMLInputElement &&
      element.type.toLowerCase() === "password" &&
      !element.disabled
    );
  }

  function inferLayout(key) {
    if (
      typeof key !== "string" ||
      Array.from(key).length !== 1 ||
      !/\p{Letter}/u.test(key)
    ) {
      return null;
    }

    for (const candidate of LETTER_PATTERNS) {
      if (candidate.pattern.test(key)) {
        return candidate;
      }
    }

    return null;
  }

  function isLayoutSwitchShortcut(event) {
    const key = event.key;
    const altShift =
      (key === "Alt" && event.shiftKey) ||
      (key === "Shift" && event.altKey);
    const controlShift =
      (key === "Control" && event.shiftKey) ||
      (key === "Shift" && event.ctrlKey);
    const metaSpace = key === " " && event.metaKey;

    return altShift || controlShift || metaSpace;
  }

  function ensureIndicator() {
    if (root?.isConnected) {
      return;
    }

    root = document.createElement("div");
    root.id = INDICATOR_ID;
    root.setAttribute("role", "status");
    root.setAttribute("aria-live", "polite");

    const shadow = root.attachShadow({ mode: "closed" });
    const style = document.createElement("style");
    style.textContent = `
      :host {
        all: initial;
        position: fixed;
        z-index: 2147483647;
        pointer-events: none;
      }

      :host([hidden]) {
        display: none;
      }

      .indicator {
        display: flex;
        align-items: center;
        justify-content: center;
        width: 100%;
        height: 100%;
      }

      .flag {
        display: block;
        width: 100%;
        height: 100%;
        border-radius: 2px;
        object-fit: cover;
      }

      .flag-placeholder {
        display: none;
      }
    `;

    const indicator = document.createElement("div");
    indicator.className = "indicator";

    flagBadge = document.createElement("img");
    flagBadge.className = "flag";
    flagBadge.title = "Keyboard language not detected yet";
    flagBadge.alt = "";

    indicator.append(flagBadge);
    shadow.append(style, indicator);
    document.documentElement.append(root);
    render();
  }

  function render() {
    if (!root || !flagBadge) {
      return;
    }

    if (inferredLayout && extensionRuntime) {
      flagBadge.src = extensionRuntime.getURL(
        `icons/flags/${inferredLayout.flag}.svg`
      );
      flagBadge.className = "flag";
    } else {
      flagBadge.removeAttribute("src");
      flagBadge.className = "flag-placeholder";
    }
    flagBadge.title = inferredLayout
      ? `${inferredLayout.label} keyboard inferred`
      : "Keyboard language not detected yet";
    root.setAttribute(
      "aria-label",
      `Keyboard language ${inferredLayout?.label ?? "not detected"}`
    );
  }

  function positionIndicator() {
    frameRequest = 0;

    if (!activeField || !root || !activeField.isConnected) {
      hideIndicator();
      return;
    }

    const rect = activeField.getBoundingClientRect();
    const flagHeight = Math.max(7, Math.min(24, rect.height * 0.44));
    const flagWidth = flagHeight * (23 / 15);
    const inset = Math.max(4, rect.height * 0.15);

    root.style.width = `${flagWidth}px`;
    root.style.height = `${flagHeight}px`;

    const rootRect = root.getBoundingClientRect();
    const viewportPadding = 4;
    let left = rect.right - rootRect.width - inset;
    let top = rect.top + (rect.height - rootRect.height) / 2;

    left = Math.max(
      viewportPadding,
      Math.min(left, window.innerWidth - rootRect.width - viewportPadding)
    );
    top = Math.max(
      viewportPadding,
      Math.min(top, window.innerHeight - rootRect.height - viewportPadding)
    );

    root.style.left = `${Math.round(left)}px`;
    root.style.top = `${Math.round(top)}px`;
  }

  function schedulePosition() {
    if (!frameRequest) {
      frameRequest = requestAnimationFrame(positionIndicator);
    }
  }

  function showIndicator(field) {
    activeField = field;
    ensureIndicator();
    root.hidden = false;
    render();
    schedulePosition();
  }

  function hideIndicator() {
    activeField = null;
    if (root) {
      root.hidden = true;
    }
  }

  document.addEventListener(
    "focusin",
    (event) => {
      if (isPasswordField(event.target)) {
        inferredLayout = null;
        showIndicator(event.target);
      }
    },
    true
  );

  document.addEventListener(
    "focusout",
    (event) => {
      if (event.target === activeField) {
        hideIndicator();
      }
    },
    true
  );

  document.addEventListener(
    "keydown",
    (event) => {
      if (!isPasswordField(event.target)) {
        return;
      }

      showIndicator(event.target);

      if (isLayoutSwitchShortcut(event)) {
        inferredLayout = null;
        render();
        schedulePosition();
        return;
      }

      const detectedLayout = inferLayout(event.key);
      if (detectedLayout) {
        inferredLayout = detectedLayout;
      }

      render();
      schedulePosition();
    },
    true
  );

  window.addEventListener("resize", schedulePosition, true);
  window.addEventListener("scroll", schedulePosition, true);
})();
