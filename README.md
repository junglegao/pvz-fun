# Pvz Fun 🌻🧟

一个使用 Godot 4.x 制作的植物大战僵尸趣味版游戏。

## 🎮 游戏功能

- **网格系统** - 9x5 的游戏棋盘，可以放置植物
- **射击植物** - 自动检测前方僵尸并发射子弹
- **防御植物** - 高血量植物，可以阻挡僵尸前进
- **僵尸 AI** - 从右向左移动，遇到植物会停下来啃食
- **子弹系统** - 子弹自动飞行并击中僵尸
- **波次系统** - 僵尸会分波次出现，难度逐渐增加
- **计分系统** - 击杀僵尸获得分数，收集阳光购买植物

## 🚀 快速开始

### 要求
- Godot 4.0 或更高版本

### 安装运行

1. 克隆或下载此仓库
2. 在 Godot 4.x 中打开项目（选择 `project.godot` 文件）
3. 双击 `scenes/main.tscn` 打开主场景
4. 按 F6 运行游戏

## 📁 项目结构

```
pvz-fun/
├── project.godot          # 项目配置文件
├── scenes/                # 场景文件
│   ├── main.tscn          # 主场景（包含 UI、GameManager）
│   ├── game_board.tscn    # 游戏棋盘（包含网格系统）
│   ├── plant_shooter.tscn # 射击植物场景
│   ├── plant_defender.tscn # 防御植物场景
│   ├── zombie.tscn        # 僵尸场景
│   └── bullet.tscn        # 子弹场景
├── scripts/               # 脚本文件
│   ├── game_manager.gd    # 游戏管理器
│   ├── grid_system.gd      # 网格系统
│   ├── plant_shooter.gd    # 射击植物逻辑
│   ├── plant_defender.gd    # 防御植物逻辑
│   ├── zombie.gd           # 僵尸 AI
│   └── bullet.gd           # 子弹逻辑
└── README.md              # 本文件
```

## 🎯 游戏操作

- **放置植物** - 点击棋盘上的格子放置植物
- **收集阳光** - 阳光会自动收集（每 5 秒 +25）
- **计分** - 击杀僵尸获得分数（每个 10 分）

## 🛠️ 技术栈

- **引擎**：Godot 4.x
- **语言**：GDScript
- **架构**：场景树 + 信号系统

## 📝 开发说明

### 自定义游戏参数

在 `scripts/game_manager.gd` 中可以修改：
- `zombie_spawn_interval` - 僵尸生成间隔（秒）
- `sun_spawn_interval` - 阳光生成间隔（秒）
- `wave_zombie_increase` - 每波增加的僵尸数量

### 植物属性

在 `scripts/plant_shooter.gd` 中：
- `health` - 植物生命值
- `shoot_damage` - 子弹伤害
- `shoot_interval` - 射击间隔

在 `scripts/plant_defender.gd` 中：
- `health` - 防御植物生命值

### 僵尸属性

在 `scripts/zombie.gd` 中：
- `health` - 僵尸生命值
- `speed` - 移动速度
- `damage` - 啃食伤害
- `eat_interval` - 啃食间隔

## 📄 许可证

MIT License - 随意使用、修改和分发

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📮 联系方式

如有问题，请提交 Issue。

---

Made with ❤️ using Godot 4.x
