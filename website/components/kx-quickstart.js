class KxQuickstart extends HTMLElement {
  connectedCallback() {
    this.innerHTML = `
      <section id="quickstart" class="section l-container">
        <h2 class="section__title" data-i18n="quickstart.title">Quick Start</h2>
        <div class="l-grid l-grid--2">
          <div class="o-card">
            <h3 class="o-card__title" data-i18n="quickstart.cliTitle">1. Scaffold with Kortex CLI</h3>
            <pre class="o-code"><code>dart pub global activate kortex_cli
kortex create my_app
cd my_app
kortex module orders</code></pre>
          </div>
          <div class="o-card">
            <h3 class="o-card__title" data-i18n="quickstart.pkgTitle">2. Or add the umbrella package</h3>
            <pre class="o-code"><code>flutter pub add kortex
flutter pub add --dev kortex_lint</code></pre>
            <p class="o-card__note" data-i18n="quickstart.pkgNote">Includes all 12 runtime packages + recommended lint rules.</p>
          </div>
        </div>
      </section>
    `;
  }
}

customElements.define('kx-quickstart', KxQuickstart);
