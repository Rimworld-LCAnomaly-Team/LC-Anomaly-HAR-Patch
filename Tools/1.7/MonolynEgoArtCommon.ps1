$ErrorActionPreference = 'Stop'

$script:MonolynCommonDll = Join-Path $env:TEMP 'MonolynArtCommon_v2.dll'
$commonCs = @'
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Collections.Generic;
using System.Globalization;
using System.Text.RegularExpressions;

namespace MonolynArt {
    public struct RenderResult {
        public int Failures;
        public string OutputDir;
        public string ReviewPath;
    }

    public static class Canvas {
        public const int N = 512;
        public const int Scale = 3;
        public static readonly Color Ink = ColorTranslator.FromHtml("#0D0A11");

        public static Color Col(string hex) { return ColorTranslator.FromHtml(hex); }
        public static Color ColAlpha(string hex, int a) { var c = Col(hex); return Color.FromArgb(a, c.R, c.G, c.B); }

        public static GraphicsPath Path(string d) {
            var tokens = Regex.Matches(d, @"[MLCQZ]|-?\d+(?:\.\d+)?");
            var path = new GraphicsPath();
            int i = 0;
            PointF cur = new PointF();
            while (i < tokens.Count) {
                string op = tokens[i++].Value;
                if (op == "Z") { path.CloseFigure(); continue; }
                int argc = (op == "C") ? 6 : (op == "Q" ? 4 : 2);
                float[] a = new float[argc];
                for (int j = 0; j < argc; j++)
                    a[j] = float.Parse(tokens[i++].Value, CultureInfo.InvariantCulture);
                if (op == "M") { path.StartFigure(); cur = new PointF(a[0], a[1]); }
                else if (op == "L") { var nx = new PointF(a[0], a[1]); path.AddLine(cur, nx); cur = nx; }
                else if (op == "Q") {
                    var cp = new PointF(a[0], a[1]); var end = new PointF(a[2], a[3]);
                    var c1 = new PointF(cur.X + 2f / 3f * (cp.X - cur.X), cur.Y + 2f / 3f * (cp.Y - cur.Y));
                    var c2 = new PointF(end.X + 2f / 3f * (cp.X - end.X), end.Y + 2f / 3f * (cp.Y - end.Y));
                    path.AddBezier(cur, c1, c2, end); cur = end;
                } else {
                    var end = new PointF(a[4], a[5]);
                    path.AddBezier(cur, new PointF(a[0], a[1]), new PointF(a[2], a[3]), end); cur = end;
                }
            }
            return path;
        }

        public static void OuterInk(Graphics g, IEnumerable<string> silhouettes, float strokeWidth = 13.0f) {
            using (var pen = new Pen(Ink, strokeWidth))
            using (var fill = new SolidBrush(Ink)) {
                pen.LineJoin = LineJoin.Round; pen.StartCap = LineCap.Round; pen.EndCap = LineCap.Round;
                foreach (string d in silhouettes) {
                    using (var p = Path(d)) { g.DrawPath(pen, p); g.FillPath(fill, p); }
                }
            }
        }

        public static void Shape(Graphics g, string d, string fillHex, float lineW = 2.2f, string inkHex = "#0D0A11") {
            using (var p = Path(d)) {
                if (!string.IsNullOrEmpty(fillHex)) using (var b = new SolidBrush(Col(fillHex))) g.FillPath(b, p);
                if (lineW > 0f) using (var pen = new Pen(Col(inkHex), lineW)) {
                    pen.LineJoin = LineJoin.Round; pen.StartCap = LineCap.Round; pen.EndCap = LineCap.Round;
                    g.DrawPath(pen, p);
                }
            }
        }

        public static void Shade(Graphics g, string d, string hex, int alpha = 95) {
            using (var p = Path(d)) using (var b = new SolidBrush(ColAlpha(hex, alpha))) g.FillPath(b, p);
        }

        public static void ClipTo(Graphics g, string d, Action drawInside) {
            var st = g.Save();
            using (var p = Path(d)) { g.SetClip(p, CombineMode.Intersect); drawInside(); }
            g.Restore(st);
        }

