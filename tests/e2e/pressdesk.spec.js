const { test, expect } = require('@playwright/test');

async function mockSupabase(page) {
  await page.route('https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2', route =>
    route.fulfill({
      status: 200,
      contentType: 'application/javascript',
      body: `
        window.supabase = {
          createClient: function () {
            return {
              auth: {
                getSession: async function () { return { data: { session: null }, error: null }; },
                onAuthStateChange: function () { return { data: { subscription: { unsubscribe: function () {} } } }; },
                signOut: async function () { return { error: null }; }
              }
            };
          }
        };
      `
    })
  );
}

test.beforeEach(async ({ page }) => {
  await mockSupabase(page);
  await page.addInitScript(() => localStorage.setItem('pressdesk.theme', 'light'));
  await page.goto('/');
  await expect(page.locator('#authForm')).toBeVisible();
});

test('loads the login screen and local editorial assets', async ({ page }) => {
  await expect(page).toHaveTitle(/PressDesk/);
  await expect(page.locator('#authEmail')).toBeVisible();
  await expect(page.locator('#authPassword')).toBeVisible();
  await expect.poll(() => page.locator('link[href="assets/css/pressdesk.css"]').evaluate(element => Boolean(element.sheet))).toBe(true);
  await expect(page.locator('#nav [data-tab]')).toHaveCount(7);
  await expect(page.locator('#nav [data-tab="events"]')).toHaveText('Centrum');
  await expect(page.locator('#v-events')).toHaveCount(1);
});

test('keeps every navigation tab connected to a matching view', async ({ page }) => {
  const tabs = await page.locator('#nav [data-tab]').evaluateAll(elements =>
    elements.map(element => element.dataset.tab)
  );
  expect(tabs).toEqual(['overview', 'events', 'card', 'acc', 'fix', 'links', 'team']);
  for (const tab of tabs) {
    await expect(page.locator('#v-' + tab)).toHaveCount(1);
  }
});

test('switches between light and dark themes and persists the choice', async ({ page }) => {
  const toggle = page.locator('#authGate [data-theme-toggle]');
  await toggle.click();
  await expect(page.locator('html')).toHaveAttribute('data-theme', 'dark');
  await expect.poll(() => page.evaluate(() => localStorage.getItem('pressdesk.theme'))).toBe('dark');
  await toggle.click();
  await expect(page.locator('html')).toHaveAttribute('data-theme', 'light');
  await expect.poll(() => page.evaluate(() => localStorage.getItem('pressdesk.theme'))).toBe('light');
});

test('keeps the navigation shell responsive on desktop and mobile', async ({ page, isMobile }) => {
  const nav = page.locator('#nav');
  // The navigation is intentionally hidden before authentication. Reveal it
  // in the test to measure the actual authenticated app-shell layout.
  await nav.evaluate(element => element.classList.remove('hidden'));
  const metrics = await nav.evaluate(element => {
    const style = getComputedStyle(element);
    return { position: style.position, width: style.width, bottom: style.bottom, left: style.left };
  });
  expect(metrics.position).toBe('fixed');
  if (isMobile) {
    expect(parseFloat(metrics.width)).toBeGreaterThan(300);
    expect(metrics.bottom).toBe('0px');
  } else {
    expect(parseFloat(metrics.width)).toBeCloseTo(236, 0);
    expect(metrics.left).toBe('0px');
  }
});

test('loads the external theme controller without browser errors', async ({ page }) => {
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  await page.reload();
  await expect(page.locator('#authForm')).toBeVisible();
  await expect(page.locator('html')).toHaveAttribute('data-theme', /light|dark/);
  expect(errors).toEqual([]);
});
