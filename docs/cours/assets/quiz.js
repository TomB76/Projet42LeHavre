/* Quiz du tronc commun — QCM 100 % local, compatible file://.
   Aucun fetch, aucun module : les questions sont dans ce fichier,
   le score est gardé en localStorage. ES5 volontaire (cohérence app.js). */
(function () {
  "use strict";

  var doc = document;

  /* q: énoncé · code: extrait optionnel · a: réponses · ok: index bonne réponse
     why: explication courte · link: fiche du cours */
  var QUESTIONS = [
    /* ---------- Libft ---------- */
    { cat: "libft", q: "Que renvoie ft_strlen(\"hello\") ?", a: ["4", "5", "6", "0"], ok: 1,
      why: "5 caractères avant le '\\0', qui n'est jamais compté.",
      link: "fonctions.html#ft_strlen" },
    { cat: "libft", q: "Pourquoi alloue-t-on len + 1 octets pour une chaîne ?", code: "char *s = malloc(len + 1);",
      a: ["Pour aligner sur 8 octets", "Pour le '\\0' final", "Pour le '\\n' final", "Par sécurité, sans raison"], ok: 1,
      why: "Toute chaîne C se termine par un octet '\\0' : il faut sa place.",
      link: "notions.html" },
    { cat: "libft", q: "Que se passe-t-il si malloc échoue et qu'on ne teste pas ?", a: ["Le programme ralentit", "Déréférencement de NULL : crash", "La mémoire se libère seule", "Rien, c'est sans danger"], ok: 1,
      why: "malloc renvoie NULL : l'utiliser sans test, c'est un crash (ou pire).",
      link: "notions.html" },
    { cat: "libft", q: "ft_memmove existe à côté de ft_memcpy. Pourquoi ?", a: ["Il est plus rapide", "Il gère les zones qui se chevauchent", "Il alloue la destination", "Il compte les octets"], ok: 1,
      why: "memcpy exige des zones non chevauchantes ; memmove copie via un tampon ou dans le bon sens.",
      link: "fonctions.html#ft_memmove" },
    { cat: "libft", q: "Que renvoie ft_strlcpy(dst, \"hello\", 3) ?", a: ["2", "3", "5", "0"], ok: 2,
      why: "strlcpy renvoie la longueur de la source (5), même tronquée : ça signale la troncation.",
      link: "fonctions.html#ft_strlcpy" },
    { cat: "libft", q: "ft_split(\"a b  c\", ' ') produit…", a: ["[\"a\", \"b\", \"\", \"c\"]", "[\"a\", \"b\", \"c\"]", "[\"a b  c\"]", "NULL"], ok: 1,
      why: "Les délimiteurs répétés sont fusionnés : pas de chaîne vide entre deux espaces.",
      link: "fonctions.html#ft_split" },
    { cat: "libft", q: "Dans t_list, à quoi sert le champ next ?", a: ["À compter les nœuds", "À chaîner le nœud suivant", "À stocker la taille", "À libérer le contenu"], ok: 1,
      why: "C'est une liste simplement chaînée : chaque nœud pointe vers le suivant (ou NULL).",
      link: "fonctions.html#ft_lstnew" },
    { cat: "libft", q: "ft_lstmap doit libérer quoi si une allocation échoue ?", a: ["Rien, l'appelant s'en charge", "La liste partiellement construite", "Seulement le dernier nœud", "La liste d'origine"], ok: 1,
      why: "Sinon la liste à moitié construite fuit : on la détruit avec del avant de renvoyer NULL.",
      link: "fonctions.html#ft_lstmap" },
    /* ---------- ft_printf ---------- */
    { cat: "printf", q: "Que renvoie ft_printf (comme printf) ?", a: ["Le nombre d'arguments", "Le nombre d'octets écrits", "Toujours 0", "La taille du format"], ok: 1,
      why: "Le contrat printf : compter exactement les octets produits sur fd 1.",
      link: "ft_printf.html" },
    { cat: "printf", q: "Quel couple va_start / va_end est correct ?", code: "va_list ap;\nva_start(ap, format);\n/* ... */\nva_end(ap);",
      a: ["va_start sans va_end suffit", "Les deux, toujours par paire", "va_end avant va_start", "Ni l'un ni l'autre"], ok: 1,
      why: "va_start et va_end vont toujours par paire, même sur les chemins d'erreur.",
      link: "ft_printf.html" },
    { cat: "printf", q: "ft_printf(\"%u\", -1) affiche…", a: ["-1", "4294967295", "(nil)", "Error"], ok: 1,
      why: "%u lit un unsigned int : -1 devient UINT_MAX (4294967295).",
      link: "ft_printf.html" },
    { cat: "printf", q: "ft_printf(\"%p\", NULL) affiche…", a: ["0x0", "(nil)", "", "NULL"], ok: 1,
      why: "Convention de cette implémentation : un pointeur NULL s'écrit (nil).",
      link: "ft_printf.html" },
    { cat: "printf", q: "Une conversion inconnue (%q) dans ce ft_printf…", a: ["est ignorée", "renvoie -1 et interrompt", "affiche %q", "crash"], ok: 1,
      why: "Le sujet impose -1 et l'arrêt du parcours sur conversion inconnue.",
      link: "ft_printf.html" },
    /* ---------- get_next_line ---------- */
    { cat: "gnl", q: "Que renvoie get_next_line à la fin du fichier ?", a: ["\"\"", "NULL", "\"\\n\"", "0"], ok: 1,
      why: "Plus rien à lire : NULL. La dernière ligne sans '\\n' a déjà été renvoyée avant.",
      link: "get_next_line.html" },
    { cat: "gnl", q: "À quoi sert le stash statique ?", a: ["À compter les lignes", "À garder les octets lus en trop", "À fermer le fd", "À choisir BUFFER_SIZE"], ok: 1,
      why: "Un read peut dépasser la fin de ligne : le surplus attend l'appel suivant.",
      link: "get_next_line.html" },
    { cat: "gnl", q: "Pourquoi allouer BUFFER_SIZE + 1 octets ?", a: ["Pour la rapidité", "Pour le '\\0' après read", "Pour le '\\n' final", "Pour le fd"], ok: 1,
      why: "read ne termine pas par '\\0' : on l'ajoute pour traiter le buffer comme une chaîne.",
      link: "get_next_line.html" },
    { cat: "gnl", q: "read renvoie moins que BUFFER_SIZE. Conclusion ?", a: ["C'est la fin du fichier", "C'est une erreur", "Lecture partielle valide, on continue", "Il faut relire aussitôt"], ok: 2,
      why: "Seuls 0 (fin) et -1 (erreur) concluent : une lecture courte est normale.",
      link: "get_next_line.html" },
    { cat: "gnl", q: "Qui libère chaque ligne renvoyée ?", a: ["get_next_line, en interne", "L'appelant", "Le système, à la fin", "Personne, c'est statique"], ok: 1,
      why: "La ligne est allouée pour l'appelant : à lui de la free après usage.",
      link: "get_next_line.html" },
    /* ---------- push_swap ---------- */
    { cat: "pushswap", q: "./push_swap 2 1 3 affiche…", a: ["sa", "ra", "pb", "rien"], ok: 0,
      why: "Échanger les deux premiers suffit : 1 opération, pile triée.",
      link: "push_swap.html" },
    { cat: "pushswap", q: "Que fait pb ?", a: ["Sommet de b vers a", "Sommet de a vers b", "Échange les sommets", "Tourne a"], ok: 1,
      why: "pb pousse le sommet de a sur b ; pa fait l'inverse.",
      link: "push_swap.html#pb" },
    { cat: "pushswap", q: "ra sur [1, 2, 3] donne…", a: ["[3, 1, 2]", "[2, 3, 1]", "[2, 1, 3]", "[1, 2, 3]"], ok: 1,
      why: "Rotation vers le haut : le premier devient dernier.",
      link: "push_swap.html#ra" },
    { cat: "pushswap", q: "rra sur [1, 2, 3] donne…", a: ["[3, 1, 2]", "[2, 3, 1]", "[2, 1, 3]", "[1, 2, 3]"], ok: 0,
      why: "Rotation inverse : le dernier devient premier.",
      link: "push_swap.html#rra" },
    { cat: "pushswap", q: "Le disorder d'une pile triée vaut…", a: ["1", "0.5", "0", "-1"], ok: 2,
      why: "Zéro inversion sur le total des paires : 0. Triée à l'envers : 1.",
      link: "push_swap.html" },
    { cat: "pushswap", q: "Disorder 0.1 → stratégie adaptative choisit…", a: ["simple", "medium", "complex", "aucune"], ok: 0,
      why: "d < 0.2 : simple. Entre 0.2 et 0.5 : medium. Au-delà : complex.",
      link: "push_swap.html" },
    { cat: "pushswap", q: "Le radix de cette implémentation trie sur…", a: ["Les valeurs brutes", "Les rangs index 0..n-1", "Les adresses", "Les compteurs"], ok: 1,
      why: "Les rangs rendent le tri par bits correct même avec des négatifs.",
      link: "push_swap.html" },
    { cat: "pushswap", q: "Entrée invalide (doublon, hors INT, \"abc\") : le programme…", code: "./push_swap 1 2 2",
      a: ["Trie quand même", "Affiche Error sur stderr, sortie 1", "Affiche Error sur stdout", "Crash"], ok: 1,
      why: "Error\\n sur stderr, rien sur stdout, code de sortie 1.",
      link: "push_swap.html" },
    /* ---------- Python ---------- */
    { cat: "python", q: "Que renvoie input(\"Age: \") ?", a: ["Un int", "Une str", "Un float", "None"], ok: 1,
      why: "input lit toujours une chaîne : convertir avec int() avant de calculer.",
      link: "python.html#4-entrees-et-conversions" },
    { cat: "python", q: "Que vaut 25 / 2 en Python 3 ?", a: ["12 (int)", "12.5 (float)", "\"12.5\" (str)", "Une erreur"], ok: 1,
      why: "L'opérateur / renvoie toujours un float ; // donne la division entière.",
      link: "python.html#2-variables-et-types" },
    { cat: "python", q: "À quoi sert __init__ dans une classe ?", a: ["À importer le module", "À initialiser l'instance", "À détruire l'objet", "À déclarer une constante"], ok: 1,
      why: "__init__ est le constructeur appelé par Plant(...) pour poser les attributs.",
      link: "python_module_01.html#plant" },
    { cat: "python", q: "Que fait super().__init__(...) dans Flower(Plant) ?", a: ["Crée une copie de l'objet", "Appelle le constructeur du parent", "Supprime le parent", "Rend l'attribut privé"], ok: 1,
      why: "super() réutilise l'initialisation de Plant avant d'ajouter les attributs de Flower.",
      link: "python_module_01.html#flower" },
    { cat: "python", q: "Une méthode décorée @staticmethod…", a: ["reçoit self", "reçoit cls", "ne reçoit ni self ni cls", "ne peut pas renvoyer de valeur"], ok: 2,
      why: "@staticmethod est une fonction rangée dans la classe : aucun argument implicite.",
      link: "python_module_01.html#is_older_than_a_year" },
    { cat: "python", q: "self._height est…", a: ["vraiment privé", "une convention d'attribut interne", "une variable globale", "une constante de classe"], ok: 1,
      why: "Le underscore est une convention : Python laisse l'accès possible.",
      link: "python_module_01.html#4-encapsulation-et-validation" },
    { cat: "python", q: "Que fait f\"{height:.1f}cm\" ?", a: ["Formate height avec 1 décimale", "Tronque la chaîne", "Convertit height en int", "Ajoute 1 à height"], ok: 0,
      why: "Le format .1f affiche un float arrondi à une décimale, sans modifier la valeur.",
      link: "python.html#3-chaines-et-f-strings" },
    { cat: "python", q: "Une récursion sans cas de base provoque…", a: ["None", "RecursionError", "une boucle silencieuse", "une erreur de syntaxe"], ok: 1,
      why: "Les appels s'empilent jusqu'à la limite de récursion de Python.",
      link: "python_module_00.html#ft_count_harvest_recursive" },
    { cat: "python", q: "Que fait le bloc finally dans un try/except ?", a: ["Il s'exécute uniquement sans erreur", "Il s'exécute toujours, même après return ou erreur", "Il relance l'exception", "Il remplace except"], ok: 1,
      why: "finally garantit le nettoyage : il s'exécute quel que soit le chemin pris par le try.",
      link: "python_module_02.html#5-le-bloc-finally" },
    { cat: "python", q: "Si PlantError hérite de GardenError, que capture except GardenError ?", a: ["Seulement GardenError", "PlantError et ses sous-classes aussi", "Rien du tout", "Uniquement ValueError"], ok: 1,
      why: "Une clause except sur un parent capture aussi toutes ses sous-classes.",
      link: "python_module_02.html#4-erreurs-personnalisees" },
    { cat: "python", q: "Que contient sys.argv[0] ?", a: ["Le premier argument utilisateur", "Le nom ou chemin du script", "Le nombre d'arguments", "Toujours une chaîne vide"], ok: 1,
      why: "sys.argv[0] est le script ; les arguments utilisateur commencent à sys.argv[1].",
      link: "python_module_03.html#2-lancer-un-script-avec-arguments" },
    { cat: "python", q: "Que fait yield dans une fonction ?", a: ["Elle renvoie une seule valeur", "Elle devient un générateur paresseux", "Elle lève une exception", "Elle arrête le programme"], ok: 1,
      why: "yield produit les valeurs une par une et suspend la fonction jusqu'au next() suivant.",
      link: "python_module_03.html#5-generateurs-et-comprehensions" },
    { cat: "python", q: "Quelle exception faut-il capturer quand open() échoue sur un fichier absent ?", a: ["ValueError", "OSError", "KeyError", "TypeError"], ok: 1,
      why: "open lève une OSError — dont FileNotFoundError et PermissionError — pour les erreurs de fichier.",
      link: "python_module_04.html#2-lire-et-fermer-un-fichier" },
    { cat: "python", q: "Que fait with open(...) as f: à la fin du bloc ?", a: ["Il supprime le fichier", "Il ferme le fichier même en cas d'erreur", "Il vide le fichier", "Rien, il faut appeler close()"], ok: 1,
      why: "Le gestionnaire de contexte ferme le fichier automatiquement, y compris si une exception traverse le bloc.",
      link: "python_module_04.html#5-api-securisee-et-with" },
    { cat: "python", q: "Où ex2 écrit-il ses messages d'erreur ?", a: ["Sur stdout", "Sur stderr", "Dans un fichier log", "Dans le fichier .env"], ok: 1,
      why: "sys.stderr sépare les erreurs de la sortie normale : le programme y écrit ses messages [STDERR].",
      link: "python_module_04.html#4-flux-standard-stdin-stdout-stderr" },
    { cat: "python", q: "Comment détecter qu'un programme tourne dans un environnement virtuel ?", a: ["os.name == 'venv'", "sys.prefix != sys.base_prefix", "sys.argv[0] contient venv", "site.getsitepackages() renvoie None"], ok: 1,
      why: "Dans un venv, sys.prefix pointe vers l'environnement et sys.base_prefix vers l'installation d'origine.",
      link: "python_module_05_bis.html#2-environnements-virtuels-et-dependances" },
    { cat: "python", q: "Que fait load_dotenv(..., override=False) ?", a: ["Il écrase les variables d'environnement", "Il charge .env sans écraser les variables déjà définies", "Il supprime .env", "Il crée un venv"], ok: 1,
      why: "override=False laisse les variables de l'environnement gagner sur le fichier .env.",
      link: "python_module_05_bis.html#3-configuration-et-secrets-avec-env" },
    { cat: "python", q: "Que provoque l'import mutuel de dark_spellbook et dark_validator au niveau module ?", a: ["Une boucle infinie", "Un ImportError de circular import", "Un AttributeError", "Une SyntaxError"], ok: 1,
      why: "Chaque module attend l'autre avant d'être initialisé : Python lève ImportError (partially initialized module).",
      link: "python_module_05_bis.html#6-eviter-l-explosion-imports-circulaires" }
  ];

  var CATS = {
    libft: { label: "Libft", count: 8 },
    printf: { label: "ft_printf", count: 5 },
    gnl: { label: "get_next_line", count: 5 },
    pushswap: { label: "push_swap", count: 8 },
    python: { label: "Python", count: 18 },
    mix: { label: "Tout mélangé", count: 8 }
  };

  var setup = doc.querySelector("[data-quiz-setup]");
  var run = doc.querySelector("[data-quiz-run]");
  var end = doc.querySelector("[data-quiz-end]");
  if (!setup || !run || !end) {
    return;
  }

  var catButtons = Array.prototype.slice.call(doc.querySelectorAll("[data-quiz-cat]"));
  var startBtn = doc.querySelector("[data-quiz-start]");
  var quitBtns = Array.prototype.slice.call(doc.querySelectorAll("[data-quiz-quit]"));
  var retryBtn = doc.querySelector("[data-quiz-retry]");
  var nextBtn = doc.querySelector("[data-quiz-next]");
  var countEl = doc.querySelector("[data-quiz-count]");
  var bestEl = doc.querySelector("[data-quiz-best]");
  var progressEl = doc.querySelector("[data-quiz-progress]");
  var posEl = doc.querySelector("[data-quiz-pos]");
  var qEl = doc.querySelector("[data-quiz-question]");
  var codeEl = doc.querySelector("[data-quiz-code]");
  var codeText = doc.querySelector("[data-quiz-code-text]");
  var answersEl = doc.querySelector("[data-quiz-answers]");
  var feedbackEl = doc.querySelector("[data-quiz-feedback]");
  var linksEl = doc.querySelector("[data-quiz-links]");
  var scoreEl = doc.querySelector("[data-quiz-score]");
  var detailEl = doc.querySelector("[data-quiz-detail]");
  var recordEl = doc.querySelector("[data-quiz-record]");

  var currentCat = "libft";
  var queue = [];
  var index = 0;
  var score = 0;
  var answered = false;

  function storeKey(cat) {
    return "quiz-best-" + cat;
  }

  function getBest(cat) {
    try {
      var raw = window.localStorage.getItem(storeKey(cat));
      var n = parseInt(raw, 10);
      return isNaN(n) ? null : n;
    } catch (e) {
      return null;
    }
  }

  function setBest(cat, value) {
    try {
      window.localStorage.setItem(storeKey(cat), String(value));
    } catch (e) {}
  }

  function shuffle(list) {
    var i, j, tmp;
    for (i = list.length - 1; i > 0; i--) {
      j = Math.floor(Math.random() * (i + 1));
      tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
    return list;
  }

  function pickQuestions(cat) {
    var pool;
    if (cat === "mix") {
      pool = shuffle(QUESTIONS.slice());
      return pool.slice(0, CATS.mix.count);
    }
    pool = QUESTIONS.filter(function (item) {
      return item.cat === cat;
    });
    return shuffle(pool.slice());
  }

  function refreshSetupMeta() {
    var best = getBest(currentCat);
    var total = CATS[currentCat].count;
    if (countEl) {
      countEl.textContent = CATS[currentCat].label + " · " + total + " questions";
    }
    if (bestEl) {
      bestEl.textContent = best === null
        ? "Meilleur score : —"
        : "Meilleur score : " + best + "/" + total;
    }
  }

  function showSetup() {
    setup.hidden = false;
    run.hidden = true;
    end.hidden = true;
    refreshSetupMeta();
  }

  function showQuestion() {
    var item = queue[index];
    answered = false;
    if (progressEl) {
      progressEl.style.width = (index / queue.length * 100) + "%";
    }
    if (posEl) {
      posEl.textContent = "Question " + (index + 1) + " / " + queue.length;
    }
    qEl.textContent = item.q;
    if (item.code && codeEl && codeText) {
      codeText.textContent = item.code;
      codeEl.hidden = false;
    } else if (codeEl) {
      codeEl.hidden = true;
    }
    answersEl.innerHTML = "";
    item.a.forEach(function (text, i) {
      var btn = doc.createElement("button");
      btn.type = "button";
      btn.className = "quiz-answer";
      btn.textContent = text;
      btn.setAttribute("data-quiz-i", String(i));
      btn.addEventListener("click", function () {
        answer(i);
      });
      answersEl.appendChild(btn);
    });
    if (feedbackEl) {
      feedbackEl.hidden = true;
      feedbackEl.textContent = "";
      feedbackEl.className = "quiz-feedback";
    }
    if (linksEl) {
      linksEl.hidden = true;
      linksEl.innerHTML = "";
    }
    if (nextBtn) {
      nextBtn.hidden = true;
    }
  }

  function answer(i) {
    if (answered) {
      return;
    }
    answered = true;
    var item = queue[index];
    var good = i === item.ok;
    if (good) {
      score++;
    }
    var buttons = answersEl.querySelectorAll(".quiz-answer");
    Array.prototype.forEach.call(buttons, function (btn) {
      var bi = parseInt(btn.getAttribute("data-quiz-i"), 10);
      btn.disabled = true;
      if (bi === item.ok) {
        btn.classList.add("is-good");
      } else if (bi === i) {
        btn.classList.add("is-bad");
      }
    });
    if (feedbackEl) {
      feedbackEl.hidden = false;
      feedbackEl.className = "quiz-feedback " + (good ? "is-good" : "is-bad");
      feedbackEl.textContent = (good ? "Bonne réponse. " : "Raté. ") + item.why;
    }
    if (linksEl) {
      linksEl.hidden = false;
      linksEl.innerHTML = 'Voir la fiche : <a href="' + item.link + '">'
        + item.link.replace(".html#", " · ").replace(".html", "") + "</a>";
    }
    if (nextBtn) {
      nextBtn.hidden = false;
      nextBtn.textContent = index + 1 < queue.length ? "Question suivante" : "Voir mon score";
    }
    if (progressEl) {
      progressEl.style.width = ((index + 1) / queue.length * 100) + "%";
    }
  }

  function showEnd() {
    run.hidden = true;
    end.hidden = false;
    var total = queue.length;
    if (scoreEl) {
      scoreEl.textContent = "Score : " + score + " / " + total;
    }
    if (detailEl) {
      detailEl.textContent = score === total
        ? "Sans faute. Tu peux défendre le projet."
        : score >= Math.ceil(total * 0.7)
          ? "Solide. Relis les fiches des questions ratées."
          : "Reprends les fiches du cours, puis retente le quiz.";
    }
    var prev = getBest(currentCat);
    if (recordEl) {
      if (prev === null || score > prev) {
        setBest(currentCat, score);
        recordEl.textContent = "Nouveau record pour " + CATS[currentCat].label + " !";
      } else {
        recordEl.textContent = "Record : " + prev + " / " + total + " pour " + CATS[currentCat].label + ".";
      }
    }
    refreshSetupMeta();
  }

  function start() {
    queue = pickQuestions(currentCat);
    index = 0;
    score = 0;
    setup.hidden = true;
    end.hidden = true;
    run.hidden = false;
    showQuestion();
  }

  catButtons.forEach(function (btn) {
    btn.addEventListener("click", function () {
      var cat = btn.getAttribute("data-quiz-cat");
      if (!cat || !CATS[cat]) {
        return;
      }
      currentCat = cat;
      catButtons.forEach(function (other) {
        var same = other.getAttribute("data-quiz-cat") === cat
          && (other.classList.contains("quiz-cat") || other.tagName === "A");
        other.classList.toggle("is-selected", other === btn
          || (same && other.classList.contains("quiz-cat")));
      });
      Array.prototype.forEach.call(
        doc.querySelectorAll(".quiz-cat"),
        function (chip) {
          chip.classList.toggle("is-selected", chip.getAttribute("data-quiz-cat") === cat);
        }
      );
      refreshSetupMeta();
    });
  });

  if (startBtn) {
    startBtn.addEventListener("click", start);
  }
  if (retryBtn) {
    retryBtn.addEventListener("click", start);
  }
  if (nextBtn) {
    nextBtn.addEventListener("click", function () {
      if (index + 1 < queue.length) {
        index++;
        showQuestion();
      } else {
        showEnd();
      }
    });
  }
  quitBtns.forEach(function (btn) {
    btn.addEventListener("click", showSetup);
  });

  refreshSetupMeta();
})();
