(function () {
  "use strict";

  var doc = document;
  var root = doc.documentElement;
  var body = doc.body;

  var themeToggle = doc.getElementById("theme-toggle");

  function updateThemeLabel() {
    if (!themeToggle) {
      return;
    }
    var dark = root.getAttribute("data-theme") === "dark";
    var label = dark ? "Activer le thème clair" : "Activer le thème sombre";
    themeToggle.setAttribute("aria-label", label);
    themeToggle.setAttribute("title", label);
  }

  if (themeToggle) {
    themeToggle.addEventListener("click", function () {
      var next = root.getAttribute("data-theme") === "dark" ? "light" : "dark";
      root.setAttribute("data-theme", next);
      try {
        localStorage.setItem("libft-theme", next);
      } catch (error) {}
      updateThemeLabel();
    });
    updateThemeLabel();
  }

  var menuBtn = doc.getElementById("menu-btn");
  var closeBtn = doc.getElementById("sidebar-close");
  var backdrop = doc.querySelector(".sidebar-backdrop");
  var sidebar = doc.getElementById("sidebar");

  function openSidebar() {
    body.classList.add("sidebar-open");
    if (menuBtn) {
      menuBtn.setAttribute("aria-expanded", "true");
    }
  }

  function closeSidebar() {
    body.classList.remove("sidebar-open");
    if (menuBtn) {
      menuBtn.setAttribute("aria-expanded", "false");
    }
  }

  if (menuBtn) {
    menuBtn.addEventListener("click", function () {
      if (body.classList.contains("sidebar-open")) {
        closeSidebar();
      } else {
        openSidebar();
      }
    });
  }

  if (backdrop) {
    backdrop.addEventListener("click", closeSidebar);
  }

  if (closeBtn) {
    closeBtn.addEventListener("click", closeSidebar);
  }

  if (sidebar) {
    sidebar.addEventListener("click", function (event) {
      var link = event.target.closest ? event.target.closest("a") : null;
      if (link && window.innerWidth <= 1024) {
        closeSidebar();
      }
    });
  }

  var progressBar = doc.getElementById("progress-bar");
  var progressTick = false;

  function updateProgress() {
    if (!progressBar) {
      return;
    }
    var height = root.scrollHeight - window.innerHeight;
    var value = height > 0 ? (window.pageYOffset / height) * 100 : 0;
    progressBar.style.width = Math.min(100, Math.max(0, value)) + "%";
  }

  function requestProgress() {
    if (progressTick) {
      return;
    }
    progressTick = true;
    window.requestAnimationFrame(function () {
      updateProgress();
      progressTick = false;
    });
  }

  window.addEventListener("scroll", requestProgress, { passive: true });
  window.addEventListener("resize", requestProgress);
  updateProgress();

  function escapeHtml(value) {
    return value.replace(/[&<>"']/g, function (character) {
      return {
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#39;"
      }[character];
    });
  }

  var cToken = /(\/\*[\s\S]*?\*\/|\/\/[^\n]*)|("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')|(^[ \t]*#[^\n]*)|(\b(?:void|char|short|int|long|float|double|signed|unsigned|size_t|ssize_t|t_list|const|static|struct|typedef|volatile|inline|register|extern|enum|union)\b)|(\b(?:return|if|else|while|for|do|switch|case|break|continue|default|goto|sizeof)\b)|(\b(?:NULL|INT_MIN|INT_MAX|SIZE_MAX|UINT_MAX|EOF|true|false)\b)|(\b(?:ft_[A-Za-z0-9_]+|malloc|calloc|realloc|free|write|read|memcpy|memmove|memset|memcmp|strlen|strcmp|strncmp|strchr|strrchr|strnstr|strdup|strlcpy|strlcat|printf|perror)\b(?=\s*\())|(\b(?:0x[0-9A-Fa-f]+|\d+)\b)/gm;

  function highlightC(code) {
    var text = code.textContent;
    var html = "";
    var last = 0;
    var match;
    cToken.lastIndex = 0;

    while ((match = cToken.exec(text)) !== null) {
      if (match[0].length === 0) {
        cToken.lastIndex += 1;
        continue;
      }
      html += escapeHtml(text.slice(last, match.index));
      var className = "tok-keyword";
      if (match[1]) {
        className = "tok-comment";
      } else if (match[2]) {
        className = match[2].charAt(0) === "'" ? "tok-char" : "tok-string";
      } else if (match[3]) {
        className = "tok-preproc";
      } else if (match[4]) {
        className = "tok-type";
      } else if (match[5]) {
        className = "tok-keyword";
      } else if (match[6]) {
        className = "tok-number";
      } else if (match[7]) {
        className = "tok-function";
      } else if (match[8]) {
        className = "tok-number";
      }
      html += '<span class="' + className + '">'
        + escapeHtml(match[0]) + "</span>";
      last = match.index + match[0].length;
    }
    html += escapeHtml(text.slice(last));
    code.innerHTML = html;
  }

  Array.prototype.forEach.call(
    doc.querySelectorAll("code.language-c"),
    highlightC
  );

  var pyToken = /(#[^\n]*)|("""[\s\S]*?"""|'''[\s\S]*?'''|[frbuFRBU]{0,2}"(?:\\.|[^"\\])*"|[frbuFRBU]{0,2}'(?:\\.|[^'\\])*')|(\b(?:def|class|return|if|elif|else|while|for|in|not|and|or|is|import|from|as|pass|break|continue|try|except|finally|with|lambda|yield|global|nonlocal|raise|assert|async|await|del|None|True|False)\b)|(\b(?:self|cls)\b)|(\b(?:print|input|range|len|round|super|isinstance|type|open|enumerate|zip|sum|min|max|abs)\b(?=\s*\())|(\b(?:int|str|float|bool|list|dict|set|tuple|object|bytes)\b)|(\b[A-Z][A-Za-z0-9_]*\b)|(@[A-Za-z_][A-Za-z0-9_.]*)|(\b(?:0x[0-9A-Fa-f]+|\d+(?:\.\d+)?)\b)/gm;

  function highlightPython(code) {
    var text = code.textContent;
    var html = "";
    var last = 0;
    var match;
    pyToken.lastIndex = 0;

    while ((match = pyToken.exec(text)) !== null) {
      if (match[0].length === 0) {
        pyToken.lastIndex += 1;
        continue;
      }
      html += escapeHtml(text.slice(last, match.index));
      var className = "tok-keyword";
      if (match[1]) {
        className = "tok-comment";
      } else if (match[2]) {
        className = "tok-string";
      } else if (match[3] || match[4]) {
        className = "tok-keyword";
      } else if (match[5]) {
        className = "tok-function";
      } else if (match[6] || match[7]) {
        className = "tok-type";
      } else if (match[8]) {
        className = "tok-preproc";
      } else if (match[9]) {
        className = "tok-number";
      }
      html += '<span class="' + className + '">'
        + escapeHtml(match[0]) + "</span>";
      last = match.index + match[0].length;
    }
    html += escapeHtml(text.slice(last));
    code.innerHTML = html;
  }

  Array.prototype.forEach.call(
    doc.querySelectorAll("code.language-python, code.language-py"),
    highlightPython
  );

  function languageLabel(code) {
    var className = code ? code.className : "";
    if (/\blanguage-(python|py)\b/.test(className)) {
      return "Python";
    }
    if (/\blanguage-c\b/.test(className)) {
      return "C";
    }
    if (/\blanguage-(sh|bash|shell)\b/.test(className)) {
      return "Shell";
    }
    if (/\blanguage-text\b/.test(className)) {
      return "Texte";
    }
    if (/\blanguage-json\b/.test(className)) {
      return "JSON";
    }
    return "Code";
  }

  function legacyCopy(text) {
    var area = doc.createElement("textarea");
    area.value = text;
    area.setAttribute("readonly", "");
    area.style.position = "fixed";
    area.style.top = "-1000px";
    area.style.opacity = "0";
    body.appendChild(area);
    area.select();
    try {
      doc.execCommand("copy");
    } catch (error) {}
    body.removeChild(area);
    return Promise.resolve();
  }

  function copyText(text) {
    if (navigator.clipboard && navigator.clipboard.writeText) {
      return navigator.clipboard.writeText(text).catch(function () {
        return legacyCopy(text);
      });
    }
    return legacyCopy(text);
  }

  Array.prototype.forEach.call(doc.querySelectorAll("pre"), function (pre) {
    if (
      pre.closest(".code-block")
      || pre.hasAttribute("data-static")
      || pre.hasAttribute("data-quiz-code")
    ) {
      return;
    }

    var code = pre.querySelector("code");
    var label = languageLabel(code);
    var wrapper = doc.createElement("div");
    var head = doc.createElement("div");
    var lang = doc.createElement("span");
    var button = doc.createElement("button");

    wrapper.className = "code-block";
    head.className = "code-head";
    lang.className = "code-lang";
    lang.textContent = label;
    button.className = "copy-btn";
    button.type = "button";
    button.setAttribute("aria-label", "Copier le code");
    button.innerHTML = '<svg viewBox="0 0 24 24" width="13" height="13" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="9" width="13" height="13" rx="2"></rect><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"></path></svg><span>Copier</span>';

    button.addEventListener("click", function () {
      var source = code ? code.textContent : pre.textContent;
      copyText(source).then(function () {
        var text = button.querySelector("span");
        if (text) {
          text.textContent = "Copié !";
        }
        button.classList.add("copied");
        window.setTimeout(function () {
          if (text) {
            text.textContent = "Copier";
          }
          button.classList.remove("copied");
        }, 1600);
      });
    });

    pre.parentNode.insertBefore(wrapper, pre);
    head.appendChild(lang);
    head.appendChild(button);
    wrapper.appendChild(head);
    wrapper.appendChild(pre);
  });

  Array.prototype.forEach.call(doc.querySelectorAll("table"), function (table) {
    if (
      table.parentElement
      && table.parentElement.classList.contains("table-wrap")
    ) {
      return;
    }
    var wrap = doc.createElement("div");
    wrap.className = "table-wrap";
    table.parentNode.insertBefore(wrap, table);
    wrap.appendChild(table);
    Array.prototype.forEach.call(
      table.querySelectorAll("thead th"),
      function (cell) {
        cell.setAttribute("scope", "col");
      }
    );
  });

  Array.prototype.forEach.call(
    doc.querySelectorAll(".doc-body blockquote"),
    function (quote) {
      var text = quote.textContent.trim();
      if (/^Piège/i.test(text)) {
        quote.classList.add("callout-warning");
      } else if (/^(Bonne pratique|À retenir)/i.test(text)) {
        quote.classList.add("callout-success");
      }
    }
  );

  var page = body.getAttribute("data-page");
  var docBody = doc.querySelector(".doc-body");

  if (page === "fonctions" && docBody) {
    var headings = Array.prototype.slice.call(
      docBody.querySelectorAll('h3[id^="ft_"]')
    );

    headings.forEach(function (heading) {
      var section = doc.createElement("section");
      var previous = heading.previousElementSibling;

      while (previous && previous.tagName !== "H2") {
        previous = previous.previousElementSibling;
      }

      var groupLabel = previous ? previous.textContent.trim() : "";
      var groupKey = groupLabel.charAt(0);

      section.className = "function-card";
      section.setAttribute("data-function", heading.id);

      if (/^[A-G]$/.test(groupKey)) {
        section.setAttribute("data-group", groupKey);
      }

      var badge = doc.createElement("span");
      badge.className = "family-badge";
      badge.textContent = groupLabel.replace(/^[A-G]\.\s*/, "");

      heading.parentNode.insertBefore(section, heading);
      section.appendChild(heading);
      heading.appendChild(badge);

      var node = section.nextElementSibling;

      while (
        node
        && node.tagName !== "H2"
        && !(node.tagName === "H3" && node.id.indexOf("ft_") === 0)
      ) {
        var next = node.nextElementSibling;
        section.appendChild(node);
        node = next;
      }
    });

    function scrollToCurrentHash() {
      if (!window.location.hash) {
        return;
      }
      var target = doc.getElementById(window.location.hash.slice(1));
      if (!target) {
        return;
      }
      Array.prototype.forEach.call(
        doc.querySelectorAll(".function-card.is-target"),
        function (card) {
          card.classList.remove("is-target");
        }
      );
      var card = target.closest ? target.closest(".function-card") : null;
      if (card) {
        card.classList.add("is-target");
      }
      var rect = target.getBoundingClientRect();
      if (rect.top < 40 || rect.top > 220) {
        target.scrollIntoView({ block: "start" });
      }
    }

    if (window.location.hash) {
      window.setTimeout(scrollToCurrentHash, 0);
      window.setTimeout(scrollToCurrentHash, 120);
      window.setTimeout(scrollToCurrentHash, 350);
    }

    window.addEventListener("hashchange", function () {
      window.setTimeout(scrollToCurrentHash, 0);
    });
  }

  if (docBody) {
    Array.prototype.forEach.call(
      docBody.querySelectorAll("h2[id], h3[id]"),
      function (heading) {
        if (heading.querySelector(".heading-anchor")) {
          return;
        }
        var anchor = doc.createElement("a");
        anchor.className = "heading-anchor";
        anchor.href = "#" + heading.id;
        anchor.textContent = "#";
        anchor.setAttribute("aria-label", "Lien vers cette section");
        heading.appendChild(anchor);
      }
    );
  }

  var searchInputs = Array.prototype.slice.call(
    doc.querySelectorAll("[data-function-search]")
  );
  var primarySearch = doc.getElementById("function-search");
  var cards = Array.prototype.slice.call(
    doc.querySelectorAll(".function-card")
  );
  var countElement = doc.getElementById("function-count");
  var clearButton = doc.getElementById("clear-search");
  var emptyElement = doc.getElementById("search-empty");

  function visibleCards() {
    return cards.filter(function (card) {
      return !card.classList.contains("is-hidden");
    });
  }

  function applyFilter(value) {
    var query = value.trim().toLowerCase();
    var visible = 0;

    cards.forEach(function (card) {
      var match = !query
        || card.textContent.toLowerCase().indexOf(query) !== -1;
      card.classList.toggle("is-hidden", !match);
      if (match) {
        visible += 1;
      }
    });

    if (docBody) {
      Array.prototype.forEach.call(
        docBody.querySelectorAll("h2"),
        function (heading) {
          var node = heading.nextElementSibling;
          var hasCard = false;
          while (node && node.tagName !== "H2") {
            if (
              node.classList
              && node.classList.contains("function-card")
              && !node.classList.contains("is-hidden")
            ) {
              hasCard = true;
              break;
            }
            node = node.nextElementSibling;
          }
          heading.classList.toggle("is-hidden", Boolean(query) && !hasCard);
        }
      );
    }

    Array.prototype.forEach.call(
      doc.querySelectorAll('.side-list a[href^="#ft_"]'),
      function (link) {
        var target = doc.getElementById(link.getAttribute("href").slice(1));
        var card = target && target.closest
          ? target.closest(".function-card")
          : null;
        var match = card
          ? !card.classList.contains("is-hidden")
          : Boolean(target);
        if (link.parentElement) {
          link.parentElement.classList.toggle("is-hidden", !match);
        }
      }
    );

    Array.prototype.forEach.call(
      doc.querySelectorAll(".side-group"),
      function (group) {
        var items = group.querySelectorAll("ul li");
        var hasVisible = false;
        Array.prototype.forEach.call(items, function (item) {
          if (!item.classList.contains("is-hidden")) {
            hasVisible = true;
          }
        });
        group.classList.toggle("is-hidden", !hasVisible);
      }
    );

    if (countElement) {
      countElement.textContent = query
        ? visible + (visible === 1 ? " fonction" : " fonctions")
        : cards.length + " fonctions";
    }

    if (emptyElement) {
      emptyElement.hidden = !query || visible !== 0;
    }

    if (clearButton) {
      clearButton.hidden = !query;
    }

    body.classList.toggle("is-searching", Boolean(query));
  }

  searchInputs.forEach(function (input) {
    input.addEventListener("input", function () {
      var value = input.value;
      searchInputs.forEach(function (other) {
        if (other !== input) {
          other.value = value;
        }
      });
      applyFilter(value);
    });

    input.addEventListener("keydown", function (event) {
      if (event.key === "Enter") {
        var first = visibleCards()[0];
        if (first) {
          event.preventDefault();
          first.scrollIntoView({ behavior: "smooth", block: "start" });
          if (window.history && window.history.replaceState) {
            window.history.replaceState(
              null,
              "",
              "#" + first.getAttribute("data-function")
            );
          }
        }
      }
    });
  });

  if (searchInputs.length) {
    applyFilter("");
  }

  if (clearButton) {
    clearButton.addEventListener("click", function () {
      searchInputs.forEach(function (input) {
        input.value = "";
      });
      applyFilter("");
      if (searchInputs[0]) {
        searchInputs[0].focus();
      }
    });
  }

  var focusSearchButton = doc.getElementById("focus-search");
  if (focusSearchButton && searchInputs.length) {
    focusSearchButton.addEventListener("click", function () {
      var target = primarySearch || searchInputs[0];
      target.scrollIntoView({ behavior: "smooth", block: "center" });
      target.focus();
    });
  }

  var homeInput = doc.getElementById("home-search");
  var suggestions = doc.getElementById("home-suggestions");
  var dataElement = doc.getElementById("function-data");
  var functions = [];

  if (dataElement) {
    try {
      functions = JSON.parse(dataElement.textContent);
    } catch (error) {
      functions = [];
    }
  }

  function renderSuggestions(value) {
    if (!suggestions) {
      return;
    }
    var query = value.trim().toLowerCase();
    suggestions.innerHTML = "";
    if (!query) {
      return;
    }
    var matches = functions.filter(function (item) {
      return item.name.toLowerCase().indexOf(query) !== -1
        || item.group.toLowerCase().indexOf(query) !== -1;
    }).slice(0, 8);

    matches.forEach(function (item) {
      var link = doc.createElement("a");
      var code = doc.createElement("code");
      var group = doc.createElement("span");
      link.className = "suggestion";
      link.href = item.href || "fonctions.html#" + item.id;
      code.textContent = item.name;
      group.textContent = item.group.replace(/^[A-G]\.\s*/, "");
      link.appendChild(code);
      link.appendChild(group);
      suggestions.appendChild(link);
    });

    if (!matches.length) {
      var message = doc.createElement("p");
      message.className = "search-empty";
      message.textContent = "Aucune fiche ne correspond à cette recherche.";
      suggestions.appendChild(message);
    }
  }

  if (homeInput) {
    homeInput.addEventListener("input", function () {
      renderSuggestions(homeInput.value);
    });

    homeInput.addEventListener("keydown", function (event) {
      if (event.key === "Enter") {
        var first = suggestions
          ? suggestions.querySelector("a.suggestion")
          : null;
        event.preventDefault();
        window.location.href = first
          ? first.getAttribute("href")
          : "fonctions.html";
      }
    });
  }

  doc.addEventListener("keydown", function (event) {
    var tag = doc.activeElement ? doc.activeElement.tagName : "";
    if (
      event.key === "/"
      && !/^(INPUT|TEXTAREA|SELECT)$/.test(tag)
      && !event.metaKey
      && !event.ctrlKey
      && !event.altKey
    ) {
      var target = primarySearch || searchInputs[0] || homeInput;
      if (target) {
        event.preventDefault();
        target.focus();
        target.scrollIntoView({ behavior: "smooth", block: "center" });
      }
    }
    if (event.key === "Escape") {
      closeSidebar();
      if (
        doc.activeElement
        && doc.activeElement.hasAttribute
        && doc.activeElement.hasAttribute("data-function-search")
      ) {
        doc.activeElement.blur();
      }
    }
  });

  var sideLinks = Array.prototype.slice.call(
    doc.querySelectorAll('.side-list a[href^="#"]')
  );

  if (sideLinks.length && "IntersectionObserver" in window) {
    var linkById = {};
    var targets = [];

    sideLinks.forEach(function (link) {
      var id = link.getAttribute("href").slice(1);
      var target = doc.getElementById(id);
      linkById[id] = link;
      if (target) {
        targets.push(target);
      }
    });

    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) {
          return;
        }
        sideLinks.forEach(function (link) {
          link.classList.remove("active");
        });
        var active = linkById[entry.target.id];
        if (active) {
          active.classList.add("active");
          var scroller = active.closest
            ? active.closest(".side-nav-scroll")
            : null;
          if (scroller) {
            var linkRect = active.getBoundingClientRect();
            var scrollerRect = scroller.getBoundingClientRect();
            if (
              linkRect.top < scrollerRect.top + 8
              || linkRect.bottom > scrollerRect.bottom - 8
            ) {
              scroller.scrollTop += linkRect.top - scrollerRect.top - 40;
            }
          }
        }
      });
    }, {
      rootMargin: "0px 0px -70% 0px",
      threshold: 0
    });

    targets.forEach(function (target) {
      observer.observe(target);
    });
  }

  /* ---------- Navigation + pied de page pilotés par les données ----------
     Une seule source de vérité (SITE_PAGES) : chaque page déclare son
     <nav data-auto-nav> et son <footer data-auto-footer>, ce script les
     remplit et marque le lien actif. Sans JS, le contenu statique
     (noscript) reste affiché. 100 % compatible file:// : pas de fetch. */
  var SITE_PAGES = [
    { href: "index.html", label: "Accueil", group: null, icon: "home" },
    { href: "notions.html", label: "Notions de C", group: "Libft", icon: "book" },
    { href: "fonctions.html", label: "Les 43 fonctions", group: "Libft", icon: "code" },
    { href: "ft_printf.html", label: "Le projet ft_printf", group: "ft_printf", icon: "terminal" },
    { href: "get_next_line.html", label: "Le projet get_next_line", group: "get_next_line", icon: "file" },
    { href: "push_swap.html", label: "Le projet push_swap", group: "push_swap", icon: "swap" },
    { href: "python.html", label: "Notions de Python", group: "Python", icon: "python" },
    { href: "python_module_00.html", label: "Module 00 · Growing Code", group: "Python", icon: "sprout" },
    { href: "python_module_01.html", label: "Module 01 · Garden Classes", group: "Python", icon: "tree" },
    { href: "python_module_02.html", label: "Module 02 · Garden Guardian", group: "Python", icon: "shield" },
    { href: "python_module_03.html", label: "Module 03 · Data Quest", group: "Python", icon: "quest" },
    { href: "python_module_04.html", label: "Module 04 · Data Archivist", group: "Python", icon: "archive" },
    { href: "python_module_05_bis.html", label: "Module 05 bis · The Codex", group: "Python", icon: "flask" },
    { href: "quiz.html", label: "Quiz", group: "Quiz", icon: "quiz" }
  ];

  var SITE_ICONS = {
    home: '<path d="M3 10.5 12 3l9 7.5"></path><path d="M5 9.5V21h14V9.5"></path><path d="M9 21v-6h6v6"></path>',
    book: '<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>',
    code: '<polyline points="16 18 22 12 16 6"></polyline><polyline points="8 6 2 12 8 18"></polyline>',
    terminal: '<polyline points="4 17 10 11 4 5"></polyline><line x1="12" y1="19" x2="20" y2="19"></line>',
    file: '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline><line x1="16" y1="13" x2="8" y2="13"></line><line x1="16" y1="17" x2="8" y2="17"></line>',
    swap: '<path d="M7 16V4"></path><path d="M7 4 3 8"></path><path d="M7 4l4 4"></path><path d="M17 8v12"></path><path d="M17 20l4-4"></path><path d="M17 20l-4-4"></path>',
    python: '<path d="M6 9V7a4 4 0 0 1 4-4h4a4 4 0 0 1 4 4v4a4 4 0 0 1-4 4h-4a4 4 0 0 0-4 4v2a4 4 0 0 0 4 4h4"></path><circle cx="9" cy="6" r=".8"></circle><circle cx="15" cy="18" r=".8"></circle>',
    sprout: '<path d="M12 21V11"></path><path d="M12 11C12 7 9 4 5 4c0 4 3 7 7 7z"></path><path d="M12 11c0-4 3-7 7-7 0 4-3 7-7 7z"></path>',
    tree: '<path d="M12 21V8"></path><path d="M12 8 6 15h12z"></path><path d="M12 3 4 12h16z"></path>',
    shield: '<path d="M12 3 4 6v6c0 4.5 3.2 7.5 8 9 4.8-1.5 8-4.5 8-9V6z"></path><path d="m9 12 2 2 4-4"></path>',
    quest: '<circle cx="12" cy="12" r="9"></circle><polygon points="15.5 8.5 13.5 13.5 8.5 15.5 10.5 10.5 15.5 8.5"></polygon>',
    archive: '<rect x="3" y="4" width="18" height="5" rx="1"></rect><path d="M5 9v9a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V9"></path><path d="M10 13h4"></path>',
    flask: '<path d="M9 3h6"></path><path d="M10 3v6l-5 9a2 2 0 0 0 1.7 3h10.6a2 2 0 0 0 1.7-3l-5-9V3"></path><path d="M7.5 15h9"></path>',
    quiz: '<circle cx="12" cy="12" r="10"></circle><path d="M9.1 9a3 3 0 0 1 5.8 1c0 2-3 3-3 3"></path><path d="M12 17h.01"></path>'
  };

  function siteIcon(name) {
    return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'
      + (SITE_ICONS[name] || SITE_ICONS.file) + "</svg>";
  }

  function currentPageHref() {
    var file = window.location.pathname.split("/").pop();
    if (!file) {
      return "index.html";
    }
    return file.split("#")[0].split("?")[0] || "index.html";
  }

  var autoNav = doc.querySelector("[data-auto-nav]");
  if (autoNav) {
    var current = currentPageHref();
    var html = "";
    var lastGroup = "\0";
    SITE_PAGES.forEach(function (item) {
      if (item.group !== lastGroup) {
        if (item.group) {
          html += '<p class="nav-label">' + escapeHtml(item.group) + "</p>";
        }
        lastGroup = item.group;
      }
      var active = item.href === current;
      html += '<a class="nav-link' + (active ? " active" : "") + '" href="'
        + item.href + '"' + (active ? ' aria-current="page"' : "") + ">"
        + siteIcon(item.icon) + escapeHtml(item.label) + "</a>";
    });
    autoNav.innerHTML = html;
  }

  var autoFooter = doc.querySelector("[data-auto-footer-links]");
  if (autoFooter) {
    autoFooter.innerHTML = SITE_PAGES.map(function (item, index) {
      var short = item.label
        .replace("Le projet ", "")
        .replace("Les 43 fonctions", "Fonctions")
        .replace("Notions de C", "Notions C")
        .replace("Notions de Python", "Python")
        .replace("Module 00 · Growing Code", "Module 00")
        .replace("Module 01 · Garden Classes", "Module 01")
        .replace("Module 02 · Garden Guardian", "Module 02")
        .replace("Module 03 · Data Quest", "Module 03")
        .replace("Module 04 · Data Archivist", "Module 04")
        .replace("Module 05 bis · The Codex", "Module 05 bis");
      return (index ? " · " : "") + '<a href="' + item.href + '">'
        + escapeHtml(short) + "</a>";
    }).join("");
  }

  /* ---------- Bouton retour en haut ---------- */  var backToTop = doc.querySelector("[data-back-to-top]");
  if (backToTop) {
    backToTop.addEventListener("click", function (event) {
      event.preventDefault();
      var reduce = window.matchMedia
        && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
      if (reduce) {
        window.scrollTo(0, 0);
      } else if ("scrollBehavior" in doc.documentElement.style) {
        window.scrollTo({ top: 0, behavior: "smooth" });
      } else {
        window.scrollTo(0, 0);
      }
    });

    var ticking = false;
    function toggleBackToTop() {
      ticking = false;
      var visible = window.pageYOffset > 600;
      backToTop.classList.toggle("is-visible", visible);
      if (visible) {
        backToTop.removeAttribute("hidden");
      } else {
        backToTop.setAttribute("hidden", "");
      }
    }
    function requestBackToTop() {
      if (!ticking) {
        ticking = true;
        window.requestAnimationFrame(toggleBackToTop);
      }
    }
    window.addEventListener("scroll", requestBackToTop, { passive: true });
    toggleBackToTop();
  }
})();
