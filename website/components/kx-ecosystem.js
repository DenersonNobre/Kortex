class KxEcosystem extends HTMLElement {
  connectedCallback() {
    this.innerHTML = `
      <section id="ecosystem" class="section l-container">
        <h2 class="section__title" data-i18n="ecosystem.title">Ecosystem</h2>
        <div class="l-grid l-grid--3">
          <div class="o-card">
            <h3 class="o-card__title">kortex_state</h3>
            <p class="o-card__body" data-i18n="eco.state">Fine-grained signals, computed values, effects, async resources, and explicit KortexScope DI.</p>
          </div>
          <div class="o-card">
            <h3 class="o-card__title">kortex_core</h3>
            <p class="o-card__body" data-i18n="eco.core">Result, Failures, Mediator, UseCases, Money, Logger, Telemetry, and Sync/Auth ports.</p>
          </div>
          <div class="o-card">
            <h3 class="o-card__title">kortex_router</h3>
            <p class="o-card__body" data-i18n="eco.router">Typed modular routing with shell navigation and clean module contexts.</p>
          </div>
          <div class="o-card">
            <h3 class="o-card__title">kortex_forms &amp; kortex_widgets</h3>
            <p class="o-card__body" data-i18n="eco.forms">Reactive form fields, validators, and declarative UI building blocks.</p>
          </div>
          <div class="o-card">
            <h3 class="o-card__title">kortex_rest, sqlite &amp; persist</h3>
            <p class="o-card__body" data-i18n="eco.data">Resilient HTTP client with circuit breaker, SQLite provider, and persisted signals.</p>
          </div>
          <div class="o-card">
            <h3 class="o-card__title">kortex_cli, lint &amp; VS Code</h3>
            <p class="o-card__body" data-i18n="eco.tooling">Interactive wizard, doctor checks, 8 analyzer rules with quick fixes, and IDE snippets.</p>
          </div>
        </div>
      </section>
    `;
  }
}

customElements.define('kx-ecosystem', KxEcosystem);
