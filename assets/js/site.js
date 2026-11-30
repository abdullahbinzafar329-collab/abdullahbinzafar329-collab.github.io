(() => {
  "use strict";

  const doc = document;
  const header = doc.querySelector("[data-header]");
  const nav = doc.getElementById("site-nav");
  const navToggle = doc.querySelector("[data-nav-toggle]");
  const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* Header elevation */
  const onScroll = () => {
    if (!header) return;
    header.classList.toggle("is-scrolled", window.scrollY > 12);
  };
  onScroll();
  window.addEventListener("scroll", onScroll, { passive: true });

  /* Mobile navigation */
  const closeNav = () => {
    if (!header || !navToggle) return;
    header.classList.remove("is-open");
    navToggle.setAttribute("aria-expanded", "false");
    doc.body.style.removeProperty("overflow");
  };

  if (navToggle && header) {
    navToggle.addEventListener("click", () => {
      const open = header.classList.toggle("is-open");
      navToggle.setAttribute("aria-expanded", open ? "true" : "false");
      doc.body.style.overflow = open ? "hidden" : "";
    });
    doc.addEventListener("keydown", (event) => {
      if (event.key === "Escape") closeNav();
    });
    doc.addEventListener("click", (event) => {
      if (!header.contains(event.target)) closeNav();
    });
    window.addEventListener("resize", () => {
      if (window.innerWidth > 900) closeNav();
    });
  }
  if (nav) {
    nav.querySelectorAll("a").forEach((link) => link.addEventListener("click", closeNav));
  }

  /* Entrance reveals */
  const revealItems = doc.querySelectorAll(".reveal");
  if (reduced || !("IntersectionObserver" in window)) {
    revealItems.forEach((item) => item.classList.add("is-in"));
  } else {
    const observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (!entry.isIntersecting) return;
          entry.target.classList.add("is-in");
          observer.unobserve(entry.target);
        });
      },
      { rootMargin: "0px 0px -8% 0px", threshold: 0.08 }
    );
    revealItems.forEach((item) => observer.observe(item));
  }

  /* Remember a language choice without forcing a redirect */
  const LANG_KEY = "biyas-language";
  const isHome = doc.body.dataset.page === "home";
  const pageLang = doc.documentElement.lang;
  doc.querySelectorAll("[data-lang-link]").forEach((link) => {
    link.addEventListener("click", () => {
      try {
        localStorage.setItem(LANG_KEY, link.getAttribute("hreflang") || "");
      } catch (_) {
        /* storage can be blocked; the site still works */
      }
    });
  });

  if (isHome && pageLang === "en") {
    let saved = "";
    try {
      saved = localStorage.getItem(LANG_KEY) || "";
    } catch (_) {
      saved = "";
    }
    const banner = doc.querySelector("[data-lang-return]");
    if (saved === "ur" && banner) {
      banner.hidden = false;
      banner.classList.add("is-visible");
      const dismiss = banner.querySelector("button");
      if (dismiss) {
        dismiss.addEventListener("click", () => {
          banner.classList.remove("is-visible");
          banner.hidden = true;
        });
      }
    }
  }

  /* External links: never pass a window reference */
  doc.querySelectorAll('a[target="_blank"]').forEach((link) => {
    link.setAttribute("rel", "noopener noreferrer");
  });
})();
