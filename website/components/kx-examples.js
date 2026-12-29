class KxExamples extends HTMLElement {
  connectedCallback() {
    this.innerHTML = `
      <section id="examples" class="section l-container">
        <h2 class="section__title" data-i18n="examples.title">Code in Action</h2>
        <div class="tabs">
          <button class="tabs__item tabs__item--active" data-tab="signals" type="button">Signals</button>
          <button class="tabs__item" data-tab="page" type="button">IKortexPage</button>
          <button class="tabs__item" data-tab="module" type="button">AppModule</button>
        </div>
        <div class="o-card code-panel">
          <pre id="code-signals" class="o-code code-panel__pane code-panel__pane--active"><code>final count = KortexSignal&lt;int&gt;(0);
final doubled = KortexComputed(() =&gt; count.value * 2);

count.value++;
print(doubled.value); // 2</code></pre>
          <pre id="code-page" class="o-code code-panel__pane"><code>class OrdersPage extends IKortexPage&lt;OrdersController&gt; {
  const OrdersPage({super.key});

  @override
  Widget buildPage(BuildContext context, OrdersController controller) {
    return KortexBuilder(
      builder: (_) =&gt; Text('Total: \${controller.total.value}'),
    );
  }
}</code></pre>
          <pre id="code-module" class="o-code code-panel__pane"><code>class AppModule extends KortexModule {
  @override
  List&lt;KortexProvider&gt; get providers =&gt; [
    KortexProvider((_) =&gt; AppController()),
  ];
}</code></pre>
        </div>
      </section>
    `;
  }
}

customElements.define('kx-examples', KxExamples);
