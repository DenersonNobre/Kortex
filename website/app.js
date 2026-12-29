const translations = {
  en: {
    'nav.quickstart': 'Quick Start',
    'nav.ecosystem': 'Ecosystem',
    'nav.examples': 'Examples',
    'hero.pill': 'Flutter • Feature-First • Zero Magic',
    'hero.title': 'Reactive state & clean architecture for Flutter, without the boilerplate.',
    'hero.subtitle': 'Explicit scoping, fine-grained signals, modular routing, CLI scaffolding, static lint rules, and VS Code tooling — built as one cohesive ecosystem.',
    'hero.ctaPrimary': 'Get Started',
    'hero.ctaSecondary': 'View on GitHub',
    'quickstart.title': 'Quick Start',
    'quickstart.cliTitle': '1. Scaffold with Kortex CLI',
    'quickstart.pkgTitle': '2. Or add the umbrella package',
    'quickstart.pkgNote': 'Includes all 12 runtime packages + recommended lint rules.',
    'ecosystem.title': 'Ecosystem',
    'eco.kortex': 'Umbrella package re-exporting all 12 runtime packages.',
    'eco.kortex_state': 'Fine-grained signals, computed, effects, and KortexScope DI.',
    'eco.kortex_core': 'Result, Failures, Mediator, UseCases, Money, and Logger.',
    'eco.kortex_router': 'Typed modular routing with shell navigation.',
    'eco.kortex_forms': 'Reactive form fields and composable validators.',
    'eco.kortex_widgets': 'Declarative Kortex UI building blocks.',
    'eco.kortex_rest': 'HTTP client with retry and circuit breaker.',
    'eco.kortex_sqlite': 'Typed SQLite provider and migrations.',
    'eco.kortex_persist': 'Persisted signals with pluggable storage.',
    'eco.kortex_l10n': 'Lightweight localization helpers.',
    'eco.kortex_br': 'Brazilian validators & formatters (CPF, CNPJ, CEP).',
    'eco.kortex_firebase': 'Firebase Auth & Firestore adapters for Kortex.',
    'eco.kortex_supabase': 'Supabase Auth & Data adapters for Kortex.',
    'eco.kortex_cli': 'Interactive wizard, generators, and kortex doctor.',
    'eco.kortex_lint': '8 analyzer rules + quick fixes for Kortex invariants.',
    'arch.title': 'Feature-First Architecture',
    'arch.treeTitle': 'Predictable Module Structure',
    'arch.whyTitle': 'Why Kortex?',
    'arch.why1': 'Zero external dependencies in kortex_state',
    'arch.why2': 'No global Service Locator or magic init',
    'arch.why3': 'Pure Dart reactive layer (no BuildContext)',
    'arch.why4': 'Typed Result & Failures instead of silent exceptions',
    'arch.why5': 'Auto-disposed scopes & leak-checked tests',
    'examples.title': 'Code in Action',
  },
  pt: {
    'nav.quickstart': 'Início Rápido',
    'nav.ecosystem': 'Ecossistema',
    'nav.examples': 'Exemplos',
    'hero.pill': 'Flutter • Feature-First • Zero Mágica',
    'hero.title': 'Estado reativo e arquitetura limpa para Flutter, sem boilerplate.',
    'hero.subtitle': 'Escopo explícito, signals granulares, roteamento modular, CLI geradora, regras de lint e extensão VS Code — tudo em um ecossistema coeso.',
    'hero.ctaPrimary': 'Começar Agora',
    'hero.ctaSecondary': 'Ver no GitHub',
    'quickstart.title': 'Início Rápido',
    'quickstart.cliTitle': '1. Gere o projeto com a Kortex CLI',
    'quickstart.pkgTitle': '2. Ou adicione o pacote guarda-chuva',
    'quickstart.pkgNote': 'Inclui os 12 pacotes runtime + regras de lint recomendadas.',
    'ecosystem.title': 'Ecossistema',
    'eco.kortex': 'Pacote guarda-chuva que reexporta os 12 pacotes runtime.',
    'eco.kortex_state': 'Signals granulares, computed, effects e DI via KortexScope.',
    'eco.kortex_core': 'Result, Failures, Mediator, UseCases, Money e Logger.',
    'eco.kortex_router': 'Roteamento modular tipado com shell navigation.',
    'eco.kortex_forms': 'Campos de formulário reativos e validadores.',
    'eco.kortex_widgets': 'Blocos declarativos de UI para o Kortex.',
    'eco.kortex_rest': 'Cliente HTTP com retry e circuit breaker.',
    'eco.kortex_sqlite': 'Provider SQLite tipado com migrações.',
    'eco.kortex_persist': 'Signals persistidos com storage plugável.',
    'eco.kortex_l10n': 'Helpers leves de localização.',
    'eco.kortex_br': 'Validadores e formatadores BR (CPF, CNPJ, CEP).',
    'eco.kortex_firebase': 'Adaptadores Firebase Auth & Firestore para Kortex.',
    'eco.kortex_supabase': 'Adaptadores Supabase Auth & Data para Kortex.',
    'eco.kortex_cli': 'Wizard interativo, geradores e kortex doctor.',
    'eco.kortex_lint': '8 regras de análise + quick fixes para o Kortex.',
    'arch.title': 'Arquitetura Feature-First',
    'arch.treeTitle': 'Estrutura Previsível por Módulo',
    'arch.whyTitle': 'Por que Kortex?',
    'arch.why1': 'Zero dependências externas no kortex_state',
    'arch.why2': 'Sem Service Locator global ou init mágico',
    'arch.why3': 'Camada reativa em Dart puro (sem BuildContext)',
    'arch.why4': 'Result e Failures tipados no lugar de exceções soltas',
    'arch.why5': 'Escopos com dispose automático e testes sem memory leak',
    'examples.title': 'Código na Prática',
  },
};

