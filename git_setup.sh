#!/bin/bash
# Git 提交脚本 - Pvz Fun 项目

echo "🚀 开始 Git 提交..."

cd ~/pvz-fun

# 初始化 Git 仓库
echo "📁 初始化 Git 仓库..."
git init

# 添加所有文件
echo "➕ 添加所有文件..."
git add .

# 创建初始提交
echo "💾 创建初始提交..."
git commit -m "Initial commit: Plants vs Zombies Fun game

- Complete Godot 4.x game framework
- Grid system for plant placement
- Shooter plants with auto-fire
- Defender plants for blocking
- Zombie AI with movement and eating
- Bullet system with collision detection
- Game manager with score and wave system
- All 13 files created (7 scenes, 6 scripts)"

echo "✅ Git 仓库已初始化并提交！"
echo ""
echo "📝 接下来的步骤："
echo "1. 在 GitHub 上创建新仓库"
echo "2. 复制仓库 URL"
echo "3. 运行以下命令："
echo "   git remote add origin <你的仓库URL>"
echo "   git branch -M main"
echo "   git push -u origin main"
