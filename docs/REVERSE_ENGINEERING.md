# 《热血奥特超人》逆向工程与复活拆解

本文档基于从逍遥模拟器实机拉取的 `base.apk`（`com.shoumeng.rxatm.egame` v2.0.0）及其运行时数据文件直接分析整理，仅记录可验证的事实。

---

## 1. 基础信息与技术栈

| 项目 | 实测值 |
| :--- | :--- |
| 包名 / 版本 | `com.shoumeng.rxatm.egame` / `2.0.0` (`versionCode=200`) |
| SDK 范围 | `minSdk=9` |
| 入口 Activity | `cn.egame.terminal.paysdk.EgameLaunchActivity` → `org.cocos2dx.lua.AppActivity` |
| 游戏引擎 | Cocos2d-x + LuaJIT (`lib/armeabi/libcocos2dlua.so`, `10,278,152` B) |
| ZIP 结构 | `3,101` 个条目，未压缩总计 `70,711,082` B |
| Lua 脚本编码 | 共 `269` 个 `.lua`：`263` 个 LuaJIT 字节码（`1b 4c 4a`）+ **`6` 个明文 Lua** |
| 原生库 | `libcocos2dlua.so`, `libegamepay_dr2.so`, `libBugly.so`, `libbd_wsp_v1_0.so`, `libdserv.so`, `libentryexstd.so`, `libplugin_phone.so`, `libusedes.so`, `libypiap.so` |
| APK 签名 | `CN=rxatm, OU=rev, O=rev, L=CN, ST=CN, C=CN`（RSA 2048，V1+V2+V3 均通过，`META-INF/RXATM.RSA` 时间戳 `2026-11-19 19:00:00`） |

> 注：原包内绝大多数脚本与数据表保持原版 LuaJIT 字节码（时间戳 `2016-03-01`），修改者直接将要调整的 **6 个核心 Lua 脚本替换为明文** 放入 `assets/src/`，利用 Cocos2d-x Lua loader 同时兼容明文与字节码的特性完成轻量级热补丁式复活。

---

## 2. 已验证的五大补丁拆解

### 2.1 内购离线模拟（`client_patches/app/Global.lua` L137–L148）
原版通过 `luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "pay", ...)` 调用中国电信爱游戏 `EgamePay.pay()`。因计费服务端已下线，支付恒返回 `payFailed`（`游戏已下线，不可正常计费。`）。

补丁在 `Global.pay(arg_2_0, arg_2_1)` 内直接注入：
```lua
do
    var_2_0("1")
    return
end
```
直接触发成功回调（派发 `CZCG` 事件、调用 `Global.payFinished` 并执行 `cb(id, true)`），无需修改 Java/Smali 层的 `EgamePay` 代码。实机截图 `04_shop.png` 中右下角「已充值：24元」即验证该逻辑已在运行中生效。

### 2.2 跳过原生签名校验 + 空场景兜底（`client_patches/main.lua` L153–L170）
1. 原版启动时通过 `LuaJavaBridge.callStaticMethod("org.cocos2dx.lua.AppActivity", "handleCheckSignKeyId", ...)` 校验证书 SHA-1 哈希是否位于白名单 `var_0_2` 中。因重打包换用了自签证书 `CN=rxatm`，补丁直接替换为 `var_0_1 = true`。
2. 原版依赖校验失败路径创建首个场景，改造后直接进入 `MyApp:run()` 会因 `Director` 缺少 `runningScene` 导致 `WelcomeScene` 无法 `replaceScene`，因此补丁显式创建空场景并调用 `runWithScene` / `replaceScene`。

### 2.3 关闭新手引导（`client_patches/main.lua` L19–L20）
```lua
SHIELDING_GUIDE = true   -- WelcomeScene 直接进 LoginScene，跳过 level 50 新手引导关卡
IS_NEW_GUIDE_2  = false  -- 关闭战斗关卡内的新版引导弹窗
```
此外，`client_patches/channel.lua` 中置有 `IS_EGAME = false`、`OPEN_ALL_LEVEL = true`、`IS_ATMCZ = true`、`IS_ENCODE = true`。

### 2.4 自定义「史莱姆」换皮怪物 Mod
由 3 处 Lua 补丁与 3 个新增资源协同完成：
- **新增资产**（时间戳 `2026-11-19 19:00:00`）：`assets/res/anim/enemy/demon9999.{csb,plist,png}`（已归档至 `custom_assets/demon9999/`）。
- **`main.lua` L22–L104**：
  - 定义 `SLIME_SPAWN_CHANCE = 0.2`（20% 概率整关变为史莱姆关）。
  - 利用 Lua `require` 缓存机制，在 Reader 读取前向 `res.data.EnemyPropData.enemyProp` 追加 `id_99999`（名称 `史莱姆`，`hp=5000`, `attack=400`, `img="demon_019"`），保留原版 `1,573` 条记录不动。
  - Hook `MainMap.getEnemyData()`：当 `_G.SLIME_LEVEL` 为真时，将本波敌人全部改写为 `id = 99999`。
  - 写入调试日志到可写目录 `files/slime_debug.txt`。
- **`app/views/LevelLoadingScene.lua` L9**：每次进关重置 `_G.SLIME_LEVEL = nil`。
- **`app/views/LoadingScene.lua` L143–L157**：加载 `demon_019` 骨架时按 `SLIME_SPAWN_CHANCE` 投骰；命中后将纹理与 plist 切换为 `demon99990.png` / `demon99990.plist`，同时复用原版 `demon_019.csb` 骨骼，避免同屏抢占纹理。

### 2.5 运行时日志验证
设备 `/data/data/com.shoumeng.rxatm.egame/files/slime_debug.txt` 实测内容：
```text
=== main.lua reached ===
EnemyPropData type=table
enemyProp count before=1573
injected=true
getEnemyData hook OK (texture-swap mode)
PATCH OK
```

---

## 3. 本地存档与配置格式

- **`files/user.db` / `user_copy.db`**：并非 SQLite 数据库，而是纯 **Base64 编码的 UTF-8 JSON**（含 `50` 个顶层字段，如 `level`, `coins`, `diamonds`, `combat`, `equiment`, `skills`, `fam`, `yb`, `vipInfo`, `achieveSystem`, `shopBuyHistory` 等）。可使用 [`tools/rxatm_save_codec.py`](../tools/rxatm_save_codec.py) 编解码。
- **`files/notices.db`**：明文 JSON，存储公告文本（如「充值返利」「坚持30分钟」「去吧奥特曼」）。
- **`shared_prefs/Cocos2dxPrefsFile.xml`**：Cocos2d-x `UserDefault` 开关与时间记录（音效、BGM、每日在线时长、礼包倒计时等）。
- **Java 层未改**：反编译 `org.cocos2dx.lua.AppActivity` 可见 `pay()`、`exit()` 仍保留原版爱游戏 SDK 调用逻辑；全部破解均发生在 Lua 层。
