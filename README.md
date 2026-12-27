# 《热血奥特超人》停服复活与史莱姆 Mod 开源归档

> 本项目完整归档了已下线单机内购手游 **《热血奥特超人》**（`com.shoumeng.rxatm.egame` v2.0.0，Cocos2d-x + LuaJIT）的逆向拆解、客户端明文 Lua 补丁集、**内购离线成功模拟**、**新手引导跳过**、**原生签名校验绕过**、**自定义「史莱姆」换皮怪物 Mod** 及实机验证截图与构建工具。

---

## 下载可直接运行的手机 / 模拟器安装包

直接前往本仓库 **[Releases → v1.0.0](https://github.com/xnylh502/hot-blood-ultraman-revival/releases/tag/v1.0.0)** 下载已签名安装包：

- 文件名：`HotBloodUltraman_v2.0.0_revived.apk`（从逍遥模拟器实机完整拉取归档）
- 体积：`47,242,035` 字节（约 `45.1 MB`）
- MD5：`ac86699997a6990beb16b5d6202923d5`
- SHA256：`aebceb0e218d7ac3a6dae37e213449d23105f918cffa7bf5e55e98d700714689`
- 签名：`CN=rxatm, OU=rev, O=rev, L=CN, ST=CN, C=CN`（V1 + V2 + V3 均校验通过）
- 架构：`armeabi`（`minSdk=9`）
- 特性：免 Root、纯离线运行；绕过爱游戏（EgamePay）下线计费、跳过原生签名校验与新手引导关卡，并内置 20% 概率整关触发的自定义「史莱姆」换皮怪物 Mod。

---

## 复活效果与实机截图

### 1. 游戏标题画面与主世界地图
| 标题画面（v2.0.0） | 主地图（Lv.8 / VIP 2 / 战斗力 36284） |
| :---: | :---: |
| ![标题画面](docs/screenshots/01_title.png) | ![主世界地图](docs/screenshots/02_world_map.png) |

### 2. 英雄装备、商城内购与关卡预热
| 英雄与装备背包 | 商城礼包（离线模拟充值生效：已充值 24 元） |
| :---: | :---: |
| ![英雄装备界面](docs/screenshots/03_hero_equip.png) | ![商城界面](docs/screenshots/04_shop.png) |

| 关卡 1-1 激战前预热 | 游戏公告弹窗 |
| :---: | :---: |
| ![关卡1-1预热](docs/screenshots/05_stage_preview.png) | ![游戏公告](docs/screenshots/06_notice.png) |

### 3. 自定义新增「史莱姆」（`demon9999`）纹理图集
![史莱姆纹理图集](docs/screenshots/07_slime_atlas.png)

---

## 仓库目录拆解

```text
hot-blood-ultraman-revival/
├── docs/
│   ├── REVERSE_ENGINEERING.md      # 逆向结构、签名校验绕过、内购模拟、史莱姆 Mod 与存档格式拆解
│   ├── GAMEPLAY_AND_SYSTEMS.md     # 基于真实数据表的玩法系统与数值资源统计
│   ├── MAINTENANCE_AND_DEPLOY.md   # 修改补丁、重打包 V1+V2+V3 签名与存档编解码指南
│   └── screenshots/                # 实机验证截图与自定义贴图
├── client_patches/                 # APK 中全部 6 个明文 Lua 文件（含 [PATCH] 注释）
│   ├── main.lua                    # 跳过新手引导、绕过签名校验、空场景兜底、史莱姆注入与 hook
│   ├── channel.lua                 # 渠道开关（IS_EGAME=false, OPEN_ALL_LEVEL=true）
│   └── app/
│       ├── config.lua              # UI 资源与活动配置
│       ├── Global.lua              # Global.pay() 直接回调模拟成功（绕过 EgamePay）
│       └── views/
│           ├── LevelLoadingScene.lua  # 每次进关重置 _G.SLIME_LEVEL
│           └── LoadingScene.lua       # demon_019 加载时按概率替换为 demon9999 图集
├── custom_assets/
│   └── demon9999/                  # 新增史莱姆动画与纹理资产（demon9999.csb / .plist / .png）
├── data/
│   └── data_stats.json             # APK 内全部 39 张数据表的真实字节数、ID 数量与中文样本
└── tools/
    ├── rxatm_save_codec.py         # user.db（Base64 JSON）编解码与摘要工具
    ├── inspect_rxatm_apk.py        # APK Lua 编码分布与补丁标记扫描工具
    └── repack_sign_rxatm.py        # 注入补丁并执行 zipalign + V1/V2/V3 签名工具
```

---

## 快速上手

```bash
# 1. 检查 APK 补丁与 Lua 编码分布
python3 tools/inspect_rxatm_apk.py HotBloodUltraman_v2.0.0_revived.apk

# 2. 查看或编辑从设备拉取的存档 user.db
python3 tools/rxatm_save_codec.py summary user.db
python3 tools/rxatm_save_codec.py decode user.db -o user.json
```

详细技术分析与重打包步骤见：
- [逆向工程与复活拆解文档](docs/REVERSE_ENGINEERING.md)
- [游戏玩法与数据资源统计](docs/GAMEPLAY_AND_SYSTEMS.md)
- [维护、改参、存档编辑与重打包指南](docs/MAINTENANCE_AND_DEPLOY.md)

---

## 免责声明

本项目仅供老游戏保存、逆向工程学习与技术研究交流使用；原游戏名称、角色形象、美术与音频素材版权均归原权利人所有。请勿用于任何商业用途。
