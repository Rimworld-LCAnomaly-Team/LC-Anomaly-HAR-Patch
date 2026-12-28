param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path,
    [string]$MonolynTexRoot = 'e:\SteamLibrary\steamapps\workshop\content\294100\3742031864\Common\Textures\Things\Races\Monolyn'
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'MonolynEgoArtCommon.ps1')

Add-Type -ReferencedAssemblies @('System.Drawing', $script:MonolynCommonDll) -TypeDefinition @'
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using MonolynArt;

public static class MonolynGroup5Suits {
    // Direction 1 Monochrome Gothic:
    // 0: Ppodae (SO CUTE!!!), 1: WarmHeartedWoodsman (Logging), 2: FragmentOfTheUniverse (Universe), 3: ScarecrowSearchingForWisdom (Harvest)

    static void DrawPaw(Graphics g, float x, float y, float s) {
        var st = g.Save();
        g.TranslateTransform(x, y);
        g.ScaleTransform(s, s);
        Canvas.Oval(g, "#FAF9FC", -14, -14, 28, 28, 2.0f);
        Canvas.Oval(g, "#EB7E92", -6.5f, -1, 13, 10, 1.4f);
        Canvas.Oval(g, "#EB7E92", -9.5f, -7.5f, 4.5f, 5.5f, 1.0f);
        Canvas.Oval(g, "#EB7E92", -2.2f, -9.5f, 4.5f, 5.5f, 1.0f);
        Canvas.Oval(g, "#EB7E92", 5, -7.5f, 4.5f, 5.5f, 1.0f);
        g.Restore(st);
    }

    static void DrawHeartCore(Graphics g, float x, float y, float s) {
        var st = g.Save();
        g.TranslateTransform(x, y);
        g.ScaleTransform(s, s);
        Canvas.Oval(g, "#1B1D23", -15, -15, 30, 30, 2.2f);
        Canvas.Heart(g, 0, -1, 1.05f, "#E23442");
        Canvas.Oval(g, "#FFA2AA", -6.5f, -7, 4.5f, 4.5f);
        g.Restore(st);
    }

    static void DrawPpodae(Graphics g, string dir) {
        string jacket = Canvas.ShortJacketSil(dir, 358f);
        Canvas.OuterInk(g, new[] { Canvas.ShortJacketSil(dir, 384f), Canvas.TallBootsSil(dir) }, 13.0f);
        Canvas.DrawTrousersAndBoots(g, dir, "#242630", "#13141A", "#191A21", "#0D0E13", "#C92B38", 326f);
        Canvas.Grad(g, jacket, "#FAF9FC", "#DFE0E8", 200, 200, 310, 362, 2.4f);

        if (dir == "south") {
            Canvas.Shape(g, "M 204 314 L 308 314 L 310 328 L 202 328 Z", "#C92B38", 2.0f);
            Canvas.Shape(g, "M 248 313 L 264 313 L 264 329 L 248 329 Z", "#D9B35C", 1.8f);
            Canvas.Line(g, "M 224 214 L 238 314 M 288 214 L 274 314", "#C92B38", 4.0f);
            DrawPaw(g, 256, 266, 0.88f);
            Canvas.Shape(g, "M 218 206 C 234 220 278 220 294 206 L 302 224 C 280 236 232 236 210 224 Z", "#FFFFFF", 2.2f);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 204 314 L 308 314 L 310 328 L 202 328 Z", "#C92B38", 2.0f);
            Canvas.Line(g, "M 226 214 L 238 314 M 286 214 L 274 314", "#C92B38", 4.0f);
            DrawPaw(g, 256, 258, 0.78f);
        } else {
            Canvas.ClipTo(g, jacket, () => {
                Canvas.Shape(g, "M 203 312 L 302 310 L 302 324 L 202 326 Z", "#C92B38", 2.0f);
                Canvas.Line(g, "M 264 214 L 268 312", "#C92B38", 3.8f);
                DrawPaw(g, 276, 264, 0.70f);
                Canvas.Shape(g, "M 234 206 L 292 200 L 300 224 L 230 230 Z", "#FFFFFF", 2.0f);
            });
            Canvas.Shape(g, jacket, null, 2.4f);
        }
    }

