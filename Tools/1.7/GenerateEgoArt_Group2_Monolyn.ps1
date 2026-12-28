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

public static class MonolynGroup2Suits {
    // Monochrome Gothic Direction 1: BurrowingHeaven, FairyFestival, WellCheers, PunishingBird, VoidDream
    static void AmberEye(Graphics g, float x, float y, float s) {
        var st = g.Save(); g.TranslateTransform(x, y); g.ScaleTransform(s, s);
        Canvas.Shape(g, "M -24 0 C -12 -16 12 -16 24 0 C 12 16 -12 16 -24 0 Z", "#D59C3C", 2.2f);
        Canvas.Shape(g, "M -19 0 C -9 -10 9 -10 19 0 C 9 10 -9 10 -19 0 Z", "#FFE69C", 1.2f);
        Canvas.Oval(g, "#D26E16", -8, -9, 16, 18);
        Canvas.Shape(g, "M 0 -9 C 4 -3 4 3 0 9 C -4 3 -4 -3 0 -9 Z", "#0D0A11", 0f);
        Canvas.Oval(g, "#FFFFFF", -5, -6, 3, 4);
        g.Restore(st);
    }

    static void DrawBurrowingHeaven(Graphics g, string dir) {
        string coat = Canvas.TrenchCoatSil(dir, 392f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) });
        Canvas.DrawTallBoots(g, dir, "#242630", "#121319", "#6B192E", "#ECDDC0", 378f);
        Canvas.Grad(g, coat, "#333642", "#171820", 200, 200, 310, 396, 2.2f);
        if (dir == "south") {
            Canvas.Grad(g, "M 218 228 L 292 276 L 284 316 L 210 270 Z", "#7B1D33", "#420D1B", 210, 228, 290, 316, 2.0f);
            Canvas.Line(g, "M 216 242 C 236 264 268 258 292 276", "#D9A896", 1.8f);
            Canvas.Shape(g, "M 204 302 L 308 302 L 308 313 L 204 313 Z", "#14151B", 2.0f);
            Canvas.Shape(g, "M 248 301 L 264 301 L 264 314 L 248 314 Z", "#DFBA62", 1.6f);
            Canvas.Collar(g, "south", "#F4F5F8", "#E4E6EE");
            AmberEye(g, 256, 272, 0.76f);
            Canvas.Line(g, "M 224 324 L 222 388 M 288 324 L 290 388", "#4D5262", 1.6f);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 228 220 L 284 220 L 280 278 L 232 278 Z", "#631729", 2.0f);
            Canvas.Line(g, "M 220 246 C 238 258 274 258 292 246", "#D9A896", 1.8f);
            AmberEye(g, 256, 248, 0.78f);
            Canvas.Shape(g, "M 204 302 L 308 302 L 308 313 L 204 313 Z", "#14151B", 2.0f);
            Canvas.Collar(g, "north", "#F4F5F8", null);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Grad(g, "M 248 228 L 306 254 L 302 296 L 240 272 Z", "#7B1D33", "#420D1B", 240, 228, 306, 296, 2.0f);
                Canvas.Shape(g, "M 202 300 L 302 298 L 302 310 L 200 312 Z", "#14151B", 2.0f);
                Canvas.Collar(g, "east", "#F4F5F8", "#E4E6EE");
                AmberEye(g, 278, 272, 0.60f);
            });
            Canvas.Shape(g, coat, null, 2.2f);
        }
    }

    static void DrawFairyFestival(Graphics g, string dir) {
        // Porcelain-white & charcoal gothic bell dress + striped slate stockings + surgical emerald fairy wing brooch
        string bell = Canvas.PuffBellSil(dir, 376f);
        Canvas.OuterInk(g, new[] { bell, Canvas.TallBootsSil(dir) });
        Canvas.DrawStockings(g, dir, "#F4F5F8", "#3B404E", "#23252E", "#121319", "#55E2A6", 364f);
        Canvas.Grad(g, bell, "#F5F7FA", "#BCC2D0", 180, 200, 330, 390, 2.2f);
        if (dir == "south") {
            Canvas.Grad(g, "M 222 214 L 290 214 L 298 300 L 214 300 Z", "#313440", "#181A22", 214, 214, 298, 300, 2.0f);
            Canvas.Line(g, "M 204 370 Q 230 384 256 372 Q 282 384 308 370", "#55E2A6", 3.2f);
            Canvas.Shape(g, "M 206 294 L 306 294 L 306 306 L 206 306 Z", "#1A1C24", 2.0f);
            Canvas.Shape(g, "M 248 293 L 264 293 L 264 307 L 248 307 Z", "#DFBA62", 1.6f);
            Canvas.Collar(g, "south", "#F5F7FA", null);
            Canvas.Shape(g, "M 242 214 L 256 222 L 270 214 L 270 227 L 256 222 L 242 227 Z", "#F2A5B8", 1.8f);
            Canvas.Shape(g, "M 256 248 C 238 230 222 240 232 256 C 224 262 236 272 256 256 C 276 272 288 262 280 256 C 290 240 274 230 256 248 Z", "#6AF2B7", 2.0f);
            Canvas.Line(g, "M 224 312 L 210 374 M 256 312 L 256 378 M 288 312 L 302 374", "#9AA2B5", 1.6f);
        } else if (dir == "north") {
            Canvas.Grad(g, "M 218 206 L 294 206 L 298 300 L 214 300 Z", "#313440", "#181A22", 214, 206, 298, 300, 2.0f);
            Canvas.Shape(g, "M 206 294 L 306 294 L 306 306 L 206 306 Z", "#1A1C24", 2.0f);
            Canvas.Shape(g, "M 256 240 C 234 218 214 232 228 252 C 218 262 236 272 256 254 C 276 272 294 262 284 252 C 298 232 278 218 256 240 Z", "#6AF2B7", 2.0f);
            Canvas.Line(g, "M 204 370 Q 230 384 256 372 Q 282 384 308 370", "#55E2A6", 3.2f);
        } else {
            Canvas.ClipTo(g, bell, () => {
                Canvas.Grad(g, "M 244 214 L 304 214 L 300 296 L 232 296 Z", "#313440", "#181A22", 232, 214, 304, 296, 2.0f);
                Canvas.Shape(g, "M 204 294 L 302 292 L 302 304 L 202 306 Z", "#1A1C24", 2.0f);
                Canvas.Collar(g, "east", "#F5F7FA", null);
                Canvas.Shape(g, "M 276 248 C 264 234 254 242 262 254 C 270 262 284 260 290 250 Z", "#6AF2B7", 1.8f);
                Canvas.Line(g, "M 188 368 Q 244 384 296 368", "#55E2A6", 3.2f);
            });
            Canvas.Shape(g, bell, null, 2.2f);
        }
    }

    static void DrawWellCheers(Graphics g, string dir) {
        // Ink-black gothic sailor uniform + crisp white sailor collar + surgical crimson neckerchief + gold anchor
        string dress = Canvas.AsymCoatSil(dir, 392f);
        Canvas.OuterInk(g, new[] { dress, Canvas.TallBootsSil(dir) });
        Canvas.DrawTallBoots(g, dir, "#242732", "#12131A", "#F4F5F8", "#E43E52", 378f);
        Canvas.Grad(g, dress, "#343744", "#171922", 200, 200, 310, 396, 2.2f);
        if (dir == "south") {
            Canvas.Shape(g, "M 224 202 L 256 244 L 288 202 L 296 222 L 256 254 L 216 222 Z", "#F4F5F8", 2.2f);
            Canvas.Shape(g, "M 248 228 L 264 228 L 262 246 L 267 272 L 256 284 L 245 272 L 250 246 Z", "#D93446", 1.8f);
            Canvas.Shape(g, "M 204 300 L 308 300 L 308 312 L 204 312 Z", "#14151B", 2.0f);
            Canvas.Shape(g, "M 248 299 L 264 299 L 264 313 L 248 313 Z", "#DFBA62", 1.6f);
            Canvas.Line(g, "M 196 376 L 316 376 M 194 384 L 318 384", "#F4F5F8", 2.0f);
            Canvas.Line(g, "M 278 260 L 278 276 M 272 264 L 284 264 M 271 271 C 274 278 282 278 285 271", "#DFBA62", 2.0f);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 216 202 L 296 202 L 298 256 L 214 256 Z", "#F4F5F8", 2.2f);
            Canvas.Line(g, "M 220 246 L 292 246", "#2558B0", 2.6f);
            Canvas.Shape(g, "M 204 300 L 308 300 L 308 312 L 204 312 Z", "#14151B", 2.0f);
            Canvas.Line(g, "M 256 268 L 256 286 M 249 273 L 263 273 M 248 281 C 252 289 260 289 264 281", "#DFBA62", 2.2f);
            Canvas.Line(g, "M 196 378 L 316 378", "#F4F5F8", 2.2f);
        } else {
            Canvas.ClipTo(g, dress, () => {
                Canvas.Shape(g, "M 234 202 L 289 200 L 298 242 L 254 254 L 222 232 Z", "#F4F5F8", 2.2f);
                Canvas.Shape(g, "M 280 224 L 292 224 L 296 264 L 286 274 L 276 262 Z", "#D93446", 1.8f);
                Canvas.Shape(g, "M 202 298 L 302 296 L 302 308 L 200 310 Z", "#14151B", 2.0f);
                Canvas.Line(g, "M 192 378 L 284 376", "#F4F5F8", 2.2f);
                Canvas.Line(g, "M 270 264 L 270 278 M 264 268 L 276 268 M 264 274 C 267 280 273 280 276 274", "#DFBA62", 1.8f);
            });
            Canvas.Shape(g, dress, null, 2.2f);
        }
    }

    static void DrawPunishingBird(Graphics g, string dir) {
        // Pure porcelain-white gothic coat + charcoal belt & boots + surgical crimson feathered crest & hem warning bar
        string coat = Canvas.TrenchCoatSil(dir, 390f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) });
        Canvas.DrawTallBoots(g, dir, "#24262E", "#121319", "#C42832", "#F4F5F8", 378f);
        Canvas.Grad(g, coat, "#FFFFFF", "#C6CCD8", 200, 200, 310, 396, 2.2f);
        if (dir == "south") {
            Canvas.Line(g, "M 228 242 L 228 386 M 246 254 L 246 392 M 266 254 L 266 392 M 284 242 L 284 386", "#9AA2B5", 1.5f);
            Canvas.Shape(g, "M 234 238 L 245 256 L 256 244 L 267 256 L 278 238 L 270 264 L 256 272 L 242 264 Z", "#D62832", 2.0f);
            Canvas.Shape(g, "M 204 300 L 308 300 L 308 312 L 204 312 Z", "#181A22", 2.0f);
            Canvas.Shape(g, "M 200 372 L 312 372 L 313 383 L 199 383 Z", "#D62832", 1.8f);
            Canvas.Shape(g, "M 248 299 L 264 299 L 264 313 L 248 313 Z", "#DFBA62", 1.6f);
            Canvas.Collar(g, "south", "#1E2028", null);
        } else if (dir == "north") {
            Canvas.Line(g, "M 226 238 L 226 386 M 256 226 L 256 392 M 286 238 L 286 386", "#9AA2B5", 1.6f);
            Canvas.Shape(g, "M 204 300 L 308 300 L 308 312 L 204 312 Z", "#181A22", 2.0f);
            Canvas.Shape(g, "M 200 372 L 312 372 L 313 383 L 199 383 Z", "#D62832", 1.8f);
            Canvas.Collar(g, "north", "#1E2028", null);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Shape(g, "M 270 238 L 282 252 L 294 240 L 290 264 L 276 270 Z", "#D62832", 1.8f);
                Canvas.Shape(g, "M 202 298 L 302 296 L 302 308 L 200 310 Z", "#181A22", 2.0f);
                Canvas.Shape(g, "M 196 370 L 286 368 L 287 379 L 195 381 Z", "#D62832", 1.8f);
                Canvas.Collar(g, "east", "#1E2028", null);
            });
            Canvas.Shape(g, coat, null, 2.2f);
        }
    }

    static void DrawVoidDream(Graphics g, string dir) {
        // Obsidian-black draped night cloak + slate-white capelet + surgical deep-violet inner slash & golden sleeping eye
        string coat = Canvas.AsymCoatSil(dir, 394f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) });
        Canvas.DrawTallBoots(g, dir, "#23222E", "#111018", "#5E3D96", "#F0CF69", 378f);
        Canvas.Grad(g, coat, "#2E303B", "#13141B", 200, 200, 310, 400, 2.2f);
        if (dir == "south") {
            Canvas.Grad(g, "M 252 292 L 314 292 L 320 394 L 244 398 Z", "#4B2B78", "#23123E", 244, 292, 320, 398, 2.0f);
            Canvas.Shape(g, "M 218 204 L 256 238 L 294 204 L 302 228 L 256 248 L 210 228 Z", "#D8DCE8", 2.0f);
            Canvas.Shape(g, "M 204 302 L 308 302 L 308 313 L 204 313 Z", "#14151B", 2.0f);
            Canvas.Shape(g, "M 238 264 C 248 256 264 256 274 264 C 264 272 248 272 238 264 Z", "#F2D16B", 1.8f);
            Canvas.Line(g, "M 240 264 Q 256 272 272 264", "#181228", 2.0f);
            Canvas.Star4(g, "#F6DC88", 230, 344, 6f); Canvas.Star4(g, "#F6DC88", 282, 356, 6f); Canvas.Star4(g, "#F6DC88", 256, 378, 7f);
            Canvas.Line(g, "M 196 388 L 316 388", "#F0CF69", 2.0f);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 214 202 L 298 202 L 298 236 L 214 236 Z", "#D8DCE8", 2.0f);
            Canvas.Shape(g, "M 238 266 C 248 258 264 258 274 266 C 264 274 248 274 238 266 Z", "#F2D16B", 1.8f);
            Canvas.Line(g, "M 240 266 Q 256 274 272 266", "#181228", 2.0f);
            Canvas.Star4(g, "#F6DC88", 232, 336, 6f); Canvas.Star4(g, "#F6DC88", 280, 362, 6f);
            Canvas.Line(g, "M 196 388 L 316 388", "#F0CF69", 2.0f);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Grad(g, "M 248 292 L 300 292 L 280 392 L 238 396 Z", "#4B2B78", "#23123E", 238, 292, 296, 396, 2.0f);
                Canvas.Shape(g, "M 238 202 L 289 200 L 298 228 L 266 244 L 228 224 Z", "#D8DCE8", 2.0f);
                Canvas.Shape(g, "M 202 300 L 302 298 L 302 310 L 200 312 Z", "#14151B", 2.0f);
                Canvas.Shape(g, "M 262 262 C 272 255 286 255 294 262 C 286 269 272 269 262 262 Z", "#F2D16B", 1.8f);
                Canvas.Star4(g, "#F6DC88", 228, 344, 6f); Canvas.Star4(g, "#F6DC88", 262, 368, 6f);
                Canvas.Line(g, "M 194 386 L 280 384", "#F0CF69", 2.0f);
            });
            Canvas.Shape(g, coat, null, 2.2f);
        }
    }

    public static RenderResult Run(string root, string monolynTexRoot, string reviewPath) {
        string[] abns = { "BurrowingHeaven", "FairyFestival", "WellCheers", "PunishingBird", "VoidDream" };
        string[] suits = { "BurrowingHeavenSuit", "FairyFestivalSuit", "WellCheersSuit", "PunishingBirdSuit", "VoidDreamSuit" };
        string[] labels = { "BurrowingHeaven\n(Heaven)", "FairyFestival\n(Wingbeat)", "WellCheers\n(Soda)", "PunishingBird\n(Beak)", "VoidDream\n(Dreamy)" };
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
                    if (idx == 0) DrawBurrowingHeaven(g, dir);
                    else if (idx == 1) DrawFairyFestival(g, dir);
                    else if (idx == 2) DrawWellCheers(g, dir);
                    else if (idx == 3) DrawPunishingBird(g, dir);
                    else DrawVoidDream(g, dir);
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

        Canvas.BuildReviewSheet("MONOLYN HAR  /  GROUP 2 (MONOCHROME GOTHIC)", labels, bmps, monolynTexRoot, reviewPath);
        for (int s = 0; s < suits.Length; s++)
            for (int d = 0; d < dirs.Length; d++)
                bmps[s, d].Dispose();

        return new RenderResult { Failures = failures, OutputDir = root, ReviewPath = reviewPath };
    }
}
'@

$review = Join-Path $env:TEMP 'Monolyn-Group2-review.png'
$res = [MonolynGroup2Suits]::Run($Root, $MonolynTexRoot, $review)
if ($res.Failures -gt 0) { throw "Group 2 coverage failures: $($res.Failures)" }
Write-Output "GROUP2 PASS; review=$review"
