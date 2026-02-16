#!/bin/bash

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${GREEN}"
cat << "EOF"
╔══════════════════════════════════════════════════════════════╗
║          Git Push Automation - GitHub & GitLab               ║
╚══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

# Navigate to project directory
cd /home/muhammad/circle-ci-project/mern-amazona

# Check if git is installed
if ! command -v git &> /dev/null; then
    echo -e "${RED}❌ Git is not installed!${NC}"
    echo "Install with: sudo apt install git -y"
    exit 1
fi

# Configure git if not configured
if [ -z "$(git config --global user.name)" ]; then
    echo -e "${YELLOW}⚠️  Git not configured${NC}"
    read -p "Enter your name: " GIT_NAME
    read -p "Enter your email: " GIT_EMAIL
    git config --global user.name "$GIT_NAME"
    git config --global user.email "$GIT_EMAIL"
    echo -e "${GREEN}✅ Git configured!${NC}"
fi

# Initialize git if needed
if [ ! -d .git ]; then
    echo -e "${BLUE}📦 Initializing git repository...${NC}"
    git init
    echo -e "${GREEN}✅ Git initialized!${NC}"
fi

# Get user input
echo ""
echo -e "${BLUE}Select where to push:${NC}"
echo "1. GitHub only"
echo "2. GitLab only"
echo "3. Both GitHub and GitLab"
read -p "Enter choice (1/2/3): " CHOICE

GITHUB_USER=""
GITLAB_USER=""

case $CHOICE in
    1)
        read -p "Enter your GitHub username: " GITHUB_USER
        ;;
    2)
        read -p "Enter your GitLab username: " GITLAB_USER
        ;;
    3)
        read -p "Enter your GitHub username: " GITHUB_USER
        read -p "Enter your GitLab username: " GITLAB_USER
        ;;
    *)
        echo -e "${RED}Invalid choice!${NC}"
        exit 1
        ;;
esac

# Get commit message
read -p "Enter commit message (default: 'Complete CI/CD setup'): " COMMIT_MSG
COMMIT_MSG=${COMMIT_MSG:-"Complete CI/CD setup with separate frontend/backend"}

# Add all files
echo ""
echo -e "${BLUE}📝 Adding files...${NC}"
git add .

# Check if there are changes to commit
if git diff --staged --quiet; then
    echo -e "${YELLOW}⚠️  No changes to commit${NC}"
else
    # Commit changes
    echo -e "${BLUE}💾 Committing changes...${NC}"
    git commit -m "$COMMIT_MSG"
    echo -e "${GREEN}✅ Changes committed!${NC}"
fi

# Push to GitHub
if [ ! -z "$GITHUB_USER" ]; then
    echo ""
    echo -e "${BLUE}🚀 Pushing to GitHub...${NC}"
    
    GITHUB_URL="https://github.com/$GITHUB_USER/mern-amazona.git"
    
    # Check if remote exists
    if git remote get-url github &>/dev/null; then
        git remote set-url github "$GITHUB_URL"
    else
        git remote add github "$GITHUB_URL"
    fi
    
    # Check if main branch exists
    if ! git show-ref --verify --quiet refs/heads/main; then
        git branch -M main
    fi
    
    # Push to GitHub
    if git push -u github main; then
        echo -e "${GREEN}✅ Successfully pushed to GitHub!${NC}"
        echo -e "${GREEN}   URL: https://github.com/$GITHUB_USER/mern-amazona${NC}"
    else
        echo -e "${RED}❌ Failed to push to GitHub${NC}"
        echo -e "${YELLOW}💡 Tip: Use Personal Access Token as password${NC}"
        echo "   1. Go to: GitHub > Settings > Developer settings > Personal access tokens"
        echo "   2. Generate new token with 'repo' scope"
        echo "   3. Use token as password when prompted"
    fi
fi

# Push to GitLab
if [ ! -z "$GITLAB_USER" ]; then
    echo ""
    echo -e "${BLUE}🚀 Pushing to GitLab...${NC}"
    
    GITLAB_URL="https://gitlab.com/$GITLAB_USER/mern-amazona.git"
    
    # Check if remote exists
    if git remote get-url gitlab &>/dev/null; then
        git remote set-url gitlab "$GITLAB_URL"
    else
        git remote add gitlab "$GITLAB_URL"
    fi
    
    # Check if main branch exists
    if ! git show-ref --verify --quiet refs/heads/main; then
        git branch -M main
    fi
    
    # Push to GitLab
    if git push -u gitlab main; then
        echo -e "${GREEN}✅ Successfully pushed to GitLab!${NC}"
        echo -e "${GREEN}   URL: https://gitlab.com/$GITLAB_USER/mern-amazona${NC}"
        echo ""
        echo -e "${YELLOW}🔄 GitLab CI/CD Pipeline will start automatically!${NC}"
        echo -e "${BLUE}   Monitor at: https://gitlab.com/$GITLAB_USER/mern-amazona/-/pipelines${NC}"
        echo ""
        echo "Pipeline stages:"
        echo "  1. BUILD (3-5 min) - Builds backend + frontend"
        echo "  2. SECURITY (1-2 min) - Trivy scans"
        echo "  3. PUSH (1-2 min) - Push to ECR"
        echo "  4. DEPLOY (3-5 min) - Deploy to EKS"
        echo ""
        echo "Total time: ~8-14 minutes"
    else
        echo -e "${RED}❌ Failed to push to GitLab${NC}"
        echo -e "${YELLOW}💡 Tip: Use Personal Access Token as password${NC}"
        echo "   1. Go to: GitLab > Settings > Access Tokens"
        echo "   2. Create token with 'api' and 'write_repository' scopes"
        echo "   3. Use token as password when prompted"
    fi
fi

# Show remotes
echo ""
echo -e "${BLUE}📋 Configured remotes:${NC}"
git remote -v

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                    🎉 Done! 🎉                               ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Show next steps
if [ ! -z "$GITLAB_USER" ]; then
    echo -e "${YELLOW}📝 Next Steps:${NC}"
    echo "1. Configure GitLab CI/CD Variables (see DEPLOYMENT_COMMANDS.md)"
    echo "2. Monitor pipeline at: https://gitlab.com/$GITLAB_USER/mern-amazona/-/pipelines"
    echo "3. After pipeline completes, get app URL:"
    echo "   kubectl get svc frontend-service -n mern-amazona"
    echo ""
fi

echo -e "${BLUE}💡 Useful commands:${NC}"
echo "  • View status: git status"
echo "  • View remotes: git remote -v"
echo "  • View logs: git log --oneline"
echo "  • Pull changes: git pull <remote> main"
echo "  • Push changes: git push <remote> main"
echo ""
