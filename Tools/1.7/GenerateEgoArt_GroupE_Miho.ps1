param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path, [string]$WorkshopBodyRoot = '')
$ErrorActionPreference = 'Stop'
# Original procedural GDI+ art at 3x SSAA; external body rasters are read only for strict QA and PSD-layer review.
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Collections.Generic;
using System.Globalization;
using System.Text.RegularExpressions;

public static class MihoGroupEArt {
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
    // Each palette and ornament is original procedural geometry. No input pixels
    // are read by the renderer; body/PSD references are used only by QA below.
    static int Theme;
    static readonly string[] Sets={"LittleRedRidingHoodedMercenary","Schadenfreude","Ppodae"};
    static string Dark { get { return Theme==0?"#29191F":Theme==1?"#252A36":"#AAA6BB"; } }
    static string Main { get { return Theme==0?"#AD1532":Theme==1?"#505968":"#F5F2FF"; } }
    static string Light { get { return Theme==0?"#F14A59":Theme==1?"#9EA5AF":"#FFFFFF"; } }
    static string Trim { get { return Theme==0?"#DDE4EE":Theme==1?"#D7A34D":"#EF8EAF"; } }
    const string White="#F7F0E6", Gold="#E9BC60";
    static void Fabric(Graphics g,string path,bool bright=false) {
        using(var p=Path(path))using(var b=new LinearGradientBrush(new Point(188,212),new Point(310,346),Col(Light),Col(Dark))) {
            var blend=new ColorBlend();blend.Positions=new float[]{0,.3f,.7f,1};
            blend.Colors=new Color[]{Col(bright?Light:Main),Col(Main),Col(Main),Col(Dark)};b.InterpolationColors=blend;
            g.FillPath(b,p);using(var pen=new Pen(Ink,4.2f)){pen.LineJoin=LineJoin.Round;g.DrawPath(pen,p);}
        }
    }
    // Original theme ornaments, independent of all QA/reference raster pixels.
    static void Buckle(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M -12 -8 L 12 -8 L 12 8 L -12 8 Z",Trim,2);
        Shape(g,"M -7 -4 L 7 -4 L 7 4 L -7 4 Z","#20171E",1);
        Line(g,"M 0 -7 L 0 6 L 5 1",Trim,1.8f);g.Restore(st);
    }
    static void Gear(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        for(int i=0;i<12;i++){var q=g.Save();g.RotateTransform(i*30);Shape(g,"M -3 -19 L 3 -19 L 4 -12 L -4 -12 Z",Trim,1);g.Restore(q);}
        Oval(g,"#140A0C",-16,-16,32,32);Oval(g,Trim,-14,-14,28,28);
        Oval(g,"#644522",-10,-10,20,20);Oval(g,"#140A0C",-5,-5,10,10);
        Line(g,"M -10 -6 L -4 -10 M 6 10 L 10 5","#FFF0B4",2);g.Restore(st);
    }
    static void Paw(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M -8 5 C -12 0 -7 -4 -3 -8 C 0 -11 3 -9 5 -6 C 8 -2 13 1 9 6 C 5 9 2 5 0 6 C -3 9 -6 8 -8 5 Z","#EF8EAF",1.3f);
        Oval(g,"#EF8EAF",-13,-10,6,8);Oval(g,"#EF8EAF",-6,-17,6,9);Oval(g,"#EF8EAF",2,-17,6,9);Oval(g,"#EF8EAF",9,-10,6,8);g.Restore(st);
    }
    static void Bell(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M -3 -12 L 3 -12 L 4 -6 L -4 -6 Z",Gold,1.2f);
        Shape(g,"M 0 -7 C 18 -7 18 17 0 17 C -18 17 -18 -7 0 -7 Z",Gold,2);
        Oval(g,"#FFF1B7",-8,-3,6,8);Line(g,"M -8 9 L 8 9 M 0 9 L 0 14","#704327",1.7f);Oval(g,"#40222A",-2,6,4,4);g.Restore(st);
    }
    static void Fur(Graphics g,string edge,float width=10) {
        Line(g,edge,"#140A0C",width+4);Line(g,edge,"#C5C2D4",width);Line(g,edge,"#FFFFFF",width-3);
        // Flatten the original edge into deterministic little fur locks, not a raster texture.
        using(var p=Path(edge)) {
            p.Flatten(null,.35f);var pts=p.PathPoints;float walk=0;int tuft=0;
            for(int i=1;i<pts.Length;i++) {
                float dx=pts[i].X-pts[i-1].X,dy=pts[i].Y-pts[i-1].Y;
                float len=(float)Math.Sqrt(dx*dx+dy*dy);if(len<.01f)continue;
                for(float d=walk;d<len;d+=6) {
                    float x=pts[i-1].X+dx*d/len,y=pts[i-1].Y+dy*d/len;
                    var st=g.Save();g.TranslateTransform(x,y);g.RotateTransform((float)(Math.Atan2(dy,dx)*180/Math.PI));
                    float h=width*.5f+(tuft%3)*.7f;
                    Shape(g,"M -3 -2 L -2 -"+(h+2).ToString(CultureInfo.InvariantCulture)+" L 2 -"+(h-1).ToString(CultureInfo.InvariantCulture)+" L 4 -2 Z","#FFFFFF",1);
                    Shape(g,"M -3 2 L 0 "+(h+1).ToString(CultureInfo.InvariantCulture)+" L 3 "+(h-2).ToString(CultureInfo.InvariantCulture)+" L 4 2 Z","#FFFFFF",1);
                    Line(g,"M -2 -1 L 2 1","#FFFFFF",4);g.Restore(st);tuft++;
                }
                walk=(walk-len)%6;if(walk<0)walk+=6;
            }
        }
    }
    static void Rivets(Graphics g,float x,float y,int n,float dx,float dy) {
        for(int i=0;i<n;i++){Oval(g,"#140A0C",x+i*dx-2,y+i*dy-2,4.8f,4.8f);Oval(g,Trim,x+i*dx-1,y+i*dy-1,2.5f,2.5f);}
    }
    static void Signature(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        if(Theme==0) {
            // Ammunition pouch and silver clasp placed on the exposed central chest.
            Shape(g,"M -19 -6 L 19 -6 L 17 22 L -16 22 Z","#35252D",2.6f);
            Shape(g,"M -20 -9 L 20 -9 L 15 4 L -14 4 Z","#5A3B41",2);
            Buckle(g,0,3,.85f);Line(g,"M -12 16 L 11 16","#A67A76",1);
            for(int i=0;i<3;i++){int xx=-10+i*10;Shape(g,"M "+xx+" -12 L "+xx+" -22 L "+(xx+3)+" -26 L "+(xx+6)+" -22 L "+(xx+6)+" -12 Z",Gold,1);}
        } else if(Theme==1) {
            // Opaque dark recess: the keyhole never compromises body coverage.
            Gear(g,0,-7,1.13f);
            Shape(g,"M -11 -10 C -24 -30 24 -30 11 -10 L 19 21 L -19 21 Z",Trim,3);
            Shape(g,"M -6 -9 C -17 -23 17 -23 6 -9 L 12 16 L -12 16 Z","#180E19",1.4f);
            Shape(g,"M -11 -11 C -6 -19 6 -19 11 -11 C 5 -3 -5 -3 -11 -11 Z","#EC173B",1.2f);
            Oval(g,"#FF7B70",-6,-13,12,5);Oval(g,"#140A0C",-2,-17,4,12);Oval(g,"#FFF3C9",-6,-14,3,3);Rivets(g,-13,11,2,26,0);
        } else {
            Shape(g,"M -24 -12 C -10 -8 10 -8 24 -12 L 23 -2 C 8 3 -8 3 -23 -2 Z","#DC163D",2);
            Line(g,"M -18 -8 L 18 -8","#FF6C83",1.5f);Bell(g,0,1,1.1f);
        }
        g.Restore(st);
    }
    static void Sleeve(Graphics g,bool right,bool side) {
        var st=g.Save();if(right){g.TranslateTransform(512,0);g.ScaleTransform(-1,1);}
        if(side){g.TranslateTransform(234,218);g.ScaleTransform(0.62f,0.88f);g.TranslateTransform(-234,-218);}
        Fabric(g,side?"M 236 216 C 214 215 203 233 196 252 C 184 265 166 278 164 293 L 174 320 L 201 337 L 231 316 C 241 290 245 249 236 216 Z":"M 224 216 C 208 213 199 231 193 252 C 178 265 159 279 161 298 L 178 323 L 205 335 L 231 304 C 228 271 236 242 224 216 Z");
        if(Theme==0) {
            Fabric(g,"M 211 225 L 229 262 L 221 287 L 228 313 L 205 336 L 199 323 L 187 332 L 183 319 L 169 321 L 154 300 L 181 274 Z",true);
            Shape(g,"M 157 296 L 178 304 L 215 321 L 204 337 L 177 325 Z","#29232C",3);
            Line(g,"M 211 233 L 201 255 L 214 282 M 186 282 L 174 298",Light,2);Buckle(g,190,315,.65f);
        } else if(Theme==1) {
            Shape(g,"M 206 239 L 225 261 L 221 283 L 228 305 L 210 332 L 180 327 L 156 303 L 178 279 Z",Dark,3.5f);
            for(int i=0;i<5;i++){int yy=261+i*12;Line(g,"M "+(199-i*6)+" "+yy+" L "+(224-i*3)+" "+(yy+17),Main,7);Line(g,"M "+(199-i*6)+" "+(yy-2)+" L "+(224-i*3)+" "+(yy+15),Light,1.5f);}
            Gear(g,198,285,.65f);Gear(g,180,307,.5f);Rivets(g,174,314,4,9,5);
        } else {
            Fabric(g,"M 207 237 C 229 243 229 269 220 284 C 236 300 229 325 209 334 C 192 343 164 323 155 305 C 150 284 178 269 183 251 C 187 241 198 237 207 237 Z",true);
            Fur(g,"M 158 297 C 174 304 188 323 211 326",15);Paw(g,188,298,.8f);
            Line(g,"M 194 250 C 204 248 213 253 215 263 M 167 288 L 162 299","#FFFFFF",3);
        }
        g.Restore(st);
    }
    static void BootDetail(Graphics g,float x,float y,float slope) {
        var st=g.Save();g.TranslateTransform(x,y);g.RotateTransform(slope);
        Line(g,"M -11 0 L 11 0 M -9 16 L 9 16",Theme==1?Trim:"#CC2143",4);
        if(Theme==1){Rivets(g,-9,5,5,0,8);Rivets(g,8,5,5,0,8);Buckle(g,0,0,.55f);}
        else {
            for(int i=0;i<5;i++){int yy=3+i*7;Line(g,"M -4 "+yy+" L 4 "+(yy+5)+" M 4 "+yy+" L -4 "+(yy+5),Theme==0?"#F05467":"#EC3054",1.7f);}
            if(Theme==2){Fur(g,"M -12 -8 L 12 -8",8);Paw(g,0,37,.35f);}else Buckle(g,0,-1,.55f);
        }
        g.Restore(st);
    }
    static void Boots(Graphics g,string dir) {
        bool side=dir=="east";string boot="#25212D";var bSt=g.Save();if(side){g.TranslateTransform(216.5f,396);g.ScaleTransform(0.92f,1.00f);g.TranslateTransform(-218,-396);}
        if(side) {
            Shape(g,"M 237 362 L 270 356 C 268 382 253 399 246 413 L 242 441 C 229 448 211 446 205 436 L 211 408 Z",boot);
            Line(g,"M 251 375 L 231 424",Theme==2?"#C51E43":Main,8);BootDetail(g,250,383,28);
            Shape(g,"M 197 359 C 207 371 222 374 244 363 C 243 384 228 399 226 416 C 227 426 240 435 242 443 C 227 450 203 448 196 436 C 190 421 187 402 191 388 Z",boot);
            Line(g,"M 201 380 C 197 406 200 427 216 438",Theme==2?"#C51E43":Main,8);
            Line(g,"M 204 383 C 202 402 205 418 211 426",Theme==2?"#FFFFFF":"#94A2B8",1.7f);
            Line(g,"M 198 365 C 213 376 228 372 240 368 M 245 364 L 265 360",Trim,4);BootDetail(g,219,386,-10);
        } else {
            Shape(g,"M 204 357 C 215 369 234 374 250 366 L 260 396 L 260 439 C 251 448 240 446 234 436 C 221 416 211 395 204 357 Z",boot);
            Shape(g,"M 252 365 C 278 373 295 368 305 355 C 307 384 290 412 279 433 C 271 442 263 447 250 445 C 242 438 246 425 251 412 Z",boot);
            Line(g,"M 218 378 C 228 396 235 418 247 435 M 291 375 C 281 400 267 421 261 436",Theme==2?"#C51E43":Main,8);
            Line(g,"M 220 379 L 236 414 M 289 379 L 276 406",Theme==2?"#FFFFFF":"#94A2B8",1.6f);
            Line(g,"M 208 365 C 221 376 236 378 249 372 M 255 372 C 275 377 294 370 302 362",Trim,4);
            BootDetail(g,229,385,-21);BootDetail(g,282,383,24);
        }
        if(Theme==1)Line(g,side?"M 199 377 C 192 407 201 429 216 438 M 255 373 L 236 423":"M 215 377 C 225 398 234 422 246 435 M 295 375 C 286 398 272 424 262 435","#C82447",2.5f);
        Line(g,side?"M 199 437 C 210 448 230 447 239 443":"M 237 440 L 255 442 M 253 442 L 274 436",Theme==1?Main:Trim,2.4f);g.Restore(bSt);
    }

