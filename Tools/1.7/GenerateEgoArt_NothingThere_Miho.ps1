param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path, [string]$WorkshopBodyRoot = '')
$ErrorActionPreference = 'Stop'
# Original procedural vector art. Workshop rasters are read only for optional QA.
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Collections.Generic;
using System.Globalization;
using System.Text.RegularExpressions;

public static class MihoMimicryArt {
    const int N=512, Scale=3;
    static readonly Color Ink=ColorTranslator.FromHtml("#12080B");
    static Color Col(string s) { return ColorTranslator.FromHtml(s); }
    static GraphicsPath Path(string s) {
        var t=Regex.Matches(s,@"[MLCZ]|-?\d+(?:\.\d+)?");
        var p=new GraphicsPath(); int i=0; PointF current=new PointF();
        while(i<t.Count) {
            string op=t[i++].Value;
            if(op=="Z") { p.CloseFigure(); continue; }
            int count=op=="C"?6:2; float[] a=new float[count];
            for(int j=0;j<count;j++) a[j]=float.Parse(t[i++].Value,CultureInfo.InvariantCulture);
            if(op=="M") { p.StartFigure(); current=new PointF(a[0],a[1]); }
            else if(op=="L") { p.AddLine(current,new PointF(a[0],a[1])); current=new PointF(a[0],a[1]); }
            else { p.AddBezier(current,new PointF(a[0],a[1]),new PointF(a[2],a[3]),new PointF(a[4],a[5])); current=new PointF(a[4],a[5]); }
        } return p;
    }
    static void Shape(Graphics g,string s,string fill,float width=4.2f) {
        using(var p=Path(s)) {
            if(fill!=null) using(var b=new SolidBrush(Col(fill))) g.FillPath(b,p);
            if(width>0) using(var pen=new Pen(Ink,width)) { pen.LineJoin=LineJoin.Round; pen.StartCap=pen.EndCap=LineCap.Round; g.DrawPath(pen,p); }
        }
    }
    static void Line(Graphics g,string s,string color,float width) {
        using(var p=Path(s)) using(var pen=new Pen(Col(color),width)) {pen.LineJoin=LineJoin.Round;pen.StartCap=pen.EndCap=LineCap.Round;g.DrawPath(pen,p);}
    }
    static void Oval(Graphics g,string color,float x,float y,float w,float h) { using(var b=new SolidBrush(Col(color))) g.FillEllipse(b,x,y,w,h); }
    static void Bone(Graphics g,float x,float y,float size) {
        var state=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        using(var p=Path("M 0 0 C 5 -3 9 -7 9 -12 C 15 -7 17 2 10 9 C 8 13 4 16 0 18 C 3 10 4 6 0 0 Z"))
        using(var b=new LinearGradientBrush(new Point(0,-10),new Point(13,18),Col("#F3EDDA"),Col("#8C7A64"))) {
            g.FillPath(b,p);using(var pen=new Pen(Ink,1.8f))g.DrawPath(pen,p);
        }
        Line(g,"M 4 12 C 8 8 11 4 11 -2","#FFF5DB",1);g.Restore(state);
    }
    static void Eye(Graphics g,float x,float y,float scale,bool blue) {
        var state=g.Save();g.TranslateTransform(x,y);g.RotateTransform(-22);g.ScaleTransform(scale,scale);
        Shape(g,"M -25 0 C -11 -19 10 -20 25 -3 C 15 17 -9 21 -25 0 Z","#6B0A10",2.8f);
        Shape(g,"M -21 0 C -9 -13 9 -15 21 -3 C 11 12 -7 15 -21 0 Z","#E8D6C9",1.3f);
        Line(g,"M -19 0 L -13 1 L -10 6 M 17 -4 L 13 -3 L 10 -8","#AD5A60",0.7f);
        using(var b=new LinearGradientBrush(new Point(-3,-12),new Point(6,13),Col(blue?"#084E83":"#00684C"),Col(blue?"#55E6FF":"#38F2AD")))g.FillEllipse(b,-9,-12,19,25);
        using(var pen=new Pen(Ink,1.3f))g.DrawEllipse(pen,-9,-12,19,25);
        Oval(g,"#071C1E",-2.7f,-11,5.5f,23);Oval(g,"#FFFFFF",-5,-8,4.3f,6);Oval(g,"#A8FFF2",5,7,2,2);
        Line(g,"M -23 -2 C -9 -20 11 -19 24 -5","#E94A4A",1.5f);g.Restore(state);
    }
    // Original vector geometry in 512px body coordinates. No raster masks or workshop input.
    static void Flesh(Graphics g,string path,bool bright) {
        using(var p=Path(path))using(var b=new LinearGradientBrush(new Point(180,205),new Point(315,345),Col(bright?"#F25D64":"#D62835"),Col("#4D0710"))) {
            var blend=new ColorBlend();blend.Positions=new float[]{0,0.35f,0.65f,1};blend.Colors=new Color[]{Col(bright?"#F25D64":"#D62835"),Col(bright?"#D62835":"#B81622"),Col("#921323"),Col("#4D0710")};b.InterpolationColors=blend;
            g.FillPath(b,p);using(var pen=new Pen(Ink,4.2f)){pen.LineJoin=LineJoin.Round;g.DrawPath(pen,p);}
        }
    }
    static void Fang(Graphics g,float x,float y,float h,bool flip) {
        var s=g.Save();g.TranslateTransform(x,y);if(flip)g.ScaleTransform(-1,1);
        Shape(g,"M 0 0 C 5 0 10 -2 13 -5 C 12 4 9 "+h+" 3 "+(h+4)+" C 5 8 2 4 0 0 Z","#F4ECE0",1.8f);
        Line(g,"M 8 1 L 5 "+(h-1),"#B8A2A1",1);g.Restore(s);
    }
    static void Sleeve(Graphics g,bool right,bool side) {
        var s=g.Save();if(right){g.TranslateTransform(512,0);g.ScaleTransform(-1,1);}
        if(side){g.TranslateTransform(234,218);g.ScaleTransform(0.62f,0.88f);g.TranslateTransform(-234,-218);}
        Flesh(g,side?"M 236 216 C 214 215 203 233 196 252 C 184 265 166 278 164 293 L 174 320 L 201 337 L 231 316 C 241 290 245 249 236 216 Z":"M 224 216 C 208 213 199 231 193 252 C 178 265 159 279 161 298 L 178 323 L 205 335 L 231 304 C 228 271 236 242 224 216 Z",false);
        Shape(g,"M 163 291 C 176 287 195 295 214 314 L 203 335 C 183 331 169 321 160 305 Z","#19141A");
        Flesh(g,"M 194 250 C 203 259 214 268 224 268 L 218 285 C 198 282 185 273 181 269 Z",true);
        Line(g,"M 171 284 C 183 276 197 287 210 295 M 182 308 L 200 322","#F25D64",2.6f);
        Line(g,"M 199 238 C 211 241 218 250 222 259 M 179 279 C 193 283 205 291 213 304","#4D0710",3);
        Line(g,"M 204 232 C 209 242 215 248 218 253 M 188 271 C 199 274 207 279 213 283","#F25D64",1.6f);
        Line(g,"M 185 280 C 192 277 198 285 204 287 M 190 283 C 187 289 191 293 195 297","#6B0A14",1.3f);
        // Swept shoulder antler and hooked cuff claw, independent of sleeve silhouette.
        Shape(g,"M 218 227 C 203 225 190 219 183 201 C 197 213 209 207 224 215 L 233 229 Z","#F4ECE0",2.8f);
        Shape(g,"M 180 317 C 166 320 158 311 158 298 C 167 305 174 303 182 308 Z","#F4ECE0",2.6f);
        Line(g,"M 199 217 L 220 223","#B2A0A2",1.4f);
        if(!right) Eye(g,181,295,side?0.68f:0.43f,true);
        g.Restore(s);
    }
    static void Boots(Graphics g,string dir) {
        bool side=dir=="east";
        if(side) {
            var bSt=g.Save();g.TranslateTransform(216.5f,396);g.ScaleTransform(0.92f,1.00f);g.TranslateTransform(-218,-396);
            Shape(g,"M 237 362 L 270 356 C 268 382 253 399 246 413 L 242 441 C 229 448 211 446 205 436 L 211 408 Z","#19141A");
            Flesh(g,"M 251 366 L 265 360 C 260 383 246 398 240 410 L 233 428 L 225 425 C 229 403 244 383 251 366 Z",false);
            Shape(g,"M 197 359 C 207 371 222 374 244 363 C 243 384 228 399 226 416 C 227 426 240 435 242 443 C 227 450 203 448 196 436 C 190 421 187 402 191 388 Z","#19141A");
            Flesh(g,"M 204 375 C 214 380 224 379 234 374 C 229 389 214 405 214 421 L 222 437 C 211 433 201 420 201 406 Z",false);
            Line(g,"M 198 389 L 230 395 M 198 402 L 220 408","#D62835",5);
            Shape(g,"M 215 387 L 223 389 L 221 397 L 213 395 Z","#F4ECE0",1.4f);
            Line(g,"M 196 414 C 197 429 207 439 218 442","#F25D64",1.6f);
            g.Restore(bSt);
        } else {
            Shape(g,"M 204 357 C 215 369 234 374 250 366 L 260 396 L 260 439 C 251 448 240 446 234 436 C 221 416 211 395 204 357 Z","#19141A");
            Shape(g,"M 252 365 C 278 373 295 368 305 355 C 307 384 290 412 279 433 C 271 442 263 447 250 445 C 242 438 246 425 251 412 Z","#19141A");
            Flesh(g,"M 213 372 L 230 381 L 248 428 L 241 432 C 229 412 219 391 213 372 Z",false);
            Flesh(g,"M 278 379 L 296 367 C 291 388 277 415 266 430 L 261 423 Z",false);
            Line(g,"M 215 383 L 241 390 M 221 398 L 246 405 M 264 387 L 291 380 M 259 403 L 282 397","#B81622",4.2f);
            Shape(g,"M 230 383 L 239 385 L 238 393 L 229 391 Z","#F4ECE0",1.3f);
            Shape(g,"M 273 382 L 282 380 L 281 388 L 272 390 Z","#F4ECE0",1.3f);
            Line(g,"M 217 378 L 238 425 M 291 377 L 270 419","#F25D64",1.5f);
            Line(g,"M 242 437 L 252 439 M 256 437 L 268 434","#64545E",2);
        }
    }
    static void Collar(Graphics g,bool side) {
        if(side) {
            Flesh(g,"M 235 217 L 235 192 L 255 208 L 273 210 L 285 229 L 261 229 Z",false);
            Shape(g,"M 251 211 L 267 216 L 279 236 L 265 229 Z","#F4ECE0",2.2f);
            Shape(g,"M 265 225 L 272 227 L 284 251 L 274 247 Z","#6B0A14",1.5f);
        } else {
            Flesh(g,"M 223 223 L 229 192 L 247 209 L 264 209 L 283 192 L 291 225 L 273 239 L 241 239 Z",false);
            Shape(g,"M 231 200 L 246 214 L 239 230 L 226 217 Z","#19141A",2);
            Shape(g,"M 280 200 L 266 214 L 274 230 L 287 217 Z","#19141A",2);
            Shape(g,"M 240 211 L 254 218 L 246 233 L 237 224 Z","#F4ECE0",1.8f);
            Shape(g,"M 269 211 L 255 218 L 263 233 L 275 223 Z","#F4ECE0",1.8f);
            Shape(g,"M 251 218 L 258 218 L 261 224 L 257 229 L 261 251 L 254 259 L 248 249 L 252 229 L 248 224 Z","#6B0A14",1.6f);
            Line(g,"M 254 232 L 256 247","#F25D64",1.2f);
        }
    }
    static void Front(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        // Opaque fitted foundation keeps the entire pelvis covered through row 336.
        Flesh(g,"M 224 214 C 234 211 278 211 288 218 C 309 235 310 262 294 280 L 286 291 C 302 303 309 319 313 337 L 200 337 C 200 315 210 299 223 284 C 205 267 202 237 224 214 Z",false);
        Flesh(g,"M 220 285 C 238 298 272 299 288 282 C 308 299 326 317 333 346 L 308 359 L 288 343 L 276 326 L 251 341 L 230 336 L 216 355 L 189 345 C 198 318 210 299 220 285 Z",false);
        Flesh(g,"M 222 300 C 215 316 208 329 201 342 L 215 347 L 235 322 L 250 318 Z",true);
        Flesh(g,"M 274 310 C 289 325 297 342 309 351 L 323 343 C 317 324 304 308 287 298 Z",true);
        Line(g,"M 209 337 L 228 313 M 306 337 L 289 314","#F25D64",2);
        // Distinct bust construction, not a silhouette mask shared with Meat Lantern.
        Flesh(g,thin?"M 222 229 C 234 225 246 234 254 242 C 267 230 279 226 290 233 L 287 266 C 276 277 266 276 255 270 C 242 277 229 274 222 263 Z":"M 221 229 C 235 222 248 232 254 244 C 266 225 282 225 292 236 C 308 251 302 269 284 275 C 270 278 259 272 254 262 C 247 276 226 279 215 266 C 205 254 210 239 221 229 Z",true);
        Line(g,thin?"M 225 256 C 236 266 246 267 253 262 M 258 263 L 284 257":"M 216 258 C 222 271 244 271 251 258 M 260 259 C 274 273 291 265 296 254","#4D0710",2.6f);
        Line(g,thin?"M 226 237 C 235 235 243 241 247 246 M 266 240 L 281 237":"M 220 239 C 230 231 242 238 245 244 M 268 239 C 280 231 289 238 293 246","#F25D64",2.2f);
        Shape(g,"M 254 263 L 260 273 L 254 283 L 248 273 Z","#19141A",1.6f);
        for(int i=0;i<3;i++){int y=282+i*6;Line(g,"M 243 "+y+" L 264 "+(y+5)+" M 264 "+y+" L 243 "+(y+5),"#F4ECE0",1.4f);}
        for(int i=0;i<3;i++){Fang(g,219+i*3,252+i*13,12,false);Fang(g,291-i*3,252+i*13,12,true);}
        // Fang border follows the asymmetric diagonal slit.
        for(int i=0;i<6;i++)Fang(g,237+i*12,328+(i<3?-i*3:(i-3)*6),8,false);
        Eye(g,278,303,0.83f,false);
        Collar(g,false);
        // One small garter; the surrounding thigh window remains truly transparent.
        Shape(g,"M 212 346 C 222 353 234 357 244 354 L 245 360 C 231 363 218 357 214 354 Z","#19141A",1.5f);
        Fang(g,229,353,5,false);
    }
    static void Back(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Flesh(g,"M 224 208 C 240 199 270 200 288 210 C 303 230 301 263 290 283 C 302 298 310 316 313 337 L 200 337 C 201 317 211 295 221 281 C 210 256 211 230 224 208 Z",false);
        Flesh(g,"M 222 282 C 239 294 270 294 289 283 C 307 301 326 324 346 345 L 313 358 L 275 327 L 256 313 L 238 329 L 201 357 L 165 344 C 190 322 209 296 222 282 Z",false);
        Line(g,"M 218 300 L 183 340 L 202 346 L 238 317 M 287 300 L 326 341 L 312 348 L 273 317","#F25D64",2.6f);
        Shape(g,"M 228 210 L 230 191 L 247 203 L 266 203 L 281 191 L 285 211 L 270 222 L 240 222 Z","#19141A");
        Line(g,"M 234 205 L 253 213 L 279 204","#D62835",3);
        Shape(g,"M 219 230 L 203 221 L 199 209 L 214 217 L 211 201 L 228 221 Z","#F4ECE0",2.2f);
        Shape(g,"M 291 230 L 307 221 L 311 209 L 296 217 L 299 201 L 282 221 Z","#F4ECE0",2.2f);
        Line(g,"M 255 221 L 255 298","#19141A",8);
        for(int i=0;i<5;i++) {
            int y=225+i*15;
            Line(g,"M 250 "+(y+5)+" C 232 "+(y+6)+" 225 "+y+" 218 "+(y-4)+" M 261 "+(y+5)+" C 278 "+(y+6)+" 285 "+y+" 293 "+(y-4),"#4D0710",4);
            Line(g,"M 239 "+(y+3)+" L 225 "+(y-3)+" M 273 "+(y+3)+" L 288 "+(y-4),"#F25D64",1.6f);
            Shape(g,"M 249 "+y+" L 254 "+(y-9)+" L 263 "+(y+3)+" L 256 "+(y+12)+" L 248 "+(y+6)+" Z","#F4ECE0",2);
        }
        Line(g,"M 213 349 L 243 357","#19141A",5);Fang(g,230,353,5,false);
    }
    static void Side(Graphics g,bool thin) {
        // Swept-back coat, with an independently fitted east-facing bust.
        Flesh(g,"M 221 216 L 265 210 C 276 220 280 229 "+(thin?"287 242 C 292 257 290 275 287 288":"306 237 C 318 252 314 276 291 288")+" C 286 298 282 315 280 337 L 191 337 C 192 317 204 297 219 282 C 224 265 223 240 221 216 Z",false);
        var skSt=g.Save();g.TranslateTransform(238,286);g.ScaleTransform(0.74f,0.96f);g.TranslateTransform(-238,-286);
        Flesh(g,"M 219 283 C 241 294 260 292 275 281 C 279 302 289 321 299 341 L 276 349 L 253 325 L 230 337 L 207 354 L 165 339 C 188 318 202 300 219 283 Z",false);
        Line(g,"M 215 307 L 184 336 L 207 343 L 234 317","#F25D64",3);
        g.Restore(skSt);
        Flesh(g,thin?"M 261 229 C 289 232 296 253 287 272 L 270 280 L 256 261 Z":"M 263 227 C 289 230 312 243 312 256 C 319 273 300 289 274 280 L 258 259 Z",true);
        Line(g,thin?"M 267 263 L 280 258":"M 277 268 C 293 271 304 262 306 255","#4D0710",2.5f);
        Line(g,thin?"M 272 239 C 282 241 286 247 286 254":"M 280 239 C 294 240 304 249 306 255","#F25D64",2);
        Sleeve(g,false,true);Collar(g,true);
        for(int i=0;i<3;i++)Fang(g,269-i*3,267+i*13,10,true);
        Shape(g,"M 199 347 L 237 352 L 235 358 L 200 353 Z","#19141A",1.5f);Fang(g,218,351,5,false);
    }
    static Bitmap Draw(string dir,bool thin) {
        using(var high=new Bitmap(N*Scale,N*Scale,PixelFormat.Format32bppArgb)) {
            using(var g=Graphics.FromImage(high)) {
                g.Clear(Color.Transparent);g.ScaleTransform(Scale,Scale);g.SmoothingMode=SmoothingMode.AntiAlias;g.PixelOffsetMode=PixelOffsetMode.HighQuality;
                Boots(g,dir);if(dir=="south")Front(g,thin);else if(dir=="north")Back(g,thin);else Side(g,thin);
            }
            var b=new Bitmap(N,N,PixelFormat.Format32bppArgb);
            using(var g=Graphics.FromImage(b)){g.InterpolationMode=InterpolationMode.HighQualityBicubic;g.PixelOffsetMode=PixelOffsetMode.HighQuality;g.DrawImage(high,new Rectangle(0,0,N,N));}return b;
        }
    }
    static Rectangle Bounds(Bitmap b) {
        int l=b.Width,t=b.Height,r=-1,d=-1;
        for(int y=0;y<b.Height;y++)for(int x=0;x<b.Width;x++)if(b.GetPixel(x,y).A>0){l=Math.Min(l,x);r=Math.Max(r,x);t=Math.Min(t,y);d=Math.Max(d,y);}
        return Rectangle.FromLTRB(l,t,r+1,d+1);
    }
    static Bitmap Icon(Bitmap b) {
        var high=new Bitmap(810,810,PixelFormat.Format32bppArgb);var box=Bounds(b);
        using(var g=Graphics.FromImage(high)){
            g.Clear(Color.Transparent);g.SmoothingMode=SmoothingMode.AntiAlias;g.PixelOffsetMode=PixelOffsetMode.HighQuality;
            float s=Math.Min(750f/box.Width,750f/box.Height);float w=box.Width*s,h=box.Height*s;
            g.TranslateTransform((810-w)/2,(810-h)/2);g.ScaleTransform(s,s);g.TranslateTransform(-box.X,-box.Y);
            Boots(g,"south");Front(g,false);
        }
        var icon=new Bitmap(270,270,PixelFormat.Format32bppArgb);using(var g=Graphics.FromImage(icon)){g.InterpolationMode=InterpolationMode.HighQualityBicubic;g.PixelOffsetMode=PixelOffsetMode.HighQuality;g.DrawImage(high,new Rectangle(0,0,270,270));}high.Dispose();return icon;
    }
    static void Stats(string name,Bitmap b) {
        int opaque=0,partial=0;for(int y=0;y<b.Height;y++)for(int x=0;x<b.Width;x++){int a=b.GetPixel(x,y).A;if(a==255)opaque++;else if(a>0)partial++;}
        Rectangle r=Bounds(b);Console.WriteLine("ART {0} {1}x{2} {3} opaque={4} partial={5} bbox=[{6},{7})-({8},{9})",name,b.Width,b.Height,b.PixelFormat,opaque,partial,r.Left,r.Top,r.Right,r.Bottom);
        if(b.PixelFormat!=PixelFormat.Format32bppArgb)throw new Exception("Not ARGB32");
    }
    static int Verify(Bitmap art,Bitmap body,int top,int bottom,string label) {
        // The source contains remote alpha 1..15 raster dust. Report it explicitly instead
        // of growing floating garment patches to hide invisible workshop export artifacts.
        int pixels=0,leaks=0,dust=0,maxDust=0;
        for(int y=top;y<=bottom;y++)for(int x=0;x<N;x++){
            int a=body.GetPixel(x,y).A;
            if(a>=16){pixels++;if(art.GetPixel(x,y).A<255)leaks++;}
            else if(a>0&&art.GetPixel(x,y).A<255){dust++;maxDust=Math.Max(maxDust,a);}
        }
        Console.WriteLine("  {0} bodyAlpha>=16={1} fullyCovered={2} leaks(alpha<255)={3}; excludedSourceDust={4} maxDustAlpha={5}",label,pixels,pixels-leaks,leaks,dust,maxDust);return leaks;
    }
    static int Window(Bitmap art,Bitmap body,string dir) {
        // Guaranteed unadorned interior window: excludes the intentional diagonal garter and pointed boot cuffs.
        int left=dir=="east"?235:260,right=dir=="east"?247:272;
        int n=0,bad=0;for(int y=344;y<=349;y++)for(int x=left;x<=right;x++)if(body.GetPixel(x,y).A==255){n++;if(art.GetPixel(x,y).A!=0)bad++;}
        int clear=0,strap=0;for(int y=338;y<=364;y++)for(int x=0;x<N;x++)if(body.GetPixel(x,y).A>0){if(art.GetPixel(x,y).A==0)clear++;else strap++;}
        Console.WriteLine("  thigh y338..364 clearBodyPixels={0} garment/garter/cuffPixels={1}; interiorWindow=[{2},344..{3},349] clear={4}/{5}",clear,strap,left,right,n-bad,n);return bad+(n==0?1:0);
    }
    static Bitmap Composite(string root,string workshop,string dest,string body,string dir) {
        var result=new Bitmap(512,512,PixelFormat.Format32bppArgb);
        string behind=System.IO.Path.Combine(root,@"Tools\1.7\Templates\MihoBody\Miho_Behind_"+dir+".png");
        string above=System.IO.Path.Combine(root,@"Tools\1.7\Templates\MihoBody\Miho_Above_"+dir+".png");
        string naked=System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png");
        string apparel=System.IO.Path.Combine(dest,"NothingThereSuit_"+body+"_"+dir+".png");
        using(var g=Graphics.FromImage(result)) {
            g.Clear(Color.Transparent);
            g.InterpolationMode=InterpolationMode.HighQualityBicubic;
            if(File.Exists(behind))using(var b=new Bitmap(behind))g.DrawImage(b,new Rectangle(0,0,512,512));
            if(File.Exists(naked))using(var n=new Bitmap(naked))g.DrawImage(n,new Rectangle(0,0,512,512));
            if(File.Exists(apparel))using(var a=new Bitmap(apparel))g.DrawImage(a,new Rectangle(0,0,512,512));
            if(File.Exists(above))using(var ov=new Bitmap(above))g.DrawImage(ov,new Rectangle(0,0,512,512));
        }return result;
    }
    public static void Run(string root,string review,string workshop) {
        string dest=System.IO.Path.Combine(root,@"Cont\Textures\Anomaly\NothingThere\Miho\Apparel");Directory.CreateDirectory(dest);
        if(String.IsNullOrEmpty(workshop))workshop=System.IO.Path.GetFullPath(System.IO.Path.Combine(root,@"..\..\..\..\workshop\content\294100\2816826107\Cont\Textures\Miho\Body"));
        int failures=0;
        foreach(string body in new[]{"Female","Thin"})foreach(string dir in new[]{"south","north","east"}) {
            string name="NothingThereSuit_"+body+"_"+dir+".png";
            using(var b=Draw(dir,body=="Thin")) {
                b.Save(System.IO.Path.Combine(dest,name),ImageFormat.Png);Stats(name,b);
                string naked=System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png");
                if(File.Exists(naked))using(var n=new Bitmap(naked)){failures+=Verify(b,n,215,336,"torso/pelvis y215..336");failures+=Verify(b,n,370,445,"boots y370..445");failures+=Window(b,n,dir);}
                else Console.WriteLine("  SKIP optional workshop body: "+naked);
                if(body=="Female"&&dir=="south")using(var icon=Icon(b)){icon.Save(System.IO.Path.Combine(dest,"Icon.png"),ImageFormat.Png);Stats("Icon.png",icon);}
            }
        }
        using(var sheet=new Bitmap(1800,1320,PixelFormat.Format32bppArgb))using(var g=Graphics.FromImage(sheet))using(var title=new Font("Arial",24,FontStyle.Bold))using(var label=new Font("Arial",13))using(var brush=new SolidBrush(Col("#EBDDE1"))) {
            g.Clear(Col("#211D29"));g.SmoothingMode=SmoothingMode.AntiAlias;g.InterpolationMode=InterpolationMode.HighQualityBicubic;
            g.DrawString("MIMICRY  /  ALEPH     -     CRIMSON LIVING-FLESH OFFICER",title,brush,35,22);
            string[] bodies={"Female","Female","Female","Female","Thin","Thin","Female","Icon"};string[] dirs={"south","north","east","south","south","east","south","south"};
            for(int i=0;i<8;i++) {
                int x=24+(i%4)*444,y=88+(i/4)*606;
                using(var panel=new SolidBrush(Col(i==3?"#B8B0BE":"#C8BFC7")))g.FillRectangle(panel,x,y,426,546);
                if(i==7)using(var b=new Bitmap(System.IO.Path.Combine(dest,"Icon.png")))g.DrawImage(b,new Rectangle(x+38,y+83,350,350));
                else if(i==6) {
                    string[] standDirs={"south","north","east"};
                    int[,] pos={{x+14,y+24},{x+216,y+24},{x+115,y+286}};
                    for(int k=0;k<3;k++)using(var b=new Bitmap(System.IO.Path.Combine(dest,"NothingThereSuit_Female_"+standDirs[k]+".png"))) {
                        g.DrawImage(b,new Rectangle(pos[k,0],pos[k,1],196,240),new Rectangle(146,184,220,270),GraphicsUnit.Pixel);
                    }
                }
                else using(var b=Composite(root,workshop,dest,bodies[i],dirs[i])) {
                    // Crop around the actual doll to keep the dress readable at review-sheet scale.
                    Rectangle crop=i==3?new Rectangle(150,187,210,264):new Rectangle(80,28,350,484);
                    g.DrawImage(b,new Rectangle(x+5,y+5,416,536),crop,GraphicsUnit.Pixel);
                }
                string text=i==3?"Female / front magnified":i==6?"Standalone apparel (S / N / E)":i==7?"270px inventory icon":bodies[i]+" / "+dirs[i]+" + real body";
                g.DrawString(text,label,brush,x+6,y+556);
            }sheet.Save(review,ImageFormat.Png);
        }
        Console.WriteLine("REVIEW "+review);Console.WriteLine("VERIFICATION failures="+failures);
        if(failures>0)throw new Exception("Coverage/window verification failed: "+failures);
    }
}
'@
$review = Join-Path $env:TEMP 'Miho-NothingThere-review.png'
[MihoMimicryArt]::Run($Root, $review, $WorkshopBodyRoot)



