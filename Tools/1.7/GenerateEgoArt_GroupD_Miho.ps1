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

public static class MihoGroupDArt {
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
    // Geometry is authored in body coordinates; reference rasters never enter Draw/Icon.
    static int Theme;
    static readonly string[] Sets={"AllAroundHelper","JudgementBird","BigBird"};
    static string Dark { get { return Theme==0?"#333C49":Theme==1?"#12121C":"#121019"; } }
    static string Main { get { return Theme==0?"#DFE7ED":Theme==1?"#232332":"#26202D"; } }
    static string Light { get { return Theme==0?"#FFFFFF":Theme==1?"#535165":"#4A3D4B"; } }
    static string Trim { get { return Theme==0?"#EFC549":"#E8B958"; } }
    const string White="#FAF5EA", Gold="#E9BC60";
    static void Fabric(Graphics g,string path,bool bright=false) {
        using(var p=Path(path))using(var b=new LinearGradientBrush(new Point(188,212),new Point(310,346),Col(Light),Col(Dark))) {
            var blend=new ColorBlend();blend.Positions=new float[]{0,.3f,.7f,1};
            blend.Colors=new Color[]{Col(bright?Light:Main),Col(Main),Col(Main),Col(Dark)};b.InterpolationColors=blend;
            g.FillPath(b,p);using(var pen=new Pen(Ink,4.2f)){pen.LineJoin=LineJoin.Round;g.DrawPath(pen,p);}
        }
    }
    static void Feather(Graphics g,float x,float y,float size,float angle) {
        var st=g.Save();g.TranslateTransform(x,y);g.RotateTransform(angle);g.ScaleTransform(size,size);
        Shape(g,"M 0 -16 C 17 -11 14 4 6 18 L 1 11 L -4 23 L -8 12 L -12 16 C -15 1 -12 -12 0 -16 Z",Main,2);
        Line(g,"M 0 -11 L -3 13 M -1 -2 L 7 -7 M -2 5 L -9 1",Light,1.5f);g.Restore(st);
    }
    static void Eye(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        // Wide-open golden eye, with a warm halo, round iris and dark pupil.
        Oval(g,"#805021",-29,-18,58,36);
        Shape(g,"M -27 0 C -13 -22 13 -22 27 0 C 14 21 -14 21 -27 0 Z","#F4C45D",2.6f);
        Shape(g,"M -22 0 C -11 -14 11 -14 22 0 C 12 14 -12 14 -22 0 Z","#FFF2B3",1);
        Oval(g,"#F7B12B",-11,-13,22,26);Oval(g,"#140A0C",-5,-11,10,23);
        Oval(g,"#FFFFFF",-7,-9,5,6);
        Line(g,"M -24 -4 L -29 -10 M -15 -12 L -18 -18 M 24 -4 L 29 -10 M 15 -12 L 18 -18",Gold,2);
        g.Restore(st);
    }
    static void Scales(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Line(g,"M 0 -23 L 0 22 M -23 -12 L 23 -12 M -11 24 L 11 24","#140A0C",6);
        Line(g,"M 0 -23 L 0 22 M -23 -12 C -10 -17 10 -17 23 -12 M -11 24 L 11 24",Gold,3.5f);
        Shape(g,"M 0 -29 L 5 -23 L 0 -17 L -5 -23 Z","#FFF0AE",1.2f);
        for(int i=-1;i<=1;i+=2){
            int xx=i*19;
            Line(g,"M "+xx+" -12 L "+(xx-10)+" 5 M "+xx+" -12 L "+(xx+10)+" 5",Gold,1.4f);
            Shape(g,"M "+(xx-12)+" 5 L "+(xx+12)+" 5 C "+(xx+8)+" 20 "+(xx-8)+" 20 "+(xx-12)+" 5 Z",Gold,1.5f);
            Line(g,"M "+(xx-7)+" 8 L "+(xx+6)+" 8","#FFF3BA",1.5f);
        }
        Line(g,"M -1 -18 L -1 19","#FFF2BC",1);g.Restore(st);
    }
    static void Scanner(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M -34 -17 L 26 -17 L 34 -8 L 34 10 L 26 18 L -28 18 L -35 10 Z",White,3);
        Shape(g,"M -29 -10 L 28 -10 L 28 3 L -29 3 Z","#252C38",1.6f);
        Line(g,"M -25 -4 L 25 -4","#8A182B",7);
        Line(g,"M -23 -4 L 24 -4","#FF3049",3.8f);
        Line(g,"M -21 -5 L 21 -5","#FFB4A7",1);
        Shape(g,"M -28 8 L 27 8 L 23 15 L -25 15 Z",Trim,1);
        for(int i=0;i<6;i++){int xx=-23+i*9;Line(g,"M "+xx+" 9 L "+(xx-4)+" 14","#171922",3);}
        Oval(g,"#FF193D",27,-1,3,3);g.Restore(st);
    }
    static void Lantern(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Line(g,"M -5 -11 C -7 -24 7 -24 5 -11",Gold,2);
        Shape(g,"M -10 -11 L 10 -11 L 13 -5 L 9 15 L -9 15 L -13 -5 Z","#9A6329",2);
        Shape(g,"M -8 -6 L 8 -6 L 5 10 L -5 10 Z","#FFD46A",1);
        Oval(g,"#FFF7BA",-4,-5,8,13);
        Line(g,"M -10 -8 L 10 -8 M -9 13 L 9 13 M 0 -8 L 0 12",Dark,1.5f);g.Restore(st);
    }
    static void Signature(Graphics g,float x,float y,float size) {
        if(Theme==0)Scanner(g,x,y,size);else if(Theme==1)Scales(g,x,y,size);else Eye(g,x,y,size);
    }
    static void Bandages(Graphics g,string path,float width) {
        Line(g,path,"#140A0C",width+3);Line(g,path,White,width);
        Line(g,path,"#B9B5BA",1);
    }
    static void Sleeve(Graphics g,bool right,bool side) {
        var st=g.Save();if(right){g.TranslateTransform(512,0);g.ScaleTransform(-1,1);}
        if(side){g.TranslateTransform(234,218);g.ScaleTransform(0.62f,0.88f);g.TranslateTransform(-234,-218);}
        Fabric(g,side?"M 236 216 C 214 215 203 233 196 252 C 184 265 166 278 164 293 L 174 320 L 201 337 L 231 316 C 241 290 245 249 236 216 Z":"M 224 216 C 208 213 199 231 193 252 C 178 265 159 279 161 298 L 178 323 L 205 335 L 231 304 C 228 271 236 242 224 216 Z");
        if(Theme==0){
            Shape(g,"M 196 247 L 219 259 L 216 277 L 185 268 Z",Dark,3);
            Line(g,"M 195 254 L 216 265 M 191 260 L 214 271","#74838C",2);
            Fabric(g,"M 190 270 L 220 283 L 232 317 L 204 337 L 176 324 L 154 301 Z",true);
            Shape(g,"M 157 299 L 176 302 L 207 327 L 201 337 L 176 324 Z",Dark,2);
            Line(g,"M 178 286 L 189 283 L 216 315 M 189 294 L 209 315",White,3);
            Line(g,"M 170 307 L 193 325","#FA3549",3);
        } else if(Theme==1){
            Bandages(g,"M 205 237 L 222 249 M 193 259 L 218 274",9);
            Shape(g,"M 184 280 L 219 298 L 226 319 L 216 317 L 213 337 L 201 327 L 194 339 L 182 324 L 167 324 L 155 301 Z",Dark,3);
            Bandages(g,"M 167 299 C 182 310 194 314 212 320",9);
            Shape(g,"M 174 302 L 181 307 L 169 330 L 165 325 L 155 336 L 159 319 Z",White,1.5f);
            Line(g,"M 182 286 L 208 304",Gold,2);
        } else {
            for(int i=0;i<5;i++)Feather(g,203-i*6,249+i*13,.88f,30+i*8);
            for(int i=0;i<5;i++)Feather(g,165+i*11,299+i*5,.72f,-20);
            Line(g,"M 174 306 C 186 314 195 319 209 323","#A7773C",2);
        }
        g.Restore(st);
    }
    static void BootDetail(Graphics g,float x,float y,float slope) {
        var st=g.Save();g.TranslateTransform(x,y);g.RotateTransform(slope);
        if(Theme==0){
            Shape(g,"M -12 -6 L 10 -6 L 13 19 L 8 38 L -9 38 L -14 15 Z",Main,2);
            Line(g,"M -8 -2 L 5 -2 L 7 13 L 3 28",White,2.5f);
            Line(g,"M -11 11 L 11 11",Dark,5);Line(g,"M -6 12 L 5 12","#FF354A",2);
        } else {
            Line(g,"M -11 0 L 11 0 M -9 19 L 9 19",Theme==1?Gold:"#9E6D32",4);
            if(Theme==1){
                Shape(g,"M -5 -5 L 6 -5 L 6 5 L -5 5 Z",Gold,1);
                Shape(g,"M -2 -2 L 3 -2 L 3 2 L -2 2 Z",Dark,0);
                Bandages(g,"M -10 29 L 7 34 M -8 36 L 4 40",4);
            } else Lantern(g,0,20,.67f);
        }
        g.Restore(st);
    }
    static void Boots(Graphics g,string dir) {
        bool side=dir=="east";string boot=Theme==0?Main:Dark;var bSt=g.Save();if(side){g.TranslateTransform(216.5f,396);g.ScaleTransform(0.92f,1.00f);g.TranslateTransform(-218,-396);}
        if(side) {
            Shape(g,"M 237 362 L 270 356 C 268 382 253 399 246 413 L 242 441 C 229 448 211 446 205 436 L 211 408 Z",boot);
            Line(g,"M 251 375 L 231 424",Main,8);BootDetail(g,250,383,28);
            Shape(g,"M 197 359 C 207 371 222 374 244 363 C 243 384 228 399 226 416 C 227 426 240 435 242 443 C 227 450 203 448 196 436 C 190 421 187 402 191 388 Z",boot);
            Line(g,"M 201 380 C 197 406 200 427 216 438",Main,8);
            Line(g,"M 204 383 C 202 402 205 418 211 426",Theme==0?"#FFFFFF":"#786779",1.7f);
            Line(g,"M 198 365 C 213 376 228 372 240 368 M 245 364 L 265 360",Trim,4);BootDetail(g,219,386,-10);
        } else {
            Shape(g,"M 204 357 C 215 369 234 374 250 366 L 260 396 L 260 439 C 251 448 240 446 234 436 C 221 416 211 395 204 357 Z",boot);
            Shape(g,"M 252 365 C 278 373 295 368 305 355 C 307 384 290 412 279 433 C 271 442 263 447 250 445 C 242 438 246 425 251 412 Z",boot);
            Line(g,"M 218 378 C 228 396 235 418 247 435 M 291 375 C 281 400 267 421 261 436",Main,8);
            Line(g,"M 220 379 L 236 414 M 289 379 L 276 406",Theme==0?"#FFFFFF":"#786779",1.6f);
            Line(g,"M 208 365 C 221 376 236 378 249 372 M 255 372 C 275 377 294 370 302 362",Trim,4);
            BootDetail(g,229,385,-21);BootDetail(g,282,383,24);
        }
        Line(g,side?"M 199 437 C 210 448 230 447 239 443":"M 237 440 L 255 442 M 253 442 L 274 436",Trim,2.4f);g.Restore(bSt);
    }
    static void Collar(Graphics g,bool side) {
        Fabric(g,side?"M 227 219 L 235 190 L 251 205 L 270 211 L 287 232 L 255 236 Z":"M 220 224 L 230 190 L 248 209 L 264 209 L 282 190 L 293 224 L 276 238 L 237 238 Z",true);
        if(Theme==0){
            Line(g,side?"M 239 200 L 250 220 L 277 230":"M 232 201 L 241 223 L 255 230 L 273 221 L 279 201",White,4);
            Line(g,side?"M 249 213 L 268 224":"M 243 216 L 267 216","#FF334C",3);
        } else if(Theme==1){
            Bandages(g,side?"M 239 206 L 273 225 M 237 214 L 268 234":"M 234 205 L 277 222 M 235 215 L 276 206 M 234 224 L 277 214",7);
            Shape(g,side?"M 259 222 L 266 228 L 252 250 L 240 250 L 239 256 L 231 248 Z":"M 244 222 L 253 226 L 230 246 L 213 240 L 213 249 L 202 241 Z",White,1.5f);
        } else {
            for(int i=0;i<6;i++)Feather(g,(side?234:227)+i*9,(side?209:210)+Math.Abs(i-2)*3,.65f,i*12-30);
            Lantern(g,side?273:256,226,.64f);
        }
    }
    static void Skirt(Graphics g,bool side,bool back) {
        // Opaque fitted pelvis with a split outer coat. Central thigh opening stays clear.
        Fabric(g,side?"M 216 283 L 288 282 C 286 298 283 318 280 337 L 191 337 C 192 318 204 298 216 283 Z":"M 220 283 C 242 294 273 293 290 282 C 303 300 310 318 313 337 L 200 337 C 201 316 210 298 220 283 Z");
        var skSt=g.Save();if(side){g.TranslateTransform(238,286);g.ScaleTransform(0.74f,0.96f);g.TranslateTransform(-238,-286);}
        Fabric(g,side?"M 219 284 C 238 296 260 293 275 282 C 276 300 288 315 305 329 L 285 337 L 253 326 L 228 337 L 207 354 L 163 340 C 185 320 205 299 219 284 Z":"M 221 282 C 241 296 273 296 290 282 C 307 304 331 322 348 341 L 316 356 L 284 336 L 257 327 L 229 337 L 200 355 L 164 340 C 184 322 207 301 221 282 Z",true);
        if(Theme==0){
            Shape(g,side?"M 219 297 L 242 303 L 221 331 L 203 343 L 178 336 Z":"M 221 297 L 244 303 L 224 329 L 200 345 L 178 336 Z",White,2.5f);
            Shape(g,side?"M 262 299 L 273 297 L 295 327 L 284 331 Z":"M 270 303 L 287 297 L 332 338 L 317 347 L 288 325 Z",White,2.5f);
            Line(g,side?"M 211 314 L 197 330 M 275 310 L 285 325":"M 213 314 L 197 330 M 293 315 L 313 336",Dark,4);
            Line(g,side?"M 201 330 L 207 324 M 282 321 L 287 325":"M 201 330 L 207 324 M 306 329 L 312 335","#FF3549",3);
            Line(g,side?"M 171 339 L 202 348 M 276 327 L 293 331":"M 172 339 L 200 350 M 315 350 L 340 341",Trim,5);
        } else if(Theme==1) {
            Line(g,side?"M 221 301 L 190 337 L 204 345 L 231 326 M 271 303 L 291 326":"M 222 301 L 188 337 L 201 346 L 234 325 M 282 301 L 331 338 L 317 348 L 283 327",Gold,3);
            Bandages(g,side?"M 220 308 L 193 336 M 267 306 L 282 326":"M 220 308 L 192 338 M 291 309 L 321 339",7);
            Shape(g,"M 209 318 L 216 321 L 198 350 L 192 345 L 184 351 L 190 333 Z",White,1.5f);
        } else {
            for(int i=0;i<7;i++)Feather(g,(side?178:177)+i*(side?18:26),i<2?333:i>4?334:317,.68f,(i-3)*10);
            Eye(g,side?253:256,305,.46f);
        }
        g.Restore(skSt);Line(g,side?"M 219 289 L 273 289":"M 220 289 C 240 300 274 300 291 289",Dark,8);
        if(Theme==0)Scanner(g,side?260:256,293,.32f);
        else if(Theme==1)Scales(g,side?260:256,300,.35f);
        if(back)Signature(g,256,309,.33f);
    }
    static void Garter(Graphics g,bool side) {
        Shape(g,side?"M 199 347 L 230 351 L 229 356 L 199 352 Z":"M 212 346 C 224 353 235 355 244 353 L 245 359 C 233 362 220 356 214 353 Z",Theme==1?White:Dark,1.3f);
        if(Theme==0)Line(g,side?"M 202 350 L 226 354":"M 217 350 L 241 357","#FF2E4E",2);
        else if(Theme==1)Scales(g,side?215:229,side?352:355,.19f);
        else Eye(g,side?215:229,side?352:355,.22f);
    }
    static void Front(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Fabric(g,"M 224 214 C 234 211 278 211 288 218 C 309 235 310 262 294 280 L 286 291 C 302 303 309 319 313 337 L 200 337 C 200 315 210 299 223 284 C 205 267 202 237 224 214 Z");Skirt(g,false,false);
        Fabric(g,thin?"M 222 229 C 234 225 246 234 254 242 C 267 230 279 226 290 233 L 287 266 C 276 277 266 276 255 270 C 242 277 229 274 222 263 Z":"M 221 229 C 235 222 248 232 254 244 C 266 225 282 225 292 236 C 308 251 302 269 284 275 C 270 278 259 272 254 262 C 247 276 226 279 215 266 C 205 254 210 239 221 229 Z",true);
        Line(g,thin?"M 224 257 C 235 267 246 268 253 262 M 260 263 L 285 257":"M 216 258 C 225 273 244 271 251 258 M 260 259 C 273 274 291 266 296 254",Dark,2.8f);
        for(int i=0;i<3;i++){int y=270+i*6;Line(g,"M 240 "+y+" L 269 "+(y+5)+" M 270 "+y+" L 242 "+(y+5),Theme==0?Dark:Gold,1.4f);}
        if(Theme==0)Line(g,"M 221 239 C 227 234 235 235 241 239 M 272 237 C 282 234 289 239 293 245",White,2.7f);
        Collar(g,false);Signature(g,256,Theme==1?253:250,Theme==0?.92f:Theme==1?.82f:.85f);
        if(Theme==2){Eye(g,228,275,.34f);Eye(g,283,275,.34f);Eye(g,256,283,.42f);}
        Garter(g,false);
    }
    static void Back(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Fabric(g,"M 224 208 C 240 199 270 200 288 210 C 303 230 301 263 290 283 C 302 298 310 316 313 337 L 200 337 C 201 317 211 295 221 281 C 210 256 211 230 224 208 Z");
        Fabric(g,"M 229 190 L 248 204 L 265 204 L 282 190 C 287 208 300 219 308 236 L 291 258 L 256 270 L 218 257 L 202 237 C 216 219 224 206 229 190 Z",true);
        Line(g,"M 207 238 L 220 253 L 255 265 L 290 254 L 305 238",Theme==0?Dark:Gold,4);
        Line(g,"M 255 209 L 255 284",Light,thin?3:5);
        if(Theme==1){Bandages(g,"M 232 204 L 278 215 M 234 215 L 275 204",7);Scales(g,256,242,.75f);}
        else if(Theme==0){Scanner(g,256,240,.85f);Line(g,"M 227 272 L 283 272","#FF3549",3);}
        else {for(int i=0;i<5;i++)Feather(g,220+i*18,222+Math.Abs(i-2)*4,.8f,(i-2)*15);Eye(g,256,246,.78f);}
        Skirt(g,false,true);Garter(g,false);
    }
    static void Side(Graphics g,bool thin) {
        Fabric(g,"M 221 216 L 265 210 C 276 220 280 229 "+(thin?"287 242 C 292 257 290 275 287 288":"306 237 C 318 252 314 276 291 288")+" C 286 298 282 315 280 337 L 191 337 C 192 317 204 297 219 282 C 224 265 223 240 221 216 Z");Skirt(g,true,false);
        Fabric(g,thin?"M 261 229 C 289 232 296 253 287 272 L 270 280 L 256 261 Z":"M 263 227 C 289 230 312 243 312 256 C 319 273 300 289 274 280 L 258 259 Z",true);
        Line(g,thin?"M 267 263 L 284 259":"M 277 268 C 293 274 307 263 307 255",Dark,2.6f);
        Line(g,"M 267 275 L 280 282 M 266 281 L 276 286",Trim,2);
        Sleeve(g,false,true);Collar(g,true);
        // Forward bust stays visible in the real PSD silver-hair stack.
        Signature(g,thin?276:290,253,thin?.48f:.61f);
        if(Theme==2)Eye(g,271,281,.35f);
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
            string[] titles={"ALL AROUND HELPER / CERAMIC MECHA MAID","JUDGEMENT BIRD / ALEPH EXECUTIONER PALADIN","BIG BIRD / WAW GOLDEN-EYED NIGHT WATCH"};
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
$review = Join-Path $env:TEMP 'Miho-GroupD-review.png'
[MihoGroupDArt]::Run($Root, $review, $WorkshopBodyRoot)
