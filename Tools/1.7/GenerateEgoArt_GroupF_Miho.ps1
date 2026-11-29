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

public static class MihoGroupFArt {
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
    static readonly string[] Sets={"WarmHeartedWoodsman","FragmentOfTheUniverse","ScarecrowSearchingForWisdom"};
    static string Dark { get { return Theme==0?"#29352F":Theme==1?"#201439":"#321C1C"; } }
    static string Main { get { return Theme==0?"#687D74":Theme==1?"#673DA0":"#9F303A"; } }
    static string Light { get { return Theme==0?"#B9C6B5":Theme==1?"#B68CED":"#E36D60"; } }
    static string Trim { get { return Theme==0?"#D33749":Theme==1?"#96FAFF":"#E6BA66"; } }
    const string White="#F7F0E6", Gold="#E9BC60";
    static void Fabric(Graphics g,string path,bool bright=false) {
        using(var p=Path(path))using(var b=new LinearGradientBrush(new Point(188,212),new Point(310,346),Col(Light),Col(Dark))) {
            var blend=new ColorBlend();blend.Positions=new float[]{0,.3f,.7f,1};
            blend.Colors=new Color[]{Col(bright?Light:Main),Col(Main),Col(Main),Col(Dark)};b.InterpolationColors=blend;
            g.FillPath(b,p);using(var pen=new Pen(Ink,4.2f)){pen.LineJoin=LineJoin.Round;g.DrawPath(pen,p);}
        }
    }
    // All material marks and ornaments are procedural and clipped to authored geometry.
    static void Material(Graphics g,string path) {
        var st=g.Save();using(var p=Path(path))g.SetClip(p,CombineMode.Intersect);
        if(Theme==0) {
            for(int y=204;y<358;y+=18)for(int x=160;x<360;x+=26) {
                Line(g,"M "+x+" "+y+" L "+(x+9)+" "+(y-3),"#40594D",1.2f);
                Oval(g,"#C0C9BB",x+2,y+6,2,2);
            }
        } else if(Theme==1) {
            for(int i=0;i<46;i++) {
                int x=156+(i*47)%202,y=205+(i*31)%145;
                Oval(g,i%3==0?"#F1B7FF":"#BCDDFF",x,y,i%4==0?2:1.2f,i%4==0?2:1.2f);
                if(i%9==0)Line(g,"M "+(x-3)+" "+y+" L "+(x+3)+" "+y+" M "+x+" "+(y-3)+" L "+x+" "+(y+3),"#B5F7FF",.7f);
            }
        } else {
            for(int x=146;x<365;x+=16)Line(g,"M "+x+" 208 L "+(x-12)+" 360","#351F29",6);
            for(int y=213;y<362;y+=17)Line(g,"M 145 "+y+" L 365 "+y,"#321B22",5);
            for(int x=150;x<365;x+=16)Line(g,"M "+x+" 208 L "+(x-12)+" 360","#E89A76",.7f);
            for(int y=217;y<362;y+=17)Line(g,"M 145 "+y+" L 365 "+y,"#DB8463",.7f);
        }g.Restore(st);
    }
    static void Rivet(Graphics g,float x,float y) {
        Oval(g,"#140A0C",x-2.7f,y-2.7f,5.4f,5.4f);Oval(g,"#ADB7A2",x-1.6f,y-1.6f,3.2f,3.2f);Oval(g,"#F3F1CE",x-1,y-1.3f,1,1);
    }
    static void Moss(Graphics g,string path) {
        Line(g,path,"#173C2A",4);Line(g,path,"#57A553",1.6f);
    }
    static void Straw(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Line(g,"M 0 10 L 0 -13 M 0 6 L -5 1 M 0 2 L 5 -4 M 0 -3 L -4 -8 M 0 -7 L 4 -12","#E8BC68",1.5f);g.Restore(st);
    }
    static void Crystal(Graphics g,float x,float y,float size,bool pink) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M 0 -23 L 12 -8 L 10 13 L 0 23 L -10 11 L -12 -8 Z",pink?"#E884F8":"#ACFAFF",2);
        Shape(g,"M 0 -23 L 1 -5 L -10 11 L -12 -8 Z",pink?"#FFCEF5":"#EDFFFF",.6f);
        Shape(g,"M 1 -5 L 12 -8 L 10 13 L 0 23 Z",pink?"#9B31AE":"#4481BF",.7f);
        Line(g,"M 0 -19 L 1 -5 L 0 18 M 1 -5 L 10 11",pink?"#FFEDFF":"#FFFFFF",1);g.Restore(st);
    }
    static void Heart(Graphics g,float x,float y,float size,bool patch) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        string h="M 0 -10 C -20 -29 -34 -7 -23 8 L 0 29 L 23 8 C 34 -7 20 -29 0 -10 Z";
        Shape(g,h,patch?"#C49D70":"#5E101F",3);
        if(patch) {
            Line(g,"M -20 -8 L -14 -14 M -9 -14 L -6 -6 M 6 -6 L 10 -14 M 17 -13 L 22 -7 M -22 5 L -15 4 M -16 14 L -9 11 M -7 22 L -2 16 M 6 21 L 1 16 M 15 14 L 9 10 M 23 4 L 16 3","#F8DB9E",2);
            Line(g,"M -3 -5 L 4 2 L -3 8 L 4 15","#5F3431",1.5f);
        } else {
            Shape(g,"M 0 -6 C -15 -23 -27 -7 -18 6 L 0 22 L 18 6 C 27 -7 15 -23 0 -6 Z","#F03150",1.5f);
            Line(g,"M -16 0 L -10 0 L -5 -8 L 1 9 L 6 -3 L 11 1 L 17 1","#FFDEBB",2.3f);
            Line(g,"M -18 -7 C -16 -13 -9 -15 -5 -10","#FFB4BA",2);
        }g.Restore(st);
    }
    static void Signature(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        if(Theme==0) {
            Shape(g,"M -30 -22 L -16 -30 L 16 -30 L 30 -22 L 31 16 L 15 34 L -15 34 L -31 16 Z","#82938A",3);
            Shape(g,"M -24 -17 L -13 -24 L 14 -24 L 24 -16 L 24 13 L 12 28 L -12 28 L -24 13 Z","#190C14",2);
            Heart(g,0,-1,.82f,false);
            foreach(int xx in new[]{-27,27})foreach(int yy in new[]{-19,15})Rivet(g,xx,yy);
            Line(g,"M -32 -7 L -21 -3 M 32 -7 L 21 -3 M -21 25 L -29 31 M 21 25 L 29 31","#B9C2AE",2);
        } else if(Theme==1) {
            Shape(g,"M -25 8 L -34 -2 L -22 -8 L -20 -25 L -6 -13 L 9 -31 L 17 -9 L 33 -13 L 25 10 L 8 24 L -13 25 Z","#402663",2);
            Crystal(g,-17,0,.7f,false);Crystal(g,18,1,.75f,true);Crystal(g,0,-5,1.05f,false);Crystal(g,-4,22,.4f,true);
            Line(g,"M -31 16 L -25 16 M -28 13 L -28 19 M 28 -24 L 36 -24 M 32 -28 L 32 -20","#EFFFFF",1.4f);
        } else {
            Straw(g,-27,1,1.3f);Straw(g,27,1,1.3f);Heart(g,0,0,.88f,true);
            Shape(g,"M -26 23 L -2 18 L -4 25 L -23 31 Z","#422825",1.2f);Shape(g,"M 26 23 L 2 18 L 4 25 L 23 31 Z","#422825",1.2f);
        }g.Restore(st);
    }
    static void Sleeve(Graphics g,bool right,bool side) {
        var st=g.Save();if(right){g.TranslateTransform(512,0);g.ScaleTransform(-1,1);}
        if(side){g.TranslateTransform(234,218);g.ScaleTransform(0.62f,0.88f);g.TranslateTransform(-234,-218);}
        string shell=side?"M 236 216 C 214 215 203 233 196 252 C 184 265 166 278 164 293 L 174 320 L 201 337 L 231 316 C 241 290 245 249 236 216 Z":"M 224 216 C 208 213 199 231 193 252 C 178 265 159 279 161 298 L 178 323 L 205 335 L 231 304 C 228 271 236 242 224 216 Z";
        Fabric(g,shell);Material(g,shell);
        if(Theme==0) {
            Fabric(g,"M 211 242 L 229 263 L 218 285 L 227 307 L 205 335 L 176 321 L 155 299 L 180 278 Z",true);
            Line(g,"M 180 280 L 215 286 M 166 298 L 206 314","#36423D",3);
            Moss(g,"M 202 252 C 183 277 213 291 184 310");
            foreach(int y in new[]{270,291,313})Rivet(g,207,y);
            Shape(g,"M 158 296 L 174 300 L 202 321 L 210 318 L 204 337 L 177 324 L 158 309 Z",Dark,3);
        } else if(Theme==1) {
            Fabric(g,"M 205 245 C 214 266 227 276 228 299 L 218 326 L 202 342 L 196 322 L 175 333 L 181 314 L 155 305 C 170 288 178 259 205 245 Z",true);
            Material(g,"M 205 245 L 228 299 L 202 342 L 196 322 L 175 333 L 181 314 L 155 305 Z");
            Line(g,"M 161 303 L 182 309 L 179 324 L 198 315 L 204 331 L 219 320",Trim,2);
            Crystal(g,190,303,.34f,true);Crystal(g,214,317,.35f,false);
        } else {
            string puff="M 205 220 C 187 226 184 246 197 259 C 208 270 225 267 228 253 C 232 233 224 218 205 220 Z";
            Shape(g,puff,Main,3);Material(g,puff);
            Shape(g,"M 198 256 C 205 273 219 282 226 301 L 205 336 C 184 331 164 317 157 302 Z","#A8865C",3);
            for(int i=0;i<6;i++)Line(g,"M "+(168+i*8)+" "+(294+i*3)+" L "+(177+i*7)+" "+(307+i*3),"#D4B686",1);
            Line(g,"M 160 301 C 174 316 190 326 208 330",Dark,6);Straw(g,190,307,.8f);
        }g.Restore(st);
    }
    static void BootDetail(Graphics g,float x,float y,float slope) {
        var st=g.Save();g.TranslateTransform(x,y);g.RotateTransform(slope);
        if(Theme==0) {
            Line(g,"M -11 0 L 11 0 M -9 17 L 9 17",Trim,4);
            Shape(g,"M -5 -4 L 5 -4 L 5 4 L -5 4 Z","#9DAB9B",1.3f);Shape(g,"M -2 -2 L 2 -2 L 2 2 L -2 2 Z",Dark,.7f);
            Rivet(g,-8,27);Rivet(g,7,27);Line(g,"M -8 35 L 7 35","#8D9D8B",2);
        } else if(Theme==1) {
            Line(g,"M -11 0 L 11 0 M -9 18 L 9 18","#9549C2",4);Crystal(g,0,0,.3f,false);Crystal(g,0,20,.26f,true);Line(g,"M -6 32 L 0 39 L 6 32",Trim,1.4f);
        } else {
            for(int i=0;i<6;i++){int yy=i*6;Line(g,"M -5 "+yy+" L 5 "+(yy+5)+" M 5 "+yy+" L -5 "+(yy+5),Trim,1.4f);Oval(g,"#BD965C",-8,yy,2,2);Oval(g,"#BD965C",6,yy,2,2);}
            Line(g,"M -12 -5 L 12 -5","#9C6242",4);
        }g.Restore(st);
    }
    static void Boots(Graphics g,string dir) {
        bool side=dir=="east";string boot=Theme==0?"#30383B":Theme==1?"#211735":"#35251F";var bSt=g.Save();if(side){g.TranslateTransform(216.5f,396);g.ScaleTransform(0.92f,1.00f);g.TranslateTransform(-218,-396);}
        if(side) {
            Shape(g,"M 237 362 L 270 356 C 268 382 253 399 246 413 L 242 441 C 229 448 211 446 205 436 L 211 408 Z",boot);
            Line(g,"M 251 375 L 231 424",Main,8);BootDetail(g,250,383,28);
            Shape(g,"M 197 359 C 207 371 222 374 244 363 C 243 384 228 399 226 416 C 227 426 240 435 242 443 C 227 450 203 448 196 436 C 190 421 187 402 191 388 Z",boot);
            Line(g,"M 201 380 C 197 406 200 427 216 438",Main,8);
            Line(g,"M 204 383 C 202 402 205 418 211 426",Theme==1?"#C2C4FF":Theme==0?"#A6B8B3":"#A47B56",1.7f);
            Line(g,"M 198 365 C 213 376 228 372 240 368 M 245 364 L 265 360",Trim,4);BootDetail(g,219,386,-10);
        } else {
            Shape(g,"M 204 357 C 215 369 234 374 250 366 L 260 396 L 260 439 C 251 448 240 446 234 436 C 221 416 211 395 204 357 Z",boot);
            Shape(g,"M 252 365 C 278 373 295 368 305 355 C 307 384 290 412 279 433 C 271 442 263 447 250 445 C 242 438 246 425 251 412 Z",boot);
            Line(g,"M 218 378 C 228 396 235 418 247 435 M 291 375 C 281 400 267 421 261 436",Main,8);
            Line(g,"M 220 379 L 236 414 M 289 379 L 276 406",Theme==1?"#C2C4FF":Theme==0?"#A6B8B3":"#A47B56",1.6f);
            Line(g,"M 208 365 C 221 376 236 378 249 372 M 255 372 C 275 377 294 370 302 362",Trim,4);
            BootDetail(g,229,385,-21);BootDetail(g,282,383,24);
        }
        Line(g,side?"M 199 437 C 210 448 230 447 239 443":"M 237 440 L 255 442 M 253 442 L 274 436",Theme==1?Main:Trim,2.4f);g.Restore(bSt);
    }
    static void Collar(Graphics g,bool side) {
        string p=side?"M 227 219 L 235 190 L 251 205 L 270 211 L 287 232 L 255 236 Z":"M 220 224 L 230 190 L 248 209 L 264 209 L 282 190 L 293 224 L 276 238 L 237 238 Z";
        Fabric(g,p,true);
        Line(g,side?"M 238 199 L 247 217 L 276 231":"M 233 201 L 245 220 L 255 226 L 267 220 L 279 201",Theme==0?"#BBC3B0":Trim,2.2f);
        if(Theme==0) {Rivet(g,side?242:235,211);Rivet(g,side?273:278,219);}
        if(Theme==1)Crystal(g,side?270:256,222,.4f,true);
        if(Theme==2){Straw(g,side?246:239,217,.65f);if(!side)Straw(g,274,217,.65f);}
    }
    static void Skirt(Graphics g,bool side,bool back) {
        Fabric(g,side?"M 216 283 L 288 282 C 286 298 283 318 280 337 L 191 337 C 192 318 204 298 216 283 Z":"M 220 283 C 242 294 273 293 290 282 C 303 300 310 318 313 337 L 200 337 C 201 316 210 298 220 283 Z");
        var skSt=g.Save();if(side){g.TranslateTransform(238,286);g.ScaleTransform(0.74f,0.96f);g.TranslateTransform(-238,-286);}
        string hem=side?"M 219 284 C 238 296 260 293 275 282 C 276 300 288 315 305 329 L 285 337 L 253 326 L 228 337 L 207 354 L 163 340 C 185 320 205 299 219 284 Z":"M 221 282 C 241 296 273 296 290 282 C 307 304 331 322 348 341 L 316 356 L 284 336 L 257 327 L 229 337 L 200 355 L 164 340 C 184 322 207 301 221 282 Z";
        Fabric(g,hem,true);Material(g,hem);
        var st=g.Save();using(var p=Path(hem))g.SetClip(p,CombineMode.Intersect);
        if(Theme==0) {
            for(int i=0;i<6;i++) {
                int x=173+i*31;
                Shape(g,"M "+(221+i*11)+" 299 L "+(232+i*11)+" 303 L "+(x+20)+" 344 L "+x+" 341 Z",i%2==0?"#89978B":"#52665D",2);Rivet(g,x+12,335);
            }
            Moss(g,"M 226 298 C 201 314 225 330 181 339 M 278 303 C 296 311 292 328 329 339");
            for(int i=0;i<7;i++){int x=184+i*23;Line(g,"M "+x+" 337 L "+(x+7)+" 330 M "+x+" 337 L "+(x+8)+" 340","#71AE55",2);}
        } else if(Theme==1) {
            for(int i=0;i<7;i++) {
                int x=177+i*25;
                Shape(g,"M "+(220+i*10)+" 300 L "+(231+i*9)+" 304 L "+(x+18)+" 346 L "+x+" 339 Z",i%2==0?"#39255D":"#8454BA",2);Crystal(g,x+9,330,.4f,i%2==0);
            }
        } else {
            for(int i=0;i<8;i++) {int x=173+i*23;Line(g,"M "+(220+i*10)+" 302 L "+x+" 350",Dark,2.8f);Line(g,"M "+(223+i*10)+" 305 L "+(x+4)+" 346",Light,1);}
            Line(g,"M 165 338 L 199 350 L 229 332 L 256 324 L 284 332 L 316 351 L 345 340","#D3A957",7);
            for(int i=0;i<30;i++){int x=165+i*6;Straw(g,x,337+(i%3)*3,.45f);}
        }g.Restore(st);
        g.Restore(skSt);Line(g,side?"M 219 289 L 273 289":"M 220 289 C 240 300 274 300 291 289","#382A26",8);
        Shape(g,side?"M 258 287 L 271 287 L 271 295 L 258 295 Z":"M 248 291 L 264 291 L 264 300 L 248 300 Z",Theme==1?Trim:Gold,1.4f);
        if(back)Signature(g,256,311,.39f);
    }
    static void Garter(Graphics g,bool side) {
        Shape(g,side?"M 199 347 L 230 351 L 229 356 L 199 352 Z":"M 212 346 C 224 353 235 355 244 353 L 245 359 C 233 362 220 356 214 353 Z",Theme==1?"#41245F":"#50372A",1.3f);
        float x=side?216:229,y=side?352:355;
        if(Theme==0) {Line(g,side?"M 200 350 L 228 354":"M 216 350 C 228 356 237 358 242 356","#A8B2A0",1.2f);Rivet(g,x,y);}
        else if(Theme==1) {
            var st=g.Save();g.TranslateTransform(x,y);Shape(g,"M 0 -5 L 2 -1 L 6 0 L 2 2 L 0 6 L -2 2 L -6 0 L -2 -1 Z",Trim,1);g.Restore(st);
        } else {
            Line(g,side?"M 200 349 L 228 353":"M 216 350 C 228 356 237 358 242 356",Trim,1);
            for(int i=0;i<5;i++){int xx=(side?201:216)+i*5,yy=(side?348:348)+i*(side?1:2);Line(g,"M "+xx+" "+yy+" L "+(xx-1)+" "+(yy+4),"#C9AB79",1);}
        }
    }
    static void Straps(Graphics g,bool side) {
        if(Theme==1) {
            Line(g,side?"M 253 230 L 267 279 M 277 240 L 279 279":"M 227 233 L 239 279 M 285 233 L 273 279",Trim,2);return;
        }
        Line(g,side?"M 249 224 L 258 273 M 275 234 L 283 276":"M 228 222 L 235 273 M 283 222 L 277 273","#392A23",8);
        Line(g,side?"M 247 228 L 255 268":"M 226 226 L 233 267 M 281 226 L 275 267","#A87C4C",1.2f);
        foreach(int x in side?new[]{254,280}:new[]{232,279}) {
            Shape(g,"M "+(x-4)+" 234 L "+(x+4)+" 234 L "+(x+4)+" 242 L "+(x-4)+" 242 Z",Theme==0?"#AAB5A7":Gold,1);
            Shape(g,"M "+(x-2)+" 236 L "+(x+2)+" 236 L "+(x+2)+" 240 L "+(x-2)+" 240 Z",Dark,.5f);
        }
    }
    static void Front(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Fabric(g,"M 224 214 C 234 211 278 211 288 218 C 309 235 310 262 294 280 L 286 291 C 302 303 309 319 313 337 L 200 337 C 200 315 210 299 223 284 C 205 267 202 237 224 214 Z");Skirt(g,false,false);
        string bust=thin?"M 222 229 C 234 225 246 234 254 242 C 267 230 279 226 290 233 L 287 266 C 276 277 266 276 255 270 C 242 277 229 274 222 263 Z":"M 221 229 C 235 222 248 232 254 244 C 266 225 282 225 292 236 C 308 251 302 269 284 275 C 270 278 259 272 254 262 C 247 276 226 279 215 266 C 205 254 210 239 221 229 Z";
        Fabric(g,bust,true);Material(g,bust);
        Line(g,thin?"M 224 257 C 235 267 246 268 253 262 M 260 263 L 285 257":"M 216 258 C 225 273 244 271 251 258 M 260 259 C 273 274 291 266 296 254",Dark,2.8f);
        Line(g,"M 237 274 L 242 287 M 275 274 L 270 287",Theme==1?Trim:Light,2);
        Straps(g,false);Collar(g,false);Signature(g,256,254,Theme==0?.83f:.85f);Garter(g,false);
    }
    static void Back(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        string p="M 224 208 C 240 199 270 200 288 210 C 303 230 301 263 290 283 C 302 298 310 316 313 337 L 200 337 C 201 317 211 295 221 281 C 210 256 211 230 224 208 Z";
        Fabric(g,p);Material(g,p);Collar(g,false);
        if(Theme==0) {
            Shape(g,"M 228 226 L 253 237 L 283 226 L 291 258 L 256 279 L 220 258 Z","#7B8C7F",3);
            Line(g,"M 255 239 L 255 270 M 226 253 L 283 253","#354D43",3);
            foreach(int x in new[]{227,283}){Rivet(g,x,238);Rivet(g,x,255);}Moss(g,"M 255 268 C 236 258 249 242 232 233");
        } else if(Theme==1) {
            Shape(g,"M 225 224 L 255 241 L 285 224 L 277 257 L 256 282 L 233 258 Z","#352051",3);
            Crystal(g,255,251,.8f,false);Crystal(g,233,244,.45f,true);Crystal(g,278,244,.45f,true);
        } else {
            Line(g,"M 228 225 L 277 281 M 282 225 L 235 281","#392A23",8);
            Line(g,"M 230 226 L 278 281 M 280 226 L 234 281","#BC8B52",1);Straw(g,254,255,1.25f);
        }
        Line(g,"M 255 270 L 255 284",Main,thin?2:4);Skirt(g,false,true);Garter(g,false);
    }
    static void Side(Graphics g,bool thin) {
        Fabric(g,"M 221 216 L 265 210 C 276 220 280 229 "+(thin?"287 242 C 292 257 290 275 287 288":"306 237 C 318 252 314 276 291 288")+" C 286 298 282 315 280 337 L 191 337 C 192 317 204 297 219 282 C 224 265 223 240 221 216 Z");Skirt(g,true,false);
        string bust=thin?"M 261 229 C 289 232 296 252 288 269 L 277 278 L 254 267 L 250 244 Z":"M 264 228 C 286 227 310 238 315 253 C 320 271 303 283 286 280 L 260 267 L 252 246 Z";
        Fabric(g,bust,true);Material(g,bust);
        Line(g,thin?"M 270 267 L 285 265":"M 280 272 C 293 278 306 272 311 263",Dark,2.6f);
        Sleeve(g,false,true);Straps(g,true);Collar(g,true);
        // Forward bust placement survives the true PSD silver hair overlay.
        Signature(g,thin?278:291,254,thin?.49f:.61f);Garter(g,true);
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
            string[] titles={"WARM HEARTED WOODSMAN / MOSS IRON HEART KNIGHT","FRAGMENT OF THE UNIVERSE / COSMIC CRYSTAL ARISTOCRAT","SCARECROW SEARCHING FOR WISDOM / CRIMSON HARVEST WITCH"};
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
$review = Join-Path $env:TEMP 'Miho-GroupF-review.png'
[MihoGroupFArt]::Run($Root, $review, $WorkshopBodyRoot)
