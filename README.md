# LC Anomaly HAR Patch

RimWorld 1.7 的可选种族贴图包。安装后直接装备 LC Abnormalities 的通用 E.G.O，角色转身、换装和读档时由 LC Anomaly Core 选择对应贴图。

## 安装与适配范围

1. 启用 Harmony、Humanoid Alien Races 和需要的种族及其前置。只需启用你正在使用的种族。
2. 按顺序启用 [LC Anomaly Core](https://github.com/Rimworld-LCAnomaly-Team/LC-Anomaly-Core)、[LC Abnormalities](https://github.com/Rimworld-LCAnomaly-Team/LC-Abnormalities) 和本补丁。补丁放在种族之后。
3. 本补丁本身不要求 Anomaly DLC。种族模组的额外依赖以各自的发布页为准。

| 种族 | 专属体型 | 专属服装 | 专属饰品 | 上游依赖与适配边界 |
| --- | --- | --- | --- | --- |
| Monolyn | Thin | 62 套 | 破晓、失乐园、教学用E.G.O及另 20 件 | 对工坊 3742031864 的两种计算井提供缺失父定义时的兼容处理。启用及禁用 Anomaly 均已验证建图、读档与换装 |
| Miho | Female、Thin | 62 套 | 肉食提灯、破晓、失乐园、教学用E.G.O及另 20 件 | 实验性支持。测试使用的本体 2816826107 仅声明支持到 1.6，需要 Royalty、Ideology、Biotech |
| Kiiro | Female | 62 套 | 肉食提灯、破晓、失乐园、教学用E.G.O | 需要 Ancot Library |
| Milira | Female | 62 套 | 破晓、失乐园、教学用E.G.O | 需要 Ancot Library、Royalty、Biotech |

四族各支持 62 套防具及破晓、失乐园、教学用E.G.O三件饰品，Miho 和 Kiiro 另有肉食提灯饰品，Miho 和 Monolyn 各适配 20 件常规饰品，共 302 条种族装备对应关系。五种种族与体型组合使用 930 张防具贴图，另有 162 张饰品贴图，共 1,092 张。每件装备提供南、东、北三个方向，西向镜像东向。

教学用E.G.O的黄白护具与碰撞测试徽章分别配有 15 张和 12 张三向图。徽章按头部饰品定位，Miho 两种体型共用一套徽章。

失乐园新增 15 张防具和 12 张背翼贴图。白翼位于员工左肩，能与右肩的破晓同时佩戴。Miho Thin 单独绘制平直上衣，前后视图区分近腿与远腿，侧视图保留两条腿。更新时请同步更新 LC Anomaly Core 和 LC Abnormalities。

银河之子、无名怪婴、雪橇鲁道夫和棘刺公交各有一套防具，四族共新增 60 张三向贴图。Miho 与 Monolyn 为这四件饰品各提供三向图，合计新增 24 张，仍由种族本身决定能否佩戴。Miho Thin 单独核对平直的胸口和裙摆下的分腿透视。

白雪公主的苹果至樱下墓两批共有 17 套防具，本补丁覆盖其中全部 17 套，合计新增 255 张三向贴图。次元衍射变体没有对应防具，1.76兆赫仅有防具和饰品。两批的常规饰品沿用种族本身的佩戴规则。Miho 和 Monolyn 使用各自的眼位、耳位、胸口及袖口坐标，新增的 32 条饰品映射均设置 `allowWear=false`，仅替换穿戴图形。

未找到匹配体型时，Monolyn 回退至 Thin，其余三族回退至 Female。专属穿戴许可仅对表内装备生效，其他物品沿用原有穿戴限制和绘制规则。Kiiro 与 Milira 的其余饰品仍受种族白名单限制。

### 墨族计算井与饰品

仅在启用了 Monolyn 且上游计算井仍依赖缺失的 `EndlessPit` 父定义时，补丁为 `MNWell3x3c` 和 `MNWell3x3cNew` 改用原版基础建筑和静态贴图。此时若 `Shard` 也缺失，两座井及配套建造器的建造配方各用 1 个高级零部件代替 1 个碎片，旧井的燃料和新井的维修材料一并替换。存在原父定义时沿用原有着色器、碎片和配方。补丁不创建同名 DLC 定义，也不改变其他物品或商人的材料。

两种井的生成、贴图、配方、燃料或维修材料以及读档由 Core 的 `CalculationWellValidation.cs` 检查。四族实测中仍有上游的缺失 DLC 引用、音效和翻译诊断。通过换装和计算井检查仅说明这些功能可用。

冰雪女皇决斗奖励遵守各族的穿戴限制。不能佩戴或已有互斥饰品时，奖励优先落在获奖者附近。若地面不可用，再尝试随身库存。自动测试还会向同一人发两次奖励，确认未替换首件且总数为两件。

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
- 迁移范围固定为 25 个旧物品定义，包括 Miho 的 22 件服装、Kiiro 的肉食提灯防具和饰品、Milira 的肉食提灯防具。转换后沿用物品编号，更新装备定义及对应引用，保留原物品的其他 XML 字段。Kiiro 与 Milira 新适配的防具直接使用通用物品，无需改档。
- 每座已放置的旧转换台按原建造成本在原地退回 50 塑钢，移除台内旧订单。已放下的转换在制品在原地恢复其原始 E.G.O 原料，取消加工进度。
- 遇到仍在工作的角色、外部任务引用、收起的转换台或原料异常的在制品，工具会拒绝不安全的转换。请先在旧版处理提示所指的对象。工具不负责其他模组的存档迁移。
- 用原模组列表和更新后的 LC 模组打开副本。核对角色、库存和退还物品后另存，再重新载入。原档应保留到确认无误后。

## 维护与验收

新绘、改图和更新上游种族后，按 [E.G.O 防具贴图审查规范](Tools/1.7/ApparelArtReview.md) 检查身体中线、胸廓、覆盖、透视与游戏实穿。配套的 [检查脚本](Tools/1.7/ReviewApparel.py) 可从种族原图生成轮廓叠图和逐图记录。

`LoadFolders.xml` 根据种族包 ID 加载 `HAR/1.7/<Race>/Defs`。发布时需要同时保留 `HAR`、`Cont`、`About`、`1.7` 和 `LoadFolders.xml`。补丁自身没有运行时 DLL。

防具沿用 `Apparel_<Set>Suit` 定义。贴图按 `Cont/Textures/Anomaly/<Set>/<Race>/Apparel/<Set>Suit_<Body>_<direction>.png` 命名，XML 的 `wornGraphicPath` 填到 `Anomaly/<Set>/<Race>/Apparel/<Set>Suit`。

四族防具均使用 512 × 512 透明 PNG。每套的剪裁、配色和标志取自对应异想体和原作 E.G.O。例如，稻草人的「猎头长耙」用格纹、草束和补丁，幸灾乐祸的「凝视」用镜头、风箱和铆接甲片。同一套防具按种族调整衣长、袖型和装饰位置。Miho 的 Female 与 Thin 分别适配胸腰和腿部，背面共用相同的身体轮廓。

正面和背面分别叠合对应种族的原始身体，按领口、躯干和腰线校准衣身，再核对下摆与双腿的相对位置。单侧披风、袖爪、斜挎带和挂件不参与居中。领口被装饰遮挡时，可用领带或背部脊线辅助定位。检查正面胸甲时，先移开披风和弹带，逐行比较身体中线到两侧的距离，核对胸廓最宽处的高度及两侧收腰的弧线，再叠回装饰检查实穿效果。

Miho Thin 按平胸体型绘制。正面衣片避免成对的球形高光和胸下弧线，侧面贴身层从锁骨到腰部平顺过渡。按 [Thin 正侧面检查规则](Tools/1.7/ApparelArtReview.md#miho-thin-必须按平胸体型绘制) 将衣身与独立配件分开核对。

绘制 Miho 鞋靴时，先画远腿，再叠近腿。正面以画面右腿为近腿，背面以画面左腿为近腿，朝右的侧面要保留右上方露出的远腿。两腿的长度、宽度和遮挡关系以对应体型的原图为准。靴口和鞋尖沿腿部外沿收边，扣件、绑带和其他装饰分别固定在各自的腿上。

当前版本直接维护上述 PNG。保留在 `Tools/1.7` 中的 `GenerateEgoArt_*.ps1` 用于查阅旧版工艺，默认运行会用旧图覆盖现版。复用旧图层时请用 `-Root` 指向独立工作目录。新增或修改防具时，检查肩线以下的身体覆盖、两侧朝向、靴口与腿部的贴合，以及背面的发型、尾巴和翅膀遮挡。

在本仓库目录使用 Core 的隔离测试，`$core` 指向同级 Core 仓库。完整四族组合依赖所有测试种族及其前置。单独测试可以选 `-Suite Miho`、`-Suite Ancot` 或 `-Suite Monolyn`。只使用本机已安装且满足前置条件的组合。

```powershell
$core = '../LC Anomaly Core'
$test = Join-Path $core 'Tools/1.7/RuntimeSmokeTest.ps1'
& $test -Suite Races -DlcProfile All -Language English
& $test -Suite Ancot -DlcProfile WithoutAnomaly -Language English
& $test -Suite Duel -DuelPair Mixed -DlcProfile WithoutAnomaly -Language English
& $test -Suite Duel -DuelPair Restricted -DlcProfile WithoutAnomaly -Language English -WithCE
```

决斗测试在第 103 刻保存，重启后检查第 120、180 刻交锋以及两件决斗饰品的归属。默认两名人类各佩戴一件。`Mixed` 使用人类与 Milira，预期一件穿戴、一件落地。`Restricted` 使用 Kiiro 与 Milira，预期两件均落地。两种 HAR 组合需要 Ancot、Kiiro、Milira 和 HAR。`Ancot` 与 `Races` 另行检查重复发放不替换首件、无地图时禁穿物品由背包接收。

四族测试为每种种族与体型组合各生成一名员工，核对 HAR 穿戴许可、实际穿戴、三向贴图及四向渲染。每轮应有 403 次换装、1,612 次方向渲染。保存后重新读取五名员工的肉食提灯装备，再重复换装。单独测试 Kiiro 与 Milira 时，每轮应有 137 次换装、548 次方向渲染。

可将 `LC17_HAR_FRAMES` 设为独立输出目录进行目检。`LC17_HAR_RENDER_SIZE` 控制测试用正方形画面的边长，默认 256 像素，可选 64 至 4096 的整数。建议用 1024 检查描边和遮挡。日志中检查 `HAR WORN`、`HAR RESTORED` 与 `HAR PASS`。种族模组自身的红字和翻译诊断需要另行核对，换装通过不能证明整个第三方组合无错。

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
