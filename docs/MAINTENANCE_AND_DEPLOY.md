# 《热血奥特超人》维护、改参、存档编辑与重打包指南

## 1. 环境准备

- Python 3.8+（仅使用标准库，无需 `pip install`）
- Android SDK `build-tools`（含 `zipalign` 与 `apksigner`）及 JDK `keytool`
- `adb`（可选，用于真机/模拟器安装与拉取存档）

## 2. 常用修改点

- **调整史莱姆刷出概率**：修改 [`client_patches/main.lua`](../client_patches/main.lua) 中的 `SLIME_SPAWN_CHANCE = 0.2`（`0` 为关闭，`1.0` 为必出）。
- **调整史莱姆属性**：修改 `main.lua` 中 `EPD.enemyProp["id_99999"]` 的 `hp`、`attack`、`speed` 等字段。
- **恢复或关闭新手引导**：修改 `main.lua` 中的 `SHIELDING_GUIDE` 与 `IS_NEW_GUIDE_2`。
- **自定义内购逻辑**：修改 [`client_patches/app/Global.lua`](../client_patches/app/Global.lua) 的 `Global.pay()`。

## 3. 生成签名密钥并重打包 APK

```bash
# 首次生成自签密钥库（请勿提交 .keystore 到 Git）
keytool -genkeypair -v -keystore rxatm.keystore -alias rxatm -keyalg RSA -keysize 2048 -validity 36500

# 注入 client_patches/ 与 custom_assets/demon9999/，并执行 zipalign + V1/V2/V3 签名
python3 tools/repack_sign_rxatm.py \
  --base-apk HotBloodUltraman_v2.0.0_revived.apk \
  --out-apk dist/HotBloodUltraman_custom.apk \
  --ks rxatm.keystore \
  --alias rxatm \
  --ks-pass <你的密码> \
  --key-pass <你的密码>
```

> 若修改了签名证书，原机覆盖安装会报 `INSTALL_FAILED_UPDATE_INCOMPATIBLE`，需先卸载旧版或保留原签名密钥库。

## 4. 备份与编辑本地存档（需 Root 或可调试环境）

```bash
adb pull /data/data/com.shoumeng.rxatm.egame/files/user.db ./user.db
python3 tools/rxatm_save_codec.py decode user.db -o user.json
# 修改 user.json 后重新编码
python3 tools/rxatm_save_codec.py encode user.json -o user_mod.db
```
