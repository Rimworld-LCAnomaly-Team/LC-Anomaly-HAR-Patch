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

public static class MihoMeatLanternArt {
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
    // Original procedural geometry only. No source raster is sampled by garment generation.
    static void Material(Graphics g,string path,string light,string dark,float width=4.2f) {
        using(var p=Path(path))
        using(var b=new LinearGradientBrush(new Point(180,210),new Point(310,352),Col(light),Col(dark))) {
            var blend=new ColorBlend();blend.Positions=new float[]{0,0.32f,0.65f,1};
            blend.Colors=new Color[]{Col(light),Col(light),Col(dark),Col(light)};
            b.InterpolationColors=blend;g.FillPath(b,p);
            using(var pen=new Pen(Ink,width)){pen.LineJoin=LineJoin.Round;g.DrawPath(pen,p);}
        }
    }
    static void Pale(Graphics g,string path) {Material(g,path,"#EAE0D7","#C8B8AC");}
    static void Chitin(Graphics g,string path,float width=3.4f) {Material(g,path,"#7B4D3A","#4B2C20",width);}
    static void Fang(Graphics g,float x,float y,float length,float angle) {
        var s=g.Save();g.TranslateTransform(x,y);g.RotateTransform(angle);
        Shape(g,"M -4 0 C -2 5 -1 "+(length-2)+" 0 "+length+" C 4 "+(length-5)+" 7 2 5 -3 Z","#F7EEE0",1.6f);
        Shape(g,"M -1 "+(length-6)+" L 0 "+length+" L 4 "+(length-6)+" L 1 "+(length-3)+" Z","#A32332",0);
        Line(g,"M 0 0 L 1 "+(length-8),"#FFFFFF",0.85f);g.Restore(s);
    }
    static void Spike(Graphics g,float x,float y,float angle) {
        var s=g.Save();g.TranslateTransform(x,y);g.RotateTransform(angle);
        Shape(g,"M -4 3 L 0 -12 L 5 2 Z","#EAE0D7",1.5f);g.Restore(s);
    }
    static void Glow(Graphics g,float x,float y,float r) {
        using(var p=new GraphicsPath()) {
            p.AddEllipse(x-r,y-r,r*2,r*2);
            using(var b=new PathGradientBrush(p)){
                b.CenterColor=Color.FromArgb(125,196,255,108);
                b.SurroundColors=new[]{Color.FromArgb(0,196,255,108)};g.FillPath(b,p);
            }
        }
    }
    static void Bud(Graphics g,float x,float y,float size) {
        var s=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);Glow(g,0,0,17);
        Shape(g,"M 0 -10 C 12 -4 11 6 0 11 C -11 5 -10 -4 0 -10 Z","#A2F538",1.8f);
        Shape(g,"M 0 -7 C 6 -2 5 5 0 8 C -3 3 -3 -2 0 -7 Z","#FAFF6B",0);
        Oval(g,"#FFFFFF",0,-4,2,4);g.Restore(s);
    }
    static void Flower(Graphics g,float x,float y,float size) {
        var s=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);Glow(g,0,0,34);
        for(int i=0;i<8;i++) {
            var petal=g.Save();g.RotateTransform(i*45);
            Shape(g,"M -4 2 C -16 -7 -12 -20 0 -27 C 11 -20 14 -7 4 2 Z","#A2F538",1.6f);
            Shape(g,"M -2 -2 C -8 -11 -6 -18 0 -23 C 5 -16 6 -8 2 -2 Z","#FAFF6B",0);
            Line(g,"M 0 -5 L 0 -18","#FFFFCC",1.2f);g.Restore(petal);
        }
        Shape(g,"M -10 -3 C -11 -14 10 -14 11 -2 C 14 11 -12 14 -10 -3 Z","#4B5C20",2);
        Oval(g,"#FAFF6B",-7,-8,14,17);Oval(g,"#FFFFD8",-3,-6,6,11);
        for(int i=0;i<5;i++) {
            double a=i*Math.PI*2/5;
            Oval(g,"#FFFFFF",(float)Math.Cos(a)*6-1,(float)Math.Sin(a)*6-1,2,2);
        }
        g.Restore(s);
    }
    static void Sleeve(Graphics g,bool right,bool side) {
        var s=g.Save();if(right){g.TranslateTransform(512,0);g.ScaleTransform(-1,1);}
        if(side){g.TranslateTransform(234,218);g.ScaleTransform(0.62f,0.88f);g.TranslateTransform(-234,-218);}
        Pale(g,side?
            "M 236 216 C 216 211 206 231 197 250 C 183 264 159 278 158 298 L 172 322 L 201 337 L 232 316 C 244 284 247 245 236 216 Z":
            "M 224 216 C 207 209 199 230 192 250 C 176 264 155 280 158 300 L 175 325 L 205 337 L 232 305 C 231 273 238 239 224 216 Z");
        Shape(g,"M 197 248 C 195 267 181 278 173 289 L 181 298 L 197 280 L 210 266 Z","#C8B8AC",0);
        Line(g,"M 209 230 C 216 243 216 255 211 267 M 198 257 C 190 273 179 281 168 290","#FFF6EF",2.6f);
        Line(g,"M 223 244 C 226 263 217 285 209 298 M 184 280 L 180 289","#A99489",1.8f);
        Chitin(g,"M 159 289 C 180 285 204 299 217 313 L 205 337 C 182 333 165 319 157 305 Z");
        Chitin(g,"M 160 299 C 177 300 192 311 208 322 L 203 332 C 185 327 168 316 160 307 Z",1.6f);
        Line(g,"M 166 295 C 181 295 199 307 210 316","#B88765",2);
        Line(g,"M 172 310 L 178 302 M 185 320 L 192 311 M 198 328 L 204 319","#2B252A",2);
        for(int i=0;i<4;i++)Fang(g,165+i*11,307+i*6,12+(i%2)*3,-25);
        Spike(g,162,289,-35);Spike(g,176,291,-17);Spike(g,191,298,2);g.Restore(s);
    }
    static void Boots(Graphics g,string dir) {
        // Opaque boot silhouettes retain the reference's proven real-body coverage.
        if(dir=="east") {
            var bSt=g.Save();g.TranslateTransform(216.5f,396);g.ScaleTransform(0.92f,1.00f);g.TranslateTransform(-218,-396);
            Shape(g,"M 237 362 L 270 356 C 268 382 253 399 246 413 L 242 441 C 229 448 211 446 205 436 L 211 408 Z","#2B252A");
            Chitin(g,"M 251 366 L 265 360 C 260 383 246 398 240 410 L 233 428 L 225 425 C 229 403 244 383 251 366 Z");
            Shape(g,"M 197 359 C 207 371 222 374 244 363 C 243 384 228 399 226 416 C 227 426 240 435 242 443 C 227 450 203 448 196 436 C 190 421 187 402 191 388 Z","#2B252A");
            Chitin(g,"M 204 375 C 214 380 224 379 234 374 C 229 389 214 405 214 421 L 222 437 C 211 433 201 420 201 406 Z");
            Line(g,"M 198 389 L 230 395 M 198 402 L 220 408","#B88765",3);
            Shape(g,"M 213 385 L 224 388 L 222 399 L 211 396 Z","#140A0C",1.2f);Bud(g,217,392,0.38f);
            Line(g,"M 196 414 C 197 429 207 439 218 442","#9D7157",1.8f);
            Chitin(g,"M 198 427 L 210 432 L 230 438 L 236 443 C 222 447 205 442 198 436 Z",1.6f);
            g.Restore(bSt);
        } else {
            Shape(g,"M 204 357 C 215 369 234 374 250 366 L 260 396 L 260 439 C 251 448 240 446 234 436 C 221 416 211 395 204 357 Z","#2B252A");
            Shape(g,"M 252 365 C 278 373 295 368 305 355 C 307 384 290 412 279 433 C 271 442 263 447 250 445 C 242 438 246 425 251 412 Z","#2B252A");
            Chitin(g,"M 213 372 L 230 381 L 248 428 L 241 432 C 229 412 219 391 213 372 Z");
            Chitin(g,"M 278 379 L 296 367 C 291 388 277 415 266 430 L 261 423 Z");
            Line(g,"M 215 383 L 241 390 M 221 398 L 246 405 M 264 387 L 291 380 M 259 403 L 282 397","#9D7157",3.2f);
            Shape(g,"M 229 382 L 240 384 L 239 395 L 228 393 Z","#140A0C",1.3f);
            Shape(g,"M 272 381 L 283 379 L 282 390 L 271 392 Z","#140A0C",1.3f);
            Bud(g,234,389,0.36f);Bud(g,277,385,0.36f);
            Line(g,"M 217 378 L 238 425 M 291 377 L 270 419","#BC9777",1.3f);
            Chitin(g,"M 236 428 L 249 431 L 256 439 L 248 442 L 239 437 Z",1.5f);
            Chitin(g,"M 257 432 L 269 425 L 277 430 L 270 439 L 256 443 Z",1.5f);
        }
    }
    static void Collar(Graphics g,bool side) {
        if(side) {
            Shape(g,"M 235 217 L 235 192 L 255 208 L 273 210 L 285 229 L 261 229 Z","#2B252A");
            Line(g,"M 239 201 L 253 215 L 269 218","#8E7972",1.5f);
            Shape(g,"M 251 211 L 267 216 L 279 236 L 265 229 Z","#FFFFFF",2);
            Shape(g,"M 266 226 L 272 227 L 283 248 L 276 253 L 271 242 Z","#FFFFFF",1.5f);
        } else {
            Shape(g,"M 223 223 L 229 192 L 247 209 L 264 209 L 283 192 L 291 225 L 273 239 L 241 239 Z","#2B252A");
            Line(g,"M 233 202 L 246 216 M 278 202 L 266 216","#8E7972",1.5f);
            Shape(g,"M 240 211 L 254 218 L 246 233 L 237 224 Z","#FFFFFF",1.8f);
            Shape(g,"M 269 211 L 255 218 L 263 233 L 275 223 Z","#FFFFFF",1.8f);
            Shape(g,"M 251 218 L 258 218 L 261 224 L 257 229 L 261 243 L 254 250 L 248 241 L 252 229 L 248 224 Z","#FFFFFF",1.5f);
        }
    }
    static void Garter(Graphics g,bool side) {
        Shape(g,side?"M 199 347 L 237 352 L 235 358 L 200 353 Z":
            "M 212 346 C 222 353 234 357 244 354 L 245 360 C 231 363 218 357 214 354 Z","#4B2C20",1.5f);
        Bud(g,side?218:229,355,0.36f);
    }
    static void Front(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        // Solid foundation covers every real torso/pelvis pixel through y336.
        Pale(g,"M 224 214 C 234 211 278 211 288 218 C 309 235 310 262 294 280 L 286 291 C 302 303 309 319 313 337 L 200 337 C 200 315 210 299 223 284 C 205 267 202 237 224 214 Z");
        Pale(g,"M 220 285 C 238 298 272 299 288 282 C 308 299 326 317 333 346 L 308 359 L 288 343 L 276 326 L 251 341 L 230 336 L 216 355 L 189 345 C 198 318 210 299 220 285 Z");
        Chitin(g,"M 223 287 C 239 297 270 298 288 284 L 300 303 L 274 321 L 249 335 L 233 331 L 215 350 L 197 343 L 210 315 Z");
        Pale(g,"M 282 300 C 294 305 316 326 326 342 L 309 351 L 288 331 L 275 316 Z");
        Line(g,"M 210 337 L 226 316 M 296 319 L 315 341","#FFF4E8",2.4f);
        Line(g,"M 223 303 L 215 328 M 233 311 L 226 329","#B88765",1.7f);
        // Rounded projecting Female cups vs sleeker athletic Thin chest.
        Pale(g,thin?
            "M 222 229 C 234 225 246 234 254 242 C 267 230 279 226 290 233 L 287 266 C 276 277 266 276 255 270 C 242 277 229 274 222 263 Z":
            "M 221 229 C 235 222 248 232 254 244 C 266 225 282 225 292 236 C 308 251 302 269 284 275 C 270 278 259 272 254 262 C 247 276 226 279 215 266 C 205 254 210 239 221 229 Z");
        Chitin(g,thin?
            "M 220 255 C 234 270 245 268 254 260 C 265 269 280 269 289 255 L 286 279 L 277 295 L 232 295 L 220 277 Z":
            "M 211 256 C 223 277 245 275 254 260 C 269 278 291 275 300 253 L 292 278 L 277 296 L 231 296 L 218 280 Z");
        Line(g,"M 225 272 L 234 288 M 284 273 L 275 289 M 240 277 L 244 290 M 269 278 L 264 290","#B88765",2);
        Shape(g,"M 227 291 L 281 291 L 286 300 L 255 307 L 224 300 Z","#2B252A",2);
        for(int i=0;i<3;i++)Line(g,"M 246 "+(281+i*5)+" L 263 "+(285+i*5)+" M 263 "+(281+i*5)+" L 246 "+(285+i*5),"#EAE0D7",1.1f);
        for(int i=0;i<7;i++)Fang(g,234+i*12,331+(i<4?-i*5:(i-3)*5-15),11+(i%2)*3,-20);
        Collar(g,false);
        Line(g,"M 255 290 C 245 281 250 272 254 267","#A2F538",2);
        Flower(g,255,251,thin?0.83f:0.9f);Garter(g,false);
    }
    static void Back(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Pale(g,"M 224 208 C 240 199 270 200 288 210 C 303 230 301 263 290 283 C 302 298 310 316 313 337 L 200 337 C 201 317 211 295 221 281 C 210 256 211 230 224 208 Z");
        Pale(g,"M 222 282 C 239 294 270 294 289 283 C 307 301 326 324 346 345 L 313 358 L 275 327 L 256 313 L 238 329 L 201 357 L 165 344 C 190 322 209 296 222 282 Z");
        Chitin(g,"M 218 250 C 237 263 273 263 294 249 L 289 281 L 276 299 L 235 299 L 220 280 Z");
        Line(g,"M 230 264 L 240 287 M 280 264 L 271 287","#B88765",2.2f);
        Shape(g,"M 224 290 L 285 290 L 292 300 L 255 309 L 219 300 Z","#2B252A",2);
        Chitin(g,"M 218 304 L 237 307 L 205 349 L 180 342 Z",2.3f);
        Chitin(g,"M 275 306 L 291 302 L 331 342 L 314 350 Z",2.3f);
        Line(g,"M 216 318 L 193 341 M 296 318 L 319 341","#B88765",1.8f);
        for(int i=0;i<5;i++){Fang(g,186+i*12,344-i*9,11,-24);Fang(g,276+i*12,319+i*8,11,24);}
        Shape(g,"M 228 210 L 230 191 L 247 203 L 266 203 L 281 191 L 285 211 L 270 222 L 240 222 Z","#2B252A");
        Chitin(g,"M 225 229 L 202 222 L 188 199 L 209 210 L 204 192 L 230 214 Z",2.5f);
        Chitin(g,"M 287 229 L 310 222 L 324 199 L 303 210 L 308 192 L 282 214 Z",2.5f);
        Line(g,"M 201 209 L 223 221 M 311 209 L 289 221","#B88765",1.5f);
        Line(g,"M 255 220 L 255 295","#4B2C20",7);Line(g,"M 255 221 L 255 292","#A2F538",1.6f);
        for(int i=0;i<4;i++){int y=232+i*15;Chitin(g,"M 247 "+y+" L 255 "+(y-7)+" L 264 "+y+" L 255 "+(y+10)+" Z",1.6f);}
        Bud(g,255,254,1.45f);Bud(g,255,285,0.55f);Garter(g,false);
    }
    static void Side(Graphics g,bool thin) {
        Pale(g,"M 221 216 L 265 210 C 276 220 280 229 "+(thin?"287 242 C 292 257 290 275 287 288":"306 237 C 318 252 314 276 291 288")+" C 286 298 282 315 280 337 L 191 337 C 192 317 204 297 219 282 C 224 265 223 240 221 216 Z");
        var skSt=g.Save();g.TranslateTransform(238,286);g.ScaleTransform(0.74f,0.96f);g.TranslateTransform(-238,-286);
        Pale(g,"M 219 283 C 241 294 260 292 275 281 C 279 302 289 321 299 341 L 276 349 L 253 325 L 230 337 L 207 354 L 165 339 C 188 318 202 300 219 283 Z");
        Chitin(g,"M 218 290 L 265 293 L 274 306 L 239 323 L 207 348 L 180 337 Z");
        Line(g,"M 214 311 L 194 334 L 206 338 M 224 316 L 211 335","#B88765",2);
        for(int i=0;i<5;i++)Fang(g,241+i*12,324+(i<2?-i*5:(i-2)*5-10),12,-25);
        g.Restore(skSt);
        Pale(g,thin?"M 261 229 C 289 232 296 253 287 272 L 270 280 L 256 261 Z":
            "M 263 227 C 289 230 312 243 312 256 C 319 273 300 289 274 280 L 258 259 Z");
        Chitin(g,thin?"M 259 260 C 270 272 282 270 289 259 L 287 280 L 272 296 L 248 292 Z":
            "M 259 260 C 275 281 299 278 312 263 L 300 284 L 275 298 L 249 291 Z");
        Line(g,thin?"M 272 275 L 271 288 M 283 273 L 279 288":
            "M 279 281 L 276 291 M 295 278 L 287 290","#B88765",2);
        Shape(g,"M 239 289 L 278 291 L 282 300 L 242 301 Z","#2B252A",2);
        Sleeve(g,false,true);Collar(g,true);
        // Forward lapel ornament survives the above-hair layer.
        Line(g,"M 280 243 C 289 234 295 247 290 255","#A2F538",1.8f);
        Bud(g,291,255,0.82f);Garter(g,true);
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
        Console.WriteLine("  thigh y338..364 clearBodyPixels={0} garment/garter/cuffPixels={1}; interiorWindow=[{2},344..{3},349] clear={4}/{5}",clear,strap,left,right,n-bad,n);return bad+(n!=78?1:0);
    }
    static Bitmap Composite(string root,string workshop,string dest,string body,string dir) {
        var result=new Bitmap(512,512,PixelFormat.Format32bppArgb);
        string behind=System.IO.Path.Combine(root,@"Tools\1.7\Templates\MihoBody\Miho_Behind_"+dir+".png");
        string above=System.IO.Path.Combine(root,@"Tools\1.7\Templates\MihoBody\Miho_Above_"+dir+".png");
        string naked=System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png");
        string apparel=System.IO.Path.Combine(dest,"MeatLanternSuit_"+body+"_"+dir+".png");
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
        string dest=System.IO.Path.Combine(root,@"Cont\Textures\Anomaly\MeatLantern\Miho\Apparel");Directory.CreateDirectory(dest);
        if(String.IsNullOrEmpty(workshop))workshop=System.IO.Path.GetFullPath(System.IO.Path.Combine(root,@"..\..\..\..\workshop\content\294100\2816826107\Cont\Textures\Miho\Body"));
        int failures=0;
        foreach(string body in new[]{"Female","Thin"})foreach(string dir in new[]{"south","north","east"}) {
            string name="MeatLanternSuit_"+body+"_"+dir+".png";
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
            g.DrawString("MEAT LANTERN  /  Miho     -     BIOLUMINESCENT ANGLER-BEAST",title,brush,35,22);
            string[] bodies={"Female","Female","Female","Female","Thin","Thin","Female","Icon"};string[] dirs={"south","north","east","south","south","east","south","south"};
            for(int i=0;i<8;i++) {
                int x=24+(i%4)*444,y=88+(i/4)*606;
                using(var panel=new SolidBrush(Col(i==3?"#B8B0BE":"#C8BFC7")))g.FillRectangle(panel,x,y,426,546);
                if(i==7)using(var b=new Bitmap(System.IO.Path.Combine(dest,"Icon.png")))g.DrawImage(b,new Rectangle(x+38,y+83,350,350));
                else if(i==6) {
                    string[] standDirs={"south","north","east"};
                    int[,] pos={{x+14,y+24},{x+216,y+24},{x+115,y+286}};
                    for(int k=0;k<3;k++)using(var b=new Bitmap(System.IO.Path.Combine(dest,"MeatLanternSuit_Female_"+standDirs[k]+".png"))) {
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
$review = Join-Path $env:TEMP 'Miho-MeatLantern-review.png'
[MihoMeatLanternArt]::Run($Root, $review, $WorkshopBodyRoot)



