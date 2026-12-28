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

public static class MonolynGroup1Suits {
    // Monochrome Gothic Direction 1: OneSin, MeatLantern, Laetitia, NothingThere
    static void DrawOneSin(Graphics g, string dir) {
        string coat = Canvas.AsymCoatSil(dir, 396f);
        string cape = (dir == "south")
            ? "M 210 210 C 232 230 264 234 298 212 L 320 392 L 256 404 L 220 350 L 202 260 Z"
            : (dir == "north"
                ? "M 210 206 L 302 206 L 320 394 C 276 406 236 406 192 394 Z"
                : "M 234 212 L 290 200 L 302 230 L 248 254 L 236 394 L 195 392 L 204 316 C 216 290 227 268 231 246 Z");

        Canvas.OuterInk(g, new[] { coat, cape, Canvas.TallBootsSil(dir) });
        Canvas.DrawTallBoots(g, dir, "#2B2D36", "#14151B", "#7E1F2A", "#D9D9E0", 384f);
        Canvas.Grad(g, coat, "#3A3D49", "#181A22", 200, 200, 310, 400, 2.2f);
        Canvas.Grad(g, cape, "#292B34", "#121319", 200, 206, 316, 400, 2.2f);

        if (dir == "south") {
            Canvas.Shape(g, "M 222 292 L 282 292 L 290 396 L 216 396 Z", "#E9EBF0", 2.0f);
            Canvas.Shade(g, "M 222 292 L 282 292 L 284 316 L 220 316 Z", "#8E94A4", 120);
            Canvas.Shape(g, "M 244 224 L 298 212 L 318 392 L 282 398 L 266 300 Z", "#23252E", 2.2f);
            Canvas.Line(g, "M 244 226 L 266 302 L 282 398", "#A32230", 3.4f);
            Canvas.Shape(g, "M 210 204 L 256 226 L 302 204 L 306 224 L 256 238 L 206 224 Z", "#F4F5F8", 2.2f);
            Canvas.Shape(g, "M 204 298 L 306 298 L 306 310 L 204 310 Z", "#14151B", 2.0f);
            Canvas.Cross(g, 256, 260, 0.72f, true, "#DFBA62");
            Canvas.Line(g, "M 226 322 L 224 388 M 286 322 L 294 388", "#4D5262", 1.8f);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 214 202 C 240 220 272 220 298 202 L 304 232 C 272 246 240 246 208 232 Z", "#F4F5F8", 2.2f);
            Canvas.Shade(g, "M 208 232 C 240 246 272 246 304 232 L 308 260 L 204 260 Z", "#0E0F14", 110);
            Canvas.Cross(g, 256, 262, 0.76f, true, "#DFBA62");
            Canvas.Line(g, "M 222 280 L 212 392 M 256 290 L 256 398 M 290 280 L 300 392", "#404452", 1.8f);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Shape(g, "M 250 288 L 300 286 L 280 394 L 242 396 Z", "#E9EBF0", 2.0f);
                Canvas.Line(g, "M 248 254 L 236 396", "#A32230", 3.2f);
                Canvas.Shape(g, "M 252 198 L 290 200 L 296 222 L 266 232 L 242 216 Z", "#F4F5F8", 2.2f);
                Canvas.Shape(g, "M 202 296 L 302 294 L 302 306 L 200 308 Z", "#14151B", 2.0f);
                Canvas.Cross(g, 276, 256, 0.54f, true, "#DFBA62");
            });
            Canvas.Shape(g, coat, null, 2.2f);
        }
    }

    static void DrawMeatLantern(Graphics g, string dir) {
        // Porcelain-white & charcoal hunter parka + dark-crimson sash + crisp jaw teeth + amber lure orb
        string parka = Canvas.TrenchCoatSil(dir, 382f);
        Canvas.OuterInk(g, new[] { parka, Canvas.TallBootsSil(dir) });
        Canvas.DrawTallBoots(g, dir, "#282932", "#14151B", "#7A1F28", "#C89B54", 374f);
        Canvas.Grad(g, parka, "#F4F5F8", "#AEB4C2", 200, 200, 310, 386, 2.2f);

        if (dir == "south") {
            Canvas.Grad(g, "M 226 220 L 286 220 L 278 362 L 234 362 Z", "#353844", "#1A1B23", 226, 220, 286, 362, 2.0f);
            Canvas.Shape(g, "M 238 228 L 274 228 L 272 296 L 240 296 Z", "#8C222C", 2.0f);
            // Jagged jaw teeth along dark lower trim
            Canvas.Shape(g, "M 199 354 L 313 354 L 314 382 C 276 390 236 390 198 382 Z", "#1A1B23", 2.2f);
            Canvas.Shape(g, "M 208 354 L 216 372 L 224 354 L 234 373 L 244 354 L 256 375 L 268 354 L 278 373 L 288 354 L 296 372 L 304 354 Z", "#F4F5F8", 1.8f);
            Canvas.Shape(g, "M 204 294 L 308 294 L 308 306 L 204 306 Z", "#14151B", 2.0f);
            Canvas.Shape(g, "M 248 293 L 264 293 L 264 307 L 248 307 Z", "#DFBA62", 1.8f);
            Canvas.Collar(g, "south", "#23252E", null);
            Canvas.OvalA(g, "#FFD84A", 110, 241, 238, 30, 30);
            Canvas.Oval(g, "#FFDC5E", 247, 244, 18, 18, 2.0f);
            Canvas.Oval(g, "#FFF9D6", 251, 248, 7, 7);
        } else if (dir == "north") {
            Canvas.Shape(g, "M 222 204 C 242 224 270 224 290 204 L 284 246 L 228 246 Z", "#23252E", 2.2f);
            Canvas.Shape(g, "M 232 208 L 280 208 L 276 238 L 236 238 Z", "#8C222C", 1.8f);
            Canvas.Shape(g, "M 204 294 L 308 294 L 308 306 L 204 306 Z", "#14151B", 2.0f);
            Canvas.Shape(g, "M 199 354 L 313 354 L 314 382 C 276 390 236 390 198 382 Z", "#1A1B23", 2.2f);
            Canvas.Shape(g, "M 208 354 L 218 370 L 230 354 L 242 372 L 256 354 L 270 372 L 282 354 L 294 370 L 304 354 Z", "#F4F5F8", 1.8f);
        } else {
            Canvas.ClipTo(g, parka, () => {
                Canvas.Grad(g, "M 254 222 L 304 222 L 292 354 L 246 354 Z", "#353844", "#1A1B23", 250, 222, 304, 354, 2.0f);
                Canvas.Shape(g, "M 264 228 L 298 228 L 296 292 L 264 292 Z", "#8C222C", 1.8f);
                Canvas.Shape(g, "M 197 352 L 296 350 L 292 382 C 258 390 220 390 194 382 Z", "#1A1B23", 2.2f);
                Canvas.Shape(g, "M 206 352 L 216 368 L 226 352 L 238 370 L 250 352 L 262 368 L 274 350 Z", "#F4F5F8", 1.8f);
                Canvas.Shape(g, "M 202 292 L 304 290 L 304 302 L 200 304 Z", "#14151B", 2.0f);
                Canvas.Collar(g, "east", "#23252E", null);
                Canvas.OvalA(g, "#FFD84A", 110, 263, 236, 28, 28);
                Canvas.Oval(g, "#FFDC5E", 269, 242, 16, 16, 2.0f);
                Canvas.Oval(g, "#FFF9D6", 273, 245, 6, 6);
            });
            Canvas.Shape(g, parka, null, 2.2f);
        }
    }

    static void DrawLaetitia(Graphics g, string dir) {
        string bell = Canvas.PuffBellSil(dir, 376f);
        Canvas.OuterInk(g, new[] { bell, Canvas.TallBootsSil(dir) });
        Canvas.DrawStockings(g, dir, "#F4F5F8", "#1B1C22", "#1C1D24", "#0D0E12", "#A32230", 364f);
        Canvas.Grad(g, bell, "#323540", "#16171E", 180, 200, 330, 390, 2.2f);

        if (dir == "south") {
            Canvas.Grad(g, "M 222 294 L 290 294 L 310 374 C 276 384 236 384 202 374 Z", "#F6F7FA", "#CDD2DF", 210, 294, 300, 384, 2.0f);
            Canvas.Shape(g, "M 228 202 L 256 226 L 284 202 L 282 234 L 256 244 L 230 234 Z", "#F6F7FA", 2.0f);
            Canvas.Shape(g, "M 192 218 C 184 234 186 246 206 252 L 214 222 Z", "#F6F7FA", 1.8f);
            Canvas.Shape(g, "M 320 218 C 328 234 326 246 306 252 L 298 222 Z", "#F6F7FA", 1.8f);
            Canvas.Line(g, "M 226 302 L 214 374 M 256 302 L 256 380 M 286 302 L 298 374", "#9AA2B5", 1.6f);
            Canvas.Heart(g, 256, 256, 0.72f, "#B52034");
            Canvas.Bow(g, 256, 292, 0.76f, "#22242E", "#A32230");
            Canvas.Heart(g, 234, 344, 0.48f, "#A32230"); Canvas.Heart(g, 278, 344, 0.48f, "#A32230");
        } else if (dir == "north") {
            Canvas.Shape(g, "M 192 218 C 184 234 186 246 206 252 L 214 222 Z", "#F6F7FA", 1.8f);
            Canvas.Shape(g, "M 320 218 C 328 234 326 246 306 252 L 298 222 Z", "#F6F7FA", 1.8f);
            Canvas.Shape(g, "M 232 198 L 280 198 L 278 214 L 234 214 Z", "#F6F7FA", 2.0f);
            Canvas.Bow(g, 256, 294, 0.94f, "#F4F5F8", "#9AA2B5");
            Canvas.Line(g, "M 204 372 Q 230 384 256 374 Q 282 384 308 372", "#F4F5F8", 3.6f);
        } else {
            Canvas.ClipTo(g, bell, () => {
                Canvas.Grad(g, "M 244 292 L 298 292 L 298 374 C 272 384 242 384 222 374 Z", "#F6F7FA", "#CDD2DF", 230, 292, 298, 384, 2.0f);
                Canvas.Shape(g, "M 252 198 L 290 200 L 296 222 L 266 232 L 244 218 Z", "#F6F7FA", 2.0f);
                Canvas.Heart(g, 282, 252, 0.60f, "#B52034");
                Canvas.Bow(g, 274, 290, 0.62f, "#22242E", "#A32230");
                Canvas.Heart(g, 268, 344, 0.46f, "#A32230");
            });
            Canvas.Shape(g, bell, null, 2.2f);
        }
    }

    static void DrawNothingThere(Graphics g, string dir) {
        string coat = Canvas.TrenchCoatSil(dir, 390f);
        Canvas.OuterInk(g, new[] { coat, Canvas.TallBootsSil(dir) });
        Canvas.DrawTallBoots(g, dir, "#23252C", "#111217", "#6B1B24", "#D8D2CA", 378f);
        Canvas.Grad(g, coat, "#373A45", "#181A22", 200, 200, 310, 392, 2.2f);

        if (dir == "south") {
            Canvas.Grad(g, "M 244 214 L 298 216 L 304 324 L 278 390 L 238 390 L 252 308 Z", "#9D212D", "#540F17", 240, 214, 300, 390, 2.2f);
            for (int i = 0; i < 4; i++) {
                float y = 248 + i * 16;
                Canvas.Shape(g, "M 242 " + y + " L 258 " + (y + 4) + " L 244 " + (y + 10) + " Z", "#F2EDE6", 1.5f);
            }
            Canvas.Collar(g, "south", "#F4F5F8", "#B51E2E");
            Canvas.MimicEye(g, 276, 272, 0.72f);
            Canvas.Shape(g, "M 204 302 L 308 302 L 308 313 L 204 313 Z", "#14151B", 2.0f);
            Canvas.Line(g, "M 222 250 L 216 382", "#525766", 1.8f);
        } else if (dir == "north") {
            Canvas.Grad(g, "M 232 214 L 280 214 L 272 288 L 240 288 Z", "#8C1E29", "#4B0E15", 232, 214, 280, 288, 2.0f);
            Canvas.MimicEye(g, 256, 248, 0.76f);
            Canvas.Shape(g, "M 204 302 L 308 302 L 308 313 L 204 313 Z", "#14151B", 2.0f);
            Canvas.Collar(g, "north", "#F4F5F8", null);
        } else {
            Canvas.ClipTo(g, coat, () => {
                Canvas.Grad(g, "M 260 218 L 306 220 L 298 316 L 274 388 L 248 388 Z", "#9D212D", "#540F17", 250, 218, 300, 388, 2.2f);
                for (int i = 0; i < 3; i++) {
                    float y = 248 + i * 15;
                    Canvas.Shape(g, "M 250 " + y + " L 264 " + (y + 3) + " L 251 " + (y + 9) + " Z", "#F2EDE6", 1.5f);
                }
                Canvas.Collar(g, "east", "#F4F5F8", "#B51E2E");
                Canvas.MimicEye(g, 280, 276, 0.60f);
                Canvas.Shape(g, "M 202 300 L 302 298 L 302 310 L 200 312 Z", "#14151B", 2.0f);
            });
            Canvas.Shape(g, coat, null, 2.2f);
        }
    }

    public static RenderResult Run(string root, string monolynTexRoot, string reviewPath) {
        string[] abns = { "OneSin", "MeatLantern", "Laetitia", "NothingThere" };
        string[] suits = { "OneSinSuit", "MeatLanternSuit", "LaetitiaSuit", "NothingThereSuit" };
        string[] labels = { "OneSin\n(Penitence)", "MeatLantern\n(Lantern)", "Laetitia\n(Laetitia)", "NothingThere\n(Mimicry)" };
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
                    if (idx == 0) DrawOneSin(g, dir);
                    else if (idx == 1) DrawMeatLantern(g, dir);
                    else if (idx == 2) DrawLaetitia(g, dir);
                    else DrawNothingThere(g, dir);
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

        Canvas.BuildReviewSheet("MONOLYN HAR  /  GROUP 1 (MONOCHROME GOTHIC)", labels, bmps, monolynTexRoot, reviewPath);
        for (int s = 0; s < suits.Length; s++)
            for (int d = 0; d < dirs.Length; d++)
                bmps[s, d].Dispose();

        return new RenderResult { Failures = failures, OutputDir = root, ReviewPath = reviewPath };
    }
}
'@

$review = Join-Path $env:TEMP 'Monolyn-Group1-review.png'
$res = [MonolynGroup1Suits]::Run($Root, $MonolynTexRoot, $review)
if ($res.Failures -gt 0) { throw "Group 1 coverage failures: $($res.Failures)" }
Write-Output "GROUP1 PASS; review=$review"
