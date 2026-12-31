# 护肤打卡 · 原生 SwiftUI 版

纯原生 SwiftUI（iOS 26+）的护肤打卡 App，替代此前的 HTML / Capacitor 网页壳版。数据以单文件 JSON 存于 Application Support，不走 SwiftData。

- Bundle ID：`com.chen.skincarecheckin.native`（与 LC 里已有的 `com.chen.skincarecheckin` 并存）
- 显示名：护肤打卡
- 部署目标：iOS 26.0（Liquid Glass：`glassEffect` / 原生 `Tab`）
- 4 个 Tab：今天 / 计划 / 复盘 / 我的

## 构建（GitHub Actions 云编译未签名 IPA）

1. 推送到 `main` 分支会触发 `.github/workflows/ios-native.yml`；也可在 Actions 页手动 Run workflow。
2. 流程：选 Xcode ≥ 26 → `brew install xcodegen` → `xcodegen generate` → `xcodebuild`（未签名）→ 打包 `SkincareCheckin-native-unsigned.ipa` → Artifact + Release（tag `native-build-<run_number>`）。
3. 下载 IPA → LiveContainer → Apps → ＋ → 导入。

## 本地生成工程（需要 Mac + Xcode 26+）

```bash
brew install xcodegen
xcodegen generate
open SkincareCheckin.xcodeproj
```

## 数据与导出

- 数据文件：`Application Support/SkincareCheckin/data.json`（每次改动自动原子写入）。
- 「我的」页可导出 JSON 备份、CSV 表格（Numbers / Excel 可打开），并可从 JSON 导入恢复。
- 覆盖安装新 IPA 数据保留；删除 App 会丢数据，重要记录先导出。

## 文案口径（已确认变更）

- 防晒：by365（Naris 娜丽丝），粉感/哑光或无色啫喱 70g，避开提亮款；玉泽 SPF42 已作废不再买。
- 传明酸：Sounderone 5% 用完可换拜瑞格（BioRegen，3% 传明酸 + 5% 烟酰胺 + 1% CLAIR BLANCHE-II），先耳后测 5% 烟酰胺耐受，只接替周二/五淡印夜红印位置，不与优色林光引叠同一点。
- 控油水：无语绿茶用完可换溪木源层孔菌控油水（无酸、含香精，舒缓水，不替代水杨酸/阿达帕林）。