    static void Collar(Graphics g,bool side) {
        Fabric(g,side?"M 227 219 L 235 190 L 251 205 L 270 211 L 287 232 L 255 236 Z":"M 220 224 L 230 190 L 248 209 L 264 209 L 282 190 L 293 224 L 276 238 L 237 238 Z",true);
        if(Theme==0) {
            Shape(g,side?"M 239 200 L 249 217 L 275 235 L 258 238 L 232 219 Z":"M 233 200 L 247 216 L 255 227 L 240 237 L 225 220 Z",Dark,2.5f);
            if(!side)Shape(g,"M 280 200 L 265 216 L 256 227 L 272 237 L 287 220 Z",Dark,2.5f);
            Line(g,side?"M 236 196 L 246 211 L 275 231":"M 233 196 L 244 212 L 255 222 L 269 212 L 279 196",Light,2.5f);
        } else if(Theme==1) {
            Line(g,side?"M 237 199 L 247 217 L 275 233":"M 233 200 L 243 219 L 256 229 L 270 219 L 280 200",Trim,4);
            if(side)Rivets(g,247,211,4,8,6);else {Rivets(g,235,207,3,6,8);Rivets(g,276,207,3,-6,8);}
        } else {
            Fur(g,side?"M 236 198 C 243 214 262 226 280 230":"M 232 199 L 240 217 L 255 228 L 272 217 L 281 199",15);
            Line(g,side?"M 247 215 L 270 225":"M 243 217 L 255 224 L 268 216","#DC163D",6);
        }
    }
    static void Skirt(Graphics g,bool side,bool back) {
        // Keep the reviewed opaque foundation and central transparent thigh window.
        Fabric(g,side?"M 216 283 L 288 282 C 286 298 283 318 280 337 L 191 337 C 192 318 204 298 216 283 Z":"M 220 283 C 242 294 273 293 290 282 C 303 300 310 318 313 337 L 200 337 C 201 316 210 298 220 283 Z");
        var skSt=g.Save();if(side){g.TranslateTransform(238,286);g.ScaleTransform(0.74f,0.96f);g.TranslateTransform(-238,-286);}
        string hem=side?"M 219 284 C 238 296 260 293 275 282 C 276 300 288 315 305 329 L 285 337 L 253 326 L 228 337 L 207 354 L 163 340 C 185 320 205 299 219 284 Z":"M 221 282 C 241 296 273 296 290 282 C 307 304 331 322 348 341 L 316 356 L 284 336 L 257 327 L 229 337 L 200 355 L 164 340 C 184 322 207 301 221 282 Z";
        Fabric(g,hem,true);
        string edge=side?"M 167 340 L 205 350 L 229 333 L 253 322 L 285 333 L 302 329":"M 168 340 L 199 351 L 230 332 L 257 323 L 285 332 L 316 352 L 344 341";
        if(Theme==0) {
            Shape(g,side?"M 222 294 L 238 302 L 217 331 L 206 350 L 196 339 L 186 348 L 165 339 Z":"M 221 293 L 241 304 L 218 332 L 199 352 L 190 340 L 181 347 L 167 339 Z",Dark,2.5f);
            Line(g,side?"M 262 302 L 285 330":"M 279 301 L 319 344",Dark,8);
            Line(g,side?"M 215 306 L 187 336":"M 214 307 L 185 336",Light,2);
            Line(g,edge,"#F66A70",2);Buckle(g,side?278:303,side?323:328,.5f);
        } else if(Theme==1) {
            for(int i=0;i<(side?4:5);i++){
                int x=178+i*(side?27:36), yy=i==0?336:i==1?333:i==2?321:339;
                Shape(g,"M "+(220+i*12)+" 301 L "+(230+i*12)+" 304 L "+(x+15)+" "+yy+" L "+x+" "+(yy+3)+" Z",i%2==0?Dark:Main,2);
                Rivets(g,x+4,yy-6,2,7,0);
            }
            Line(g,edge,Trim,3);Gear(g,side?267:280,311,.38f);
        } else {
            for(int i=0;i<4;i++){int x=(side?215:219)+i*17;Line(g,"M "+x+" 303 L "+(x+(i-1)*8)+" 324","#D7CCDF",2);}
            Fur(g,edge,9);Paw(g,side?216:229,316,.46f);
            Line(g,side?"M 263 311 L 273 321 M 268 308 L 278 319 M 273 306 L 283 317":"M 280 310 L 291 324 M 285 308 L 297 322 M 290 306 L 302 320","#DA1740",2.5f);
        }
        g.Restore(skSt);Line(g,side?"M 219 289 L 273 289":"M 220 289 C 240 300 274 300 291 289","#29212C",8);
        Buckle(g,side?263:256,side?290:296,.65f);
        if(back)Signature(g,256,309,.45f);
    }
    static void Garter(Graphics g,bool side) {
        Shape(g,side?"M 199 347 L 230 351 L 229 356 L 199 352 Z":"M 212 346 C 224 353 235 355 244 353 L 245 359 C 233 362 220 356 214 353 Z",Theme==2?"#D51A3D":"#28212C",1.3f);
        float x=side?216:229,y=side?352:355;
        if(Theme==2)Bell(g,x,y,.28f);
        else {Buckle(g,x,y,.31f);if(Theme==0)for(int i=0;i<3;i++)Line(g,"M "+((side?202:216)+i*5)+" 350 L "+((side?202:216)+i*5)+" 354",Gold,2);}
    }
    static void Harness(Graphics g,bool side) {
        if(Theme==0) {
            Line(g,side?"M 263 233 L 280 273 L 267 286":"M 223 231 L 249 275 M 289 231 L 263 275","#201B25",8);
            Line(g,side?"M 266 235 L 282 269":"M 225 233 L 247 269 M 287 233 L 266 269","#75616C",1.2f);
        } else if(Theme==1) {
            if(side){Rivets(g,278,239,4,7,8);Line(g,"M 268 271 L 280 284",Trim,3);}
            else {Rivets(g,221,240,4,0,9);Rivets(g,291,240,4,0,9);}
        } else {
            Line(g,side?"M 272 233 L 282 250":"M 228 232 L 235 256 M 283 232 L 277 255","#EF8EAF",7);
            Paw(g,side?278:234,side?241:246,.3f);if(!side)Paw(g,279,246,.3f);
        }
    }
    static void Front(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Fabric(g,"M 224 214 C 234 211 278 211 288 218 C 309 235 310 262 294 280 L 286 291 C 302 303 309 319 313 337 L 200 337 C 200 315 210 299 223 284 C 205 267 202 237 224 214 Z");Skirt(g,false,false);
        Fabric(g,thin?"M 222 229 C 234 225 246 234 254 242 C 267 230 279 226 290 233 L 287 266 C 276 277 266 276 255 270 C 242 277 229 274 222 263 Z":"M 221 229 C 235 222 248 232 254 244 C 266 225 282 225 292 236 C 308 251 302 269 284 275 C 270 278 259 272 254 262 C 247 276 226 279 215 266 C 205 254 210 239 221 229 Z",true);
        Line(g,thin?"M 224 257 C 235 267 246 268 253 262 M 260 263 L 285 257":"M 216 258 C 225 273 244 271 251 258 M 260 259 C 273 274 291 266 296 254",Dark,2.8f);

        Shape(g,"M 239 270 L 253 277 L 272 270 L 269 289 L 243 289 Z",Theme==2?White:Dark,1.8f);
        for(int i=0;i<3;i++){int y=275+i*5;Line(g,"M 246 "+y+" L 265 "+(y+4)+" M 265 "+y+" L 246 "+(y+4),Trim,1.2f);}
        Harness(g,false);Collar(g,false);Signature(g,256,Theme==2?239:254,Theme==1?.92f:.85f);Garter(g,false);
    }
    static void Back(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Fabric(g,"M 224 208 C 240 199 270 200 288 210 C 303 230 301 263 290 283 C 302 298 310 316 313 337 L 200 337 C 201 317 211 295 221 281 C 210 256 211 230 224 208 Z");
        Fabric(g,"M 229 190 L 248 204 L 265 204 L 282 190 C 287 208 300 219 308 236 L 291 258 L 256 270 L 218 257 L 202 237 C 216 219 224 206 229 190 Z",true);
        if(Theme==0){
            Line(g,"M 217 228 L 288 279 M 294 229 L 225 278",Dark,9);
            Line(g,"M 228 203 C 238 230 273 231 284 203",Dark,4);Buckle(g,256,256,.72f);
        } else if(Theme==1){Gear(g,256,247,1);Line(g,"M 255 267 L 255 289",Trim,4);Rivets(g,220,242,6,14,3);}
        else {Fur(g,"M 208 236 L 220 253 L 255 265 L 291 254 L 303 237",12);Paw(g,256,244,.8f);}
        Skirt(g,false,true);Garter(g,false);
    }
    static void Side(Graphics g,bool thin) {
        Fabric(g,"M 221 216 L 265 210 C 276 220 280 229 "+(thin?"287 242 C 292 257 290 275 287 288":"306 237 C 318 252 314 276 291 288")+" C 286 298 282 315 280 337 L 191 337 C 192 317 204 297 219 282 C 224 265 223 240 221 216 Z");Skirt(g,true,false);
        Fabric(g,thin?"M 261 229 C 289 232 296 253 287 272 L 270 280 L 256 261 Z":"M 263 227 C 289 230 312 243 312 256 C 319 273 300 289 274 280 L 258 259 Z",true);
        Line(g,thin?"M 267 263 L 284 259":"M 277 268 C 293 274 307 263 307 255",Dark,2.6f);

        Sleeve(g,false,true);Harness(g,true);Collar(g,true);
        // Center the east signature on the exposed front bust, ahead of silver hair.
        Signature(g,thin?279:291,Theme==2?237:253,thin?.58f:.69f);Garter(g,true);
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
        string apparel=System.IO.Path.Combine(dest,""+Sets[Theme]+@"Suit_"+body+"_"+dir+".png");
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
        // Fail before writing if any required QA input is absent. No body PNG is copied.
        foreach(string body in new[]{"Female","Thin"})foreach(string dir in new[]{"south","north","east"}) {
            string naked=System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png");
            if(!File.Exists(naked))throw new FileNotFoundException("Required coverage reference missing",naked);
            foreach(string layer in new[]{"Miho_Behind_","Miho_Above_"}) {
                string path=System.IO.Path.Combine(root,@"Tools\1.7\Templates\MihoBody",layer+dir+".png");
                if(!File.Exists(path))throw new FileNotFoundException("Required PSD review layer missing",path);
            }
        }
        int failures=0,outputs=0;
        for(Theme=0;Theme<3;Theme++) {
            string dest=System.IO.Path.Combine(root,@"Cont\Textures\Anomaly",Sets[Theme],@"Miho\Apparel");Directory.CreateDirectory(dest);
            foreach(string body in new[]{"Female","Thin"})foreach(string dir in new[]{"south","north","east"}) {
                string name=Sets[Theme]+"Suit_"+body+"_"+dir+".png";
                using(var b=Draw(dir,body=="Thin")) {
                    b.Save(System.IO.Path.Combine(dest,name),ImageFormat.Png);outputs++;Stats(name,b);
                    using(var n=new Bitmap(System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png"))){
                        failures+=Verify(b,n,215,336,"torso/pelvis y215..336");
                        failures+=Verify(b,n,370,445,"boots y370..445");failures+=Window(b,n,dir);
                    }
                    if(body=="Female"&&dir=="south")using(var icon=Icon(b)){
                        icon.Save(System.IO.Path.Combine(dest,"Icon.png"),ImageFormat.Png);outputs++;Stats(Sets[Theme]+" Icon.png",icon);
                    }
                }
            }
        }
        // Eight columns per row: four true layered dolls, three unobstructed apparel
        // crops, and one icon at its exact native 270px size. No flattened doll stand-in.
        using(var sheet=new Bitmap(3000,1770,PixelFormat.Format32bppArgb))using(var g=Graphics.FromImage(sheet))
        using(var title=new Font("Arial",21,FontStyle.Bold))using(var label=new Font("Arial",14))
        using(var brush=new SolidBrush(Col("#F7EEE6"))) {
            g.Clear(Col("#211D29"));g.SmoothingMode=SmoothingMode.AntiAlias;g.InterpolationMode=InterpolationMode.HighQualityBicubic;g.PixelOffsetMode=PixelOffsetMode.HighQuality;
            string[] titles={"LITTLE RED RIDING HOODED MERCENARY / SCARLET WOLF HUNTER","SCHADENFREUDE / CRIMSON-EYED IRON KEYHOLE","PPODAE / SNOWY PUPPY BELL STREETWEAR"};
            string[] labels={"Female S (PSD)","Female N (PSD)","Female E (PSD)","Thin E (PSD)","Standalone S unobstructed","Standalone N unobstructed","Standalone E unobstructed","270px Icon"};
            for(Theme=0;Theme<3;Theme++) {
                int row=Theme*590;string dest=System.IO.Path.Combine(root,@"Cont\Textures\Anomaly",Sets[Theme],@"Miho\Apparel");
                g.DrawString(titles[Theme],title,brush,22,row+14);
                for(int i=0;i<8;i++) {
                    int x=20+i*372,y=row+59;
                    using(var panel=new SolidBrush(Col(i<4?"#C8BFC7":"#ABA4B0")))g.FillRectangle(panel,x,y,356,475);
                    if(i<4)using(var b=Composite(root,workshop,dest,i==3?"Thin":"Female",i==0?"south":i==1?"north":"east")) {
                        g.DrawImage(b,new Rectangle(x+3,y,350,475),new Rectangle(80,20,350,475),GraphicsUnit.Pixel);
                    } else if(i<7)using(var b=new Bitmap(System.IO.Path.Combine(dest,Sets[Theme]+"Suit_Female_"+(i==4?"south":i==5?"north":"east")+".png"))) {
                        g.DrawImage(b,new Rectangle(x+32,y+58,292,359),new Rectangle(146,184,220,270),GraphicsUnit.Pixel);
                    } else using(var b=new Bitmap(System.IO.Path.Combine(dest,"Icon.png")))g.DrawImageUnscaled(b,x+43,y+102);
                    g.DrawString(labels[i],label,brush,x+3,y+488);
                }
            }
            sheet.Save(review,ImageFormat.Png);
        }
        Console.WriteLine("OUTPUTS "+outputs+"/21");Console.WriteLine("REVIEW "+review);Console.WriteLine("VERIFICATION failures="+failures);
        if(outputs!=21||failures>0)throw new Exception("Coverage/window verification failed: "+failures);
    }
}
'@
$review = Join-Path $env:TEMP 'Miho-GroupE-review.png'
[MihoGroupEArt]::Run($Root, $review, $WorkshopBodyRoot)


