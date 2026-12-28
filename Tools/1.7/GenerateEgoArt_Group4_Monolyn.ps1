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

public static class MonolynGroup4Suits {
    // Direction 1 Monochrome Gothic:
    // 0: JudgementBird (Justitia), 1: BigBird (Lamp), 2: LittleRedRidingHoodedMercenary (Crimson Scar), 3: Schadenfreude (Gaze)

    static void DrawGoldEye(Graphics g, float x, float y, float s) {
        var st = g.Save();
        g.TranslateTransform(x, y);
        g.ScaleTransform(s, s);
        Canvas.OvalA(g, "#FFCA45", 75, -24, -17, 48, 34);
        Canvas.Shape(g, "M -20 0 C -10 -12 10 -12 20 0 C 10 12 -10 12 -20 0 Z", "#FFD45A", 2.0f);
        Canvas.Oval(g, "#C77414", -7, -8, 14, 16, 1.2f);
        Canvas.Shape(g, "M 0 -7 C 3 -2 3 2 0 7 C -3 2 -3 -2 0 -7 Z", "#0D0A11", 0f);
        Canvas.Oval(g, "#FFFFFF", -4, -5, 3, 3);
        g.Restore(st);
    }

    static void DrawKeyhole(Graphics g, float x, float y, float s) {
        var st = g.Save();
        g.TranslateTransform(x, y);
        g.ScaleTransform(s, s);
        Canvas.Shape(g, "M -18 -22 L 18 -22 L 18 22 L -18 22 Z", "#353944", 2.2f);
        Canvas.Shape(g, "M -13 -17 L 13 -17 L 13 17 L -13 17 Z", "#ECEEF3", 1.5f);
        Canvas.Oval(g, "#C92B38", -8, -12, 16, 16, 1.8f);
        Canvas.Shape(g, "M -3.5 0 L 3.5 0 L 6 14 L -6 14 Z", "#C92B38", 1.8f);
        Canvas.Oval(g, "#FFC454", -2.5f, -7.5f, 5, 5);
        g.Restore(st);
    }

