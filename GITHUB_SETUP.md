# GitHub Upload Commands

Run these commands in your VS Code terminal to upload your project:

```bash
# 1. Initialize Git repository (if not already done)
git init

# 2. Check what will be committed (verify API key is NOT visible)
git status

# 3. Stage all files for commit
git add .

# 4. Create initial commit
git commit -m "Initial commit: Weatherly Flutter app with secure API key handling"

# 5. Create repository on GitHub first:
#    Go to: https://github.com/new
#    Create a new repository (don't initialize with README)
#    Copy the repository URL

# 6. Add remote repository (replace with your actual GitHub URL)
git remote add origin https://github.com/YOUR_USERNAME/weatherly.git

# 7. Rename branch to main (if needed)
git branch -M main

# 8. Push to GitHub
git push -u origin main
```

## Important Notes:

- Replace `YOUR_USERNAME` with your actual GitHub username
- Make sure your actual API key is NOT in the code before pushing
- The placeholder `'YOUR_API_KEY_HERE'` is safe to commit