        public static void Grad(Graphics g, string d, string lightHex, string darkHex, float x1, float y1, float x2, float y2, float lineW = 2.2f, string inkHex = "#0D0A11") {
            using (var p = Path(d)) using (var b = new LinearGradientBrush(new PointF(x1, y1), new PointF(x2, y2), Col(lightHex), Col(darkHex))) {
                b.WrapMode = WrapMode.TileFlipXY;
                g.FillPath(b, p);
                if (lineW > 0f) using (var pen = new Pen(Col(inkHex), lineW)) {
                    pen.LineJoin = LineJoin.Round; pen.StartCap = LineCap.Round; pen.EndCap = LineCap.Round;
                    g.DrawPath(pen, p);
                }
            }
        }

        public static void Line(Graphics g, string d, string hex, float width) {
            using (var p = Path(d)) using (var pen = new Pen(Col(hex), width)) {
                pen.LineJoin = LineJoin.Round; pen.StartCap = LineCap.Round; pen.EndCap = LineCap.Round;
                g.DrawPath(pen, p);
            }
        }

        public static void LineA(Graphics g, string d, string hex, int alpha, float width) {
            using (var p = Path(d)) using (var pen = new Pen(ColAlpha(hex, alpha), width)) {
                pen.LineJoin = LineJoin.Round; pen.StartCap = LineCap.Round; pen.EndCap = LineCap.Round;
                g.DrawPath(pen, p);
            }
        }

        public static void Oval(Graphics g, string hex, float x, float y, float w, float h, float lineW = 0f, string inkHex = "#0D0A11") {
            using (var b = new SolidBrush(Col(hex))) g.FillEllipse(b, x, y, w, h);
            if (lineW > 0f) using (var pen = new Pen(Col(inkHex), lineW)) g.DrawEllipse(pen, x, y, w, h);
        }

        public static void OvalA(Graphics g, string hex, int alpha, float x, float y, float w, float h) {
            using (var b = new SolidBrush(ColAlpha(hex, alpha))) g.FillEllipse(b, x, y, w, h);
        }

        public static void Star4(Graphics g, string hex, float cx, float cy, float r) {
            float ir = r * 0.28f;
            string d = string.Format(CultureInfo.InvariantCulture,
                "M {0} {1} L {2} {3} L {4} {5} L {2} {6} L {0} {7} L {8} {6} L {9} {5} L {8} {3} Z",
                cx, cy - r, cx + ir, cy - ir, cx + r, cy, cy + ir, cy + r, cx - ir, cx - r);
            Shape(g, d, hex, 0f);
        }

        // ---- Silhouette Builders ----
        public static string AsymCoatSil(string dir, float botY = 396f) {
            if (dir == "east") {
                float fx = 276f - (botY - 376f) * 0.55f;
                return string.Format(CultureInfo.InvariantCulture,
                    "M 258 196 L 292 198 L 306 218 C 309 242 308 262 303 284 C 301 304 298 326 292 346 L {0} {1} C {2} {3} 214 {4} 195 {5} L 200 342 C 206 314 216 290 227 268 C 231 248 231 228 234 212 Z",
                    fx, botY, fx - 22f, botY + 6f, botY + 5f, botY - 2f);
            }
            return string.Format(CultureInfo.InvariantCulture, "M 237 196 L 275 196 L 304 214 L 315 266 L 310 328 L 322 {0} C 280 {1} 232 {1} 190 {0} L 202 328 L 197 266 L 208 214 Z", botY, botY + 12f);
        }

        public static string TrenchCoatSil(string dir, float botY = 390f) {
            if (dir == "east") {
                float fx = 275f - (botY - 376f) * 0.55f;
                return string.Format(CultureInfo.InvariantCulture,
                    "M 258 196 L 292 198 L 306 218 C 309 242 308 262 303 284 C 301 304 298 326 292 346 L {0} {1} C {2} {3} 214 {3} 195 {1} L 200 342 C 206 314 216 290 227 268 C 231 248 231 228 234 212 Z",
                    fx, botY, fx - 22f, botY + 5f);
            }
            return string.Format(CultureInfo.InvariantCulture, "M 237 196 L 275 196 L 304 214 L 312 266 L 308 328 L 314 {0} C 276 {1} 236 {1} 198 {0} L 204 328 L 200 266 L 208 214 Z", botY, botY + 8f);
        }

