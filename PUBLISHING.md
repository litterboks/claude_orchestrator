# Publishing Guide for Orchestrator Plugin

This guide explains how to publish and distribute the orchestrator plugin to your colleagues.

## 📋 Publishing Options

### Option 1: GitHub Repository (Recommended) ⭐

**Best for:** Public distribution, version control, easy updates

#### Step 1: Create GitHub Repository

1. Go to https://github.com/new
2. Repository name: `claude-orchestrator` (or your preferred name)
3. Description: "Multi-agent orchestration plugin for Claude Code"
4. Choose **Public** (for open source) or **Private** (for internal team only)
5. **Do NOT** initialize with README (we already have one)
6. Click "Create repository"

#### Step 2: Push Your Code

GitHub will show you commands. Run these in your orchestrator directory:

```bash
cd C:\Users\motch\orchestrator

# Add GitHub as remote
git remote add origin https://github.com/YOUR-USERNAME/claude-orchestrator.git

# Push to GitHub
git branch -M main
git push -u origin main
```

#### Step 3: Create a Release

1. Go to your repository: `https://github.com/YOUR-USERNAME/claude-orchestrator`
2. Click **"Releases"** → **"Create a new release"**
3. Tag version: `v0.2.0`
4. Release title: `Orchestrator v0.2.0 - Multi-Agent Orchestration`
5. Description:
   ```markdown
   ## Orchestrator Plugin v0.2.0

   Multi-agent orchestration system for Claude Code.

   ### Features
   - 🤖 Three specialized agents: Planner (Opus), Developer (Sonnet), Reviewer (Sonnet)
   - 🔄 Iterative workflow with automatic feedback loops
   - ⚙️ Per-agent Claude model configuration
   - 🛠️ Interactive configuration wizard
   - 📝 File-based agent communication via artifacts

   ### Installation
   See [INSTALL.md](INSTALL.md) for installation instructions.

   ### Quick Start
   ```bash
   # Install plugin
   git clone https://github.com/YOUR-USERNAME/claude-orchestrator.git ~/.claude/plugins/orchestrator

   # Configure
   claude /orchestrator:configure

   # Run your first orchestration
   claude /orchestrator:orchestrate "Build a REST API for todos"
   ```

   ### What's New in v0.2.0
   - Per-agent model selection (Opus for planning, Sonnet for dev/review)
   - Model conversion logic in run-agent.sh
   - Updated documentation and configuration defaults

   See [CHANGELOG.md](CHANGELOG.md) for full details.
   ```
6. Click **"Publish release"**

#### Step 4: Share with Colleagues

Send them the installation command:

```bash
git clone https://github.com/YOUR-USERNAME/claude-orchestrator.git ~/.claude/plugins/orchestrator
```

Or share the release page with download instructions.

---

### Option 2: Internal Git Server (GitLab/Bitbucket/Azure DevOps)

**Best for:** Private company repositories, enterprise environments

#### If your company uses GitLab:

```bash
cd C:\Users\motch\orchestrator

# Add your GitLab remote
git remote add origin git@gitlab.yourcompany.com:your-team/claude-orchestrator.git

# Push
git push -u origin main
```

#### If your company uses Bitbucket:

```bash
git remote add origin git@bitbucket.org:your-team/claude-orchestrator.git
git push -u origin main
```

#### If your company uses Azure DevOps:

```bash
git remote add origin https://dev.azure.com/yourorg/yourproject/_git/claude-orchestrator
git push -u origin main
```

Then share the repository URL with colleagues for cloning.

---

### Option 3: Direct File Sharing

**Best for:** Quick sharing, no git access, small teams

#### Create a Distribution Package:

```bash
cd C:\Users\motch

# Create a clean copy (exclude test files)
mkdir orchestrator-dist
cp -r orchestrator/.claude-plugin orchestrator-dist/
cp -r orchestrator/commands orchestrator-dist/
cp -r orchestrator/scripts orchestrator-dist/
cp -r orchestrator/skills orchestrator-dist/
cp -r orchestrator/agents orchestrator-dist/
cp orchestrator/README.md orchestrator-dist/
cp orchestrator/INSTALL.md orchestrator-dist/
cp orchestrator/CHANGELOG.md orchestrator-dist/
cp orchestrator/LICENSE orchestrator-dist/
cp orchestrator/.gitignore orchestrator-dist/

# Create zip file
# On Windows PowerShell:
Compress-Archive -Path orchestrator-dist\* -DestinationPath orchestrator-v0.2.0.zip

# On macOS/Linux:
cd orchestrator-dist && zip -r ../orchestrator-v0.2.0.zip . && cd ..
```

