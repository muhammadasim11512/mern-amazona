# 🚀 Ubuntu Commands - Push to GitHub & GitLab

## Prerequisites Installation (Ubuntu)

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Git
sudo apt install git -y

# Verify installation
git --version

# Configure Git (first time only)
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# Verify configuration
git config --list
```

---

## OPTION 1: Push to GitHub

### Step 1: Create GitHub Repository

1. Go to: https://github.com
2. Click "New repository"
3. Repository name: `mern-amazona`
4. Visibility: Private or Public
5. Click "Create repository"

### Step 2: Initialize and Push to GitHub

```bash
# Navigate to project directory
cd /home/muhammad/circle-ci-project/mern-amazona

# Initialize git (if not already initialized)
git init

# Check current status
git status

# Add all files
git add .

# Commit changes
git commit -m "Initial commit: Complete CI/CD setup with separate frontend/backend"

# Add GitHub remote
git remote add github https://github.com/YOUR_USERNAME/mern-amazona.git

# Verify remote
git remote -v

# Push to GitHub (main branch)
git push -u github main

# If you get authentication error, use Personal Access Token:
# 1. Go to: GitHub > Settings > Developer settings > Personal access tokens > Tokens (classic)
# 2. Generate new token with 'repo' scope
# 3. Copy the token
# 4. When prompted for password, paste the token
```

### Alternative: Push with SSH (More Secure)

```bash
# Generate SSH key (if you don't have one)
ssh-keygen -t ed25519 -C "your.email@example.com"
# Press Enter for default location
# Press Enter for no passphrase (or set one)

# Start SSH agent
eval "$(ssh-agent -s)"

# Add SSH key
ssh-add ~/.ssh/id_ed25519

# Copy public key
cat ~/.ssh/id_ed25519.pub
# Copy the output

# Add to GitHub:
# 1. Go to: GitHub > Settings > SSH and GPG keys
# 2. Click "New SSH key"
# 3. Paste the key
# 4. Click "Add SSH key"

# Test SSH connection
ssh -T git@github.com

# Add GitHub remote with SSH
git remote add github git@github.com:YOUR_USERNAME/mern-amazona.git

# Push to GitHub
git push -u github main
```

---

## OPTION 2: Push to GitLab

### Step 1: Create GitLab Repository

1. Go to: https://gitlab.com
2. Click "New project"
3. Project name: `mern-amazona`
4. Visibility: Private or Public
5. Click "Create project"

### Step 2: Initialize and Push to GitLab

```bash
# Navigate to project directory
cd /home/muhammad/circle-ci-project/mern-amazona

# Initialize git (if not already initialized)
git init

# Check current status
git status

# Add all files
git add .

# Commit changes
git commit -m "Initial commit: Complete CI/CD setup with separate frontend/backend"

# Add GitLab remote
git remote add gitlab https://gitlab.com/YOUR_USERNAME/mern-amazona.git

# Verify remote
git remote -v

# Push to GitLab (main branch)
git push -u gitlab main

# If you get authentication error, use Personal Access Token:
# 1. Go to: GitLab > Settings > Access Tokens
# 2. Create token with 'api' and 'write_repository' scopes
# 3. Copy the token
# 4. When prompted for password, paste the token
```

### Alternative: Push with SSH (More Secure)

```bash
# Generate SSH key (if you don't have one)
ssh-keygen -t ed25519 -C "your.email@example.com"
# Press Enter for default location
# Press Enter for no passphrase (or set one)

# Start SSH agent
eval "$(ssh-agent -s)"

# Add SSH key
ssh-add ~/.ssh/id_ed25519

# Copy public key
cat ~/.ssh/id_ed25519.pub
# Copy the output

# Add to GitLab:
# 1. Go to: GitLab > Settings > SSH Keys
# 2. Paste the key
# 3. Click "Add key"

# Test SSH connection
ssh -T git@gitlab.com

# Add GitLab remote with SSH
git remote add gitlab git@gitlab.com:YOUR_USERNAME/mern-amazona.git

# Push to GitLab
git push -u gitlab main
```

---

## OPTION 3: Push to BOTH GitHub & GitLab

```bash
# Navigate to project directory
cd /home/muhammad/circle-ci-project/mern-amazona

# Initialize git (if not already initialized)
git init

# Add all files
git add .

# Commit changes
git commit -m "Initial commit: Complete CI/CD setup"

# Add both remotes
git remote add github https://github.com/YOUR_USERNAME/mern-amazona.git
git remote add gitlab https://gitlab.com/YOUR_USERNAME/mern-amazona.git

# Verify remotes
git remote -v

# Push to GitHub
git push -u github main

# Push to GitLab
git push -u gitlab main

# For future pushes to both:
git push github main
git push gitlab main

# Or create alias to push to both at once
git remote add all https://github.com/YOUR_USERNAME/mern-amazona.git
git remote set-url --add --push all https://github.com/YOUR_USERNAME/mern-amazona.git
git remote set-url --add --push all https://gitlab.com/YOUR_USERNAME/mern-amazona.git

# Now push to both with one command
git push all main
```

---

## Complete Step-by-Step Commands

### For GitHub:

```bash
# 1. Navigate to project
cd /home/muhammad/circle-ci-project/mern-amazona

# 2. Initialize git
git init

# 3. Add files
git add .

# 4. Commit
git commit -m "Initial commit: Complete CI/CD setup"

# 5. Add GitHub remote (replace YOUR_USERNAME)
git remote add github https://github.com/YOUR_USERNAME/mern-amazona.git

# 6. Push to GitHub
git push -u github main

# If authentication fails, use Personal Access Token as password
```

### For GitLab:

```bash
# 1. Navigate to project
cd /home/muhammad/circle-ci-project/mern-amazona

# 2. Initialize git
git init