const html = document.documentElement;
const themeBtn = document.getElementById('theme-toggle');
const langBtn = document.getElementById('lang-toggle');

function applyTheme(theme) {
  html.setAttribute('data-theme', theme);
  localStorage.setItem('kortex-theme', theme);
  themeBtn.textContent = theme === 'dark' ? '☀️' : '🌙';
}

function applyLang(lang) {
  html.setAttribute('lang', lang === 'pt' ? 'pt-BR' : 'en');
  localStorage.setItem('kortex-lang', lang);
  langBtn.textContent = lang === 'pt' ? 'EN' : 'PT-BR';
  document.querySelectorAll('[data-i18n]').forEach((el) => {
    const key = el.getAttribute('data-i18n');
    if (translations[lang]?.[key]) {
      el.textContent = translations[lang][key];
    }
  });
}

const savedTheme =
  localStorage.getItem('kortex-theme') ||
  (window.matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark');
applyTheme(savedTheme);

const savedLang = localStorage.getItem('kortex-lang') || 'en';
applyLang(savedLang);

themeBtn.addEventListener('click', () => {
  applyTheme(html.getAttribute('data-theme') === 'dark' ? 'light' : 'dark');
});

langBtn.addEventListener('click', () => {
  applyLang(localStorage.getItem('kortex-lang') === 'pt' ? 'en' : 'pt');
});

document.querySelectorAll('.tabs__item').forEach((tab) => {
  tab.addEventListener('click', () => {
    const target = tab.getAttribute('data-tab');
    document
      .querySelectorAll('.tabs__item')
      .forEach((t) => t.classList.remove('tabs__item--active'));
    document
      .querySelectorAll('.code-panel__pane')
      .forEach((p) => p.classList.remove('code-panel__pane--active'));
    tab.classList.add('tabs__item--active');
    document
      .getElementById(`code-${target}`)
      ?.classList.add('code-panel__pane--active');
  });
});
