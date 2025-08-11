import { chromium } from 'playwright';

(async () => {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();
  
  try {
    // Navigate to the app
    await page.goto('http://localhost:3000');
    console.log('✓ Navigated to home page');
    
    // Wait for page to load
    await page.waitForLoadState('networkidle');
    
    // Look for draft-related links
    const draftLinks = await page.locator('a[href*="draft"]').all();
    console.log(`Found ${draftLinks.length} draft-related links`);
    
    // Check for "make draft selection" link specifically
    const selectionLink = page.locator('a', { hasText: /make.*draft.*selection/i });
    const selectionLinkExists = await selectionLink.count() > 0;
    
    if (selectionLinkExists) {
      console.log('✓ Found "make draft selection" link');
      
      // Click the link and see what happens
      await selectionLink.first().click();
      await page.waitForLoadState('networkidle');
      
      const currentUrl = page.url();
      console.log(`✓ Clicked link, navigated to: ${currentUrl}`);
      
      // Check if we're on the selection page
      if (currentUrl.includes('/draft/select')) {
        console.log('✓ Successfully navigated to draft selection page');
      } else {
        console.log('⚠ Link did not navigate to expected draft selection page');
      }
    } else {
      console.log('✗ "Make draft selection" link not found');
      
      // List all links for debugging
      const allLinks = await page.locator('a').all();
      console.log('\nAll links found:');
      for (const link of allLinks) {
        const href = await link.getAttribute('href');
        const text = await link.textContent();
        console.log(`- "${text}" → ${href}`);
      }
    }
    
  } catch (error) {
    console.error('Error:', error.message);
  } finally {
    await browser.close();
  }
})();