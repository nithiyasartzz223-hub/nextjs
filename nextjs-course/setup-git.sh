#!/bin/bash
# =============================================
# Next.js Course — Git Setup Script
# Usage: ./setup-git.sh https://github.com/yourusername/nextjs-course.git
# =============================================

if [ -z "$1" ]; then
  echo "❌ Error: Please provide your GitHub repository URL"
  echo "Usage: ./setup-git.sh https://github.com/yourusername/nextjs-course.git"
  exit 1
fi

REPO_URL=$1

echo "🚀 Initializing git repository..."
git init

echo "📁 Staging all course files..."
git add .

echo "✍️  Creating initial commit..."
git commit -m "🎓 Initial commit: Complete Next.js Course — Zero to Interview Ready

Modules included:
- 00: Setup & Installation
- 01: File-Based Routing
- 02: Rendering Strategies (CSR/SSR/SSG/ISR)
- 03: Data Fetching
- 04: App Router
- 05: API Routes
- 06: Styling
- 07: Navigation
- 08: Images & Fonts
- 09: Authentication
- 10: Deployment
- 11: Capstone Blog Project

Each module includes:
✅ Beginner-friendly explanations
✅ Running code examples
✅ React vs Next.js comparisons
✅ Flow diagrams (Mermaid)
✅ 5 real interview Q&As per concept"

echo "🔗 Adding remote origin..."
git remote add origin $REPO_URL

echo "⬆️  Pushing to GitHub..."
git branch -M main
git push -u origin main

echo ""
echo "✅ SUCCESS! Your Next.js course is now on GitHub at:"
echo "   $REPO_URL"
echo ""
echo "🎓 Happy learning!"
