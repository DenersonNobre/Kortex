class KxNavbar extends HTMLElement {
  connectedCallback() {
    this.innerHTML = `
      <header class="navbar">
        <div class="l-container navbar__inner">
          <a href="#" class="brand">
            <img class="brand__logo" src="assets/kortex_logo.png" alt="Kortex logo" />
            <span class="brand__name">Kortex</span>
          </a>
          <nav class="navbar__links">
            <a class="navbar__link" href="#quickstart" data-i18n="nav.quickstart">Quick Start</a>
            <a class="navbar__link" href="#ecosystem" data-i18n="nav.ecosystem">Ecosystem</a>
            <a class="navbar__link" href="#examples" data-i18n="nav.examples">Examples</a>
            <a class="navbar__link" href="https://pub.dev/packages/kortex" target="_blank" rel="noopener">pub.dev</a>
            <a class="navbar__link" href="https://github.com/DenersonNobre/Kortex" target="_blank" rel="noopener">GitHub</a>
          </nav>
          <div class="navbar__actions">
            <button id="lang-toggle" class="o-btn o-btn--sm o-btn--ghost" type="button" aria-label="Toggle language">PT-BR</button>
            <button id="theme-toggle" class="o-btn o-btn--sm o-btn--ghost" type="button" aria-label="Toggle theme">☀️</button>
          </div>
        </div>
      </header>
    `;
  }
}

customElements.define('kx-navbar', KxNavbar);