    static void DrawJudgementBird(Graphics g, string dir) {
        string coat = Canvas.AsymCoatSil(dir, 394f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) }, 13.0f);
        Canvas.DrawTallBoots(g, dir, "#1D1E25", "#0E0F14", "#EFECE5", "#D9B35C", 378f);
        Canvas.Grad(g, coat, "#2B2D38", "#15161D", 200, 200, 310, 400, 2.4f);

        if (dir == "south") {
            // Vertical dark pleats & subtle slate trim
            Canvas.LineA(g, "M 224 316 L 222 390 M 256 312 L 256 392 M 288 316 L 290 390", "#6B7082", 110, 1.6f);
            Canvas.Shape(g, "M 256 218 L 304 218 L 308 386 L 244 394 Z", "#1B1C23", 1.8f);
            // Crisp porcelain bandage wraps across upper torso
            Canvas.Shape(g, "M 212 214 L 298 206 L 302 222 L 210 230 Z", "#F4F0E8", 2.0f);
            Canvas.Shape(g, "M 208 232 L 302 242 L 300 258 L 206 248 Z", "#E4DFD4", 2.0f);
            Canvas.Shape(g, "M 210 262 L 302 252 L 302 268 L 210 278 Z", "#F4F0E8", 2.0f);
            // Surgical accent: tilted golden balance scale & crimson thread
            Canvas.Line(g, "M 228 286 L 284 306", "#E2BC5E", 3.4f);
            Canvas.Line(g, "M 244 292 L 236 312 M 244 292 L 252 312 M 270 301 L 262 321 M 270 301 L 278 321", "#E2BC5E", 1.6f);
            Canvas.Shape(g, "M 233 312 L 255 312 L 244 320 Z", "#E2BC5E", 1.5f);
            Canvas.Shape(g, "M 259 321 L 281 321 L 270 329 Z", "#E2BC5E", 1.5f);
            Canvas.Line(g, "M 202 386 L 310 386", "#D9B35C", 2.0f);
            Canvas.Line(g, "M 206 322 L 306 322", "#111218", 4.5f);
        } else if (dir == "north") {
            Canvas.LineA(g, "M 232 316 L 230 390 M 280 316 L 282 390", "#6B7082", 110, 1.6f);
            Canvas.Shape(g, "M 214 210 L 298 210 L 302 226 L 210 226 Z", "#F4F0E8", 2.0f);
            Canvas.Shape(g, "M 208 234 L 304 244 L 302 260 L 206 250 Z", "#E4DFD4", 2.0f);
            Canvas.Shape(g, "M 208 264 L 302 254 L 302 270 L 208 280 Z", "#F4F0E8", 2.0f);
            Canvas.Line(g, "M 228 294 L 284 312", "#E2BC5E", 3.2f);
            Canvas.Line(g, "M 202 386 L 310 386", "#D9B35C", 2.0f);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Shape(g, "M 226 210 L 296 206 L 302 222 L 222 226 Z", "#F4F0E8", 2.0f);
                Canvas.Shape(g, "M 218 234 L 304 242 L 302 256 L 214 248 Z", "#E4DFD4", 2.0f);
                Canvas.Shape(g, "M 214 262 L 302 254 L 302 270 L 212 278 Z", "#F4F0E8", 2.0f);
                Canvas.Line(g, "M 242 288 L 284 306", "#E2BC5E", 3.2f);
                Canvas.Shape(g, "M 264 314 L 284 314 L 274 322 Z", "#E2BC5E", 1.5f);
                Canvas.Line(g, "M 197 382 L 280 380", "#D9B35C", 2.0f);
                Canvas.Line(g, "M 212 318 L 298 316", "#111218", 4.5f);
            });
            Canvas.Shape(g, coat, null, 2.4f);
        }
    }

    static void DrawBigBird(Graphics g, string dir) {
        string coat = Canvas.TrenchCoatSil(dir, 392f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) }, 13.0f);
        Canvas.DrawTallBoots(g, dir, "#1B1C23", "#0D0E13", "#2A2C37", "#D9B35C", 378f);
        Canvas.Grad(g, coat, "#2B2D38", "#121319", 200, 200, 310, 395, 2.4f);

        if (dir == "south") {
            Canvas.LineA(g, "M 210 248 Q 232 264 256 248 Q 280 264 302 248 M 208 296 Q 232 312 256 296 Q 280 312 304 296 M 204 344 Q 230 360 256 344 Q 282 360 308 344", "#55596B", 150, 2.0f);
            DrawGoldEye(g, 234, 240, 0.56f);
            DrawGoldEye(g, 278, 240, 0.56f);
            DrawGoldEye(g, 256, 282, 0.72f);
            DrawGoldEye(g, 232, 338, 0.58f);
            DrawGoldEye(g, 280, 338, 0.58f);
            DrawGoldEye(g, 256, 372, 0.54f);
            Canvas.Collar(g, "south", "#14151B", null);
        } else if (dir == "north") {
            Canvas.LineA(g, "M 210 248 Q 232 264 256 248 Q 280 264 302 248 M 208 302 Q 232 318 256 302 Q 280 318 304 302", "#55596B", 150, 2.0f);
            DrawGoldEye(g, 256, 244, 0.74f);
            DrawGoldEye(g, 232, 304, 0.56f);
            DrawGoldEye(g, 280, 304, 0.56f);
            DrawGoldEye(g, 256, 360, 0.60f);
            Canvas.Collar(g, "north", "#14151B", null);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.LineA(g, "M 214 252 Q 252 266 294 252 M 208 304 Q 248 318 292 304 M 204 352 Q 246 366 286 352", "#55596B", 150, 2.0f);
                DrawGoldEye(g, 272, 244, 0.60f);
                DrawGoldEye(g, 250, 294, 0.64f);
                DrawGoldEye(g, 266, 344, 0.54f);
                Canvas.Collar(g, "east", "#14151B", null);
            });
            Canvas.Shape(g, coat, null, 2.4f);
        }
    }

    static void DrawCrimsonScar(Graphics g, string dir) {
        string coat = Canvas.AsymCoatSil(dir, 390f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) }, 13.0f);
        Canvas.DrawTallBoots(g, dir, "#1C1D24", "#0E0F14", "#2E303B", "#C92B38", 378f);
        Canvas.Grad(g, coat, "#2D303A", "#14151B", 200, 200, 310, 395, 2.4f);

        if (dir == "south") {
            // Surgical crimson asymmetric mantle & inner scar panel
            Canvas.Shape(g, "M 254 206 L 300 206 L 310 384 L 242 390 Z", "#9E1F2A", 2.0f);
            Canvas.Shade(g, "M 254 206 L 300 206 L 310 384 L 242 390 Z", "#0A070B", 55);
            // Crisp crimson scarf wrap at collar + leather belt & silver shells
            Canvas.Shape(g, "M 218 202 C 236 218 276 218 294 202 L 304 226 C 280 242 232 242 208 226 Z", "#C92B38", 2.2f);
            Canvas.Shape(g, "M 250 226 L 266 226 L 262 270 L 248 262 Z", "#B52330", 1.8f);
            Canvas.Shape(g, "M 204 304 L 308 304 L 308 320 L 204 320 Z", "#17181E", 2.2f);
            Canvas.Shape(g, "M 248 303 L 264 303 L 264 321 L 248 321 Z", "#D8DCE4", 1.8f);
            Canvas.Line(g, "M 224 228 L 288 304", "#17181E", 4.6f);
            Canvas.Oval(g, "#D8DCE4", 238, 246, 5, 11, 1.0f);
            Canvas.Oval(g, "#D8DCE4", 252, 262, 5, 11, 1.0f);
            Canvas.Oval(g, "#D8DCE4", 266, 278, 5, 11, 1.0f);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 216 202 C 236 218 276 218 296 202 L 304 232 C 280 250 232 250 208 232 Z", "#9E1F2A", 2.2f);
            Canvas.Shape(g, "M 262 224 L 278 224 L 284 294 L 266 286 Z", "#C92B38", 1.8f);
            Canvas.Shape(g, "M 204 304 L 308 304 L 308 320 L 204 320 Z", "#17181E", 2.2f);
            Canvas.Line(g, "M 230 228 L 282 304", "#17181E", 4.6f);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Shape(g, "M 246 204 L 298 202 L 294 380 L 234 384 Z", "#9E1F2A", 2.0f);
                Canvas.Shape(g, "M 226 202 L 294 200 L 300 226 L 218 230 Z", "#C92B38", 2.2f);
                Canvas.Shape(g, "M 204 302 L 302 300 L 302 316 L 202 318 Z", "#17181E", 2.2f);
                Canvas.Line(g, "M 236 228 L 284 302", "#17181E", 4.4f);
                Canvas.Oval(g, "#D8DCE4", 250, 248, 5, 10, 1.0f);
                Canvas.Oval(g, "#D8DCE4", 264, 266, 5, 10, 1.0f);
            });
            Canvas.Shape(g, coat, null, 2.4f);
        }
    }

    static void DrawSchadenfreude(Graphics g, string dir) {
        string jacket = Canvas.ShortJacketSil(dir, 360f);
        Canvas.OuterInk(g, new[] { Canvas.ShortJacketSil(dir, 384f), Canvas.TallBootsSil(dir) }, 13.0f);
        Canvas.DrawTrousersAndBoots(g, dir, "#262831", "#14151C", "#1A1B22", "#0D0E13", "#C92B38", 328f);
        Canvas.Grad(g, jacket, "#444956", "#232630", 200, 200, 310, 364, 2.4f);

        if (dir == "south") {
            Canvas.Shape(g, "M 222 224 L 290 224 L 286 290 L 226 290 Z", "#2A2D37", 2.0f);
            Canvas.Shape(g, "M 206 300 L 306 300 L 306 314 L 206 314 Z", "#15161C", 2.2f);
            Canvas.Shape(g, "M 248 299 L 264 299 L 264 315 L 248 315 Z", "#D9B35C", 1.8f);
            DrawKeyhole(g, 256, 258, 0.86f);
            Canvas.Line(g, "M 224 316 L 222 356 M 288 316 L 290 356", "#C92B38", 2.0f);
            Canvas.Collar(g, "south", "#1B1C23", null);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 224 224 L 288 224 L 284 282 L 228 282 Z", "#2A2D37", 2.0f);
            DrawKeyhole(g, 256, 254, 0.74f);
            Canvas.Shape(g, "M 206 300 L 306 300 L 306 314 L 206 314 Z", "#15161C", 2.2f);
            Canvas.Line(g, "M 226 316 L 224 356 M 286 316 L 288 356", "#C92B38", 2.0f);
            Canvas.Collar(g, "north", "#1B1C23", null);
        } else {
            Canvas.ClipTo(g, jacket, () => {
                Canvas.Shape(g, "M 204 298 L 302 296 L 302 310 L 202 312 Z", "#15161C", 2.2f);
                DrawKeyhole(g, 276, 258, 0.72f);
                Canvas.Line(g, "M 236 316 L 232 356 M 270 314 L 264 356", "#C92B38", 2.0f);
                Canvas.Collar(g, "east", "#1B1C23", null);
            });
            Canvas.Shape(g, jacket, null, 2.4f);
        }
    }

    public static RenderResult Run(string root, string monolynTexRoot, string reviewPath) {
        string[] abns = { "JudgementBird", "BigBird", "LittleRedRidingHoodedMercenary", "Schadenfreude" };
        string[] suits = { "JudgementBirdSuit", "BigBirdSuit", "LittleRedRidingHoodedMercenarySuit", "SchadenfreudeSuit" };
        string[] labels = { "JudgementBird\n(Justitia)", "BigBird\n(Lamp)", "LittleRed\n(Crimson Scar)", "Schadenfreude\n(Gaze)" };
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
                    if (idx == 0) DrawJudgementBird(g, dir);
                    else if (idx == 1) DrawBigBird(g, dir);
                    else if (idx == 2) DrawCrimsonScar(g, dir);
                    else DrawSchadenfreude(g, dir);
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

        Canvas.BuildReviewSheet("MONOLYN HAR  /  GROUP 4  -  MONOCHROME GOTHIC (JUSTITIA, LAMP, CRIMSON SCAR, GAZE)", labels, bmps, monolynTexRoot, reviewPath);
        for (int s = 0; s < suits.Length; s++)
            for (int d = 0; d < dirs.Length; d++)
                bmps[s, d].Dispose();

        return new RenderResult { Failures = failures, OutputDir = root, ReviewPath = reviewPath };
    }
}
'@

$review = Join-Path $env:TEMP 'Monolyn-Group4-review.png'
$res = [MonolynGroup4Suits]::Run($Root, $MonolynTexRoot, $review)
if ($res.Failures -gt 0) { throw "Group 4 coverage failures: $($res.Failures)" }
Write-Output "GROUP4 PASS; review=$review"
