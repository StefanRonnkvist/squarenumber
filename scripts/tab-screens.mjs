// Waits for the Flutter app to finish booting (past the splash screen),
// then exercises the tabs at each layout and screenshots the result.
export default async function run(page, ui) {
  const results = [];

  async function waitForApp() {
    // The splash shows "Loading..."; the real UI paints a Material Scaffold
    // with canvaskit and replaces the splash. Wait for canvas + non-splash.
    for (let i = 0; i < 90; i++) {
      await page.waitForTimeout(1000);
      const state = await page.evaluate(() => {
        const text = document.body.innerText || '';
        return {
          hasCanvas: !!document.querySelector('canvas, flt-scene-host'),
          stillLoading: text.includes('Loading'),
        };
      });
      if (state.hasCanvas && !state.stillLoading && i > 3) return true;
    }
    return false;
  }

  async function enableSemantics() {
    await page.evaluate(() => {
      const placeholder = document.querySelector('flt-semantics-placeholder');
      if (placeholder) placeholder.click();
    });
    await page.waitForTimeout(2000);
  }

  async function readLabels() {
    return page.evaluate(() =>
      Array.from(
        document.querySelectorAll('flt-semantics[aria-label], [role=tab], [role=button]')
      )
        .map((e) => (e.getAttribute('aria-label') || e.textContent || '').trim())
        .filter(Boolean)
    );
  }

  const sizes = [
    { name: 'phone', width: 400, height: 800 },
    { name: 'tablet', width: 900, height: 800 },
    { name: 'desktop', width: 1440, height: 900 },
  ];

  for (const size of sizes) {
    await page.setViewportSize({ width: size.width, height: size.height });
    await page.goto('http://localhost:8099/', { waitUntil: 'load', timeout: 120000 });
    const ready = await waitForApp();
    await enableSemantics();

    const entry = { layout: size.name, ready, labels: await readLabels() };
    await page.screenshot({ path: `screens/${size.name}-default.png` });

    for (const label of ['Settings', 'Privacy']) {
      const clicked = await page.evaluate((target) => {
        const nodes = Array.from(
          document.querySelectorAll('flt-semantics[aria-label], [role=tab], [role=button]')
        );
        const node = nodes.find(
          (e) => (e.getAttribute('aria-label') || e.textContent || '').trim() === target
        );
        if (!node) return false;
        node.click();
        return true;
      }, label);
      await page.waitForTimeout(2000);
      entry[`clicked_${label}`] = clicked;
      if (clicked) {
        await page.screenshot({
          path: `screens/${size.name}-${label.toLowerCase()}.png`,
        });
      }
    }

    results.push(entry);
  }

  return results;
}