        public static string PuffBellSil(string dir, float skirtBot = 376f) {
            if (dir == "east")
                return string.Format(CultureInfo.InvariantCulture,
                    "M 258 196 L 292 198 L 306 218 C 309 240 307 262 300 286 L 298 {0} C 266 {1} 214 {1} 186 {0} L 206 308 C 216 290 224 276 227 262 C 231 244 231 226 234 212 Z",
                    skirtBot, skirtBot + 9f);
            return string.Format(CultureInfo.InvariantCulture, "M 237 196 L 275 196 L 302 212 C 314 226 318 240 314 252 L 304 256 L 302 292 L 334 {0} C 284 {1} 228 {1} 178 {0} L 210 292 L 208 256 L 198 252 C 194 240 198 226 210 212 Z", skirtBot, skirtBot + 12f);
        }

        public static string ShortJacketSil(string dir, float hemY = 360f) {
            if (dir == "east") {
                float fx = hemY > 365f ? 272f : 286f;
                float bx = hemY > 365f ? 196f : 198f;
                return string.Format(CultureInfo.InvariantCulture,
                    "M 258 196 L 292 198 L 306 218 C 309 242 307 264 303 286 C 301 308 297 332 {0} {1} L {2} {3} L 204 316 C 214 292 224 276 227 264 C 231 246 231 228 234 212 Z",
                    fx, hemY, bx, hemY - 4f);
            }
            return string.Format(CultureInfo.InvariantCulture, "M 237 196 L 275 196 L 304 215 L 312 264 L 312 {0} C 278 {1} 234 {1} 200 {0} L 200 264 L 208 215 Z", hemY, hemY + 8f);
        }

        public static string TallBootsSil(string dir) {
            if (dir == "east") return "M 197 364 C 226 370 256 368 280 364 C 272 384 260 402 246 418 L 238 438 C 222 442 204 441 197 434 C 195 414 195 388 197 364 Z";
            return "M 204 364 C 224 372 242 370 253 366 L 254 442 C 237 444 222 443 213 436 L 206 404 Z M 259 366 C 270 370 288 372 308 364 L 306 404 L 299 436 C 290 443 275 444 258 442 Z";
        }

        public static string ShoesSil(string dir) {
            if (dir == "east") return "M 196 414 C 214 412 230 416 241 424 L 238 439 C 222 442 204 441 197 435 Z";
            return "M 213 409 C 228 405 244 406 254 414 L 253 442 C 237 444 222 443 213 436 Z M 258 414 C 268 406 284 405 299 409 L 299 436 C 290 443 275 444 259 442 Z";
        }

        // ---- Footwear ----
        public static void DrawTallBoots(Graphics g, string dir, string main, string dark, string cuff, string lace, float startY = 378f) {
            if (dir == "east") {
                string b = string.Format(CultureInfo.InvariantCulture,
                    "M 197 {0} C 224 {1} 248 {1} 271 {0} C 263 398 250 414 242 424 L 238 439 C 222 442 204 441 197 435 C 195 414 195 394 197 {0} Z", startY, startY + 6f);
                Grad(g, b, main, dark, 197, startY, 266, 440, 2.2f);
                Shape(g, string.Format(CultureInfo.InvariantCulture, "M 197 {0} C 224 {1} 248 {1} 271 {0} L 269 {2} C 246 {3} 222 {3} 197 {2} Z", startY - 2, startY + 4, startY + 9, startY + 14), cuff, 1.8f);
                Line(g, "M 210 398 L 246 400 M 206 412 L 238 414", lace, 2.0f);
                Shape(g, "M 197 429 L 238 429 L 238 439 C 222 442 204 441 197 435 Z", "#0E0C12", 1.8f);
            } else {
                string bl = string.Format(CultureInfo.InvariantCulture, "M 205 {0} C 224 {1} 242 {1} 254 {0} L 254 442 C 237 444 222 443 213 436 L 207 404 Z", startY, startY + 6f);
                string br = string.Format(CultureInfo.InvariantCulture, "M 258 {0} C 270 {1} 288 {1} 307 {0} L 305 404 L 299 436 C 290 443 275 444 258 442 Z", startY, startY + 6f);
                Grad(g, bl, main, dark, 205, startY, 254, 442, 2.2f);
                Grad(g, br, main, dark, 258, startY, 307, 442, 2.2f);
                Shape(g, string.Format(CultureInfo.InvariantCulture, "M 204 {0} C 224 {1} 242 {1} 255 {0} L 254 {2} C 242 {3} 224 {3} 205 {2} Z", startY - 2, startY + 4, startY + 9, startY + 14), cuff, 1.8f);
                Shape(g, string.Format(CultureInfo.InvariantCulture, "M 257 {0} C 270 {1} 288 {1} 308 {0} L 307 {2} C 288 {3} 270 {3} 258 {2} Z", startY - 2, startY + 4, startY + 9, startY + 14), cuff, 1.8f);
                Line(g, "M 218 398 L 245 400 M 267 400 L 294 398 M 220 413 L 246 415 M 266 415 L 292 413", lace, 2.0f);
                Shape(g, "M 215 430 L 253 430 L 253 442 C 237 444 222 443 213 436 Z", "#0E0C12", 1.8f);
                Shape(g, "M 259 430 L 297 430 L 299 436 C 290 443 275 444 259 442 Z", "#0E0C12", 1.8f);
            }
        }

