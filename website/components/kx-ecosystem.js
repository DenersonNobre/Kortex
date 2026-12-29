class KxEcosystem extends HTMLElement {
  connectedCallback() {
    const packages = [
      ['kortex', 'Umbrella package re-exporting all 12 runtime packages.'],
      ['kortex_state', 'Fine-grained signals, computed, effects, and KortexScope DI.'],
      ['kortex_core', 'Result, Failures, Mediator, UseCases, Money, and Logger.'],
      ['kortex_router', 'Typed modular routing with shell navigation.'],
      ['kortex_forms', 'Reactive form fields and composable validators.'],
      ['kortex_widgets', 'Declarative Kortex UI building blocks.'],
      ['kortex_rest', 'HTTP client with retry and circuit breaker.'],
      ['kortex_sqlite', 'Typed SQLite provider and migrations.'],
      ['kortex_persist', 'Persisted signals with pluggable storage.'],
      ['kortex_l10n', 'Lightweight localization helpers.'],
      ['kortex_br', 'Brazilian validators & formatters (CPF, CNPJ, CEP).'],
      ['kortex_firebase', 'Firebase Auth & Firestore adapters for Kortex.'],
      ['kortex_supabase', 'Supabase Auth & Data adapters for Kortex.'],
      ['kortex_cli', 'Interactive wizard, generators, and kortex doctor.'],
      ['kortex_lint', '8 analyzer rules + quick fixes for Kortex invariants.'],
    ];

    const cards = packages
      .map(
        ([name, desc]) => `
          <a class="o-card o-card--link" href="https://pub.dev/packages/${name}" target="_blank" rel="noopener">
            <h3 class="o-card__title">${name}</h3>
            <p class="o-card__body" data-i18n="eco.${name}">${desc}</p>
          </a>
        `,
      )
      .join('');

    this.innerHTML = `
      <section id="ecosystem" class="section l-container">
        <h2 class="section__title" data-i18n="ecosystem.title">Ecosystem</h2>
        <div class="l-grid l-grid--3">${cards}</div>
      </section>
    `;
  }
}

customElements.define('kx-ecosystem', KxEcosystem);
