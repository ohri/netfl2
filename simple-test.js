// Simple browser automation test using Puppeteer instead of Playwright
const puppeteer = require('puppeteer');

(async () => {
  let browser;
  try {
    console.log('Starting browser...');
    browser = await puppeteer.launch({ 
      headless: false,
      args: ['--no-sandbox', '--disable-setuid-sandbox'] 
    });
    
    const page = await browser.newPage();
    
    // Listen for console messages and errors
    page.on('console', msg => {
      console.log(`[BROWSER ${msg.type()}]:`, msg.text());
    });
    
    page.on('pageerror', error => {
      console.log('[PAGE ERROR]:', error.message);
    });
    
    page.on('requestfailed', request => {
      console.log('[REQUEST FAILED]:', request.url(), request.failure().errorText);
    });
    
    console.log('Navigating to homepage...');
    await page.goto('http://localhost:3000', { waitUntil: 'networkidle2' });
    console.log('✓ Homepage loaded');
    
    console.log('Navigating to draft page...');
    await page.goto('http://localhost:3000/draft', { waitUntil: 'networkidle2' });
    console.log('✓ Draft page loaded');
    
    // Check for selection buttons
    const selectionButtons = await page.$$eval('button:has-text("Make Selection"), button:has-text("Select Player")', buttons => buttons.length);
    console.log(`Found ${selectionButtons} selection buttons`);
    
    if (selectionButtons > 0) {
      console.log('Clicking first selection button...');
      await page.click('button');
      await page.waitForTimeout(2000);
      console.log('Current URL after click:', page.url());
    }
    
    console.log('Test completed successfully');
    
  } catch (error) {
    console.error('Test failed:', error);
  } finally {
    if (browser) {
      await browser.close();
    }
  }
})();