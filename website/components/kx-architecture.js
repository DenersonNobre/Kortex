class KxArchitecture extends HTMLElement {
  connectedCallback() {
    this.innerHTML = `
      <section id="architecture" class="section l-container">
        <h2 class="section__title" data-i18n="arch.title">Feature-First Architecture</h2>
        <div class="l-grid l-grid--2">
          <div class="o-card">
            <h3 class="o-card__title" data-i18n="arch.treeTitle">Predictable Module Structure</h3>
            <pre class="o-code"><code>lib/
├── app/
│   ├── app_module.dart
│   ├── app_router.dart
│   └── app_shell.dart
└── modules/
    └── orders/
        ├── orders_context.dart
        ├── domain/
        ├── data/
        └── features/
            └── checkout/</code></pre>
          </div>
          <div class="o-card">
            <h3 class="o-card__title" data-i18n="arch.whyTitle">Why Kortex?</h3>
            <ul class="o-list">
              <li data-i18n="arch.why1">Zero external dependencies in kortex_state</li>
              <li data-i18n="arch.why2">No global Service Locator or magic init</li>
              <li data-i18n="arch.why3">Pure Dart reactive layer (no BuildContext)</li>
              <li data-i18n="arch.why4">Typed Result &amp; Failures instead of silent exceptions</li>
              <li data-i18n="arch.why5">Auto-disposed scopes &amp; leak-checked tests</li>
            </ul>
          </div>
        </div>
      </section>
    `;
  }
}

customElements.define('kx-architecture', KxArchitecture);
