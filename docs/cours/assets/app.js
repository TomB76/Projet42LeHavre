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

  function languageLabel(code) {
    var className = code ? code.className : "";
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
    if (pre.closest(".code-block") || pre.hasAttribute("data-static")) {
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
      message.textContent = "Aucune fonction ne correspond à cette recherche.";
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
})();
