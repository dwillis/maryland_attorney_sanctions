# Deploying to GitHub Pages

This guide explains how to deploy the Maryland Attorney Sanctions web interface to GitHub Pages.

## Quick Setup

### Step 1: Merge the Pull Request

First, merge the web interface changes to the `main` branch:

1. Visit the pull request at: https://github.com/dwillis/maryland_attorney_sanctions/pull/new/claude/sanctions-search-webpage-01S7pELk1pdeL49SVeyfJzAM
2. Create and merge the pull request

Alternatively, merge locally:
```bash
git checkout main
git merge claude/sanctions-search-webpage-01S7pELk1pdeL49SVeyfJzAM
git push origin main
```

### Step 2: Enable GitHub Pages

1. Go to your repository on GitHub
2. Click on **Settings**
3. Scroll down to **Pages** in the left sidebar
4. Under **Source**, select:
   - **Branch**: `main`
   - **Folder**: `/ (root)`
5. Click **Save**

### Step 3: Wait for Deployment

GitHub will automatically build and deploy your site. This usually takes 1-2 minutes.

Your site will be available at:
```
https://dwillis.github.io/maryland_attorney_sanctions/
```

## Accessing the Site

Once deployed, you can access:
- **Home**: https://dwillis.github.io/maryland_attorney_sanctions/
- **Search**: https://dwillis.github.io/maryland_attorney_sanctions/search.html
- **Browse**: https://dwillis.github.io/maryland_attorney_sanctions/browse.html
- **Charts**: https://dwillis.github.io/maryland_attorney_sanctions/actions.html

## Troubleshooting

### 404 Errors
If you see 404 errors, make sure:
- The `data/processed/all_sanctions_combined.json` file exists in the repository
- GitHub Pages is enabled and the deployment completed successfully

### Data Not Loading
If the web interface loads but shows no data:
- Check the browser console for errors
- Verify that `data/processed/all_sanctions_combined.json` is accessible
- Make sure the file path in the JavaScript matches the repository structure

## Updating the Site

To update the site after making changes:
1. Commit your changes to a branch
2. Push to GitHub
3. Merge to `main`
4. GitHub Pages will automatically redeploy (usually within 1-2 minutes)

## Custom Domain (Optional)

To use a custom domain:
1. In repository Settings > Pages
2. Enter your custom domain
3. Add appropriate DNS records (see GitHub's documentation)