        public static void DrawSeparatedShoes(Graphics g, string dir, string shoeLight, string shoeDark, string strapHex) {
            if (dir == "east") {
                Grad(g, "M 196 416 C 214 414 230 418 241 426 L 238 439 C 222 442 204 441 197 435 Z", shoeLight, shoeDark, 197, 414, 240, 441, 2.2f);
                if (!string.IsNullOrEmpty(strapHex)) Line(g, "M 203 422 L 233 426", strapHex, 2.2f);
                LineA(g, "M 222 426 Q 232 429 235 434", "#FFFFFF", 90, 1.6f);
            } else {
                Grad(g, "M 213 414 C 228 410 244 411 254 418 L 253 442 C 237 444 222 443 213 436 Z", shoeLight, shoeDark, 214, 412, 252, 442, 2.2f);
                Grad(g, "M 258 418 C 268 411 284 410 299 414 L 299 436 C 290 443 275 444 259 442 Z", shoeLight, shoeDark, 260, 412, 298, 442, 2.2f);
                if (!string.IsNullOrEmpty(strapHex)) Line(g, "M 216 420 L 250 420 M 262 420 L 296 420", strapHex, 2.2f);
                OvalA(g, "#FFFFFF", 75, 224, 424, 14, 8); OvalA(g, "#FFFFFF", 75, 274, 424, 14, 8);
            }
        }

        public static void DrawStockings(Graphics g, string dir, string baseCol, string stripeCol, string shoeMain, string shoeDark, string strap, float startY = 364f) {
            if (dir == "east") {
                string leg = string.Format(CultureInfo.InvariantCulture, "M 198 {0} L 281 {0} C 266 392 250 414 238 439 L 197 439 C 195 414 196 388 198 {0} Z", startY);
                Shape(g, leg, baseCol, 2.2f);
                if (!string.IsNullOrEmpty(stripeCol))
                    for (float y = startY + 10; y <= 416; y += 11) {
                        float rx = 272f - (y - startY) * 0.65f;
                        Line(g, "M 198 " + y.ToString(CultureInfo.InvariantCulture) + " L " + rx.ToString(CultureInfo.InvariantCulture) + " " + (y - 2).ToString(CultureInfo.InvariantCulture), stripeCol, 4.0f);
                    }
            } else {
                string ll = string.Format(CultureInfo.InvariantCulture, "M 205 {0} L 254 {0} L 254 441 L 213 436 L 207 402 Z", startY);
                string lr = string.Format(CultureInfo.InvariantCulture, "M 258 {0} L 307 {0} L 305 402 L 299 436 L 258 441 Z", startY);
                Shape(g, ll, baseCol, 2.2f); Shape(g, lr, baseCol, 2.2f);
                if (!string.IsNullOrEmpty(stripeCol))
                    for (float y = startY + 10; y <= 416; y += 11) Line(g, "M 207 " + y + " L 252 " + y + " M 260 " + y + " L 305 " + y, stripeCol, 4.0f);
            }
            DrawSeparatedShoes(g, dir, shoeMain, shoeDark, strap);
        }

