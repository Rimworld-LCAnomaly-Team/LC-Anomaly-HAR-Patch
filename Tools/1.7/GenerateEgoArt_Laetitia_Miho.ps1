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

public static class MihoLaetitiaArt {
    const int N=512, Scale=3;
    static readonly Color Ink=ColorTranslator.FromHtml("#140A0C");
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
    // Pure procedural C# vector art: reference PNGs are used only after rendering.
    static void Velvet(Graphics g,string path,bool bright=false) {
        using(var p=Path(path))using(var b=new LinearGradientBrush(new Point(193,212),new Point(300,343),Col("#C8384D"),Col("#5D0F1C"))) {
            var mix=new ColorBlend();mix.Positions=new float[]{0,.32f,.72f,1};mix.Colors=new Color[]{Col(bright?"#D94C60":"#9B2235"),Col("#9B2235"),Col("#761426"),Col("#5D0F1C")};b.InterpolationColors=mix;
            g.FillPath(b,p);using(var pen=new Pen(Ink,3.4f)){pen.LineJoin=LineJoin.Round;g.DrawPath(pen,p);}
        }
    }
    static void Lace(Graphics g,float x,float y,int count,float dx,float dy=0) {
        for(int i=0;i<count;i++){float a=x+i*dx,b=y+i*dy;Oval(g,"#F0E6D8",a-3,b-3,6,6);Oval(g,"#9B2235",a-.5f,b,1,1);}
        Line(g,"M "+x+" "+(y-2)+" L "+(x+(count-1)*dx)+" "+(y+(count-1)*dy-2),"#F0E6D8",2);
    }
    static void Heart(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);Shape(g,"M 0 3 C -12 -3 -8 -12 0 -6 C 8 -12 12 -3 0 3 Z","#21141D",1);g.Restore(st);
    }
    static void Bell(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M -2 -7 C -3 -13 4 -13 3 -7","#D3B552",1.4f);
        using(var b=new LinearGradientBrush(new Point(-7,-5),new Point(8,8),Col("#FFF0A1"),Col("#927126")))g.FillEllipse(b,-8,-8,16,16);
        using(var pen=new Pen(Ink,1.5f))g.DrawEllipse(pen,-8,-8,16,16);
        Line(g,"M -4 4 L 4 4 M 0 0 L 0 4","#49301C",1.3f);Oval(g,"#FFF6CB",-4,-6,3,3);g.Restore(st);
    }
    static void Bow(Graphics g,float x,float y,float size,bool back=false) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M -3 4 L -22 34 L -24 20 L -35 25 L -21 0 Z","#20131C",2);
        Shape(g,"M 4 2 L 27 29 L 25 15 L 36 18 L 22 -2 Z","#9B2235",2);
        Shape(g,"M -1 -3 C -12 -17 -33 -22 -34 -10 L -31 9 C -22 14 -9 6 -1 3 Z","#17121B",2.4f);
        Shape(g,"M 2 -3 C 16 -20 34 -22 35 -9 L 32 9 C 21 14 10 7 2 3 Z","#17121B",2.4f);
        Shape(g,"M -4 -3 C -15 -13 -28 -17 -30 -10 L -28 3 C -18 3 -11 -1 -4 0 Z",back?"#9B2235":"#761426",1);
        Shape(g,"M 4 -3 C 16 -15 28 -16 31 -10 L 28 3 C 18 2 11 -1 4 0 Z","#9B2235",1);
        Line(g,"M -28 -10 C -19 -12 -11 -5 -6 -3 M 9 -3 C 19 -11 25 -13 29 -10","#D45C6A",1.2f);
        Line(g,"M -29 7 L -8 2 M 10 2 L 30 7","#685261",1.2f);
        Shape(g,"M -5 -6 C -1 -8 3 -8 6 -5 L 5 6 L -5 6 Z","#4A1726",1.3f);
        if(!back)Bell(g,0,13,.68f);g.Restore(st);
    }
    static void Sleeve(Graphics g,bool right,bool side) {
        var st=g.Save();if(right){g.TranslateTransform(512,0);g.ScaleTransform(-1,1);}
        if(side){g.TranslateTransform(234,218);g.ScaleTransform(0.62f,0.88f);g.TranslateTransform(-234,-218);}
        Velvet(g,side?"M 236 216 C 214 215 203 233 196 252 C 184 265 166 278 164 293 L 174 320 L 201 337 L 231 316 C 241 290 245 249 236 216 Z":"M 224 216 C 208 213 199 231 193 252 C 178 265 159 279 161 298 L 178 323 L 205 335 L 231 304 C 228 271 236 242 224 216 Z");
        Velvet(g,"M 199 245 C 210 259 222 271 225 291 L 212 327 L 202 337 C 181 333 162 319 157 302 C 170 279 184 262 199 245 Z",true);
        Shape(g,"M 159 297 C 175 309 188 320 209 323 L 203 337 C 181 332 166 321 157 307 Z","#F0E6D8",2);
        Lace(g,161,309,8,5.6f,2.7f);
        Line(g,"M 181 275 C 175 286 171 290 168 297 M 206 269 L 214 291","#E65C6B",1.8f);
        for(int i=0;i<4;i++)Oval(g,"#C8384D",185+i*5,299+i*4,2,2);
        Bow(g,195,318,.24f);g.Restore(st);
    }
    static void Boots(Graphics g,string dir) {
        bool side=dir=="east";
        if(side) {
            var bSt=g.Save();g.TranslateTransform(216.5f,396);g.ScaleTransform(0.92f,1.00f);g.TranslateTransform(-218,-396);
            Shape(g,"M 237 362 L 270 356 C 268 382 253 399 246 413 L 242 441 C 229 448 211 446 205 436 L 211 408 Z","#17121B");
            Shape(g,"M 197 359 C 207 371 222 374 244 363 C 243 384 228 399 226 416 C 227 426 240 435 242 443 C 227 450 203 448 196 436 C 190 421 187 402 191 388 Z","#17121B");
            Line(g,"M 202 380 C 197 406 200 427 216 438 M 252 375 L 231 424","#615362",4);
            Line(g,"M 204 383 C 202 402 205 418 211 426","#C2A9AD",1.3f);
            Line(g,"M 198 365 C 213 376 228 372 240 368 M 245 364 L 265 360","#F0E6D8",5);Lace(g,201,370,7,5);Lace(g,246,365,4,5,-1);
            for(int i=0;i<7;i++){int y=382+i*7,x=218-i;Line(g,"M "+(x-6)+" "+y+" L "+(x+6)+" "+(y+6)+" M "+(x+6)+" "+y+" L "+(x-6)+" "+(y+6),"#AD324A",2);}
            Bow(g,218,376,.24f);
            Line(g,"M 199 437 C 210 448 230 447 239 443","#6F4851",2);
            g.Restore(bSt);
        } else {
            Shape(g,"M 204 357 C 215 369 234 374 250 366 L 260 396 L 260 439 C 251 448 240 446 234 436 C 221 416 211 395 204 357 Z","#17121B");
            Shape(g,"M 252 365 C 278 373 295 368 305 355 C 307 384 290 412 279 433 C 271 442 263 447 250 445 C 242 438 246 425 251 412 Z","#17121B");
            Line(g,"M 218 378 C 228 396 235 418 247 435 M 291 375 C 281 400 267 421 261 436","#615362",4);
            Line(g,"M 220 379 L 236 414 M 289 379 L 276 406","#C2A9AD",1.3f);
            Line(g,"M 208 365 C 221 376 236 378 249 372 M 255 372 C 275 377 294 370 302 362","#F0E6D8",5);
            Lace(g,212,370,8,5,.9f);Lace(g,258,375,8,5.5f,-1.4f);
            for(int i=0;i<7;i++){float y=381+i*7,x=225+i*3.2f,x2=285-i*3.7f;
                Line(g,"M "+(x-5)+" "+y+" L "+(x+6)+" "+(y+6)+" M "+(x+5)+" "+y+" L "+(x-3)+" "+(y+6),"#AD324A",1.7f);
                Line(g,"M "+(x2-5)+" "+y+" L "+(x2+3)+" "+(y+6)+" M "+(x2+5)+" "+y+" L "+(x2-6)+" "+(y+6),"#AD324A",1.7f);
            }Bow(g,231,377,.23f);Bow(g,280,376,.23f);
            Line(g,"M 237 440 L 255 442 M 253 442 L 274 436","#6F4851",2);
        }
    }
    static void Collar(Graphics g,bool side) {
        Velvet(g,side?"M 227 219 L 235 190 L 251 205 L 270 211 L 287 232 L 255 236 Z":"M 220 224 L 230 190 L 248 209 L 264 209 L 282 190 L 293 224 L 276 238 L 237 238 Z");
        Shape(g,side?"M 244 208 L 263 215 L 280 234 L 264 239 L 250 226 Z":"M 234 207 L 255 217 L 278 207 L 287 220 L 274 235 L 256 225 L 238 235 L 226 220 Z","#F0E6D8",2);
        if(side){Lace(g,259,231,4,5);Bow(g,280,240,.70f);}else {Lace(g,235,229,5,4,1.5f);Lace(g,262,235,5,4,-1.5f);Bow(g,256,239,.87f);}
    }
    static void Skirt(Graphics g,bool side,bool back) {
        // Preserve opaque pelvis through 336 and an unadorned central thigh window.
        Velvet(g,side?"M 216 283 L 288 282 C 286 298 283 318 280 337 L 191 337 C 192 318 204 298 216 283 Z":"M 220 283 C 242 294 273 293 290 282 C 303 300 310 318 313 337 L 200 337 C 201 316 210 298 220 283 Z");
        var skSt=g.Save();
        if(side){g.TranslateTransform(238,286);g.ScaleTransform(0.74f,0.96f);g.TranslateTransform(-238,-286);}
        Velvet(g,side?"M 219 284 C 238 296 260 293 275 282 C 276 300 288 315 305 329 L 285 337 L 253 326 L 228 337 L 207 354 L 163 340 C 185 320 205 299 219 284 Z":"M 221 282 C 241 296 273 296 290 282 C 307 304 331 322 348 341 L 316 356 L 284 336 L 257 327 L 229 337 L 200 355 L 164 340 C 184 322 207 301 221 282 Z",true);
        if(side)Line(g,"M 220 303 L 181 337 M 231 304 L 210 337 M 245 303 L 239 327 M 260 301 L 277 327","#4C0B1B",2.4f); else for(int i=0;i<7;i++){int x=178+i*23;Line(g,"M "+(221+i*11)+" 301 L "+x+" "+(i==0||i==6?337:329),"#4C0B1B",2.4f);}
        Line(g,side?"M 167 340 L 205 350 L 229 333 L 253 322 L 285 333 L 302 329":"M 168 340 L 199 351 L 230 332 L 257 323 L 285 332 L 316 352 L 344 341","#F0E6D8",5);
        Lace(g,171,342,6,5,1.7f);Lace(g,202,349,6,5,-3);Lace(g,232,331,6,5,-1.3f);
        Lace(g,260,324,5,5,1.7f);if(!side){Lace(g,287,334,6,5,3.2f);Lace(g,317,352,6,5,-2);}
        Bow(g,201,342,.18f);Bow(g,252,320,.18f);if(!side)Bow(g,316,345,.18f);
        g.Restore(skSt);
        Line(g,side?"M 219 289 L 273 289":"M 220 289 C 240 300 274 300 291 289","#17121B",6);
        if(back)Bow(g,256,284,1.1f);else {Heart(g,side?267:255,290,.62f);Bell(g,side?267:255,299,.34f);}
    }
    static void Garter(Graphics g,bool side) {
        Shape(g,side?"M 199 347 L 230 351 L 229 356 L 199 352 Z":"M 212 346 C 224 353 235 355 244 353 L 245 359 C 233 362 220 356 214 353 Z","#21141D",1.2f);
        Line(g,side?"M 200 349 L 229 353":"M 215 350 C 225 355 236 358 242 356","#C8384D",1.2f);
        Bow(g,side?215:229,side?352:355,.20f);Bell(g,side?218:232,side?357:360,.24f);
    }
    static void Front(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Velvet(g,"M 224 214 C 234 211 278 211 288 218 C 309 235 310 262 294 280 L 286 291 C 302 303 309 319 313 337 L 200 337 C 200 315 210 299 223 284 C 205 267 202 237 224 214 Z");Skirt(g,false,false);
        Velvet(g,thin?"M 222 229 C 234 225 246 234 254 242 C 267 230 279 226 290 233 L 287 266 C 276 277 266 276 255 270 C 242 277 229 274 222 263 Z":"M 221 229 C 235 222 248 232 254 244 C 266 225 282 225 292 236 C 308 251 302 269 284 275 C 270 278 259 272 254 262 C 247 276 226 279 215 266 C 205 254 210 239 221 229 Z",true);
        Line(g,thin?"M 224 257 C 235 267 246 268 253 262 M 260 263 L 285 257":"M 216 258 C 225 273 244 271 251 258 M 260 259 C 273 274 291 266 296 254","#4D1022",2.4f);
        Shape(g,"M 241 266 C 248 271 263 271 270 266 L 267 289 L 244 289 Z","#25131D",1.7f);
        for(int i=0;i<4;i++){int y=269+i*5;Line(g,"M 245 "+y+" L 266 "+(y+5)+" M 266 "+y+" L 245 "+(y+5),"#F0E6D8",1.25f);Oval(g,"#D3B552",242,y,2,2);Oval(g,"#D3B552",268,y,2,2);}
        Collar(g,false);Garter(g,false);
    }
    static void Back(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Velvet(g,"M 224 208 C 240 199 270 200 288 210 C 303 230 301 263 290 283 C 302 298 310 316 313 337 L 200 337 C 201 317 211 295 221 281 C 210 256 211 230 224 208 Z");
        Velvet(g,"M 229 190 L 248 204 L 265 204 L 282 190 C 287 208 300 219 308 236 L 291 258 L 256 270 L 218 257 L 202 237 C 216 219 224 206 229 190 Z",true);
        Line(g,"M 228 213 C 223 231 234 245 249 254 M 280 213 C 287 232 277 245 262 256","#C8384D",2);
        Line(g,"M 207 238 L 220 253 L 255 265 L 290 254 L 305 238","#F0E6D8",4);
        Lace(g,219,254,5,9,2.7f);Lace(g,255,265,5,9,-2.7f);Line(g,"M 255 209 L 255 254","#5D0F1C",2);Skirt(g,false,true);Garter(g,false);
    }
    static void Side(Graphics g,bool thin) {
        Velvet(g,"M 221 216 L 265 210 C 276 220 280 229 "+(thin?"287 242 C 292 257 290 275 287 288":"306 237 C 318 252 314 276 291 288")+" C 286 298 282 315 280 337 L 191 337 C 192 317 204 297 219 282 C 224 265 223 240 221 216 Z");Skirt(g,true,false);
        Velvet(g,thin?"M 261 229 C 289 232 296 253 287 272 L 270 280 L 256 261 Z":"M 263 227 C 289 230 312 243 312 256 C 319 273 300 289 274 280 L 258 259 Z",true);
        Line(g,thin?"M 267 263 L 284 259":"M 277 268 C 293 274 307 263 307 255","#4D1022",2.5f);
        Shape(g,"M 264 271 L 283 277 L 275 291 L 261 287 Z","#25131D",1.4f);
        for(int i=0;i<3;i++){int y=273+i*5;Line(g,"M 265 "+y+" L 278 "+(y+6)+" M 279 "+(y+2)+" L 264 "+(y+5),"#F0E6D8",1.3f);}
        Sleeve(g,false,true);Collar(g,true);Garter(g,true);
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
            if(a>=16){pixels++;if(art.GetPixel(x,y).A<255){leaks++;Console.WriteLine("    uncovered ({0},{1}) artAlpha={2}",x,y,art.GetPixel(x,y).A);}}
            else if(a>0&&art.GetPixel(x,y).A<255){dust++;maxDust=Math.Max(maxDust,a);}
        }
        Console.WriteLine("  {0} bodyAlpha>=16={1} fullyCovered={2} leaks(alpha<255)={3}; excludedSourceDust={4} maxDustAlpha={5}",label,pixels,pixels-leaks,leaks,dust,maxDust);return leaks;
    }
    static int Window(Bitmap art,Bitmap body,string dir) {
        // Guaranteed unadorned interior window: excludes the intentional diagonal garter and pointed boot cuffs.
        int left=dir=="east"?235:260,right=dir=="east"?247:272;
        int n=0,bad=0;for(int y=344;y<=349;y++)for(int x=left;x<=right;x++)if(body.GetPixel(x,y).A==255){n++;if(art.GetPixel(x,y).A!=0)bad++;}
        int clear=0,strap=0;for(int y=338;y<=364;y++)for(int x=0;x<N;x++)if(body.GetPixel(x,y).A>0){if(art.GetPixel(x,y).A==0)clear++;else strap++;}
        Console.WriteLine("  thigh y338..364 clearBodyPixels={0} garment/garter/cuffPixels={1}; interiorWindow=[{2},344..{3},349] clear={4}/{5}",clear,strap,left,right,n-bad,n);return bad+(n==78?0:1);
    }
    static Bitmap Composite(string root,string workshop,string dest,string body,string dir) {
        var result=new Bitmap(512,512,PixelFormat.Format32bppArgb);
        string behind=System.IO.Path.Combine(root,@"Tools\1.7\Templates\MihoBody\Miho_Behind_"+dir+".png");
        string above=System.IO.Path.Combine(root,@"Tools\1.7\Templates\MihoBody\Miho_Above_"+dir+".png");
        string naked=System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png");
        string apparel=System.IO.Path.Combine(dest,"LaetitiaSuit_"+body+"_"+dir+".png");
        foreach(string layer in new[]{behind,naked,apparel,above})if(!File.Exists(layer))throw new FileNotFoundException("Required review layer missing",layer);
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
        string dest=System.IO.Path.Combine(root,@"Cont\Textures\Anomaly\Laetitia\Miho\Apparel");Directory.CreateDirectory(dest);
        if(String.IsNullOrEmpty(workshop))workshop=System.IO.Path.GetFullPath(System.IO.Path.Combine(root,@"..\..\..\..\workshop\content\294100\2816826107\Cont\Textures\Miho\Body"));
        int failures=0;
        foreach(string body in new[]{"Female","Thin"})foreach(string dir in new[]{"south","north","east"}) {
            string name="LaetitiaSuit_"+body+"_"+dir+".png";
            using(var b=Draw(dir,body=="Thin")) {
                b.Save(System.IO.Path.Combine(dest,name),ImageFormat.Png);Stats(name,b);
                string naked=System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png");
                if(File.Exists(naked))using(var n=new Bitmap(naked)){failures+=Verify(b,n,215,336,"torso/pelvis y215..336");failures+=Verify(b,n,370,445,"boots y370..445");failures+=Window(b,n,dir);}
                else throw new FileNotFoundException("Required coverage reference missing",naked);
                if(body=="Female"&&dir=="south")using(var icon=Icon(b)){icon.Save(System.IO.Path.Combine(dest,"Icon.png"),ImageFormat.Png);Stats("Icon.png",icon);}
            }
        }
        using(var sheet=new Bitmap(1800,1320,PixelFormat.Format32bppArgb))using(var g=Graphics.FromImage(sheet))using(var title=new Font("Arial",24,FontStyle.Bold))using(var label=new Font("Arial",13))using(var brush=new SolidBrush(Col("#EBDDE1"))) {
            g.Clear(Col("#211D29"));g.SmoothingMode=SmoothingMode.AntiAlias;g.InterpolationMode=InterpolationMode.HighQualityBicubic;
            g.DrawString("LAETITIA  /  HE     -     GOTHIC LOLITA DOLL-WITCH",title,brush,35,22);
            string[] bodies={"Female","Female","Female","Female","Thin","Thin","Female","Icon"};string[] dirs={"south","north","east","south","south","east","south","south"};
            for(int i=0;i<8;i++) {
                int x=24+(i%4)*444,y=88+(i/4)*606;
                using(var panel=new SolidBrush(Col(i==3?"#B8B0BE":"#C8BFC7")))g.FillRectangle(panel,x,y,426,546);
                if(i==7)using(var b=new Bitmap(System.IO.Path.Combine(dest,"Icon.png")))g.DrawImage(b,new Rectangle(x+38,y+83,350,350));
                else if(i==6) {
                    string[] standDirs={"south","north","east"};
                    int[,] pos={{x+14,y+24},{x+216,y+24},{x+115,y+286}};
                    for(int k=0;k<3;k++)using(var b=new Bitmap(System.IO.Path.Combine(dest,"LaetitiaSuit_Female_"+standDirs[k]+".png"))) {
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
$review = Join-Path $env:TEMP 'Miho-Laetitia-review.png'
[MihoLaetitiaArt]::Run($Root, $review, $WorkshopBodyRoot)



