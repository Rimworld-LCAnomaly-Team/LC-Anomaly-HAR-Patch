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

public static class MonolynGroup3Suits {
    // Monochrome Gothic Direction 1: ScorchedGirl, DerFreischutz, FuneralOfDeadButterflies, SnowQueen, AllAroundHelper
    static void DrawButterfly(Graphics g, float x, float y, float s, string fill, string line) {
        var st = g.Save(); g.TranslateTransform(x, y); g.ScaleTransform(s, s);
        Canvas.Shape(g, "M 0 -2 C -12 -18 -26 -14 -20 -1 C -16 4 -6 3 0 2 C -12 4 -18 16 -10 18 C -4 18 0 10 0 4 Z", fill, 1.5f, line);
        Canvas.Shape(g, "M 0 -2 C 12 -18 26 -14 20 -1 C 16 4 6 3 0 2 C 12 4 18 16 10 18 C 4 18 0 10 0 4 Z", fill, 1.5f, line);
        Canvas.Oval(g, line, -2, -7, 4, 15);
        g.Restore(st);
    }

    static void ArcaneSigil(Graphics g, float cx, float cy, float r) {
        Canvas.OvalA(g, "#4AD7FF", 95, cx - r * 1.35f, cy - r * 1.35f, r * 2.7f, r * 2.7f);
        Canvas.Oval(g, "#163B59", cx - r, cy - r, r * 2, r * 2, 2.0f, "#7CE9FF");
        Canvas.Line(g, string.Format(System.Globalization.CultureInfo.InvariantCulture,
            "M {0} {1} L {0} {2} M {3} {4} L {5} {4} M {6} {7} L {8} {9} M {6} {9} L {8} {7}",
            cx, cy - r, cy + r, cx - r, cy, cx + r,
            cx - r * 0.7f, cy - r * 0.7f, cx + r * 0.7f, cy + r * 0.7f), "#9AF2FF", 1.8f);
        Canvas.Oval(g, "#D6FAFF", cx - 3.5f, cy - 3.5f, 7f, 7f);
    }