# 3. Add files
git add .

# 4. Commit
git commit -m "Initial commit: Complete CI/CD setup"

# 5. Add GitLab remote (replace YOUR_USERNAME)
git remote add gitlab https://gitlab.com/YOUR_USERNAME/mern-amazona.git

# 6. Push to GitLab
git push -u gitlab main

# If authentication fails, use Personal Access Token as password
```

---

## Troubleshooting

### Error: "fatal: not a git repository"

```bash
# Initialize git
git init
```

### Error: "fatal: remote origin already exists"

```bash
# Remove existing remote
git remote remove origin

# Add new remote
git remote add github https://github.com/YOUR_USERNAME/mern-amazona.git
```

### Error: "Authentication failed"

```bash
# For GitHub: Use Personal Access Token
# 1. Go to: GitHub > Settings > Developer settings > Personal access tokens
# 2. Generate new token with 'repo' scope
# 3. Use token as password when pushing

# For GitLab: Use Personal Access Token
# 1. Go to: GitLab > Settings > Access Tokens
# 2. Create token with 'api' and 'write_repository' scopes
# 3. Use token as password when pushing
```

### Error: "Permission denied (publickey)"

```bash
# Generate SSH key
ssh-keygen -t ed25519 -C "your.email@example.com"

# Add to SSH agent
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519

# Copy public key
cat ~/.ssh/id_ed25519.pub

# Add to GitHub/GitLab SSH keys in settings
```

### Error: "Updates were rejected"

```bash
# Pull first, then push
git pull github main --rebase
git push github main

# Or force push (careful!)
git push -f github main
```

---

## Useful Git Commands

```bash
# Check status
git status

# View commit history
git log --oneline

# View remotes
git remote -v

# Add remote
git remote add <name> <url>

# Remove remote
git remote remove <name>

# Rename remote
git remote rename <old-name> <new-name>

# Change remote URL
git remote set-url <name> <new-url>

# Pull from remote
git pull <remote> <branch>

# Push to remote
git push <remote> <branch>

# Create new branch
git checkout -b <branch-name>

# Switch branch
git checkout <branch-name>

# Delete branch
git branch -d <branch-name>

# View branches
git branch -a

# Undo last commit (keep changes)
git reset --soft HEAD~1

# Undo last commit (discard changes)
git reset --hard HEAD~1

# Discard local changes
git checkout -- .

# View differences
git diff
```

---

## Complete Automated Script

Save as `push-to-git.sh`:

```bash
#!/bin/bash

echo "🚀 Git Push Automation Script"
echo ""

# Get user input
read -p "Enter your GitHub username (or press Enter to skip): " GITHUB_USER
read -p "Enter your GitLab username (or press Enter to skip): " GITLAB_USER
read -p "Enter commit message (default: 'Update project'): " COMMIT_MSG
COMMIT_MSG=${COMMIT_MSG:-"Update project"}

# Navigate to project
cd /home/muhammad/circle-ci-project/mern-amazona

# Initialize git if needed
if [ ! -d .git ]; then
    echo "Initializing git repository..."
    git init
fi

# Add all files
echo "Adding files..."
git add .

# Commit
echo "Committing changes..."
git commit -m "$COMMIT_MSG"

# Push to GitHub
if [ ! -z "$GITHUB_USER" ]; then
    echo "Pushing to GitHub..."
    
    # Check if remote exists
    if git remote get-url github &>/dev/null; then
        git remote set-url github https://github.com/$GITHUB_USER/mern-amazona.git
    else
        git remote add github https://github.com/$GITHUB_USER/mern-amazona.git
    fi
    
    git push -u github main
    echo "✅ Pushed to GitHub!"
fi

# Push to GitLab
if [ ! -z "$GITLAB_USER" ]; then
    echo "Pushing to GitLab..."
    
    # Check if remote exists
    if git remote get-url gitlab &>/dev/null; then
        git remote set-url gitlab https://gitlab.com/$GITLAB_USER/mern-amazona.git
    else
        git remote add gitlab https://gitlab.com/$GITLAB_USER/mern-amazona.git
    fi
    
    git push -u gitlab main
    echo "✅ Pushed to GitLab!"
fi

echo ""
echo "🎉 Done!"
```

Make it executable and run:

```bash
chmod +x push-to-git.sh
./push-to-git.sh
```

---

## Quick Reference

### Push to GitHub:
```bash
cd /home/muhammad/circle-ci-project/mern-amazona
git init
git add .
git commit -m "Initial commit"
git remote add github https://github.com/YOUR_USERNAME/mern-amazona.git
git push -u github main
```

### Push to GitLab:
```bash
cd /home/muhammad/circle-ci-project/mern-amazona
git init
git add .
git commit -m "Initial commit"
git remote add gitlab https://gitlab.com/YOUR_USERNAME/mern-amazona.git
git push -u gitlab main
```

### Push to Both:
```bash
cd /home/muhammad/circle-ci-project/mern-amazona
git init
git add .
git commit -m "Initial commit"
git remote add github https://github.com/YOUR_USERNAME/mern-amazona.git
git remote add gitlab https://gitlab.com/YOUR_USERNAME/mern-amazona.git
git push -u github main
git push -u gitlab main
```

---

## After Pushing to GitLab

The GitLab CI/CD pipeline will automatically trigger!

Monitor at: `https://gitlab.com/YOUR_USERNAME/mern-amazona/-/pipelines`

Pipeline stages:
1. BUILD (3-5 min) - Builds backend + frontend
2. SECURITY (1-2 min) - Trivy scans
3. PUSH (1-2 min) - Push to ECR
4. DEPLOY (3-5 min) - Deploy to EKS

Total time: ~8-14 minutes

---

**🎉 You're all set! Your code is now on GitHub and/or GitLab!**
