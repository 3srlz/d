//!file="backend.w"
//!dir="/docs"
//!wie_ver="1.1.2"

ready(function () {

  var sidebar = $safe("sidebar");
  var overlay = $safe("sidebar-overlay");
  var menuBtn = $safe("menu-toggle");

  function openSidebar() {
    if (sidebar) addClass(sidebar, "open");
    if (overlay) addClass(overlay, "open");
  }
  function closeSidebar() {
    if (sidebar) removeClass(sidebar, "open");
    if (overlay) removeClass(overlay, "open");
  }

  if (menuBtn) {
    click(menuBtn, function () {
      if (sidebar && hasClass(sidebar, "open")) closeSidebar();
      else openSidebar();
    });
  }
  if (overlay) {
    click(overlay, closeSidebar);
  }

  $$("#nav a").forEach(function (a) {
    on(a, "click", function () {
      if (winW() < 900) closeSidebar();
    });
  });

  var links = $$("#nav a.nav-link");
  var sections = links.map(function (a) {
    var id = (a.getAttribute("href") || "").replace("#", "");
    return { id: id, link: a, el: $safe(id) };
  }).filter(function (s) { return s.el; });

  var topbarTitle = $safe("topbar-title");

  if ("IntersectionObserver" in window) {
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        var id = entry.target.id;
        links.forEach(function (l) { removeClass(l, "active"); });
        var match = sections.find(function (s) { return s.id === id; });
        if (match) {
          addClass(match.link, "active");
          try {
            match.link.scrollIntoView({ block: "nearest", behavior: "smooth" });
          } catch (e) {}
          if (topbarTitle) {
            topbarTitle.textContent = match.link.textContent || "Документация";
          }
        }
      });
    }, {
      rootMargin: "-15% 0px -70% 0px",
      threshold: 0
    });

    sections.forEach(function (s) { io.observe(s.el); });
  }

  var searchInput = $safe("nav-search");
  if (searchInput) {
    on(searchInput, "input", debounce(function () {
      var q = lower(trim(searchInput.value || ""));
      var items = $$("#nav a.nav-link");
      var sectionsEl = $$("#nav .nav-section");

      items.forEach(function (a) {
        var text = lower(a.textContent || "");
        var href = lower(a.getAttribute("href") || "");
        var show = !q || contains(text, q) || contains(href, q);
        a.style.display = show ? "" : "none";
      });

      sectionsEl.forEach(function (sec) {
        var visible = $$("a.nav-link", sec).some(function (a) {
          return a.style.display !== "none";
        });
        var anyVisible = false;
        var children = sec.querySelectorAll("a.nav-link");
        for (var i = 0; i < children.length; i++) {
          if (children[i].style.display !== "none") {
            anyVisible = true;
            break;
          }
        }
        sec.style.display = anyVisible || !q ? "" : "none";
      });
    }, 120));
  }

  $$(".copy-btn").forEach(function (btn) {
    click(btn, function () {
      var pre = btn.closest(".code-header");
      if (!pre) return;
      var codeBlock = pre.nextElementSibling;
      if (!codeBlock || codeBlock.tagName !== "PRE") return;
      var code = codeBlock.textContent || "";

      copy(code).then(function () {
        var old = btn.textContent;
        btn.textContent = "Скопировано ✓";
        addClass(btn, "copied");
        delay(1600, function () {
          btn.textContent = old || "Копировать";
          removeClass(btn, "copied");
        });
      }).catch(function () {
        toastErr("Не удалось скопировать");
      });
    });
  });

  var btnOk = $safe("demo-toast-ok");
  var btnErr = $safe("demo-toast-err");
  var btnInfo = $safe("demo-toast-info");

  if (btnOk) click(btnOk, function () { toastOk("Операция выполнена успешно"); });
  if (btnErr) click(btnErr, function () { toastErr("Произошла ошибка"); });
  if (btnInfo) click(btnInfo, function () { toastInfo("Это информационное сообщение"); });

  var progressEl = $safe("progress-demo");
  var progressBtn = $safe("demo-progress");
  if (progressEl && progressBtn) {
    progressBar(progressEl, 0);
    click(progressBtn, function () {
      progressBar(progressEl, 0);
      var v = 0;
      var timer = every(30, function () {
        v += 2;
        progressBar(progressEl, v, v > 80 ? "#4ade80" : "#38bdf8");
        if (v >= 100) {
          stopInterval(timer);
          toastOk("Прогресс завершён");
        }
      });
    });
  }

  function showAddToSite() {
    var snippet = '<script src="https://cdn.fbn.su/static/wielang/wie.js"><\/script>';
    var snippetW1 = '<script data-wie="app.w"><\/script>';
    var snippetW2 = '<script src="app.w"><\/script>';

    var old = $safe("wie-add-modal");
    if (old) old.remove();

    var overlay = make("div", {
      id: "wie-add-modal",
      style: {
        position: "fixed", inset: "0",
        background: "rgba(0,0,0,0.65)",
        backdropFilter: "blur(6px)",
        display: "flex", alignItems: "center", justifyContent: "center",
        zIndex: 10000, padding: "20px"
      }
    });

    var box = make("div", {
      style: {
        background: "#111827",
        border: "1px solid #1e293b",
        borderRadius: "14px",
        maxWidth: "520px",
        width: "100%",
        maxHeight: "90vh",
        overflowY: "auto",
        boxShadow: "0 20px 50px rgba(0,0,0,0.5)",
        color: "#e2e8f0",
        fontFamily: "Inter, system-ui, sans-serif"
      }
    });

    var header = make("div", {
      style: {
        display: "flex", alignItems: "center", justifyContent: "space-between",
        padding: "18px 22px",
        borderBottom: "1px solid #1e293b"
      }
    });
    header.appendChild(make("div", {
      text: "Добавить на сайт",
      style: { fontWeight: "600", fontSize: "16px", color: "#f1f5f9" }
    }));
    var closeBtn = make("button", {
      text: "✕",
      style: {
        background: "transparent", border: "none", color: "#64748b",
        fontSize: "18px", cursor: "pointer", lineHeight: "1",
        padding: "4px 8px", borderRadius: "6px"
      }
    });
    closeBtn.onmouseenter = function () { closeBtn.style.background = "#1c2538"; closeBtn.style.color = "#e2e8f0"; };
    closeBtn.onmouseleave = function () { closeBtn.style.background = "transparent"; closeBtn.style.color = "#64748b"; };
    closeBtn.onclick = function () { overlay.remove(); };
    header.appendChild(closeBtn);
    box.appendChild(header);

    var body = make("div", { style: { padding: "20px 22px 24px" } });

    body.appendChild(make("p", {
      html: "Вставьте этот код в <code style='background:#0b0f19;border:1px solid #1e293b;padding:2px 7px;border-radius:5px;font-size:12px;color:#7dd3fc'>&lt;head&gt;</code> или перед закрывающим <code style='background:#0b0f19;border:1px solid #1e293b;padding:2px 7px;border-radius:5px;font-size:12px;color:#7dd3fc'>&lt;/body&gt;</code>:",
      style: { margin: "0 0 12px", color: "#94a3b8", fontSize: "14px", lineHeight: "1.55" }
    }));

    var codeBox1 = make("div", {
      style: {
        background: "#0b0f19", border: "1px solid #1e293b", borderRadius: "10px",
        padding: "14px 16px", marginBottom: "12px"
      }
    });
    codeBox1.appendChild(make("pre", {
      text: snippet,
      style: {
        margin: "0", fontFamily: "JetBrains Mono, ui-monospace, monospace",
        fontSize: "12.5px", color: "#7dd3fc", whiteSpace: "pre-wrap", wordBreak: "break-all"
      }
    }));
    body.appendChild(codeBox1);

    var copyBtn = make("button", {
      text: "Скопировать код",
      style: {
        padding: "9px 16px", borderRadius: "8px", border: "none",
        background: "#38bdf8", color: "#0b0f19", cursor: "pointer",
        fontWeight: "600", fontSize: "13px", marginBottom: "24px",
        fontFamily: "Inter, system-ui, sans-serif"
      }
    });
    copyBtn.onclick = function () {
      copy(snippet).then(function () {
        copyBtn.textContent = "Скопировано ✓";
        toastOk("Код скопирован");
        delay(1600, function () { copyBtn.textContent = "Скопировать код"; });
      }).catch(function () {
        toastErr("Не удалось скопировать");
      });
    };
    body.appendChild(copyBtn);

    body.appendChild(make("p", {
      text: "Подключение .w файлов",
      style: { margin: "0 0 8px", color: "#f1f5f9", fontWeight: "600", fontSize: "14px" }
    }));
    body.appendChild(make("p", {
      text: "После рантайма добавьте свой файл с логикой:",
      style: { margin: "0 0 12px", color: "#94a3b8", fontSize: "13.5px" }
    }));

    var codeBox2 = make("div", {
      style: {
        background: "#0b0f19", border: "1px solid #1e293b", borderRadius: "10px",
        padding: "14px 16px", marginBottom: "16px"
      }
    });
    codeBox2.appendChild(make("pre", {
      text: snippetW1 + "\n\n<!-- или -->\n" + snippetW2,
      style: {
        margin: "0", fontFamily: "JetBrains Mono, ui-monospace, monospace",
        fontSize: "12.5px", color: "#cbd5e1", whiteSpace: "pre-wrap"
      }
    }));
    body.appendChild(codeBox2);

    var exampleBox = make("div", {
      style: {
        background: "rgba(56,189,248,0.06)",
        border: "1px solid rgba(56,189,248,0.18)",
        borderRadius: "10px",
        padding: "14px 16px"
      }
    });
    exampleBox.appendChild(make("p", {
      text: "Пример app.w:",
      style: { margin: "0 0 8px", fontSize: "12px", fontWeight: "600", color: "#7dd3fc", textTransform: "uppercase", letterSpacing: "0.04em" }
    }));
    exampleBox.appendChild(make("pre", {
      text: '//!file="app.w"\n//!dir="/"\n//!wie_ver="1.1.2"\n\nlog("Привет из wieLang!");\ntoastOk("Готово");',
      style: {
        margin: "0", fontFamily: "JetBrains Mono, ui-monospace, monospace",
        fontSize: "12.5px", color: "#e2e8f0", whiteSpace: "pre-wrap", lineHeight: "1.55"
      }
    }));
    body.appendChild(exampleBox);

    box.appendChild(body);
    overlay.appendChild(box);

    overlay.addEventListener("click", function (e) {
      if (e.target === overlay) overlay.remove();
    });

    document.body.appendChild(overlay);
  }

  var addBtn = $safe("btn-add-to-site");
  var addBtnBottom = $safe("btn-add-to-site-bottom");
  if (addBtn) click(addBtn, showAddToSite);
  if (addBtnBottom) click(addBtnBottom, showAddToSite);

  onKey("Escape", function () {
    if (winW() < 900) closeSidebar();
  });

  var content = $$one(".content");
  if (content) {
    content.style.opacity = "0";
    content.style.transform = "translateY(8px)";
    content.style.transition = "opacity .4s ease, transform .4s ease";
    raf(function () {
      content.style.opacity = "1";
      content.style.transform = "none";
    });
  }

  log("wieLang docs ready · v" + version);
});