#### Share the ZIP:

Upload `orchestrator-v0.2.0.zip` to:
- Company file share / network drive
- Email (if small enough)
- Slack / Teams channel
- Internal wiki / documentation site

Include these installation instructions:

```
1. Download orchestrator-v0.2.0.zip
2. Extract to ~/.claude/plugins/orchestrator/
3. Run: claude /orchestrator:configure
4. Try: claude /orchestrator:orchestrate "Create a simple hello world function"
```

---

### Option 4: Package Registry (Advanced)

**Best for:** Large organizations, automated deployment

If your company has a private npm registry or artifact repository:

1. Create a `package.json` in orchestrator/:
   ```json
   {
     "name": "@yourcompany/claude-orchestrator",
     "version": "0.2.0",
     "description": "Multi-agent orchestration plugin for Claude Code",
     "repository": "https://github.com/yourcompany/claude-orchestrator",
     "files": [
       ".claude-plugin/",
       "commands/",
       "scripts/",
       "skills/",
       "agents/",
       "README.md",
       "INSTALL.md",
       "CHANGELOG.md",
       "LICENSE"
     ]
   }
   ```

2. Publish to your registry:
   ```bash
   npm publish --registry=https://your-private-registry.com
   ```

3. Colleagues install with:
   ```bash
   npm install -g @yourcompany/claude-orchestrator --registry=https://your-private-registry.com
   ln -s $(npm root -g)/@yourcompany/claude-orchestrator ~/.claude/plugins/orchestrator
   ```

---

## 📧 Email Template for Colleagues

Copy and customize this email:

```
Subject: New Claude Code Plugin: Multi-Agent Orchestrator

Hi team,

I've created a plugin for Claude Code that enables multi-agent orchestration for complex development tasks.

🎯 What it does:
- Multiple specialized Claude agents (Planner, Developer, Reviewer) work together on tasks
- Automatic iteration and feedback loops
- Each agent can use a different Claude model (Opus for planning, Sonnet for dev)
- Great for building features, refactoring, and complex implementations

📦 Installation:

Option A - From GitHub:
git clone https://github.com/YOUR-USERNAME/claude-orchestrator.git ~/.claude/plugins/orchestrator
claude /orchestrator:configure

Option B - From zip (attached):
1. Extract to ~/.claude/plugins/orchestrator/
2. Run: claude /orchestrator:configure

📚 Quick Start:
claude /orchestrator:orchestrate "Build a REST API for todos with CRUD operations and tests"

Documentation: https://github.com/YOUR-USERNAME/claude-orchestrator

Let me know if you have any questions!
```

---

## 🔄 Updating After Publishing

### For GitHub:

1. Make changes to code
2. Update version in `.claude-plugin/plugin.json` and `CHANGELOG.md`
3. Commit changes:
   ```bash
   git add .
   git commit -m "Release v0.3.0: Add new feature"
   git push
   ```
4. Create new release on GitHub with new version tag

### For Direct Sharing:

1. Make changes
2. Update version
3. Create new zip: `orchestrator-v0.3.0.zip`
4. Share updated zip with colleagues

---

## 📊 Recommended Approach

**For most teams:** Use **GitHub** (Option 1)
- Easy to clone and update
- Version control built-in
- Issue tracking
- Easy collaboration
- Free for public repos

**For enterprise/private:** Use **Internal Git** (Option 2)
- Company security policies
- Private repositories
- Existing infrastructure

**For quick tests:** Use **File Sharing** (Option 3)
- Fastest to get started
- No git required
- Good for pilot testing

---

## ✅ Pre-Publishing Checklist

Before sharing with colleagues:

- [ ] Updated README.md with clear documentation
- [ ] Created INSTALL.md with installation steps
- [ ] Updated CHANGELOG.md with latest changes
- [ ] Tested plugin installation in clean environment
- [ ] Verified all scripts are executable (chmod +x)
- [ ] Removed test files (greeting.js, test-plugin.sh, etc.)
- [ ] Updated version in plugin.json
- [ ] Created LICENSE file (already done - MIT)
- [ ] Tested on both macOS/Linux and Windows if possible

---

## 🆘 Support Plan

Consider setting up:

1. **Documentation site** - Host README on GitHub Pages
2. **Issue tracker** - Use GitHub Issues for bug reports
3. **Discussion forum** - GitHub Discussions or Slack channel
4. **Update notifications** - GitHub watch/star, or email list

---

Need help with any of these steps? Let me know!
