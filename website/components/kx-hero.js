class KxHero extends HTMLElement {
  connectedCallback() {
    this.innerHTML = `
      <section class="hero l-container">
        <img class="hero__logo" src="assets/kortex_logo.png" alt="Kortex" />
        <div class="o-pill hero__pill" data-i18n="hero.pill">Flutter • Feature-First • Zero Magic</div>
        <h1 class="hero__title" data-i18n="hero.title">Reactive state &amp; clean architecture for Flutter, without the boilerplate.</h1>
        <p class="hero__subtitle" data-i18n="hero.subtitle">
          Explicit scoping, fine-grained signals, modular routing, CLI scaffolding, static lint rules, and VS Code tooling — built as one cohesive ecosystem.
        </p>
        <div class="hero__cta">
          <a class="o-btn o-btn--primary" href="#quickstart" data-i18n="hero.ctaPrimary">Get Started</a>
          <a class="o-btn o-btn--secondary" href="https://github.com/DenersonNobre/Kortex" target="_blank" rel="noopener" data-i18n="hero.ctaSecondary">View on GitHub</a>
        </div>
      </section>
    `;
  }
}

customElements.define('kx-hero', KxHero);
