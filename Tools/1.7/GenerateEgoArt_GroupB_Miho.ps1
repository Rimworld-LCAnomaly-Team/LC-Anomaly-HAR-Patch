param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path, [string]$WorkshopBodyRoot = '')
$ErrorActionPreference = 'Stop'
# Original procedural C# GDI+ vector art at 3x supersampling.
# Workshop rasters are strict QA-only inputs. Draw and Icon never read external images.
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Collections.Generic;
using System.Globalization;
using System.Text.RegularExpressions;

public static class MihoGroupBArt {
    const int N=512, Scale=3;
    static readonly Color Ink=ColorTranslator.FromHtml("#140A0C");
    static int Theme;
    static readonly string[] Sets={"PunishingBird","VoidDream","ScorchedGirl"};
    static string Main {get{return Theme==0?"#FFFFFF":Theme==1?"#60319B":"#302D32";}}
    static string Dark {get{return Theme==0?"#A6AABC":Theme==1?"#21103F":"#100F16";}}
    static string Accent {get{return Theme==0?"#EF123D":Theme==1?"#ECC45B":"#FF681F";}}
    static string Pale {get{return Theme==0?"#FFFFFF":Theme==1?"#CBB4FA":"#A6A0A2";}}
    static string Trim {get{return Theme==0?"#11111C":Theme==1?"#EDC866":"#FF7A26";}}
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
        using(var p=Path(path))using(var b=new LinearGradientBrush(new Point(193,212),new Point(300,343),Col(Main),Col(Dark))) {
            var mix=new ColorBlend();mix.Positions=new float[]{0,.32f,.72f,1};
            mix.Colors=new Color[]{Col(bright?Pale:Main),Col(Main),Col(Theme==0?"#EBECF4":Theme==1?"#4C227E":"#24222A"),Col(Dark)};b.InterpolationColors=mix;
            g.FillPath(b,p);using(var pen=new Pen(Ink,4.2f)){pen.LineJoin=LineJoin.Round;g.DrawPath(pen,p);}
        }
    }
    static void Star(Graphics g,float x,float y,float r) {
        var p=new GraphicsPath();var points=new PointF[10];
        for(int i=0;i<10;i++){double a=-Math.PI/2+i*Math.PI/5;float v=i%2==0?r:r*.43f;points[i]=new PointF(x+(float)Math.Cos(a)*v,y+(float)Math.Sin(a)*v);}
        p.AddPolygon(points);using(p)using(var brush=new SolidBrush(Col("#FFE28C")))using(var pen=new Pen(Ink,1.1f)){g.FillPath(brush,p);g.DrawPath(pen,p);}
    }
    static void Feather(Graphics g,float x,float y,float size,bool black=false) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M 0 -12 C -10 -7 -12 4 -5 15 L 0 9 L 3 13 C 12 1 10 -8 0 -12 Z",black?"#11111C":"#FFFFFF",1.6f);
        Line(g,"M 0 -7 L -2 10 M -1 1 L -6 -2 M -1 6 L 5 0",black?"#787887":"#B6B9CB",1);g.Restore(st);
    }
    static void Flame(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M 0 -21 C 4 -8 18 -4 12 9 C 8 21 -10 21 -15 9 C -21 -3 -8 -7 -9 -15 L -3 -6 Z","#FF5C16",2.1f);
        Shape(g,"M 0 -9 C 2 -1 10 4 5 12 C 1 19 -10 11 -8 5 Z","#FFD85A",.9f);
        Line(g,"M -2 13 L -2 24","#FFE5AB",3);g.Restore(st);
    }
    static void Sigil(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        if(Theme==0) {
            Shape(g,"M 0 -10 C -13 -27 -30 -12 -22 1 L 0 21 L 22 1 C 31 -14 12 -27 0 -10 Z","#F2133E",2.8f);
            Line(g,"M 12 -19 L -1 -3 L 5 0 L -12 20","#140A0C",4);
            Line(g,"M 9 -17 L -4 -2 M 2 2 L -12 17","#FFF4E4",1.1f);
            Shape(g,"M -27 -4 L -39 -14 L -35 2 L -24 8 Z","#FFFFFF",1.8f);
            Shape(g,"M 27 -4 L 39 -14 L 35 2 L 24 8 Z","#FFFFFF",1.8f);
        } else if(Theme==1) {
            Shape(g,"M 12 -21 C -14 -21 -22 12 -2 21 C -31 24 -37 -10 -14 -23 C -4 -28 5 -26 12 -21 Z","#FFDC71",2);
            Line(g,"M -4 2 C 5 11 18 10 25 0 M 3 7 L 1 13 M 11 9 L 11 15 M 20 6 L 23 11","#FFE89B",2.5f);
            Star(g,20,-13,7);Star(g,-12,30,4);
        } else {
            Shape(g,"M -21 12 L -17 6 L -10 12 L -4 5 L 2 12 L 9 7 L 19 13 L 14 23 L -15 22 Z","#807678",1.8f);
            Flame(g,0,-4,1.05f);
        }
        g.Restore(st);
    }
    static void Ribbon(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M 0 0 L -21 -10 L -18 7 L -5 5 L -14 22 L -3 18 L 2 6 L 12 24 L 16 14 L 7 3 L 22 6 L 21 -11 Z",Accent,2);
        if(Theme==1)Star(g,1,0,7);else if(Theme==2)Flame(g,1,-1,.3f);else Oval(g,"#FFE7A3",-3,-3,6,6);
        g.Restore(st);
    }
    // Embroidery is clipped to vector panels, never to reference raster masks.
    static void Embroider(Graphics g,string path) {
        var st=g.Save();using(var p=Path(path))g.SetClip(p,CombineMode.Intersect);
        if(Theme==1)for(int i=0;i<26;i++){float x=162+(i*43)%186,y=223+(i*37)%116;Star(g,x,y,i%4==0?4:2.3f);}
        if(Theme==2)for(int i=0;i<14;i++){int x=165+(i*47)%180,y=247+(i*19)%85;Line(g,"M "+x+" "+y+" L "+(x+5)+" "+(y+9)+" L "+(x+1)+" "+(y+15)+" L "+(x+10)+" "+(y+23),i%3==0?"#FFB73F":"#BE3B24",1.5f);}
        g.Restore(st);
    }
    static void Sleeve(Graphics g,bool right,bool side) {
        var st=g.Save();if(right){g.TranslateTransform(512,0);g.ScaleTransform(-1,1);}
        if(side){g.TranslateTransform(234,218);g.ScaleTransform(0.62f,0.88f);g.TranslateTransform(-234,-218);}
        Velvet(g,side?"M 236 216 C 214 215 203 233 196 252 C 184 265 166 278 164 293 L 174 320 L 201 337 L 231 316 C 241 290 245 249 236 216 Z":"M 224 216 C 208 213 199 231 193 252 C 178 265 159 279 161 298 L 178 323 L 205 335 L 231 304 C 228 271 236 242 224 216 Z");
        string p=Theme==2?"M 199 245 C 210 259 222 271 225 291 L 212 327 L 202 337 L 197 328 L 185 333 L 180 321 L 165 319 L 169 307 L 155 302 C 170 279 184 262 199 245 Z":"M 199 245 C 210 259 222 271 225 291 L 212 327 L 202 337 C 181 333 162 319 157 302 C 170 279 184 262 199 245 Z";
        Velvet(g,p,true);Embroider(g,p);
        Line(g,"M 181 274 C 173 285 169 295 168 301 M 205 268 L 216 294",Dark,3);
        Line(g,"M 161 302 C 176 316 188 324 203 331",Trim,5);
        if(Theme==0)for(int i=0;i<7;i++)Feather(g,165+i*6,306+i*3.8f,.49f,true);
        if(Theme==1){Line(g,"M 168 302 C 180 316 193 320 207 323",Pale,1.6f);Star(g,193,317,7);}
        if(Theme==2)Line(g,"M 158 301 L 173 307 L 169 314 L 183 318 L 187 329 L 196 325 L 203 335","#FF9A2B",2);
        g.Restore(st);
    }
    static void Boots(Graphics g,string dir) {
        bool side=dir=="east";string boot=Theme==0?"#FAFBFF":Theme==1?"#281342":"#17151D";var bSt=g.Save();if(side){g.TranslateTransform(216.5f,396);g.ScaleTransform(0.92f,1.00f);g.TranslateTransform(-218,-396);}
        if(side) {
            Shape(g,"M 237 362 L 270 356 C 268 382 253 399 246 413 L 242 441 C 229 448 211 446 205 436 L 211 408 Z",boot);
            Shape(g,"M 197 359 C 207 371 222 374 244 363 C 243 384 228 399 226 416 C 227 426 240 435 242 443 C 227 450 203 448 196 436 C 190 421 187 402 191 388 Z",boot);
            Line(g,"M 202 380 C 197 406 200 427 216 438 M 252 375 L 231 424",Theme==0?"#B8BFCE":Main,5);
            Line(g,"M 198 365 C 213 376 228 372 240 368 M 245 364 L 265 360",Trim,4);
        } else {
            Shape(g,"M 204 357 C 215 369 234 374 250 366 L 260 396 L 260 439 C 251 448 240 446 234 436 C 221 416 211 395 204 357 Z",boot);
            Shape(g,"M 252 365 C 278 373 295 368 305 355 C 307 384 290 412 279 433 C 271 442 263 447 250 445 C 242 438 246 425 251 412 Z",boot);
            Line(g,"M 218 378 C 228 396 235 418 247 435 M 291 375 C 281 400 267 421 261 436",Theme==0?"#BCC1D2":Main,5);
            Line(g,"M 208 365 C 221 376 236 378 249 372 M 255 372 C 275 377 294 370 302 362",Trim,4);
        }
        for(int leg=0;leg<2;leg++)for(int i=0;i<4;i++) {
            float y=382+i*12,x=side?(leg==0?214:251-i*5):(leg==0?225+i*5:287-i*6);
            if(Theme<2) {
                Line(g,"M "+(x-9)+" "+y+" L "+(x+10)+" "+(y-3),Trim,5);
                Shape(g,"M "+(x-3)+" "+(y-5)+" L "+(x+4)+" "+(y-6)+" L "+(x+4)+" "+(y+1)+" L "+(x-3)+" "+(y+2)+" Z","#E3BA59",1.1f);
            } else {
                Line(g,"M "+(x-5)+" "+y+" L "+(x+6)+" "+(y+9)+" M "+(x+6)+" "+y+" L "+(x-5)+" "+(y+9),"#E84C21",2.2f);
                Line(g,"M "+x+" "+y+" L "+(x+4)+" "+(y+5),"#FFBD48",1);
            }
        }
        Line(g,side?"M 201 387 C 199 406 204 427 216 437":"M 219 379 L 235 415 M 290 378 L 277 410",Theme==2?"#AA6C5A":"#FFFFFF",1.6f);
        Line(g,side?"M 199 437 C 210 448 230 447 239 443":"M 237 440 L 255 442 M 253 442 L 274 436",Trim,3);g.Restore(bSt);
    }
    static void Collar(Graphics g,bool side) {
        string p=side?"M 227 219 L 235 190 L 251 205 L 270 211 L 287 232 L 255 236 Z":"M 220 224 L 230 190 L 248 209 L 264 209 L 282 190 L 293 224 L 276 238 L 237 238 Z";
        Shape(g,p,Theme==0?"#FFFFFF":Theme==1?"#29123F":"#4C474E");
        if(Theme==0)for(int i=0;i<7;i++)Feather(g,side?236+i*6:226+i*10,side?212+i*2:216+(i<3?i*3:(6-i)*3),.72f);
        else if(Theme==1) {
            for(int i=0;i<8;i++)Oval(g,"#3C2058",side?229+i*6:220+i*9,side?210+i*2:215+(i%3)*3,12,13);
            Shape(g,side?"M 263 219 L 279 228 L 284 244 L 272 237 L 268 248 L 261 235 Z":"M 242 216 L 255 222 L 270 216 L 267 230 L 261 234 L 267 248 L 254 244 L 245 251 L 250 233 L 242 228 Z",Pale,1.8f);
            Line(g,side?"M 268 226 L 277 238":"M 255 228 L 255 242","#F1DBFF",1.3f);
        } else {
            Shape(g,side?"M 248 215 L 270 224 L 281 237 L 265 234 Z":"M 233 211 L 254 220 L 277 210 L 283 227 L 258 238 L 233 230 Z",Pale,2);
            Line(g,side?"M 252 220 L 275 231":"M 237 216 L 258 228 L 279 218 M 235 225 L 259 234 L 281 226","#625B64",2);
        }
    }
    static void Skirt(Graphics g,bool side,bool back) {
        // Opaque fitted pelvis through row 336; central bare-thigh window remains clear.
        Velvet(g,side?"M 216 283 L 288 282 C 286 298 283 318 280 337 L 191 337 C 192 318 204 298 216 283 Z":"M 220 283 C 242 294 273 293 290 282 C 303 300 310 318 313 337 L 200 337 C 201 316 210 298 220 283 Z");
        var skSt=g.Save();if(side){g.TranslateTransform(238,286);g.ScaleTransform(0.74f,0.96f);g.TranslateTransform(-238,-286);}
        string p=side?"M 219 284 C 238 296 260 293 275 282 C 276 300 288 315 305 329 L 285 337 L 253 326 L 228 337 L 207 354 L 163 340 C 185 320 205 299 219 284 Z":"M 221 282 C 241 296 273 296 290 282 C 307 304 331 322 348 341 L 316 356 L 284 336 L 257 327 L 229 337 L 200 355 L 164 340 C 184 322 207 301 221 282 Z";
        if(Theme==1&&!side)p="M 221 282 C 241 296 273 296 290 282 C 310 305 334 332 350 354 L 323 365 L 298 341 L 277 332 L 257 327 L 229 337 L 200 355 L 164 340 C 184 322 207 301 221 282 Z";
        if(Theme==2&&!side)p="M 221 282 C 241 296 273 296 290 282 L 311 307 L 333 329 L 348 341 L 335 345 L 330 357 L 320 349 L 314 360 L 302 341 L 289 344 L 278 331 L 257 327 L 229 337 L 200 355 L 184 346 L 164 340 C 184 322 207 301 221 282 Z";
        Shape(g,p,Theme==0?"#EB1740":Theme==1?"#B292DE":"#D63822");
        Velvet(g,side?"M 220 285 L 241 300 L 222 332 L 205 347 L 170 338 Z":"M 222 285 L 246 305 L 228 331 L 199 348 L 172 338 Z",true);
        string rightPanel=side?"M 258 296 L 275 286 L 298 327 L 284 331 L 266 322 Z":"M 268 304 L 289 286 L 341 338 L 318 350 L 286 329 Z";
        if(Theme==1&&!side)rightPanel="M 268 304 L 289 286 C 307 307 331 332 346 353 L 324 360 L 299 336 L 286 329 Z";
        if(Theme==2&&!side)rightPanel="M 268 304 L 289 286 L 309 308 L 331 331 L 343 339 L 331 342 L 328 351 L 320 343 L 314 354 L 304 335 L 290 338 L 286 329 Z";
        Velvet(g,rightPanel,true);
        if(Theme==1&&!side){Line(g,"M 290 305 C 309 325 328 342 337 353",Trim,2);Star(g,324,349,7);}
        if(Theme==2&&!side)Line(g,"M 343 339 L 331 342 L 328 351 L 320 343 L 314 354 L 304 335 L 290 338",Accent,2.3f);
        if(Theme==2) {
            Shape(g,side?"M 219 293 L 238 301 L 219 335 L 213 329 L 202 346 L 191 339 L 178 342 L 183 329 Z":"M 220 293 L 244 305 L 226 332 L 216 326 L 203 347 L 192 337 L 178 341 L 183 328 Z",Main,2);
            Line(g,side?"M 178 342 L 191 339 L 202 346 L 213 329 L 219 335":"M 178 341 L 192 337 L 203 347 L 216 326 L 226 332",Accent,2);
        }
        for(int i=0;i<5;i++) {
            Line(g,"M "+(219+i*3)+" 305 L "+(180+i*7)+" "+(337+i*2),Theme==0?"#ABB0C3":Dark,2);
            if(!side)Line(g,"M "+(280+i*3)+" 305 L "+(299+i*9)+" "+(335+i*2),Dark,2);
        }
        Embroider(g,p);
        Line(g,side?"M 167 340 L 205 350 L 229 333 L 253 322 L 285 333 L 302 329":"M 168 340 L 199 351 L 230 332 L 257 323 L 285 332 L 316 352 L 344 341",Trim,3);
        g.Restore(skSt);Line(g,side?"M 219 289 L 273 289":"M 220 289 C 240 300 274 300 291 289",Theme==0?"#14101B":Dark,7);
        if(Theme==1){Star(g,side?265:255,295,8);Star(g,200,333,6);if(!side)Star(g,315,337,6);}
        else if(Theme==0){Oval(g,"#E5BE59",side?269:255,289,6,6);Feather(g,201,335,.5f);}
        else {Flame(g,side?265:255,299,.4f);Flame(g,197,333,.38f);if(!side)Flame(g,316,335,.4f);}
        if(back)Sigil(g,255,309,.5f);
    }
    static void Garter(Graphics g,bool side) {
        Shape(g,side?"M 199 347 L 230 351 L 229 356 L 199 352 Z":"M 212 346 C 224 353 235 355 244 353 L 245 359 C 233 362 220 356 214 353 Z",Theme==1?"#503076":Accent,1.2f);
        Line(g,side?"M 200 349 L 229 353":"M 215 350 C 225 355 236 358 242 356",Theme==2?"#FFE07F":Pale,1);
        Ribbon(g,side?215:229,side?352:355,.29f);
    }
    static void Front(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Velvet(g,"M 224 214 C 234 211 278 211 288 218 C 309 235 310 262 294 280 L 286 291 C 302 303 309 319 313 337 L 200 337 C 200 315 210 299 223 284 C 205 267 202 237 224 214 Z");Skirt(g,false,false);
        Velvet(g,thin?"M 222 229 C 234 225 246 234 254 242 C 267 230 279 226 290 233 L 287 266 C 276 277 266 276 255 270 C 242 277 229 274 222 263 Z":"M 221 229 C 235 222 248 232 254 244 C 266 225 282 225 292 236 C 308 251 302 269 284 275 C 270 278 259 272 254 262 C 247 276 226 279 215 266 C 205 254 210 239 221 229 Z",true);
        Line(g,thin?"M 224 257 C 235 267 246 268 253 262 M 260 263 L 285 257":"M 216 258 C 225 273 244 271 251 258 M 260 259 C 273 274 291 266 296 254",Dark,2.4f);
        Line(g,"M 240 272 L 244 287 M 272 272 L 268 287",Trim,2);
        if(Theme==2) {
            Shape(g,thin?"M 223 237 L 288 241 L 286 264 L 226 261 Z":"M 216 239 C 234 242 268 236 296 244 L 296 261 C 268 270 235 269 216 259 Z",Pale,2);
            Line(g,"M 220 247 L 292 253 M 224 257 L 288 244","#68616C",2);
        }
        Collar(g,false);
        if(Theme==1){Star(g,226,247,4);Star(g,285,245,4);Star(g,234,270,3);Star(g,279,270,3);}
        Sigil(g,255,252,Theme==0?.66f:.73f);
        for(int i=0;i<3;i++){Oval(g,"#EBC667",252,276+i*6,5,5);Oval(g,"#FFF1B0",253,276+i*6,1.5f,1.5f);}
        Garter(g,false);
    }
    static void Back(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Velvet(g,"M 224 208 C 240 199 270 200 288 210 C 303 230 301 263 290 283 C 302 298 310 316 313 337 L 200 337 C 201 317 211 295 221 281 C 210 256 211 230 224 208 Z");
        string cape="M 229 190 L 248 204 L 265 204 L 282 190 C 287 208 300 219 308 236 L 291 258 L 256 270 L 218 257 L 202 237 C 216 219 224 206 229 190 Z";
        Velvet(g,cape,true);Embroider(g,cape);
        Line(g,"M 207 238 L 220 253 L 255 265 L 290 254 L 305 238",Trim,4);
        if(Theme==0)for(int i=0;i<9;i++)Feather(g,216+i*10,245+(i<4?i*3:(8-i)*3),.7f);
        else Sigil(g,255,238,.67f);
        Line(g,"M 255 272 L 255 286",Trim,2);Skirt(g,false,true);Garter(g,false);
    }
    static void Side(Graphics g,bool thin) {
        Velvet(g,"M 221 216 L 265 210 C 276 220 280 229 "+(thin?"287 242 C 292 257 290 275 287 288":"306 237 C 318 252 314 276 291 288")+" C 286 298 282 315 280 337 L 191 337 C 192 317 204 297 219 282 C 224 265 223 240 221 216 Z");Skirt(g,true,false);
        Velvet(g,thin?"M 261 229 C 289 232 296 253 287 272 L 270 280 L 256 261 Z":"M 263 227 C 289 230 312 243 312 256 C 319 273 300 289 274 280 L 258 259 Z",true);
        Line(g,thin?"M 267 263 L 284 259":"M 277 268 C 293 274 307 263 307 255",Dark,2.5f);
        Line(g,"M 265 273 L 263 286 M 280 278 L 275 288",Trim,2);
        if(Theme==2) {
            Shape(g,thin?"M 267 241 L 285 246 L 286 263 L 270 268 Z":"M 272 239 C 289 238 305 248 308 257 L 297 271 L 275 268 Z",Pale,2);
            Line(g,"M 273 250 L 302 257 M 275 259 L 300 249","#68616C",2);
        }
        Sleeve(g,false,true);Collar(g,true);
        // East signature sits on the front bust, beyond the sleeve and outer hair.
        Sigil(g,thin?282:289,257,Theme==0?.48f:.57f);
        for(int i=0;i<2;i++)Oval(g,"#EBC667",273-i*2,280+i*6,4,4);
        Garter(g,true);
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
        string apparel=System.IO.Path.Combine(dest,Sets[Theme]+"Suit_"+body+"_"+dir+".png");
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
        if(String.IsNullOrEmpty(workshop))workshop=System.IO.Path.GetFullPath(System.IO.Path.Combine(root,@"..\..\..\..\workshop\content\294100\2816826107\Cont\Textures\Miho\Body"));
        int failures=0;
        using(var sheet=new Bitmap(2790,1680,PixelFormat.Format32bppArgb))using(var g=Graphics.FromImage(sheet))
        using(var title=new Font("Arial",21,FontStyle.Bold))using(var label=new Font("Arial",12))using(var brush=new SolidBrush(Col("#F6EBF5"))) {
            g.Clear(Col("#211D29"));g.SmoothingMode=SmoothingMode.AntiAlias;g.InterpolationMode=InterpolationMode.HighQualityBicubic;g.PixelOffsetMode=PixelOffsetMode.HighQuality;
            for(Theme=0;Theme<3;Theme++) {
                string dest=System.IO.Path.Combine(root,@"Cont\Textures\Anomaly\"+Sets[Theme]+@"\Miho\Apparel");Directory.CreateDirectory(dest);
                foreach(string body in new[]{"Female","Thin"})foreach(string dir in new[]{"south","north","east"}) {
                    string name=Sets[Theme]+"Suit_"+body+"_"+dir+".png";
                    using(var b=Draw(dir,body=="Thin")) {
                        b.Save(System.IO.Path.Combine(dest,name),ImageFormat.Png);Stats(name,b);
                        string naked=System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png");
                        if(!File.Exists(naked))throw new FileNotFoundException("Required coverage reference missing",naked);
                        using(var n=new Bitmap(naked)){failures+=Verify(b,n,215,336,"torso/pelvis y215..336");failures+=Verify(b,n,370,445,"boots y370..445");failures+=Window(b,n,dir);}
                        if(body=="Female"&&dir=="south")using(var icon=Icon(b)){icon.Save(System.IO.Path.Combine(dest,"Icon.png"),ImageFormat.Png);Stats("Icon.png",icon);}
                    }
                }
                int row=Theme*560;
                string[] titles={"PUNISHING BIRD / BEAK - SNOW-WHITE WINGED JUDGE","VOID DREAM / DOZING - ROYAL-VIOLET DREAM WITCH","SCORCHED GIRL / FOURTH MATCH FLAME - EMBER GOTHIC"};
                g.DrawString(titles[Theme],title,brush,20,row+8);
                string[] labels={"Female S (PSD)","Female N (PSD)","Female E (PSD)","Thin E (PSD)","Standalone S unobstructed","Standalone N unobstructed","Standalone E unobstructed","270px Icon"};
                for(int i=0;i<8;i++) {
                    int x=16+i*346,y=row+52;
                    using(var panel=new SolidBrush(Col(i<4?"#B8B3C1":"#C8C3D0")))g.FillRectangle(panel,x,y,334,466);
                    if(i<4)using(var b=Composite(root,workshop,dest,i==3?"Thin":"Female",i==0?"south":i==1?"north":"east"))
                        g.DrawImage(b,new Rectangle(x+1,y+1,332,464),new Rectangle(80,20,350,490),GraphicsUnit.Pixel);
                    else if(i<7)using(var b=new Bitmap(System.IO.Path.Combine(dest,Sets[Theme]+"Suit_Female_"+(i==4?"south":i==5?"north":"east")+".png")))
                        g.DrawImage(b,new Rectangle(x+1,y+24,332,408),new Rectangle(146,184,220,270),GraphicsUnit.Pixel);
                    else using(var b=new Bitmap(System.IO.Path.Combine(dest,"Icon.png")))g.DrawImageUnscaled(b,x+32,y+94);
                    g.DrawString(labels[i],label,brush,x+1,y+474);
                }
            }
            sheet.Save(review,ImageFormat.Png);
        }
        Console.WriteLine("REVIEW "+review);Console.WriteLine("VERIFICATION failures="+failures);
        if(failures>0)throw new Exception("Coverage/window verification failed: "+failures);
    }
}
'@
$review = Join-Path $env:TEMP 'Miho-GroupB-review.png'
[MihoGroupBArt]::Run($Root, $review, $WorkshopBodyRoot)
