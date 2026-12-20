# LC Anomaly HAR Patch

RimWorld 1.7 的可选种族贴图包。安装后直接装备 LC Abnormalities 的通用 E.G.O，角色转身、换装和读档时由 LC Anomaly Core 选择对应贴图。

## 安装与适配范围

1. 启用 Harmony、Humanoid Alien Races 和需要的种族及其前置。只需启用你正在使用的种族。
2. 按顺序启用 [LC Anomaly Core](https://github.com/Rimworld-LCAnomaly-Team/LC-Anomaly-Core)、[LC Abnormalities](https://github.com/Rimworld-LCAnomaly-Team/LC-Abnormalities) 和本补丁。补丁放在种族之后。
3. 本补丁本身不要求 Anomaly DLC。种族模组的额外依赖以各自的发布页为准。

| 种族 | 专属体型 | 专属服装 | 专属饰品 | 上游依赖与适配边界 |
| --- | --- | --- | --- | --- |
| Monolyn | Thin | 22 套 | 无 | 上游已有 1.7 版。部分版本存在神名生成及音效引用警告 |
| Miho | Female、Thin | 22 套 | 肉食提灯 | 实验性支持。测试使用的本体 2816826107 仅声明支持到 1.6，需要 Royalty、Ideology、Biotech |
| Kiiro | Female | 肉食提灯 | 肉食提灯 | 需要 Ancot Library |
| Milira | Female | 肉食提灯 | 无 | 需要 Ancot Library、Royalty、Biotech |

当前覆盖 48 条种族装备对应关系、210 张穿戴贴图。西向复用东向镜像。表外物品沿用原有穿戴限制和绘制规则。未找到匹配体型时，Monolyn 回退至 Thin，其余三族回退至 Female。种族专属白名单仅对已映射物品生效，其他种族或未覆盖的 E.G.O 可能无法穿戴。服装改版不会更换现有装备的物品类型。

## 旧测试存档迁移

使用现行通用 E.G.O 的存档可以直接加载。只有曾使用 1.7 测试版独立种族装备或 E.G.O 转换台的玩家需要检查旧档。迁移工具随本仓库的 `Tools/1.7` 提供，使用 PowerShell 7。工具仅接受标准 XML 格式的 1.7 存档。

先留存原档和旧版模组。若仍能打开旧版，取消转换工作和订单，放下搬运中的物品，展开缩小的转换台，清理待建蓝图或施工框架，然后另存。退出游戏，在本仓库目录执行以下命令。示例中的文件名请替换为实际存档名。

```powershell
$saves = Join-Path $env:USERPROFILE 'AppData/LocalLow/Ludeon Studios/RimWorld by Ludeon Studios/Saves'
$old = Join-Path $saves 'Colony.rws'
$new = Join-Path $saves 'Colony-HAR.rws'
# 只检查并列出受影响的对象和引用
& ./Tools/1.7/ConvertLegacyHarSave.ps1 -InputPath $old
# 确认需要迁移时使用全新文件名输出副本
& ./Tools/1.7/ConvertLegacyHarSave.ps1 -InputPath $old -OutputPath $new
```

- `Changed=False` 表示没有匹配的历史记录，无需迁移，也不会输出文件。`Written=True` 表示已经写入独立副本。原档与目标位置的既有文件均不会被覆盖。
- 工具识别旧版 22 件 Miho 服装、两件 Kiiro 装备和一件 Milira 服装。转换后沿用物品编号，更新装备定义及对应引用，保留原物品的其他 XML 字段。
- 每座已放置的旧转换台按原建造成本在原地退回 50 塑钢，移除台内旧订单。已放下的转换在制品在原地恢复其原始 E.G.O 原料，取消加工进度。
- 遇到仍在工作的角色、外部任务引用、收起的转换台或原料异常的在制品，工具会拒绝不安全的转换。请先在旧版处理提示所指的对象。工具不负责其他模组的存档迁移。
- 用原模组列表和更新后的 LC 模组打开副本。核对角色、库存和退还物品后另存，再重新载入。原档应保留到确认无误后。

## 维护与验收

`LoadFolders.xml` 根据种族包 ID 加载 `HAR/1.7/<Race>/Defs`。发布时需要同时保留 `HAR`、`Cont`、`About`、`1.7` 和 `LoadFolders.xml`。补丁自身没有运行时 DLL。

在本仓库目录使用 Core 的隔离测试，`$core` 指向同级 Core 仓库。完整四族组合依赖所有测试种族及其前置。单独测试可以选 `-Suite Miho`、`-Suite Ancot` 或 `-Suite Monolyn`。只使用本机已安装且满足前置条件的组合。

```powershell
$core = '../LC Anomaly Core'
$test = Join-Path $core 'Tools/1.7/RuntimeSmokeTest.ps1'
& $test -Suite Races -DlcProfile All -Language English
```

四族测试为每个种族和体型各生成一名员工，核对 HAR 穿戴许可、实际穿戴、三向贴图及四向渲染。保存后重新读取五名员工的肉食提灯装备，再重复换装。可将 `LC17_HAR_FRAMES` 设为独立输出目录进行目检。日志中检查 `HAR WORN`、`HAR RESTORED` 与 `HAR PASS`。种族模组自身的红字和翻译诊断需要另行核对，换装通过不能证明整个第三方组合无错。

测试还调用原版地图渲染入口绘制已穿戴的肉食提灯套装。`HAR FALLBACK` 表示用未适配体型 Hulk 查询贴图时回退到预期的 Female 或 Thin。`HAR UNMAPPED` 检查无专属贴图的一罪与百善饰品仍走默认图形，补丁没有额外放开白名单。若上游种族限制穿戴，只验证权限和默认路径，跳过该饰品的实穿。

迁移验收使用上述隔离测试生成的地图，合成历史物品和转换台，在全新目录中生成回读副本。测试同时检查 25 件旧装备及其 ID、引用、禁止覆盖、拒绝未完成工作与二次运行的一致性。独立的 XML 样本验证仓库物品、储存筛选器、运输队成员库存、禁止出售和待卸货引用，核对编号、品质等字段是否保留。该样本不进入游戏回读副本，无法代表所有玩家的历史存档。

```powershell
$base = Join-Path $core '.runtime-test-1.7/Races-All-English/Saves/LC17_Validation.rws'
$out = Join-Path $core ".runtime-test-1.7/har-migration-$([guid]::NewGuid())"
$fixture = & ./Tools/1.7/TestLegacyHarSave.ps1 -BaseSave $base -OutputDirectory $out
$fixture
$env:LC17_HAR_LEGACY_BENCH_ID = $fixture.BenchId
try {
    & $test -Suite Races -DlcProfile All -Language English -LoadSave $fixture.Save
} finally {
    Remove-Item Env:LC17_HAR_LEGACY_BENCH_ID -ErrorAction SilentlyContinue
}
```

读档日志还应有 `HAR MIGRATION PASS`，确认塑钢数量、原始服装编号和物品落点。
