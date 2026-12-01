'use strict';
const fs = require('node:fs');
const {test, expect} = require('@playwright/test');
test.skip(!process.env.QUIZ_CODE, 'Set QUIZ_CODE for the disposable ship.');
test.beforeEach(async ({page}) => {
  await page.request.post('/~/login', {form:{password:process.env.QUIZ_CODE}});
  await page.goto('/apps/quiz/');
  await page.waitForFunction(() => window.quiz?.ready);
  await page.evaluate(() => window.quiz.ready);
});

test('rendered help routes, repository links and restored tabs', async ({page}, info) => {
  test.skip(process.env.QUIZ_DOCS !== 'present', 'Install a Markdown-capable %docs and set QUIZ_DOCS=present.');
  test.setTimeout(300000);
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  const toc = [];
  const parents = [];
  for (const line of fs.readFileSync('desk/doc.toc','utf8').trimEnd().split('\n')) {
    const depth = line.search(/\S/) / 2;
    const [path, title] = line.trim().split(/\s{2,}/);
    parents.length = depth;
    const parts = path.split('/').filter(Boolean);
    if (parts.at(-1) === 'md') {
      toc.push([[...parents, ...parts.slice(0, -1)].join('/'), title]);
    } else parents.push(...parts);
  }
  const routes = [];
  for (const [slug, title] of toc) {
    const {status, html} = await page.evaluate(async slug => {
      const response = await fetch(`/docs/d/quiz/${slug}`);
      return {status:response.status, html:await response.text()};
    }, slug);
    expect(status, title).toBe(200);
    expect(html, title).toContain('<h1');
    expect(html, title).not.toContain('mark conversion failure');
    routes.push({slug, title, status});
    console.log(`Rendered ${slug}: ${status}`);
  }
  await page.locator('#help').click();
  await expect(page.locator('#docs-help-content')).toBeVisible();
  await page.locator('#docs-help-nav').getByText('Users Guide',{exact:true}).click();
  const guide = page.frameLocator('iframe[title="User\'s Guide documentation"]');
  await expect(guide.locator('main h1')).toHaveText("Quiz user's guide");
  const external = guide.getByRole('link',{name:'normalizing',exact:true});
  await expect(external).toHaveAttribute('href',/^https:\/\/www\.splunk\.com\//);
  await expect(external).toHaveAttribute('target','_blank');
  await page.context().route('https://www.splunk.com/**',
    route => route.fulfill({status:200, contentType:'text/html', body:'<title>stub</title>'}));
  const [popup] = await Promise.all([page.waitForEvent('popup'), external.click()]);
  await popup.close();
  await expect(guide.locator('main h1')).toHaveText("Quiz user's guide");
  //  doc.toc's x-docs-version versions every Help address, so a reload
  //  after an update cannot be answered from a cache.
  const version = await page.evaluate(async () => (await fetch('/apps/quiz/doc.toc',
    {cache:'no-store'})).headers.get('x-docs-version'));
  expect(version).toMatch(/^0v/);
  const query = `?v=${encodeURIComponent(version)}`;
  await expect(page.locator('iframe[title="User\'s Guide documentation"]'))
    .toHaveAttribute('src',`/docs/d/quiz/users-guide${query}`);
  await expect(guide.getByRole('link',{name:'reference',exact:true}).first())
    .toHaveAttribute('href',`/docs/d/quiz/reference/engine-and-library${query}`);
  await guide.getByRole('link',{name:'reference',exact:true}).first().click();
  await expect(guide.locator('main h1')).toHaveText('Quiz engine and library');
  await page.locator('#help').click();
  await page.locator('#docs-help-nav').getByText('Reference',{exact:true}).click();
  await page.locator('#docs-help-nav').getByText('Engine and Library',{exact:true}).click();
  await page.locator('#help').click();
  await page.locator('#docs-help-nav').getByText('Users Guide',{exact:true}).click();
  await page.locator('#help').click();
  await page.locator('#docs-help-nav').getByText('Keyboard Shortcuts',{exact:true}).click();
  await page.locator('#docs-help-nav').getByText('Quiz Keys',{exact:true}).click();
  await expect(page.locator('.docs-tab')).toHaveCount(3);
  await page.evaluate(() => window.quiz.runtime.session.save());
  await page.reload();
  await page.waitForFunction(() => window.quiz?.ready);
  await page.evaluate(() => window.quiz.ready);
  await expect(page.locator('.docs-tab')).toHaveCount(3);
  const restoredPanel = await page.locator('.docs-tab[data-doc-path="keyboard/quiz-keys"]')
    .getAttribute('aria-controls');
  await expect(page.frameLocator(`#${restoredPanel} iframe`).locator('main h1'))
    .toHaveText('Keyboard shortcuts');
  expect(errors).toEqual([]);
  fs.writeFileSync(info.outputPath('help-routes.json'),JSON.stringify(routes,null,2)+'\n');
  await page.screenshot({path:info.outputPath('help.png'),fullPage:true});
});

test('fallback help documents the configured commands', async ({page}) => {
  test.skip(process.env.QUIZ_DOCS === 'present', 'Run this check with %docs absent.');
  await page.locator('#help').click();
  await expect(page.locator('#fallback-help-content')).toBeVisible();
  const text = await page.locator('#fallback-help-content').innerText();
  for (const key of ['Ctrl-S','Ctrl-Shift-S','Alt-O','Command']) expect(text).toContain(key);
  expect(text).not.toContain('Heathcliff');
});