    static void DrawWarmHeartedWoodsman(Graphics g, string dir) {
        string coat = Canvas.TrenchCoatSil(dir, 386f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) }, 13.0f);
        Canvas.DrawTallBoots(g, dir, "#2B2F37", "#14161B", "#3D424D", "#C92B38", 378f);
        Canvas.Grad(g, coat, "#525866", "#23262E", 200, 200, 310, 392, 2.4f);

        if (dir == "south") {
            Canvas.Shape(g, "M 222 218 L 290 218 L 286 292 L 226 292 Z", "#3A3E4A", 2.0f);
            Canvas.Line(g, "M 234 214 L 230 384 M 278 214 L 282 384", "#1A1B21", 4.6f);
            // Subtle emerald moss accents on riveted seams
            Canvas.Shape(g, "M 204 224 C 216 238 216 250 206 258 L 202 238 Z", "#429456", 1.6f);
            Canvas.Shape(g, "M 308 224 C 296 238 296 250 306 258 L 310 238 Z", "#429456", 1.6f);
            DrawHeartCore(g, 256, 254, 0.90f);
            Canvas.Collar(g, "south", "#1E2027", null);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 224 218 L 288 218 L 286 288 L 226 288 Z", "#3A3E4A", 2.0f);
            Canvas.Line(g, "M 234 214 L 230 384 M 278 214 L 282 384", "#1A1B21", 4.6f);
            Canvas.Shape(g, "M 290 222 C 280 238 284 252 298 258 L 302 232 Z", "#429456", 1.6f);
            Canvas.Collar(g, "north", "#1E2027", null);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Line(g, "M 252 214 L 240 382 M 288 214 L 278 382", "#1A1B21", 4.2f);
                Canvas.Shape(g, "M 226 228 C 236 242 236 258 224 266 L 220 242 Z", "#429456", 1.6f);
                DrawHeartCore(g, 276, 254, 0.72f);
                Canvas.Collar(g, "east", "#1E2027", null);
            });
            Canvas.Shape(g, coat, null, 2.4f);
        }
    }

    static void DrawFragmentOfTheUniverse(Graphics g, string dir) {
        string coat = Canvas.AsymCoatSil(dir, 396f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) }, 13.0f);
        Canvas.DrawTallBoots(g, dir, "#1E2029", "#0E0F15", "#EFEFF5", "#A278F2", 378f);
        Canvas.Grad(g, coat, "#2C2E3C", "#13141B", 200, 200, 310, 400, 2.4f);

        if (dir == "south") {
            Canvas.Shape(g, "M 256 218 L 304 218 L 308 386 L 244 394 Z", "#1A1B24", 1.8f);
            Canvas.Collar(g, "south", "#F2F1F6", null);
            Canvas.Line(g, "M 206 320 L 306 320", "#111218", 4.5f);
            // Surgical violet/cyan cosmic accents
            Canvas.Line(g, "M 252 222 L 246 392", "#B57EFF", 2.0f);
            Canvas.Star4(g, "#FFFFFF", 232, 254, 11f);
            Canvas.Star4(g, "#D46BFF", 282, 268, 9f);
            Canvas.Star4(g, "#52D8FF", 230, 354, 10f);
            Canvas.Star4(g, "#D46BFF", 280, 366, 8f);
            Canvas.Oval(g, "#FFFFFF", 256, 294, 4, 4);
            Canvas.Oval(g, "#52D8FF", 268, 340, 4, 4);
        } else if (dir == "north") {
            Canvas.Collar(g, "north", "#F2F1F6", null);
            Canvas.Line(g, "M 206 320 L 306 320", "#111218", 4.5f);
            Canvas.Star4(g, "#D46BFF", 240, 256, 10f);
            Canvas.Star4(g, "#FFFFFF", 276, 286, 8f);
            Canvas.Star4(g, "#52D8FF", 256, 358, 11f);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Collar(g, "east", "#F2F1F6", null);
                Canvas.Line(g, "M 212 318 L 298 316", "#111218", 4.5f);
                Canvas.Line(g, "M 256 222 L 246 388", "#B57EFF", 1.8f);
                Canvas.Star4(g, "#FFFFFF", 272, 258, 10f);
                Canvas.Star4(g, "#52D8FF", 228, 352, 9f);
                Canvas.Star4(g, "#D46BFF", 258, 366, 8f);
            });
            Canvas.Shape(g, coat, null, 2.4f);
        }
    }

    static void DrawScarecrowSearchingForWisdom(Graphics g, string dir) {
        string coat = Canvas.TrenchCoatSil(dir, 392f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) }, 13.0f);
        Canvas.DrawTallBoots(g, dir, "#23252C", "#111217", "#E0B95E", "#C92B38", 378f);
        Canvas.Grad(g, coat, "#383B45", "#181A20", 200, 200, 310, 395, 2.4f);

        if (dir == "south") {
            // Straw-gold jagged collar fringe + dark patchwork + ivory cross-stitches
            Canvas.Shape(g, "M 224 202 L 238 220 L 256 208 L 274 220 L 288 202 L 282 228 L 230 228 Z", "#E2BA5A", 2.0f);
            Canvas.Shape(g, "M 218 258 L 246 258 L 244 284 L 216 284 Z", "#272A32", 1.8f);
            Canvas.Shape(g, "M 268 348 L 294 348 L 294 374 L 268 374 Z", "#B88C4B", 1.8f);
            Canvas.Line(g, "M 222 222 L 286 298 M 290 222 L 226 298", "#17181E", 4.2f);
            Canvas.Line(g, "M 208 308 L 304 308", "#131419", 4.8f);
            Canvas.LineA(g, "M 216 254 L 224 262 M 242 280 L 248 288 M 266 344 L 274 352", "#F2EDE3", 210, 1.8f);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 228 200 L 242 216 L 256 204 L 270 216 L 284 200 L 278 224 L 234 224 Z", "#E2BA5A", 2.0f);
            Canvas.Line(g, "M 232 216 L 278 298 M 280 216 L 234 298", "#17181E", 4.2f);
            Canvas.Shape(g, "M 224 344 L 252 344 L 252 372 L 224 372 Z", "#B88C4B", 1.8f);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Shape(g, "M 244 202 L 278 214 L 292 200 L 288 224 L 238 224 Z", "#E2BA5A", 2.0f);
                Canvas.Line(g, "M 268 216 L 260 302", "#17181E", 4.0f);
                Canvas.Shape(g, "M 266 256 L 292 256 L 290 280 L 264 280 Z", "#272A32", 1.8f);
                Canvas.Shape(g, "M 220 344 L 246 344 L 244 372 L 218 372 Z", "#B88C4B", 1.8f);
            });
            Canvas.Shape(g, coat, null, 2.4f);
        }
    }

    public static RenderResult Run(string root, string monolynTexRoot, string reviewPath) {
        string[] abns = { "Ppodae", "WarmHeartedWoodsman", "FragmentOfTheUniverse", "ScarecrowSearchingForWisdom" };
        string[] suits = { "PpodaeSuit", "WarmHeartedWoodsmanSuit", "FragmentOfTheUniverseSuit", "ScarecrowSearchingForWisdomSuit" };
        string[] labels = { "Ppodae\n(SO CUTE!!!)", "Woodsman\n(Logging)", "Fragment\n(Universe)", "Scarecrow\n(Harvest)" };
        string[] dirs = { "south", "north", "east" };

        Bitmap[,] bmps = new Bitmap[suits.Length, dirs.Length];
        int failures = 0;

        for (int s = 0; s < suits.Length; s++) {
            string dest = System.IO.Path.Combine(root, "ArtSource", "Cont", "Textures", "Anomaly", abns[s], "Monolyn", "Apparel");
            Directory.CreateDirectory(dest);
            for (int d = 0; d < dirs.Length; d++) {
                string dir = dirs[d];
                int idx = s;
                Bitmap b = Canvas.RenderTexture(g => {
                    if (idx == 0) DrawPpodae(g, dir);
                    else if (idx == 1) DrawWarmHeartedWoodsman(g, dir);
                    else if (idx == 2) DrawFragmentOfTheUniverse(g, dir);
                    else DrawScarecrowSearchingForWisdom(g, dir);
                });
                string outFile = System.IO.Path.Combine(dest, suits[s] + "_Thin_" + dir + ".png");
                b.Save(outFile, ImageFormat.Png);
                bmps[s, d] = b;

                string nakedFile = System.IO.Path.Combine(monolynTexRoot, "Bodies", "Naked_Thin_" + dir + ".png");
                using (var naked = new Bitmap(nakedFile)) {
                    failures += Canvas.VerifyBodyCoverage(b, naked, dir, 214, 336, suits[s]);
                    failures += Canvas.VerifyBodyCoverage(b, naked, dir, 384, 439, suits[s]);
                }
            }
        }

        Canvas.BuildReviewSheet("MONOLYN HAR  /  GROUP 5  -  MONOCHROME GOTHIC (SO CUTE, LOGGING, UNIVERSE, HARVEST)", labels, bmps, monolynTexRoot, reviewPath);
        for (int s = 0; s < suits.Length; s++)
            for (int d = 0; d < dirs.Length; d++)
                bmps[s, d].Dispose();

        return new RenderResult { Failures = failures, OutputDir = root, ReviewPath = reviewPath };
    }
}
'@

$review = Join-Path $env:TEMP 'Monolyn-Group5-review.png'
$res = [MonolynGroup5Suits]::Run($Root, $MonolynTexRoot, $review)
if ($res.Failures -gt 0) { throw "Group 5 coverage failures: $($res.Failures)" }
Write-Output "GROUP5 PASS; review=$review"
