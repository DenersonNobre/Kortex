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
    'eco.state': 'Fine-grained signals, computed values, effects, async resources, and explicit KortexScope DI.',
    'eco.core': 'Result, Failures, Mediator, UseCases, Money, Logger, Telemetry, and Sync/Auth ports.',
    'eco.router': 'Typed modular routing with shell navigation and clean module contexts.',
    'eco.forms': 'Reactive form fields, validators, and declarative UI building blocks.',
    'eco.data': 'Resilient HTTP client with circuit breaker, SQLite provider, and persisted signals.',
    'eco.tooling': 'Interactive wizard, doctor checks, 8 analyzer rules with quick fixes, and IDE snippets.',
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
    'eco.state': 'Signals granulares, computed, effects, resources assíncronos e DI explícita via KortexScope.',
    'eco.core': 'Result, Failures, Mediator, UseCases, Money, Logger, Telemetria e portas de Sync/Auth.',
    'eco.router': 'Roteamento modular tipado com shell navigation e contextos de módulo limpos.',
    'eco.forms': 'Campos de formulário reativos, validadores e blocos declarativos de UI.',
    'eco.data': 'Cliente HTTP resiliente com circuit breaker, SQLite e signals persistidos.',
    'eco.tooling': 'Wizard interativo, kortex doctor, 8 regras de lint com quick fixes e snippets na IDE.',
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