        public static void DrawTrousersAndBoots(Graphics g, string dir, string pantLight, string pantDark, string shoeMain, string shoeDark, string accent, float topY = 330f) {
            if (dir == "east") {
                Grad(g, string.Format(CultureInfo.InvariantCulture, "M 200 {0} L 293 {0} C 280 374 256 406 238 439 L 197 439 C 195 404 197 368 200 {0} Z", topY), pantLight, pantDark, 198, topY, 286, 440, 2.2f);
            } else {
                Grad(g, string.Format(CultureInfo.InvariantCulture, "M 205 {0} L 307 {0} L 302 396 L 289 441 L 258 441 L 256 386 L 254 441 L 223 441 L 210 396 Z", topY), pantLight, pantDark, 205, topY, 307, 442, 2.2f);
                Line(g, "M 256 354 L 256 441", "#0D0A11", 2.4f);
            }
            DrawSeparatedShoes(g, dir, shoeMain, shoeDark, accent);
        }

        // ---- Shared Emblems & Collars ----
        public static void Collar(Graphics g, string dir, string colHex, string tieHex = null) {
            if (dir == "south") {
                Shape(g, "M 228 200 L 256 226 L 284 200 L 280 230 L 256 238 L 232 230 Z", colHex, 2.0f);
                if (!string.IsNullOrEmpty(tieHex)) Shape(g, "M 251 224 L 261 224 L 263 262 L 256 272 L 249 262 Z", tieHex, 1.8f);
            } else if (dir == "north") {
                Shape(g, "M 234 196 L 278 196 L 276 212 L 236 212 Z", colHex, 2.0f);
            } else {
                Shape(g, "M 254 198 L 290 200 L 295 220 L 268 228 L 246 214 Z", colHex, 2.0f);
                if (!string.IsNullOrEmpty(tieHex)) Shape(g, "M 282 218 L 290 218 L 293 252 L 286 260 L 279 250 Z", tieHex, 1.8f);
            }
        }

        public static void Cross(Graphics g, float x, float y, float s, bool thorn, string gold = "#DFBA62") {
            var st = g.Save(); g.TranslateTransform(x, y); g.ScaleTransform(s, s);
            Shape(g, "M -4 -22 L 4 -22 L 4 -8 L 15 -8 L 15 -1 L 4 -1 L 4 22 L -4 22 L -4 -1 L -15 -1 L -15 -8 L -4 -8 Z", gold, 1.8f);
            Shape(g, "M -1.5 -18 L 1.5 -18 L 1.5 -5.5 L 11.5 -5.5 L 11.5 -3.5 L 1.5 -3.5 L 1.5 18 L -1.5 18 L -1.5 -3.5 L -11.5 -3.5 L -11.5 -5.5 L -1.5 -5.5 Z", "#FFF8E4", 0f);
            if (thorn) Line(g, "M -7 -16 C 10 -12 10 -4 -5 0 C -13 4 12 10 4 17 M 5 -16 C -11 -10 -10 -5 6 0 C 14 5 -9 11 -3 17", "#6B1E1B", 2.6f);
            g.Restore(st);
        }

        public static void Heart(Graphics g, float x, float y, float s, string fill, string line = "#0D0A11") {
            var st = g.Save(); g.TranslateTransform(x, y); g.ScaleTransform(s, s);
            Shape(g, "M 0 10 C -11 2 -14 -8 -7 -13 C -3 -15 0 -11 0 -7 C 0 -11 3 -15 7 -13 C 14 -8 11 2 0 10 Z", fill, 1.8f, line);
            OvalA(g, "#FFFFFF", 110, -7, -10, 4, 4);
            g.Restore(st);
        }

        public static void Bow(Graphics g, float x, float y, float s, string fill, string shade) {
            var st = g.Save(); g.TranslateTransform(x, y); g.ScaleTransform(s, s);
            Shape(g, "M -4 5 L -16 26 L -7 22 L -1 6 Z", shade, 1.8f);
            Shape(g, "M 4 5 L 16 26 L 7 22 L 1 6 Z", shade, 1.8f);
            Shape(g, "M -2 0 L -22 -13 C -27 -4 -27 7 -20 14 Z", fill, 2.0f);
            Shape(g, "M 2 0 L 22 -13 C 27 -4 27 7 20 14 Z", fill, 2.0f);
            Line(g, "M -6 0 L -18 -3 M 6 0 L 18 -3", shade, 1.6f);
            Shape(g, "M -5 -5 L 5 -5 L 5 5 L -5 5 Z", fill, 2.0f);
            g.Restore(st);
        }

