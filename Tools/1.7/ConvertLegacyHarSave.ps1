#requires -Version 7.0
<#
.SYNOPSIS
Checks a RimWorld 1.7 save for pre-2d37252 HAR items. Writes a new copy only with -OutputPath.
.EXAMPLE
pwsh -File ./ConvertLegacyHarSave.ps1 -InputPath colony.rws -OutputPath colony-migrated.rws
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$InputPath,
    [string]$OutputPath
)
$ErrorActionPreference = 'Stop'
$source = (Get-Item -LiteralPath $InputPath -ErrorAction Stop).FullName
$target = if ($OutputPath) { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath) }
if ([IO.Path]::GetExtension($source) -ine '.rws' -or ($target -and [IO.Path]::GetExtension($target) -ine '.rws')) {
    throw 'Only RimWorld .rws files are accepted.'
}
if ($target -and (Test-Path -LiteralPath $target)) { throw 'Output already exists. Select a new save name.' }

# One XML pass over potentially large saves. Keep the 25 retired Def names fixed even when more races are added.
if (-not ('LC17LegacyHarSave' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Xml;
using System.Xml.Linq;

public sealed class LC17LegacyHarSave
{
    const string Bench = "LC_EGOConvertBench", Unfinished = "LC_UnfinishedApparelEGO";
    const string Worker = "LC_HAR_EgoConvertBenchBill";
    static readonly string[] Miho = {
        "OneSin", "MeatLantern", "Laetitia", "NothingThere", "BurrowingHeaven", "FairyFestival",
        "WellCheers", "PunishingBird", "VoidDream", "ScorchedGirl", "DerFreischutz", "FuneralOfDeadButterflies",
        "SnowQueen", "AllAroundHelper", "JudgementBird", "BigBird", "LittleRedRidingHoodedMercenary",
        "Schadenfreude", "Ppodae", "WarmHeartedWoodsman", "FragmentOfTheUniverse", "ScarecrowSearchingForWisdom"
    };
    static readonly Dictionary<string,string> Names = Miho.Select(n => "Apparel_" + n + "Suit_Miho")
        .Concat(new[] { "Apparel_MeatLanternSuit_Kiiro", "Accessory_MeatLantern_Kiiro", "Apparel_MeatLanternSuit_Milira" })
        .ToDictionary(s => s, s => s.Substring(0, s.LastIndexOf('_')));
    static readonly Regex ItemId = new Regex(@"^(Thing_)?((?:Apparel|Accessory)_\w+_(?:Miho|Kiiro|Milira))([0-9]+)$");

    public int Equipment, Filters, References, Benches, UnfinishedItems;
    public bool Changed => Equipment + Filters + References + Benches + UnfinishedItems > 0;
    public bool Written { get; private set; }

    public void Convert(string source, string target)
    {
        XDocument doc;
        using (var xml = XmlReader.Create(source, new XmlReaderSettings { DtdProcessing = DtdProcessing.Prohibit }))
            doc = XDocument.Load(xml, LoadOptions.PreserveWhitespace);
        var game = doc.Element("savegame")?.Element("game");
        var version = (string)doc.Root?.Element("meta")?.Element("gameVersion");
        if (game == null || version == null || !version.StartsWith("1.7.", StringComparison.Ordinal))
            throw new InvalidDataException("Expected an uncompressed RimWorld 1.7 save.");

        // Only built benches and dropped work pieces are safe to retire without touching active jobs.
        foreach (var def in game.Descendants("def").Where(e => e.Value == Bench || e.Value == Unfinished).ToList())
            Retire(def.Parent, def.Value);

        foreach (var node in game.Descendants().Where(e => !e.HasElements && !e.IsEmpty).ToList())
        {
            string value = node.Value;
            if (value.Length > 250 || value.Length < 10) continue;
            bool filter = node.Name == "li" && node.Parent.Name == "allowedDefs";
            if (Names.TryGetValue(value, out string replacement))
            {
                if (filter && node.Parent.Elements("li").Any(li => li.Value == replacement)) node.Remove();
                else node.Value = replacement;
                if (node.Name == "def") Equipment++;
                else Filters++;
                continue;
            }
            if (filter && (value == Bench || value == Unfinished ||
                value == "Blueprint_" + Bench || value == "Frame_" + Bench))
            {
                node.Remove();
                Filters++;
                continue;
            }
            if (value.Contains(Bench) || value.Contains(Unfinished) || value == Worker ||
                (value.StartsWith("Make_", StringComparison.Ordinal) && Names.ContainsKey(value.Substring(5))))
                throw new InvalidDataException("Unresolved legacy job, building or recipe: " + value +
                    ". Cancel work and unpack or remove the bench in the old version first.");
            var match = ItemId.Match(value);
            if (match.Success && Names.TryGetValue(match.Groups[2].Value, out replacement))
            {
                node.Value = match.Groups[1].Value + replacement + match.Groups[3].Value;
                References++;
            }
        }
        if (!Changed || string.IsNullOrEmpty(target)) return;
        // Never open the input or an existing save for writing, including a concurrent creation.
        using (var file = new FileStream(target, FileMode.CreateNew, FileAccess.Write, FileShare.None))
        using (var xml = XmlWriter.Create(file, new XmlWriterSettings { Encoding = new UTF8Encoding(false), NewLineHandling = NewLineHandling.Entitize }))
            doc.Save(xml);
        Written = true;
    }

    void Retire(XElement item, string legacy)
    {
        string id = (string)item.Element("id");
        if (item.Name != "thing" || item.Parent.Name != "things" || item.Parent.Parent?.Parent?.Name != "maps" ||
            item.Element("pos") == null ||
            item.Element("map") == null || id == null || !Regex.IsMatch(id, "^" + legacy + "[0-9]+$"))
            throw new InvalidDataException("Cannot safely convert a packed, carried or unplaced " + legacy + ".");
        XElement result;
        if (legacy == Bench)
        {
            // Original 1x1 bench cost exactly 50 plasteel. The obsolete bills disappear with it.
            result = new XElement("thing", new XAttribute("Class", "ThingWithComps"),
                new XElement("def", "Plasteel"), new XElement("id", "Plasteel" + id.Substring(legacy.Length)),
                new XElement("stackCount", 50));
            Benches++;
        }
        else
        {
            // Reuse the original ingredient (including its ID, quality, health and comps), never mint new gear.
            var ingredients = item.Element("ingredients")?.Elements().ToList();
            var gear = ingredients?.Count == 1 ? ingredients[0] : null;
            string def = (string)gear?.Element("def");
            if (def == null || !Names.ContainsValue(def) ||
                !Regex.IsMatch((string)gear.Element("id") ?? "", "^" + def + "[0-9]+$") ||
                ((int?)gear.Element("stackCount") ?? 1) != 1)
                throw new InvalidDataException("Expected one intact E.G.O ingredient in " + id + ".");
            result = new XElement("thing", new XAttribute("Class", "Apparel"), gear.Elements());
            result.Elements("map").Remove();
            result.Elements("pos").Remove();
            UnfinishedItems++;
        }
        result.Add(item.Element("map"), item.Element("pos"));
        item.ReplaceWith(result);
    }
}
'@
}

$report = [LC17LegacyHarSave]::new()
$report.Convert($source, $target)
$report
