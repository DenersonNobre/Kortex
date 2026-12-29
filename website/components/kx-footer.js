class KxFooter extends HTMLElement {
  connectedCallback() {
    this.innerHTML = `
      <footer class="footer l-container">
        <span class="footer__copy">MIT License • Kortex Ecosystem</span>
        <div class="footer__links">
          <a class="footer__link" href="https://pub.dev/packages/kortex" target="_blank" rel="noopener">pub.dev</a>
          <a class="footer__link" href="https://github.com/DenersonNobre/Kortex" target="_blank" rel="noopener">GitHub</a>
        </div>
      </footer>
    `;
  }
}

customElements.define('kx-footer', KxFooter);
