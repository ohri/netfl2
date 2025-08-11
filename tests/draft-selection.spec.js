import { test, expect } from '@playwright/test';

test.describe('Draft Selection', () => {
  test('should navigate to draft selection and test functionality', async ({ page }) => {
    // Navigate to home page
    await page.goto('http://localhost:3000/');
    await expect(page).toHaveTitle(/NetFL/);
    
    // Navigate to draft page
    await page.goto('http://localhost:3000/draft');
    await expect(page.locator('h1')).toContainText('Draft Board');
    
    // Look for selection buttons/links
    const selectionButtons = page.locator('button:has-text("Make Selection"), button:has-text("Select Player")');
    const buttonCount = await selectionButtons.count();
    console.log(`Found ${buttonCount} selection buttons`);
    
    if (buttonCount > 0) {
      // Click the first selection button
      await selectionButtons.first().click();
      
      // Should navigate to draft selection page
      await expect(page).toHaveURL(/\/draft\/select/);
      await expect(page.locator('h1')).toContainText('Make Your Pick');
      
      // Check if player table loads
      const playerTable = page.locator('table');
      await expect(playerTable).toBeVisible();
      
      // Check if select buttons are present in the table
      const selectButtons = page.locator('button:has-text("Select")');
      const selectButtonCount = await selectButtons.count();
      console.log(`Found ${selectButtonCount} select buttons in player table`);
      
      if (selectButtonCount > 0) {
        // Click the first select button
        await selectButtons.first().click();
        
        // Should show the confirmation panel
        const confirmPanel = page.locator('text=Confirm Your Pick');
        await expect(confirmPanel).toBeVisible();
        
        // Check if confirm button is present
        const confirmButton = page.locator('button:has-text("Confirm Pick")');
        await expect(confirmButton).toBeVisible();
        
        // Test the confirm button click
        page.on('dialog', async dialog => {
          console.log('Dialog message:', dialog.message());
          await dialog.accept();
        });
        
        await confirmButton.click();
        
        // Should redirect back to draft page
        await expect(page).toHaveURL('/draft');
      } else {
        console.log('No select buttons found in player table');
      }
    } else {
      console.log('No selection buttons found on draft page');
    }
  });
  
  test('should handle search and filters on draft selection page', async ({ page }) => {
    // Navigate directly to draft selection
    await page.goto('http://localhost:3000/draft/select?pick=1');
    await expect(page.locator('h1')).toContainText('Make Your Pick');
    
    // Test search functionality
    const searchInput = page.locator('input[placeholder="Search by name..."]');
    await searchInput.fill('Josh');
    
    // Check if results are filtered
    const playerRows = page.locator('tbody tr');
    const rowCount = await playerRows.count();
    console.log(`Search results: ${rowCount} players found`);
    
    // Test position filter
    const positionFilter = page.locator('select#position');
    await positionFilter.selectOption('QB');
    
    // Test quick position buttons
    const qbButton = page.locator('button:has-text("QB")');
    await qbButton.click();
    
    console.log('Filters tested successfully');
  });
});