        public static void MimicEye(Graphics g, float x, float y, float s, string iris = "#2AC95D") {
            var st = g.Save(); g.TranslateTransform(x, y); g.ScaleTransform(s, s);
            OvalA(g, iris, 65, -24, -15, 48, 30);
            Shape(g, "M -20 0 C -10 -12 10 -12 20 0 C 10 12 -10 12 -20 0 Z", "#ECFBE1", 2.2f);
            Oval(g, iris, -8, -8, 16, 16, 1.6f);
            Oval(g, "#0D0A11", -3, -6, 6, 12);
            Oval(g, "#FFFFFF", -6, -5, 3, 3);
            g.Restore(st);
        }

        public static Bitmap RenderTexture(Action<Graphics> drawAction) {
            using (var hi = new Bitmap(N * Scale, N * Scale, PixelFormat.Format32bppArgb)) {
                using (var g = Graphics.FromImage(hi)) {
                    g.Clear(Color.Transparent);
                    g.ScaleTransform(Scale, Scale);
                    g.SmoothingMode = SmoothingMode.AntiAlias;
                    g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                    drawAction(g);
                }
                var outBmp = new Bitmap(N, N, PixelFormat.Format32bppArgb);
                using (var g = Graphics.FromImage(outBmp)) {
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                    g.DrawImage(hi, new Rectangle(0, 0, N, N));
                }
                return outBmp;
            }
        }

        public static int VerifyBodyCoverage(Bitmap art, Bitmap naked, string dir, int yTop, int yBot, string suitName) {
            int covered = 0, leaks = 0;
            for (int y = yTop; y <= yBot; y++)
                for (int x = 0; x < N; x++)
                    if (naked.GetPixel(x, y).A >= 16) { covered++; if (art.GetPixel(x, y).A < 255) leaks++; }
            Console.WriteLine("  [{0}] {1} ({2}) y={3}..{4}: bodyPx={5}, leaks={6}", leaks > 0 ? "LEAK" : "OK", suitName, dir, yTop, yBot, covered, leaks);
            return leaks;
        }

        public static Bitmap CompositeMonolyn(string monolynTexRoot, Bitmap suitBmp, string dir) {
            var res = new Bitmap(N, N, PixelFormat.Format32bppArgb);
            string nakedPath = System.IO.Path.Combine(monolynTexRoot, "Bodies", "Naked_Thin_" + dir + ".png");
            string headPath = System.IO.Path.Combine(monolynTexRoot, "Heads", "MonolynHead1_" + dir + ".png");
            string hairBPath = System.IO.Path.Combine(monolynTexRoot, "Hairs", "HairB", "HairB1_" + dir + ".png");
            string hairFPath = System.IO.Path.Combine(monolynTexRoot, "Hairs", "HairF", "HairF1_" + dir + ".png");
            int hDx = (dir == "east") ? 18 : 0, hDy = (dir == "east") ? -124 : -120;

            using (var g = Graphics.FromImage(res)) {
                g.Clear(Color.Transparent);
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                if (dir == "north") {
                    if (File.Exists(nakedPath)) using (var n = new Bitmap(nakedPath)) g.DrawImage(n, new Rectangle(0, 0, N, N));
                    g.DrawImage(suitBmp, new Rectangle(0, 0, N, N));
                    if (File.Exists(headPath)) using (var h = new Bitmap(headPath)) g.DrawImage(h, new Rectangle(hDx, hDy, N, N));
                    if (File.Exists(hairBPath)) using (var hb = new Bitmap(hairBPath)) g.DrawImage(hb, new Rectangle(hDx, hDy, N, N));
                    if (File.Exists(hairFPath)) using (var hf = new Bitmap(hairFPath)) g.DrawImage(hf, new Rectangle(hDx, hDy, N, N));
                } else {
                    if (File.Exists(hairBPath)) using (var hb = new Bitmap(hairBPath)) g.DrawImage(hb, new Rectangle(hDx, hDy, N, N));
                    if (File.Exists(nakedPath)) using (var n = new Bitmap(nakedPath)) g.DrawImage(n, new Rectangle(0, 0, N, N));
                    g.DrawImage(suitBmp, new Rectangle(0, 0, N, N));
                    if (File.Exists(headPath)) using (var h = new Bitmap(headPath)) g.DrawImage(h, new Rectangle(hDx, hDy, N, N));
                    if (File.Exists(hairFPath)) using (var hf = new Bitmap(hairFPath)) g.DrawImage(hf, new Rectangle(hDx, hDy, N, N));
                }
            }
            return res;
        }