    static void DrawScorchedGirl(Graphics g, string dir) {
        string coat = Canvas.TrenchCoatSil(dir, 392f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) });
        Canvas.DrawTallBoots(g, dir, "#242228", "#121015", "#8E261C", "#FF9233", 378f);
        Canvas.Grad(g, coat, "#3A3740", "#17151A", 200, 200, 310, 396, 2.2f);
        if (dir == "south") {
            Canvas.Grad(g, "M 234 328 L 278 328 L 288 394 L 224 394 Z", "#C93320", "#5C120E", 230, 328, 285, 394, 2.0f);
            for (int i = 0; i < 3; i++) {
                float y = 264 + i * 16;
                Canvas.Shape(g, "M 222 " + y + " L 290 " + (y + 8) + " L 288 " + (y + 15) + " L 220 " + (y + 7) + " Z", "#D2D4DC", 1.6f);
            }
            Canvas.Collar(g, "south", "#232026", "#C83422");
            Canvas.OvalA(g, "#FF8A2B", 110, 241, 238, 30, 30);
            Canvas.Shape(g, "M 256 234 C 266 248 264 262 256 266 C 248 262 246 248 256 234 Z", "#FF9336", 1.8f);
            Canvas.Shape(g, "M 256 244 C 261 252 260 260 256 262 C 252 260 251 252 256 244 Z", "#FFF1A6", 0f);
            Canvas.Line(g, "M 206 384 L 224 374 L 238 390 L 256 374 L 274 390 L 288 374 L 306 384", "#FF6D2A", 2.0f);
        } else if (dir == "north") {
            Canvas.Grad(g, "M 236 332 L 276 332 L 286 394 L 226 394 Z", "#C93320", "#5C120E", 230, 332, 280, 394, 2.0f);
            for (int i = 0; i < 3; i++) {
                float y = 262 + i * 16;
                Canvas.Shape(g, "M 220 " + y + " L 292 " + (y + 7) + " L 290 " + (y + 14) + " L 218 " + (y + 7) + " Z", "#D2D4DC", 1.6f);
            }
            Canvas.Collar(g, "north", "#232026", null);
            Canvas.Shape(g, "M 256 236 C 265 248 263 260 256 264 C 249 260 247 248 256 236 Z", "#FF9336", 1.8f);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Grad(g, "M 240 330 L 288 328 L 278 390 L 236 394 Z", "#C93320", "#5C120E", 236, 328, 286, 394, 2.0f);
                for (int i = 0; i < 3; i++) {
                    float y = 262 + i * 15;
                    Canvas.Shape(g, "M 224 " + y + " L 296 " + (y + 7) + " L 294 " + (y + 13) + " L 222 " + (y + 6) + " Z", "#D2D4DC", 1.6f);
                }
                Canvas.Collar(g, "east", "#232026", "#C83422");
                Canvas.OvalA(g, "#FF8A2B", 110, 265, 236, 26, 26);
                Canvas.Shape(g, "M 278 234 C 286 246 284 258 278 262 C 272 258 270 246 278 234 Z", "#FF9336", 1.6f);
            });
            Canvas.Shape(g, coat, null, 2.2f);
        }
    }

    static void DrawDerFreischutz(Graphics g, string dir) {
        // Ink-black & charcoal hunter greatcoat with asymmetric shoulder capelet & surgical glowing cyan arcane sigil
        string coat = Canvas.AsymCoatSil(dir, 396f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) });
        Canvas.DrawTallBoots(g, dir, "#232530", "#111218", "#344266", "#DFBA62", 378f);
        Canvas.Grad(g, coat, "#2E3240", "#14161E", 200, 200, 310, 400, 2.2f);
        if (dir == "south") {
            Canvas.Shape(g, "M 208 212 L 256 234 L 304 212 L 312 248 L 256 262 L 200 248 Z", "#1F263B", 2.2f);
            Canvas.Line(g, "M 202 246 C 232 260 280 260 310 246", "#DFBA62", 2.0f);
            Canvas.Shape(g, "M 204 304 L 308 304 L 308 315 L 204 315 Z", "#14151B", 2.0f);
            Canvas.Shape(g, "M 248 303 L 264 303 L 264 316 L 248 316 Z", "#DFBA62", 1.6f);
            ArcaneSigil(g, 256, 264, 14f);
            Canvas.Line(g, "M 196 388 L 316 388", "#DFBA62", 2.0f);
            Canvas.Collar(g, "south", "#191C26", null);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 208 206 L 304 206 L 310 250 L 256 264 L 202 250 Z", "#1F263B", 2.2f);
            Canvas.Line(g, "M 204 248 C 236 262 276 262 308 248", "#DFBA62", 2.0f);
            ArcaneSigil(g, 256, 264, 15f);
            Canvas.Shape(g, "M 204 304 L 308 304 L 308 315 L 204 315 Z", "#14151B", 2.0f);
            Canvas.Line(g, "M 196 388 L 316 388", "#DFBA62", 2.0f);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Shape(g, "M 222 210 L 296 206 L 306 246 L 274 260 L 216 246 Z", "#1F263B", 2.2f);
                Canvas.Line(g, "M 218 244 C 254 258 286 256 304 244", "#DFBA62", 2.0f);
                Canvas.Shape(g, "M 202 302 L 302 300 L 302 311 L 200 313 Z", "#14151B", 2.0f);
                ArcaneSigil(g, 278, 262, 12f);
                Canvas.Line(g, "M 194 386 L 280 384", "#DFBA62", 2.0f);
                Canvas.Collar(g, "east", "#191C26", null);
            });
            Canvas.Shape(g, coat, null, 2.2f);
        }
    }

    static void DrawFuneralOfDeadButterflies(Graphics g, string dir) {
        // Pure monochrome mourning tailcoat (black suit, white dress shirt, black tie, butterfly brooches)
        string coat = Canvas.AsymCoatSil(dir, 394f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) });
        Canvas.DrawTallBoots(g, dir, "#23252C", "#101116", "#F2F4F7", "#8D93A3", 378f);
        Canvas.Grad(g, coat, "#383B45", "#14151B", 200, 200, 310, 400, 2.2f);
        if (dir == "south") {
            Canvas.Line(g, "M 220 318 L 214 388 M 242 318 L 240 396 M 270 318 L 272 396 M 292 318 L 298 388", "#74798A", 1.4f);
            Canvas.Collar(g, "south", "#F6F7FA", "#181A20");
            Canvas.Shape(g, "M 204 304 L 308 304 L 308 315 L 204 315 Z", "#14161B", 2.0f);
            DrawButterfly(g, 232, 246, 0.55f, "#F4F6FA", "#0D0A11");
            DrawButterfly(g, 280, 354, 0.52f, "#F4F6FA", "#0D0A11");
            DrawButterfly(g, 230, 368, 0.45f, "#D5D9E4", "#0D0A11");
        } else if (dir == "north") {
            Canvas.Line(g, "M 222 316 L 216 388 M 256 308 L 256 398 M 290 316 L 296 388", "#74798A", 1.4f);
            Canvas.Shape(g, "M 204 304 L 308 304 L 308 315 L 204 315 Z", "#14161B", 2.0f);
            DrawButterfly(g, 256, 252, 0.85f, "#F4F6FA", "#0D0A11");
            DrawButterfly(g, 230, 356, 0.50f, "#D5D9E4", "#0D0A11");
            DrawButterfly(g, 282, 366, 0.45f, "#F4F6FA", "#0D0A11");
            Canvas.Collar(g, "north", "#F6F7FA", null);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Line(g, "M 218 314 L 210 388 M 244 312 L 238 394 M 272 310 L 266 390", "#74798A", 1.4f);
                Canvas.Collar(g, "east", "#F6F7FA", "#181A20");
                Canvas.Shape(g, "M 202 302 L 302 300 L 302 311 L 200 313 Z", "#14161B", 2.0f);
                DrawButterfly(g, 264, 254, 0.50f, "#F4F6FA", "#0D0A11");
                DrawButterfly(g, 236, 356, 0.48f, "#D5D9E4", "#0D0A11");
            });
            Canvas.Shape(g, coat, null, 2.2f);
        }
    }

    static void DrawSnowQueen(Graphics g, string dir) {
        // Porcelain-white & cool-silver gothic winter bell dress + white fur collar + surgical glacier-cyan crystal
        string bell = Canvas.PuffBellSil(dir, 376f);
        Canvas.OuterInk(g, new[] { bell, Canvas.TallBootsSil(dir) });
        Canvas.DrawStockings(g, dir, "#F5FAFF", "#B8C7D9", "#282D38", "#14171F", "#7DD4FF", 364f);
        Canvas.Grad(g, bell, "#FFFFFF", "#B9C6D9", 180, 200, 330, 390, 2.2f);
        if (dir == "south") {
            Canvas.Line(g, "M 222 288 L 210 374 M 256 290 L 256 380 M 290 288 L 302 374", "#E6F4FF", 1.8f);
            Canvas.Shape(g, "M 206 218 C 218 242 238 248 256 248 C 274 248 294 242 306 218 L 290 202 L 222 202 Z", "#FFFFFF", 2.2f);
            Canvas.Shape(g, "M 256 236 L 265 252 L 256 268 L 247 252 Z", "#7DD4FF", 2.0f);
            Canvas.Shape(g, "M 206 298 L 306 298 L 306 308 L 206 308 Z", "#425B78", 2.0f);
            Canvas.Star4(g, "#7DD4FF", 224, 366, 7f); Canvas.Star4(g, "#7DD4FF", 256, 370, 8f); Canvas.Star4(g, "#7DD4FF", 288, 366, 7f);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 212 202 L 300 202 L 306 234 C 280 248 232 248 206 234 Z", "#FFFFFF", 2.2f);
            Canvas.Shape(g, "M 256 258 L 266 278 L 256 298 L 246 278 Z", "#7DD4FF", 2.0f);
            Canvas.Star4(g, "#7DD4FF", 220, 368, 7f); Canvas.Star4(g, "#7DD4FF", 256, 370, 8f); Canvas.Star4(g, "#7DD4FF", 292, 368, 7f);
        } else {
            Canvas.ClipTo(g, bell, () => {
                Canvas.Shape(g, "M 224 214 L 292 200 L 306 226 C 284 246 244 248 214 236 Z", "#FFFFFF", 2.2f);
                Canvas.Shape(g, "M 278 236 L 286 250 L 278 264 L 270 250 Z", "#7DD4FF", 1.8f);
                Canvas.Shape(g, "M 204 296 L 302 294 L 302 304 L 202 306 Z", "#425B78", 2.0f);
                Canvas.Star4(g, "#7DD4FF", 224, 366, 7f); Canvas.Star4(g, "#7DD4FF", 268, 368, 7f);
            });
            Canvas.Shape(g, bell, null, 2.2f);
        }
    }

    static void DrawAllAroundHelper(Graphics g, string dir) {
        // Glossy porcelain-white & charcoal ceramic-plated armor coat + crimson chest visor bar & hazard belt
        string armor = Canvas.TrenchCoatSil(dir, 392f);
        Canvas.OuterInk(g, new[] { armor, Canvas.TallBootsSil(dir) });
        Canvas.DrawTallBoots(g, dir, "#2B2F38", "#14161B", "#F4F6F9", "#FF3D47", 378f);
        Canvas.Grad(g, armor, "#FFFFFF", "#ACB4C2", 200, 200, 310, 396, 2.2f);
        if (dir == "south") {
            Canvas.Shape(g, "M 224 222 L 288 222 L 292 284 L 220 284 Z", "#F4F6FA", 2.2f);
            Canvas.Shape(g, "M 232 236 L 280 236 L 280 250 L 232 250 Z", "#23262E", 2.0f);
            Canvas.Shape(g, "M 237 240 L 275 240 L 275 246 L 237 246 Z", "#FF3B45", 0f);
            Canvas.Shape(g, "M 204 298 L 308 298 L 308 316 L 204 316 Z", "#23262E", 2.0f);
            Canvas.Shape(g, "M 218 300 L 240 300 L 236 314 L 214 314 Z", "#F5B82E", 1.5f);
            Canvas.Shape(g, "M 272 300 L 294 300 L 290 314 L 268 314 Z", "#F5B82E", 1.5f);
            Canvas.Shape(g, "M 220 336 L 292 336 L 286 380 L 226 380 Z", "#353944", 2.0f);
            Canvas.Collar(g, "south", "#23262E", null);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 236 220 L 276 220 L 276 286 L 236 286 Z", "#2B2F38", 2.2f);
            for (int y = 228; y <= 276; y += 10) Canvas.Line(g, "M 242 " + y + " L 270 " + y, "#8F97A6", 2.2f);
            Canvas.Shape(g, "M 204 298 L 308 298 L 308 316 L 204 316 Z", "#23262E", 2.0f);
            Canvas.Collar(g, "north", "#23262E", null);
        } else {
            Canvas.ClipTo(g, armor, () => {
                Canvas.Shape(g, "M 260 224 L 304 224 L 300 282 L 256 282 Z", "#F4F6FA", 2.2f);
                Canvas.Shape(g, "M 268 236 L 299 236 L 299 248 L 268 248 Z", "#23262E", 2.0f);
                Canvas.Shape(g, "M 272 240 L 296 240 L 296 245 L 272 245 Z", "#FF3B45", 0f);
                Canvas.Shape(g, "M 202 296 L 302 294 L 302 312 L 200 314 Z", "#23262E", 2.0f);
                Canvas.Shape(g, "M 228 226 L 252 226 L 244 288 L 220 288 Z", "#2B2F38", 2.0f);
                Canvas.Collar(g, "east", "#23262E", null);
            });
            Canvas.Shape(g, armor, null, 2.2f);
        }
    }

    public static RenderResult Run(string root, string monolynTexRoot, string reviewPath) {
        string[] abns = { "ScorchedGirl", "DerFreischutz", "FuneralOfDeadButterflies", "SnowQueen", "AllAroundHelper" };
        string[] suits = { "ScorchedGirlSuit", "DerFreischutzSuit", "FuneralOfDeadButterfliesSuit", "SnowQueenSuit", "AllAroundHelperSuit" };
        string[] labels = { "ScorchedGirl\n(MatchFlame)", "DerFreischutz\n(MagicBullet)", "DeadButterflies\n(SolemnLament)", "SnowQueen\n(FrostSplinter)", "AllAroundHelper\n(Grinder Mk4)" };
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
                    if (idx == 0) DrawScorchedGirl(g, dir);
                    else if (idx == 1) DrawDerFreischutz(g, dir);
                    else if (idx == 2) DrawFuneralOfDeadButterflies(g, dir);
                    else if (idx == 3) DrawSnowQueen(g, dir);
                    else DrawAllAroundHelper(g, dir);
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

        Canvas.BuildReviewSheet("MONOLYN HAR  /  GROUP 3 (MONOCHROME GOTHIC)", labels, bmps, monolynTexRoot, reviewPath);
        for (int s = 0; s < suits.Length; s++)
            for (int d = 0; d < dirs.Length; d++)
                bmps[s, d].Dispose();

        return new RenderResult { Failures = failures, OutputDir = root, ReviewPath = reviewPath };
    }
}
'@

$review = Join-Path $env:TEMP 'Monolyn-Group3-review.png'
$res = [MonolynGroup3Suits]::Run($Root, $MonolynTexRoot, $review)
if ($res.Failures -gt 0) { throw "Group 3 coverage failures: $($res.Failures)" }
Write-Output "GROUP3 PASS; review=$review"
