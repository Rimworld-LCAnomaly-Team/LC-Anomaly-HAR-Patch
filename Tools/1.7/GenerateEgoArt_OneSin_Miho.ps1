param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path, [string]$WorkshopBodyRoot = '')
$ErrorActionPreference = 'Stop'
# Original procedural vector art. Workshop rasters are read only for strict QA and review.
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Collections.Generic;
using System.Globalization;
using System.Text.RegularExpressions;

public static class MihoPenitenceArt {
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
    // Deterministic original vector geometry; workshop imagery is never used by Draw or Icon.
    static void Gradient(Graphics g,string path,string light,string dark,float width=4.2f) {
        using(var p=Path(path))using(var b=new LinearGradientBrush(new Point(190,210),new Point(307,340),Col(light),Col(dark))) {
            g.FillPath(b,p);if(width>0)using(var pen=new Pen(Ink,width)){pen.LineJoin=LineJoin.Round;g.DrawPath(pen,p);}
        }
    }
    static void Armor(Graphics g,string path,bool bright){Gradient(g,path,bright?"#963D3E":"#6E2125","#491216");}
    static void Cross(Graphics g,float x,float y,float scale,bool thorn){
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(scale,scale);
        Shape(g,"M -5 -26 L 5 -26 L 5 -11 L 17 -11 L 17 -3 L 5 -3 L 5 25 L -5 25 L -5 -3 L -17 -3 L -17 -11 L -5 -11 Z","#D9B664",2);
        Shape(g,"M -2 -23 L 2 -23 L 2 -8 L 14 -8 L 14 -6 L 2 -6 L 2 21 L -2 21 L -2 -6 L -14 -6 L -14 -8 L -2 -8 Z","#FFF5DC",0);
        if(thorn){
            Line(g,"M -8 -21 C 13 -16 13 -6 -7 -2 C -17 3 15 11 6 20 M 6 -21 C -14 -13 -13 -7 8 -2 C 18 5 -12 13 -5 21","#6E241C",3.4f);
            Line(g,"M -8 -21 L -13 -26 M 9 -12 L 16 -17 M -10 1 L -16 -3 M 10 8 L 17 4 M -5 17 L -11 22","#6E241C",2.2f);
            Line(g,"M -6 -19 C 10 -15 10 -8 -5 -4 M -5 3 L 7 11","#B36348",0.9f);
        }g.Restore(st);
    }
    static void Briar(Graphics g,float x,float y,float scale){
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(scale,scale);
        Line(g,"M 0 0 C 12 -12 24 11 39 -2 M 0 3 C 14 -5 22 6 39 -5","#6E241C",3);
        for(int i=0;i<4;i++){int a=i*10;Shape(g,"M "+a+" 0 L "+(a-3)+" -9 L "+(a+5)+" -2 Z","#6E241C",1);}
        Line(g,"M 2 -1 C 12 -7 24 6 36 -3","#B78458",0.8f);g.Restore(st);
    }
    static void Rivet(Graphics g,float x,float y){Oval(g,"#140A0C",x-2.4f,y-2.4f,4.8f,4.8f);Oval(g,"#D9B664",x-1.5f,y-1.5f,3,3);Oval(g,"#FFF5DC",x-0.8f,y-1,1,1);}
    static void Sleeve(Graphics g,bool right,bool side){
        var st=g.Save();if(right){g.TranslateTransform(512,0);g.ScaleTransform(-1,1);}
        if(side){g.TranslateTransform(234,218);g.ScaleTransform(0.62f,0.88f);g.TranslateTransform(-234,-218);}
        Gradient(g,side?"M 237 215 C 214 212 204 231 196 252 C 180 266 159 281 157 301 L 174 323 L 203 337 L 234 313 C 243 283 247 244 237 215 Z":"M 223 214 C 207 210 198 231 191 251 C 177 265 156 281 157 301 L 176 324 L 205 337 L 232 306 C 232 274 238 242 223 214 Z","#C9C5BD","#95918A");
        Shape(g,"M 192 252 C 199 267 213 283 228 290 L 218 318 L 203 333 L 179 319 L 165 300 C 181 288 188 270 192 252 Z","#1D2338",2.5f);
        Line(g,"M 193 261 C 197 280 208 293 216 300 L 204 321 L 178 306","#D9B664",2);
        Gradient(g,"M 161 294 C 178 293 199 303 214 315 L 203 337 C 181 333 166 320 158 306 Z","#963D3E","#491216",3);
        Line(g,"M 162 301 C 177 303 194 314 207 320","#D9B664",2);
        Cross(g,190,294,0.30f,false);Briar(g,157,309,1.15f);
        Shape(g,"M 205 232 L 193 222 L 185 204 L 200 213 L 202 199 L 211 214 L 224 216 L 229 231 Z","#2E303A",2.6f);
        Line(g,"M 198 219 L 219 225","#D9B664",2);Briar(g,193,217,0.7f);g.Restore(st);
    }
    static void Boots(Graphics g,string dir) {
        bool side=dir=="east";
        if(side) {
            var bSt=g.Save();g.TranslateTransform(216.5f,396);g.ScaleTransform(0.92f,1.00f);g.TranslateTransform(-218,-396);
            Shape(g,"M 237 362 L 270 356 C 268 382 253 399 246 413 L 242 441 C 229 448 211 446 205 436 L 211 408 Z","#252431");
            Armor(g,"M 251 366 L 265 360 C 260 383 246 398 240 410 L 233 428 L 225 425 C 229 403 244 383 251 366 Z",false);
            Shape(g,"M 197 359 C 207 371 222 374 244 363 C 243 384 228 399 226 416 C 227 426 240 435 242 443 C 227 450 203 448 196 436 C 190 421 187 402 191 388 Z","#252431");
            Armor(g,"M 204 375 C 214 380 224 379 234 374 C 229 389 214 405 214 421 L 222 437 C 211 433 201 420 201 406 Z",false);
            Line(g,"M 198 389 L 230 395 M 198 402 L 220 408","#D9B664",5);
            Shape(g,"M 215 387 L 223 389 L 221 397 L 213 395 Z","#FFF5DC",1.4f);
            Line(g,"M 196 414 C 197 429 207 439 218 442","#B88473",1.6f);
            g.Restore(bSt);
        } else {
            Shape(g,"M 204 357 C 215 369 234 374 250 366 L 260 396 L 260 439 C 251 448 240 446 234 436 C 221 416 211 395 204 357 Z","#252431");
            Shape(g,"M 252 365 C 278 373 295 368 305 355 C 307 384 290 412 279 433 C 271 442 263 447 250 445 C 242 438 246 425 251 412 Z","#252431");
            Armor(g,"M 213 372 L 230 381 L 248 428 L 241 432 C 229 412 219 391 213 372 Z",false);
            Armor(g,"M 278 379 L 296 367 C 291 388 277 415 266 430 L 261 423 Z",false);
            Line(g,"M 215 383 L 241 390 M 221 398 L 246 405 M 264 387 L 291 380 M 259 403 L 282 397","#D9B664",4.2f);
            Shape(g,"M 230 383 L 239 385 L 238 393 L 229 391 Z","#FFF5DC",1.3f);
            Shape(g,"M 273 382 L 282 380 L 281 388 L 272 390 Z","#FFF5DC",1.3f);
            Line(g,"M 217 378 L 238 425 M 291 377 L 270 419","#B88473",1.5f);
            Line(g,"M 242 437 L 252 439 M 256 437 L 268 434","#64545E",2);
        }
    }
    static void BootBuckles(Graphics g,string dir){
        if(dir=="east"){Cross(g,218,392,0.22f,false);Cross(g,240,391,0.16f,false);}
        else {Cross(g,234,388,0.22f,false);Cross(g,277,385,0.22f,false);}
    }
    static void Collar(Graphics g,bool side){
        if(side){
            Shape(g,"M 235 220 L 235 190 L 255 207 L 274 211 L 286 232 L 262 235 Z","#2E303A",3);
            Shape(g,"M 251 210 L 266 215 L 280 236 L 266 229 Z","#FFFFFF",1.8f);
            Shape(g,"M 269 225 L 276 229 L 288 249 L 279 254 L 270 235 Z","#FFFFFF",1.5f);
        }else{
            Shape(g,"M 222 222 L 229 189 L 246 207 L 266 207 L 282 189 L 291 223 L 273 239 L 240 239 Z","#2E303A",3.4f);
            Line(g,"M 231 198 L 246 214 M 279 198 L 267 214","#95918A",1.4f);
            Shape(g,"M 239 210 L 254 217 L 246 234 L 235 223 Z","#FFFFFF",1.8f);
            Shape(g,"M 271 210 L 255 217 L 264 234 L 278 222 Z","#FFFFFF",1.8f);
            Shape(g,"M 251 218 L 259 218 L 262 224 L 258 231 L 263 247 L 255 257 L 247 247 L 252 231 L 248 224 Z","#FFFFFF",1.6f);
            Line(g,"M 255 234 L 256 246","#C9C5BD",1.3f);
        }
    }
    static void Garter(Graphics g,bool side){
        Shape(g,side?"M 199 350 L 229 353 L 230 359 L 200 356 Z":"M 212 347 C 223 353 235 356 244 354 L 245 360 C 231 363 218 357 214 354 Z","#302328",1.5f);
        float x=side?215:229;Briar(g,x-8,355,0.42f);
        Line(g,"M "+x+" 355 C "+(x+9)+" 359 "+(x+8)+" 366 "+(x+4)+" 369","#D9B664",1);
        for(int i=0;i<4;i++)Oval(g,"#FFF5DC",x+4+i%2*2,357+i*3,1.7f,1.7f);
        Cross(g,x+4,370,0.13f,false);
    }
    static void Front(Graphics g,bool thin){
        Sleeve(g,false,false);Sleeve(g,true,false);
        Armor(g,"M 224 214 C 237 209 278 211 288 218 C 308 235 311 261 294 280 L 286 291 C 302 303 309 319 313 337 L 200 337 C 200 315 210 299 223 284 C 205 267 202 237 224 214 Z",false);
        Shape(g,"M 221 283 C 241 294 274 294 289 282 C 309 303 325 323 336 344 L 310 357 L 282 332 L 268 319 L 250 337 L 229 336 L 214 356 L 185 343 C 199 315 210 297 221 283 Z","#1D2338",3.6f);
        Gradient(g,"M 219 289 L 241 301 L 250 319 L 227 334 L 214 351 L 197 341 Z","#C9C5BD","#95918A",2.8f);
        Gradient(g,"M 276 296 L 288 287 C 303 304 318 326 328 340 L 311 350 L 285 326 Z","#C9C5BD","#95918A",2.8f);
        Line(g,"M 204 338 L 216 342 L 237 315 M 287 306 L 315 342 L 322 339","#D9B664",2);
        Armor(g,thin?"M 222 229 C 235 226 247 235 254 242 C 267 231 279 227 290 233 L 287 266 C 276 278 266 277 255 270 C 242 278 229 274 222 263 Z":"M 221 229 C 235 222 248 232 254 244 C 266 225 282 225 292 236 C 308 251 302 269 284 275 C 270 278 259 272 254 262 C 247 276 226 279 215 266 C 205 254 210 239 221 229 Z",true);
        Line(g,thin?"M 226 256 C 238 268 245 266 251 262 M 260 263 L 284 257":"M 216 258 C 222 271 244 271 251 258 M 260 259 C 274 273 291 265 296 254","#491216",2.6f);
        Line(g,"M 221 225 L 232 275 L 239 291 M 289 224 L 278 275 L 271 290","#302328",5);
        Line(g,"M 223 228 L 234 272 M 287 228 L 276 272","#B88473",1);
        Shape(g,"M 235 274 L 245 286 L 266 286 L 277 273 L 274 296 L 238 296 Z","#491216",2);
        for(int i=0;i<4;i++){Rivet(g,233+i*1.5f,267+i*7);Rivet(g,278-i*1.5f,267+i*7);}
        Cross(g,255,271,0.76f,true);
        Shape(g,"M 218 299 C 241 309 275 309 294 297 L 299 307 C 271 319 240 317 212 309 Z","#302328",2);
        Shape(g,"M 247 303 L 265 303 L 265 315 L 247 315 Z","#D9B664",1.5f);
        Shape(g,"M 252 306 L 260 306 L 260 311 L 252 311 Z","#491216",0);
        Cross(g,215,332,0.24f,false);Cross(g,309,331,0.25f,false);
        Briar(g,199,340,0.55f);Briar(g,305,341,0.48f);Collar(g,false);Garter(g,false);
    }
    static void Back(Graphics g,bool thin){
        Sleeve(g,false,false);Sleeve(g,true,false);
        Armor(g,"M 224 208 C 240 199 270 200 288 210 C 303 230 301 263 290 283 C 302 298 310 316 313 337 L 200 337 C 201 317 211 295 221 281 C 210 256 211 230 224 208 Z",false);
        Shape(g,"M 221 282 L 255 302 L 289 283 C 306 301 326 325 346 345 L 313 358 L 274 329 L 256 314 L 238 330 L 201 357 L 165 344 Z","#1D2338",3.6f);
        Gradient(g,"M 218 290 L 246 307 L 235 325 L 202 351 L 181 341 Z","#C9C5BD","#95918A",2.8f);
        Gradient(g,"M 268 307 L 289 290 L 333 341 L 314 351 L 278 325 Z","#C9C5BD","#95918A",2.8f);
        Armor(g,"M 220 297 L 230 307 L 202 343 L 193 340 Z",false);Armor(g,"M 287 301 L 297 307 L 323 339 L 314 345 Z",false);
        Line(g,"M 188 341 L 201 346 L 238 315 M 278 315 L 314 346 L 327 341","#D9B664",2);
        Shape(g,"M 227 212 L 230 189 L 248 203 L 265 203 L 281 189 L 286 212 L 269 223 L 240 223 Z","#2E303A",3);
        Shape(g,"M 222 229 L 242 218 L 269 218 L 290 230 L 282 269 L 256 289 L 229 269 Z","#2E303A",3);
        Line(g,"M 229 232 L 242 224 L 268 224 L 283 233 L 276 265 L 256 281 L 235 265 Z","#D9B664",1.8f);
        using(var pen=new Pen(Col("#6E241C"),3.2f))g.DrawEllipse(pen,235,231,42,43);
        Briar(g,236,235,1);Briar(g,236,270,1);Cross(g,256,252,0.78f,true);
        Line(g,"M 218 280 L 253 298 L 292 278","#302328",6);Rivet(g,255,297);
        Cross(g,201,336,0.28f,false);Cross(g,313,336,0.28f,false);Briar(g,180,342,0.6f);Briar(g,313,344,0.55f);Garter(g,false);
    }
    static void Side(Graphics g,bool thin){
        Armor(g,"M 221 216 L 265 210 C 276 220 280 229 "+(thin?"287 242 C 292 257 290 275 287 288":"306 237 C 318 252 314 276 291 288")+" C 286 298 282 315 280 337 L 191 337 C 192 317 204 297 219 282 C 224 265 223 240 221 216 Z",false);
        var skSt=g.Save();g.TranslateTransform(238,286);g.ScaleTransform(0.74f,0.96f);g.TranslateTransform(-238,-286);
        Shape(g,"M 219 283 C 241 294 260 292 275 281 C 279 302 289 321 299 341 L 276 349 L 253 325 L 230 337 L 207 354 L 165 339 C 188 318 202 300 219 283 Z","#1D2338",3.6f);
        Gradient(g,"M 215 294 L 238 310 L 229 326 L 207 349 L 180 336 Z","#C9C5BD","#95918A",2.8f);
        Gradient(g,"M 263 297 L 273 288 L 291 335 L 277 343 L 255 321 Z","#C9C5BD","#95918A",2.8f);
        Line(g,"M 189 335 L 207 341 L 229 315 M 272 310 L 282 337","#D9B664",2);
        Cross(g,279,326,0.27f,false);Briar(g,182,338,0.6f);
        g.Restore(skSt);
        Armor(g,thin?"M 261 229 C 289 232 296 253 287 272 L 270 280 L 256 261 Z":"M 263 227 C 289 230 312 243 312 256 C 319 273 300 289 274 280 L 258 259 Z",true);
        Line(g,thin?"M 267 263 L 280 258":"M 277 268 C 293 271 304 262 306 255","#491216",2.5f);
        Line(g,"M 277 232 L 286 248 M 272 278 L 266 295","#302328",5);
        Cross(g,thin?284:298,258,0.47f,true);
        Shape(g,"M 244 298 L 281 292 L 285 303 L 243 311 Z","#302328",2);Rivet(g,276,301);
        Sleeve(g,false,true);Collar(g,true);Garter(g,true);
    }
    static Bitmap Draw(string dir,bool thin) {
        using(var high=new Bitmap(N*Scale,N*Scale,PixelFormat.Format32bppArgb)) {
            using(var g=Graphics.FromImage(high)) {
                g.Clear(Color.Transparent);g.ScaleTransform(Scale,Scale);g.SmoothingMode=SmoothingMode.AntiAlias;g.PixelOffsetMode=PixelOffsetMode.HighQuality;
                Boots(g,dir);BootBuckles(g,dir);if(dir=="south")Front(g,thin);else if(dir=="north")Back(g,thin);else Side(g,thin);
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
            Boots(g,"south");BootBuckles(g,"south");Front(g,false);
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
        Console.WriteLine("  thigh y338..364 clearBodyPixels={0} garment/garter/cuffPixels={1}; interiorWindow=[{2},344..{3},349] clear={4}/{5}",clear,strap,left,right,n-bad,n);return bad+(n!=78?1:0);
    }
    static Bitmap Composite(string root,string workshop,string dest,string body,string dir) {
        var result=new Bitmap(512,512,PixelFormat.Format32bppArgb);
        string behind=System.IO.Path.Combine(root,@"Tools\1.7\Templates\MihoBody\Miho_Behind_"+dir+".png");
        string above=System.IO.Path.Combine(root,@"Tools\1.7\Templates\MihoBody\Miho_Above_"+dir+".png");
        string naked=System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png");
        string apparel=System.IO.Path.Combine(dest,"OneSinSuit_"+body+"_"+dir+".png");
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
        string dest=System.IO.Path.Combine(root,@"Cont\Textures\Anomaly\OneSin\Miho\Apparel");Directory.CreateDirectory(dest);
        if(String.IsNullOrEmpty(workshop))workshop=System.IO.Path.GetFullPath(System.IO.Path.Combine(root,@"..\..\..\..\workshop\content\294100\2816826107\Cont\Textures\Miho\Body"));
        // Require every real body and both true PSD layers before producing any outputs.
        foreach(string dir in new[]{"south","north","east"}) {
            foreach(string layer in new[]{"Miho_Behind_","Miho_Above_"}) {
                string file=System.IO.Path.Combine(root,@"Tools\1.7\Templates\MihoBody",layer+dir+".png");
                if(!File.Exists(file))throw new FileNotFoundException("Required PSD review layer missing",file);
            }
            foreach(string body in new[]{"Female","Thin"}) {
                string file=System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png");
                if(!File.Exists(file))throw new FileNotFoundException("Required read-only QA body missing",file);
                using(var b=new Bitmap(file))if(b.Width!=N||b.Height!=N)throw new Exception("QA body must be 512x512: "+file);
            }
        }
        int failures=0;
        foreach(string body in new[]{"Female","Thin"})foreach(string dir in new[]{"south","north","east"}) {
            string name="OneSinSuit_"+body+"_"+dir+".png";
            using(var b=Draw(dir,body=="Thin")) {
                b.Save(System.IO.Path.Combine(dest,name),ImageFormat.Png);Stats(name,b);
                string naked=System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png");
                if(File.Exists(naked))using(var n=new Bitmap(naked)){failures+=Verify(b,n,215,336,"torso/pelvis y215..336");failures+=Verify(b,n,370,445,"boots y370..445");failures+=Window(b,n,dir);}
                else throw new FileNotFoundException("Required read-only QA body missing",naked);
                if(body=="Female"&&dir=="south")using(var icon=Icon(b)){icon.Save(System.IO.Path.Combine(dest,"Icon.png"),ImageFormat.Png);Stats("Icon.png",icon);}
            }
        }
        using(var sheet=new Bitmap(1800,1320,PixelFormat.Format32bppArgb))using(var g=Graphics.FromImage(sheet))using(var title=new Font("Arial",24,FontStyle.Bold))using(var label=new Font("Arial",13))using(var brush=new SolidBrush(Col("#EBDDE1"))) {
            g.Clear(Col("#211D29"));g.SmoothingMode=SmoothingMode.AntiAlias;g.InterpolationMode=InterpolationMode.HighQualityBicubic;
            g.DrawString("PENITENCE  /  ONE SIN     -     THORNED NUN-KNIGHT",title,brush,35,22);
            string[] bodies={"Female","Female","Female","Female","Thin","Thin","Female","Icon"};string[] dirs={"south","north","east","south","south","east","south","south"};
            for(int i=0;i<8;i++) {
                int x=24+(i%4)*444,y=88+(i/4)*606;
                using(var panel=new SolidBrush(Col(i==3?"#B8B0BE":"#C8BFC7")))g.FillRectangle(panel,x,y,426,546);
                if(i==7)using(var b=new Bitmap(System.IO.Path.Combine(dest,"Icon.png")))g.DrawImage(b,new Rectangle(x+38,y+83,350,350));
                else if(i==6) {
                    string[] standDirs={"south","north","east"};
                    int[,] pos={{x+14,y+24},{x+216,y+24},{x+115,y+286}};
                    for(int k=0;k<3;k++)using(var b=new Bitmap(System.IO.Path.Combine(dest,"OneSinSuit_Female_"+standDirs[k]+".png"))) {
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
$review = Join-Path $env:TEMP 'Miho-OneSin-review.png'
[MihoPenitenceArt]::Run($Root, $review, $WorkshopBodyRoot)