        public static void BuildReviewSheet(string title, string[] suitLabels, Bitmap[,] suitBmps, string monolynTexRoot, string reviewPath) {
            int rows = suitLabels.Length;
            int cols = 4;
            int cellW = 300, cellH = 340, padX = 20, padY = 24, headerH = 68;
            int W = padX * 2 + cols * cellW + (cols - 1) * 14 + 210;
            int H = headerH + rows * (cellH + padY) + 20;

            using (var sheet = new Bitmap(W, H, PixelFormat.Format32bppArgb))
            using (var g = Graphics.FromImage(sheet))
            using (var fTitle = new Font("Arial", 22, FontStyle.Bold))
            using (var fLabel = new Font("Arial", 14, FontStyle.Bold))
            using (var fSub = new Font("Arial", 11))
            using (var brushTxt = new SolidBrush(Col("#ECE8F2")))
            using (var brushDim = new SolidBrush(Col("#A7A0B5"))) {
                g.Clear(Col("#1B1923"));
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.DrawString(title, fTitle, brushTxt, 24, 18);

                string[] dirs = { "south", "north", "east" };
                for (int r = 0; r < rows; r++) {
                    int ry = headerH + r * (cellH + padY);
                    g.DrawString(suitLabels[r], fLabel, brushTxt, 24, ry + 112);
                    g.DrawString("Monochrome Gothic\nS / N / E + Raw", fSub, brushDim, 24, ry + 178);

                    int startX = 224;
                    for (int c = 0; c < 4; c++) {
                        int cx = startX + c * (cellW + 14);
                        using (var panel = new SolidBrush(Col(c == 3 ? "#B8B2BF" : "#C9C3CE"))) {
                            g.FillRectangle(panel, cx, ry, cellW, cellH);
                        }
                        if (c < 3) {
                            using (var comp = CompositeMonolyn(monolynTexRoot, suitBmps[r, c], dirs[c])) {
                                Rectangle crop = new Rectangle(96, 48, 320, 405);
                                g.DrawImage(comp, new Rectangle(cx + 12, ry + 8, cellW - 24, cellH - 36), crop, GraphicsUnit.Pixel);
                            }
                            g.DrawString(dirs[c].ToUpperInvariant() + " + Monolyn", fSub, brushDim, cx + 6, ry + cellH - 22);
                        } else {
                            Rectangle crop = new Rectangle(138, 178, 236, 276);
                            g.DrawImage(suitBmps[r, 0], new Rectangle(cx + 12, ry + 14, 134, 152), crop, GraphicsUnit.Pixel);
                            g.DrawImage(suitBmps[r, 2], new Rectangle(cx + 154, ry + 14, 134, 152), crop, GraphicsUnit.Pixel);
                            g.DrawImage(suitBmps[r, 1], new Rectangle(cx + 83, ry + 168, 134, 146), crop, GraphicsUnit.Pixel);
                            g.DrawString("Apparel Only (S / E / N)", fSub, brushDim, cx + 6, ry + cellH - 22);
                        }
                    }
                }
                sheet.Save(reviewPath, ImageFormat.Png);
            }
            Console.WriteLine("REVIEW " + reviewPath);
        }
    }
}
'@
if (-not ('MonolynArt.Canvas' -as [type])) {
    if (Test-Path -LiteralPath $script:MonolynCommonDll) { Remove-Item -LiteralPath $script:MonolynCommonDll -Force -ErrorAction SilentlyContinue }
    Add-Type -ReferencedAssemblies @('System.Drawing') -TypeDefinition $commonCs -OutputAssembly $script:MonolynCommonDll
    Add-Type -Path $script:MonolynCommonDll
}
