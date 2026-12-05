/* 顶栏点击展开大卡片 · 原型交互（无依赖） */
(() => {
  "use strict";

  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));
  const stage = $("#stage");
  const mini = $("#mini");
  const miniWrap = $("#miniWrap");
  const miniTip = $("#miniTip");
  const popup = $("#popup");
  const toast = $("#toast");

  const tracks = [
    {
      title: "More One Night",
      artist: "久保ユリカ",
      album: "TVアニメ「少女終末旅行」エンディングテーマ",
      cover: "assets/cover.jpg",
      length: 218,
      position: 84,
      accentDark: "#df0a78",
      accentLight: "#b0085c",
      onAccentDark: "#ffffff",
      onAccentLight: "#ffffff",
      tintDark: "#5d1038",
      tintLight: "#f6e1eb"
    },
    {
      title: "青春のアーカイブ",
      artist: "アビドス高等学校対策委員会",
      album: "TVアニメ「ブルーアーカイブ The Animation」テーマソング",
      cover: "assets/cover2.jpg",
      length: 263,
      position: 112,
      accentDark: "#6db7e3",
      accentLight: "#1f6f9e",
      onAccentDark: "#0c0d10",
      onAccentLight: "#ffffff",
      tintDark: "#0f4b6b",
      tintLight: "#e4f2fb"
    }
  ];

  const loopLabels = ["循环：关", "循环：列表", "循环：单曲"];

  const state = {
    open: false,
    theme: "dark",
    appearance: "wash",
    idle: false,
    playing: true,
    track: 0,
    position: tracks[0].position,
    volume: 0.72,
    lastVolume: 0.72,
    loop: 1,
    shuffle: false,
    showAlbum: true,
    showVolume: true,
    titleSize: 20,
    width: 420,
    height: 240,
    clickOpens: true,
    panelShowCover: true,
    panelShowTitle: true,
    panelShowPrevNext: true,
    panelShowProgress: true,
    panelShowBackground: true
  };

  const params = new URLSearchParams(location.search);
  if (params.get("theme") === "light") state.theme = "light";
  if (params.get("appearance") === "split") state.appearance = "split";
  if (params.get("state") === "idle") state.idle = true;

  let seeking = false;
  let toastTimer = 0;
  let autoOpenTimer = 0;
  let userInteracted = false;

  const current = () => tracks[state.track];

  function formatTime(seconds) {
    const total = Math.max(0, Math.round(seconds));
    const minutes = Math.floor(total / 60);
    const rest = total % 60;
    return String(minutes).padStart(2, "0") + ":" + String(rest).padStart(2, "0");
  }

  function hexToRgba(hex, alpha) {
    const h = hex.replace("#", "");
    const r = parseInt(h.slice(0, 2), 16);
    const g = parseInt(h.slice(2, 4), 16);
    const b = parseInt(h.slice(4, 6), 16);
    return "rgba(" + r + "," + g + "," + b + "," + alpha + ")";
  }

  function showToast(text) {
    clearTimeout(toastTimer);
    toast.textContent = text;
    toast.classList.add("is-on");
    toastTimer = window.setTimeout(() => toast.classList.remove("is-on"), 1900);
  }

  function applyTrackColors() {
    const track = current();
    const light = state.theme === "light";
    const accent = state.idle
      ? (light ? "#5f6672" : "#5b626f")
      : (light ? track.accentLight : track.accentDark);
    stage.style.setProperty("--accent", accent);
    stage.style.setProperty("--accent-soft", hexToRgba(accent, 0.24));
    stage.style.setProperty("--art", "url(" + track.cover + ")");
    const tint = light ? track.tintLight : track.tintDark;
    stage.style.setProperty("--tint", tint);
    stage.style.setProperty("--wash-tint-bg", "linear-gradient(180deg," +
      hexToRgba(tint, 0.92) + " 0%," +
      hexToRgba(tint, 0.72) + " 28%," +
      hexToRgba(tint, 0.46) + " 54%," +
      hexToRgba(tint, 0.70) + " 80%," +
      hexToRgba(tint, 0.92) + " 100%)");
    stage.style.setProperty("--on-accent", state.idle ? "#ffffff" : (light ? track.onAccentLight : track.onAccentDark));
  }

  function renderTheme() {
    document.body.classList.toggle("theme-light", state.theme === "light");
  }

  function renderText() {
    const track = current();
    const idle = state.idle;
    const title = idle ? "未在播放" : track.title;
    const artist = idle ? "未检测到播放器" : track.artist;
    const album = idle ? "播放器空闲" : track.album;
    const player = idle ? "没有可用的播放器" : "Open Orpheus";
    const playLabel = idle ? "" : (state.playing ? "正在播放" : "已暂停");

    $$("[data-title]").forEach((el) => { el.textContent = title; });
    $$("[data-artist]").forEach((el) => { el.textContent = artist; });
    $$("[data-album]").forEach((el) => { el.textContent = album; });
    $$("[data-player]").forEach((el) => { el.textContent = player; });
    $$("[data-play-label]").forEach((el) => { el.textContent = playLabel; });
    $$("[data-cover]").forEach((img) => {
      const next = track.cover;
      if (img.getAttribute("src") !== next) img.setAttribute("src", next);
      img.setAttribute("alt", idle ? "" : track.title + " 封面");
    });
  }

  function renderPlay() {
    const icon = (!state.idle && state.playing) ? "#i-pause" : "#i-play";
    $$("[data-play-icon]").forEach((use) => use.setAttribute("href", icon));
    $$("[data-play-btn]").forEach((btn) => {
      btn.setAttribute("aria-label", state.idle ? "播放" : (state.playing ? "暂停" : "播放"));
    });
    stage.classList.toggle("is-playing", !state.idle && state.playing);
  }

  function renderProgress() {
    const total = state.idle ? 0 : current().length;
    const pos = state.idle ? 0 : Math.min(state.position, total);
    const pct = total > 0 ? (pos / total) * 100 : 0;
    const width = pct.toFixed(2) + "%";
    $$("[data-seek-fill]").forEach((el) => { el.style.width = width; });
    $$("[data-seek-knob]").forEach((el) => { el.style.left = width; });
    const miniFill = $("#miniProgressFill");
    if (miniFill) miniFill.style.width = width;
    $$("[data-position]").forEach((el) => { el.textContent = formatTime(pos); });
    $$("[data-length]").forEach((el) => { el.textContent = formatTime(total); });
    $$("[data-seek]").forEach((el) => el.setAttribute("aria-valuenow", String(Math.round(pct))));
  }

  function renderVolume() {
    const value = Math.round(state.volume * 100);
    $$("[data-vol-fill]").forEach((el) => { el.style.width = value + "%"; });
    $$("[data-volume]").forEach((el) => el.setAttribute("aria-valuenow", String(value)));
  }

  function renderControls() {
    const idle = state.idle;
    $$("[data-action]").forEach((btn) => {
      const action = btn.dataset.action;
      if (action === "prev" || action === "next" || action === "play" || action === "shuffle" || action === "loop" || action === "mute") {
        btn.disabled = idle;
        btn.setAttribute("aria-disabled", String(idle));
      }
    });
    $$("[data-action=\"shuffle\"]").forEach((btn) => {
      btn.classList.toggle("is-on", !idle && state.shuffle);
      btn.setAttribute("aria-label", state.shuffle ? "随机播放：开" : "随机播放：关");
    });
    $$("[data-action=\"loop\"]").forEach((btn) => {
      btn.classList.toggle("is-on", !idle && state.loop !== 0);
      btn.setAttribute("aria-label", loopLabels[state.loop]);
    });
    $$("[data-loop-badge]").forEach((el) => { el.hidden = idle || state.loop !== 2; });
  }

  function renderIdle() {
    stage.classList.toggle("is-idle", state.idle);
    $$(".bigcard").forEach((card) => card.classList.toggle("is-idle", state.idle));
    mini.classList.toggle("is-idle", state.idle);
    $$("[data-seek],[data-volume]").forEach((el) => {
      el.setAttribute("aria-disabled", String(state.idle));
      el.tabIndex = state.idle ? -1 : 0;
    });
  }

  function renderStageOptions() {
    stage.classList.toggle("hide-album", !state.showAlbum);
    stage.classList.toggle("hide-volume", !state.showVolume);
  }

  function renderPanel() {
    mini.classList.toggle("no-cover", !state.panelShowCover);
    mini.classList.toggle("no-title", !state.panelShowTitle);
    mini.classList.toggle("no-prevnext", !state.panelShowPrevNext);
    mini.classList.toggle("no-progress", !state.panelShowProgress);
    mini.classList.toggle("no-bg", !state.panelShowBackground);
    if (!state.clickOpens) {
      miniTip.textContent = "点击展开已在设置里关闭";
    } else {
      miniTip.textContent = state.open ? "再次点击收起" : "点击展开大卡片";
    }
    const closedHint = document.querySelector(".hint-closed");
    if (closedHint) {
      closedHint.textContent = state.clickOpens
        ? "点击右上角的音乐控件展开大卡片"
        : "展开已关闭：在设置 → 顶栏里重新打开";
    }
  }

  function syncToolbar() {
    $$("#themeSeg button").forEach((btn) => {
      const on = btn.dataset.value === state.theme;
      btn.classList.toggle("is-on", on);
      btn.setAttribute("aria-pressed", String(on));
    });
    $$("#appearanceSeg button").forEach((btn) => {
      const on = btn.dataset.value === state.appearance;
      btn.classList.toggle("is-on", on);
      btn.setAttribute("aria-pressed", String(on));
    });
    $$("#stateSeg button").forEach((btn) => {
      const on = btn.dataset.value === (state.idle ? "idle" : "playing");
      btn.classList.toggle("is-on", on);
      btn.setAttribute("aria-pressed", String(on));
    });
  }

  function syncSettingsUI() {
    const style = $("#styleSelect");
    if (style) style.value = state.appearance;
    const album = $("#expandedAlbum");
    if (album) album.checked = state.showAlbum;
    const volume = $("#expandedVolume");
    if (volume) volume.checked = state.showVolume;
    const font = $("#fontSize");
    if (font) font.value = String(state.titleSize);
    const width = $("#cardWidth");
    if (width) width.value = String(state.width);
    const height = $("#cardHeight");
    if (height) height.value = String(state.height);
    const fontVal = $("#fontVal");
    if (fontVal) fontVal.textContent = state.titleSize + " px";
    const widthVal = $("#widthVal");
    if (widthVal) widthVal.textContent = state.width + " px";
    const heightVal = $("#heightVal");
    if (heightVal) heightVal.textContent = state.height + " px";
    const readout = $("#sizeReadout");
    if (readout) readout.textContent = state.width + " × " + state.height;
    stage.style.setProperty("--card-w", state.width + "px");
    stage.style.setProperty("--card-h", state.height + "px");
    stage.style.setProperty("--title-size", state.titleSize + "px");
    stage.style.setProperty("--artist-size", Math.max(11, state.titleSize - 6) + "px");
    stage.style.setProperty("--album-size", Math.max(9, state.titleSize - 9) + "px");

    const click = $("#clickOpens");
    if (click) click.checked = state.clickOpens;
    const cover = $("#panelCover");
    if (cover) cover.checked = state.panelShowCover;
    const title = $("#panelTitle");
    if (title) title.checked = state.panelShowTitle;
    const prevNext = $("#panelPrevNext");
    if (prevNext) prevNext.checked = state.panelShowPrevNext;
    const progress = $("#panelProgress");
    if (progress) progress.checked = state.panelShowProgress;
    const bg = $("#panelBg");
    if (bg) bg.checked = state.panelShowBackground;

    window.requestAnimationFrame(syncPopupPosition);
  }

  function renderAll() {
    renderTheme();
    applyTrackColors();
    renderText();
    renderIdle();
    renderPlay();
    renderProgress();
    renderVolume();
    renderControls();
    renderStageOptions();
    renderPanel();
    syncToolbar();
    syncSettingsUI();
  }

  function syncPopupPosition() {
    if (!stage || !popup || !miniWrap) return;
    const stageRect = stage.getBoundingClientRect();
    const miniRect = miniWrap.getBoundingClientRect();
    const popupWidth = popup.offsetWidth;
    const right = Math.max(8, Math.round(stageRect.right - miniRect.right));
    const left = Math.round(stageRect.width - right - popupWidth);
    if (left < 12) {
      popup.style.left = "12px";
      popup.style.right = "auto";
    } else {
      popup.style.right = right + "px";
      popup.style.left = "auto";
    }
  }

  function setOpen(open, options = {}) {
    const focus = options.focus !== false;
    if (options.user) userInteracted = true;
    if (open && !state.clickOpens) {
      if (options.user) showToast("展开已关闭：在设置 → 顶栏里重新打开");
      return;
    }
    state.open = open;
    stage.classList.toggle("is-open", open);
    mini.classList.toggle("is-active", open);
    mini.setAttribute("aria-expanded", String(open));
    popup.setAttribute("aria-hidden", String(!open));
    renderPanel();
    if (open) {
      syncPopupPosition();
      if (focus) {
        window.requestAnimationFrame(() => popup.focus({ preventScroll: true }));
      }
    } else if (focus) {
      mini.focus({ preventScroll: true });
    }
  }

  function switchTrack(direction, user) {
    if (state.idle) return;
    state.track = (state.track + direction + tracks.length) % tracks.length;
    state.position = current().position;
    applyTrackColors();
    renderText();
    renderProgress();
    renderControls();
    renderVolume();
    if (user) showToast((direction > 0 ? "下一首：" : "上一首：") + current().title);
  }

  function toggleMute() {
    if (state.idle) return;
    if (state.volume > 0.001) {
      state.lastVolume = state.volume;
      state.volume = 0;
    } else {
      state.volume = state.lastVolume > 0.001 ? state.lastVolume : 0.5;
    }
    renderVolume();
  }

  function doAction(action) {
    if (action === "mute") {
      toggleMute();
      return;
    }
    if (state.idle) return;
    if (action === "play") {
      state.playing = !state.playing;
      renderPlay();
      renderText();
      return;
    }
    if (action === "next") {
      switchTrack(1, true);
      return;
    }
    if (action === "prev") {
      switchTrack(-1, true);
      return;
    }
    if (action === "shuffle") {
      state.shuffle = !state.shuffle;
      renderControls();
      showToast(state.shuffle ? "随机播放：开" : "随机播放：关");
      return;
    }
    if (action === "loop") {
      state.loop = (state.loop + 1) % 3;
      renderControls();
      showToast(loopLabels[state.loop]);
    }
  }

  function bindSeek(el) {
    let dragging = false;
    const update = (event) => {
      const rect = el.getBoundingClientRect();
      const fraction = Math.max(0, Math.min(1, (event.clientX - rect.left) / Math.max(1, rect.width)));
      state.position = fraction * current().length;
      renderProgress();
    };
    const up = (event) => {
      if (!dragging) return;
      dragging = false;
      seeking = false;
      stage.classList.remove("is-seeking");
      el.removeEventListener("pointermove", move);
      el.removeEventListener("pointerup", up);
      el.removeEventListener("pointercancel", up);
      try { el.releasePointerCapture(event.pointerId); } catch (err) {}
    };
    const move = (event) => {
      if (dragging) update(event);
    };
    el.addEventListener("pointerdown", (event) => {
      if (state.idle) return;
      event.preventDefault();
      dragging = true;
      seeking = true;
      stage.classList.add("is-seeking");
      try { el.setPointerCapture(event.pointerId); } catch (err) {}
      update(event);
      el.addEventListener("pointermove", move);
      el.addEventListener("pointerup", up);
      el.addEventListener("pointercancel", up);
    });
    el.addEventListener("keydown", (event) => {
      if (state.idle) return;
      if (event.key === "ArrowLeft" || event.key === "ArrowRight") {
        event.preventDefault();
        const delta = event.key === "ArrowLeft" ? -5 : 5;
        state.position = Math.max(0, Math.min(current().length, state.position + delta));
        renderProgress();
      }
    });
  }

  function bindVolume(el) {
    let dragging = false;
    const update = (event) => {
      const rect = el.getBoundingClientRect();
      const fraction = Math.max(0, Math.min(1, (event.clientX - rect.left) / Math.max(1, rect.width)));
      state.volume = fraction;
      if (fraction > 0.01) state.lastVolume = fraction;
      renderVolume();
    };
    const up = (event) => {
      if (!dragging) return;
      dragging = false;
      el.removeEventListener("pointermove", move);
      el.removeEventListener("pointerup", up);
      el.removeEventListener("pointercancel", up);
      try { el.releasePointerCapture(event.pointerId); } catch (err) {}
    };
    const move = (event) => {
      if (dragging) update(event);
    };
    el.addEventListener("pointerdown", (event) => {
      if (state.idle) return;
      event.preventDefault();
      dragging = true;
      try { el.setPointerCapture(event.pointerId); } catch (err) {}
      update(event);
      el.addEventListener("pointermove", move);
      el.addEventListener("pointerup", up);
      el.addEventListener("pointercancel", up);
    });
    el.addEventListener("keydown", (event) => {
      if (state.idle) return;
      if (event.key === "ArrowLeft" || event.key === "ArrowRight") {
        event.preventDefault();
        const delta = event.key === "ArrowLeft" ? -0.05 : 0.05;
        state.volume = Math.max(0, Math.min(1, state.volume + delta));
        if (state.volume > 0.01) state.lastVolume = state.volume;
        renderVolume();
      }
    });
  }

  function bindEvents() {
    mini.addEventListener("click", (event) => {
      if (event.target.closest("button")) return;
      setOpen(!state.open, { user: true });
    });

    mini.addEventListener("keydown", (event) => {
      if (event.target !== mini) return;
      if (event.key === "Enter" || event.key === " ") {
        event.preventDefault();
        setOpen(!state.open, { user: true });
      }
    });

    stage.addEventListener("click", (event) => {
      if (!state.open) return;
      if (event.target.closest(".popup, .mini-wrap")) return;
      setOpen(false, { user: true });
    });

    document.addEventListener("click", (event) => {
      const cover = event.target.closest("[data-cover-click]");
      if (cover) {
        showToast("正式部件：这里会打开 Open Orpheus 窗口");
        return;
      }
      const btn = event.target.closest("[data-action]");
      if (!btn) return;
      event.preventDefault();
      doAction(btn.dataset.action);
    });

    $$("#themeSeg button").forEach((btn) => {
      btn.addEventListener("click", () => {
        state.theme = btn.dataset.value;
        renderAll();
      });
    });

    $$("#appearanceSeg button").forEach((btn) => {
      btn.addEventListener("click", () => {
        state.appearance = btn.dataset.value;
        stage.dataset.appearance = state.appearance;
        renderAll();
        window.requestAnimationFrame(syncPopupPosition);
      });
    });

    $$("#stateSeg button").forEach((btn) => {
      btn.addEventListener("click", () => {
        state.idle = btn.dataset.value === "idle";
        renderAll();
        showToast(state.idle ? "演示：没有可用的播放器" : "演示：播放中");
      });
    });

    $("#replayBtn").addEventListener("click", () => {
      if (!state.clickOpens) {
        showToast("展开已在设置里关闭");
        return;
      }
      userInteracted = true;
      setOpen(false, { focus: false });
      window.setTimeout(() => setOpen(true, { focus: false }), 240);
    });

    $$(".nav-item").forEach((btn) => {
      btn.addEventListener("click", () => {
        $$(".nav-item").forEach((item) => item.classList.toggle("is-active", item === btn));
        $$(".win-page").forEach((page) => {
          page.hidden = page.dataset.page !== btn.dataset.page;
        });
      });
    });

    $("#winClose").addEventListener("click", () => showToast("原型里设置窗口保持展开"));

    $("#styleSelect").addEventListener("change", (event) => {
      state.appearance = event.target.value;
      stage.dataset.appearance = state.appearance;
      renderAll();
      window.requestAnimationFrame(syncPopupPosition);
    });

    $("#expandedAlbum").addEventListener("change", (event) => {
      state.showAlbum = event.target.checked;
      renderStageOptions();
    });

    $("#expandedVolume").addEventListener("change", (event) => {
      state.showVolume = event.target.checked;
      renderStageOptions();
    });

    $("#fontSize").addEventListener("input", (event) => {
      state.titleSize = Number(event.target.value);
      syncSettingsUI();
    });

    $("#cardWidth").addEventListener("input", (event) => {
      state.width = Number(event.target.value);
      syncSettingsUI();
    });

    $("#cardHeight").addEventListener("input", (event) => {
      state.height = Number(event.target.value);
      syncSettingsUI();
    });

    $("#clickOpens").addEventListener("change", (event) => {
      state.clickOpens = event.target.checked;
      renderPanel();
      if (!state.clickOpens && state.open) setOpen(false, { focus: false });
      showToast(state.clickOpens ? "单击展开已打开" : "单击展开已关闭");
    });

    const panelToggles = [
      ["#panelCover", "panelShowCover"],
      ["#panelTitle", "panelShowTitle"],
      ["#panelPrevNext", "panelShowPrevNext"],
      ["#panelProgress", "panelShowProgress"],
      ["#panelBg", "panelShowBackground"]
    ];
    panelToggles.forEach(([selector, key]) => {
      const input = $(selector);
      if (!input) return;
      input.addEventListener("change", (event) => {
        state[key] = event.target.checked;
        renderPanel();
      });
    });

    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape" && state.open) {
        event.preventDefault();
        setOpen(false, { user: true });
        return;
      }
      if (!state.open || state.idle) return;
      const active = document.activeElement;
      if (active && active.closest("input, select, textarea, button, a")) return;
      if (event.key === " " || event.code === "Space") {
        event.preventDefault();
        doAction("play");
      } else if (event.key === "ArrowLeft" || event.key === "ArrowRight") {
        event.preventDefault();
        const delta = event.key === "ArrowLeft" ? -5 : 5;
        state.position = Math.max(0, Math.min(current().length, state.position + delta));
        renderProgress();
      }
    });

    window.addEventListener("resize", syncPopupPosition);
    if (document.fonts && document.fonts.ready) {
      document.fonts.ready.then(syncPopupPosition).catch(() => {});
    }
  }

  function startClock() {
    window.setInterval(() => {
      if (state.idle || !state.playing || seeking) return;
      const total = current().length;
      state.position += 0.5;
      if (state.position >= total) {
        if (state.loop === 0) {
          state.position = total;
          state.playing = false;
          renderPlay();
          renderText();
        } else if (state.loop === 2) {
          state.position = 0;
        } else {
          switchTrack(1, false);
          return;
        }
      }
      renderProgress();
    }, 500);
  }

  function boot() {
    $$("[data-seek]").forEach(bindSeek);
    $$("[data-volume]").forEach(bindVolume);
    bindEvents();
    renderAll();
    stage.dataset.appearance = state.appearance;

    const closed = params.get("closed") === "1";
    const forceOpen = params.get("open") === "1";
    const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (closed) {
      setOpen(false, { focus: false });
    } else if (forceOpen) {
      setOpen(true, { focus: false });
    } else {
      if (reduceMotion) {
        setOpen(true, { focus: false });
      } else {
        autoOpenTimer = window.setTimeout(() => {
          if (!userInteracted) setOpen(true, { focus: false });
        }, 650);
      }
    }
    startClock();
  }

  boot();
})();