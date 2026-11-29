param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path, [string]$WorkshopBodyRoot = '')
$ErrorActionPreference = 'Stop'
# Original procedural C# GDI+ at 3x. Workshop rasters are read only for mandatory QA.
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Collections.Generic;
using System.Globalization;
using System.Text.RegularExpressions;

public static class MihoGroupCArt {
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
    // Original vector geometry only; no reference image participates in rendering.
    static int Theme;
    static readonly string[] Sets={"DerFreischutz","FuneralOfDeadButterflies","SnowQueen"};
    static string Dark {get{return Theme==0?"#11172F":Theme==1?"#080A12":"#86AFCB";}}
    static string Main {get{return Theme==0?"#293968":Theme==1?"#242530":"#DBEFF9";}}
    static string Light {get{return Theme==0?"#6177AA":Theme==1?"#555766":"#FFFFFF";}}
    static string Trim {get{return Theme==0?"#DEBA68":Theme==1?"#DAE5EF":"#ACCEE5";}}
    static string Glow {get{return Theme==1?"#FFFFFF":"#6DEFFF";}}
    static string Boot {get{return Theme==2?"#F0F9FF":Dark;}}
    static void Fabric(Graphics g,string path,bool bright=false) {
        using(var p=Path(path))using(var b=new LinearGradientBrush(new Point(188,212),new Point(310,346),Col(Light),Col(Dark))) {
            var mix=new ColorBlend();mix.Positions=new float[]{0,.3f,.72f,1};
            mix.Colors=new Color[]{Col(bright?Light:Main),Col(Main),Col(Main),Col(Dark)};b.InterpolationColors=mix;
            g.FillPath(b,p);using(var pen=new Pen(Ink,4.2f)){pen.LineJoin=LineJoin.Round;g.DrawPath(pen,p);}
        }
    }
    static void Lace(Graphics g,float x,float y,int count,float dx,float dy=0) {
        for(int i=0;i<count;i++){float xx=x+i*dx,yy=y+i*dy;Oval(g,"#F9FDFF",xx-3,yy-3,6,6);Oval(g,Dark,xx-1,yy-1,2,2);}
    }
    static void Spark(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Line(g,"M -5 0 L 5 0 M 0 -7 L 0 7","#FFFFFF",1.5f);g.Restore(st);
    }
    static void Butterfly(Graphics g,float x,float y,float size,float angle=0) {
        var st=g.Save();g.TranslateTransform(x,y);g.RotateTransform(angle);g.ScaleTransform(size,size);
        for(int i=0;i<2;i++){
            var mirror=g.Save();if(i==1)g.ScaleTransform(-1,1);
            Shape(g,"M -1 0 C -7 -20 -23 -20 -20 -8 C -19 -2 -10 2 -3 3 C -12 1 -19 9 -12 14 C -6 18 -2 9 0 3 Z","#F4FBFF",1.6f);
            Line(g,"M -3 0 L -15 -10 M -3 4 L -10 10","#AAC0D8",1);g.Restore(mirror);
        }
        Line(g,"M 0 -6 L 0 9 M 0 -5 L -4 -10 M 0 -5 L 4 -10",Dark,1.5f);g.Restore(st);
    }
    static void Crystal(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M 0 -22 L 14 -8 L 11 12 L 0 24 L -12 11 L -14 -8 Z","#3CACC9",2.6f);
        Shape(g,"M 0 -19 L 6 -5 L 0 18 L -7 -5 Z","#D9FFFF",.8f);
        Shape(g,"M 6 -5 L 12 -7 L 9 11 L 0 20 Z","#71DEEF",.6f);
        Line(g,"M -12 -7 L -7 -5 L 0 -19 M -7 -5 L -10 10 M 6 -5 L 12 -7","#FFFFFF",1.4f);
        Spark(g,13,-16,.7f);Spark(g,-15,9,.45f);g.Restore(st);
    }
    static void Seal(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Oval(g,Dark,-21,-21,42,42);
        using(var pen=new Pen(Col(Glow),2.2f)){g.DrawEllipse(pen,-18,-18,36,36);g.DrawEllipse(pen,-13,-13,26,26);}
        for(int i=0;i<7;i++){
            var rot=g.Save();g.RotateTransform(i*360f/7);
            Line(g,"M 0 -22 L 0 -17 M -2 -24 L 2 -24",Trim,1.5f);g.Restore(rot);
        }
        Shape(g,"M -4 8 L -4 -6 C -4 -13 0 -16 0 -16 C 0 -16 4 -13 4 -6 L 4 8 Z",Glow,1.4f);
        Line(g,"M -5 9 L 5 9 M -3 5 L 3 5","#FFFFFF",1.5f);Spark(g,14,-15,.6f);g.Restore(st);
    }
    static void Signature(Graphics g,float x,float y,float size) {
        if(Theme==0)Seal(g,x,y,size);
        else if(Theme==1){Butterfly(g,x,y,size,-9);Butterfly(g,x-27*size,y+9*size,size*.42f,-25);Butterfly(g,x+27*size,y-5*size,size*.42f,24);}
        else Crystal(g,x,y,size);
    }
    static void Buckle(Graphics g,float x,float y,float angle) {
        var st=g.Save();g.TranslateTransform(x,y);g.RotateTransform(angle);
        Line(g,"M -10 0 L 10 0 M -9 17 L 8 17",Theme==2?"#6DB5D8":Main,5);
        Shape(g,"M -5 -5 L 5 -5 L 5 5 L -5 5 Z",Trim,1.4f);
        Shape(g,"M -2 -2 L 2 -2 L 2 2 L -2 2 Z",Boot,.6f);
        Line(g,"M -3 0 L 3 0",Trim,1);
        if(Theme==2)Crystal(g,0,28,.23f);else if(Theme==1)Butterfly(g,0,29,.23f);
        else Line(g,"M 0 23 L 0 40 M -3 29 L 3 29",Glow,1.5f);g.Restore(st);
    }
    static void Sleeve(Graphics g,bool right,bool side) {
        var st=g.Save();if(right){g.TranslateTransform(512,0);g.ScaleTransform(-1,1);}
        if(side){g.TranslateTransform(234,218);g.ScaleTransform(0.62f,0.88f);g.TranslateTransform(-234,-218);}
        Fabric(g,side?"M 236 216 C 214 215 203 233 196 252 C 184 265 166 278 164 293 L 174 320 L 201 337 L 231 316 C 241 290 245 249 236 216 Z":"M 224 216 C 208 213 199 231 193 252 C 178 265 159 279 161 298 L 178 323 L 205 335 L 231 304 C 228 271 236 242 224 216 Z");
        Fabric(g,"M 217 217 C 211 240 192 252 184 274 L 156 297 C 166 319 185 331 203 337 L 218 313 C 222 286 237 248 229 224 Z",true);
        Shape(g,"M 158 295 C 176 305 192 316 214 320 L 204 337 C 182 331 166 319 157 307 Z",Theme==1?"#F4F6FF":Dark,2.6f);
        Line(g,"M 160 300 C 176 314 191 323 208 326 M 163 307 C 178 322 188 327 204 332",Trim,2.4f);
        Line(g,"M 209 238 C 201 260 190 274 172 294 M 218 261 L 211 301",Light,1.8f);
        if(Theme==1)Lace(g,164,310,8,5,2.7f);
        else if(Theme==2)for(int i=0;i<5;i++)Spark(g,173+i*7,311+i*4,.45f);
        else Line(g,"M 175 310 C 183 304 194 322 201 316 M 184 316 C 192 310 199 325 205 322",Trim,1.2f);
        g.Restore(st);
    }
    static void Collar(Graphics g,bool side) {
        Fabric(g,side?"M 227 219 L 235 190 L 251 205 L 270 211 L 287 232 L 255 236 Z":"M 220 224 L 230 190 L 248 209 L 264 209 L 282 190 L 293 224 L 276 238 L 237 238 Z");
        if(Theme==2) {
            Shape(g,side?"M 238 204 C 248 200 261 216 270 214 L 285 230 C 288 239 274 241 269 232 C 258 238 249 224 248 222 C 238 226 229 214 238 204 Z":"M 232 203 L 255 214 L 280 203 L 289 220 C 292 230 278 234 272 227 C 269 239 259 236 255 229 C 247 239 239 236 237 228 C 225 235 220 218 232 203 Z","#FFFFFF",2.4f);
            Line(g,side?"M 240 211 L 244 216 M 253 219 L 257 224 M 270 226 L 275 231":"M 232 213 L 237 219 M 246 218 L 250 225 M 262 222 L 267 218 M 276 215 L 281 211","#CCE1EF",1.4f);
        } else {
            Shape(g,side?"M 244 207 L 263 215 L 280 234 L 266 237 L 250 225 Z":"M 233 205 L 255 217 L 279 205 L 287 220 L 273 235 L 255 224 L 237 235 L 226 220 Z",Theme==1?"#FFFFFF":Dark,2);
            Line(g,side?"M 238 200 L 248 216 L 264 225":"M 233 200 L 243 217 M 279 200 L 268 217",Trim,1.8f);
            Shape(g,side?"M 266 218 L 272 222 L 285 241 L 277 248 L 270 231 Z":"M 251 218 L 260 218 L 263 224 L 258 229 L 263 242 L 256 250 L 249 241 L 253 229 L 248 224 Z",Theme==1?"#080A12":Main,1.6f);
            if(Theme==0)Crystal(g,side?273:256,side?228:226,.23f);
        }
    }
    static void Skirt(Graphics g,bool side,bool back) {
        // Reviewed opaque foundation; extensions avoid the clear interior thigh window.
        Fabric(g,side?"M 216 283 L 288 282 C 286 298 283 318 280 337 L 191 337 C 192 318 204 298 216 283 Z":"M 220 283 C 242 294 273 293 290 282 C 303 300 310 318 313 337 L 200 337 C 201 316 210 298 220 283 Z");
        var skSt=g.Save();if(side){g.TranslateTransform(238,286);g.ScaleTransform(0.74f,0.96f);g.TranslateTransform(-238,-286);}
        Fabric(g,side?"M 219 284 C 238 296 260 293 275 282 C 276 300 288 315 305 329 L 285 337 L 253 326 L 228 337 L 207 354 L 163 340 C 185 320 205 299 219 284 Z":"M 221 282 C 241 296 273 296 290 282 C 307 304 331 322 348 341 L 316 356 L 284 336 L 257 327 L 229 337 L 200 355 L 164 340 C 184 322 207 301 221 282 Z",true);
        if(Theme!=2) {
            Shape(g,side?"M 221 295 L 238 302 L 208 348 L 176 340 Z":"M 221 294 L 242 303 L 201 350 L 176 340 Z",Dark,2.2f);
            Line(g,side?"M 224 303 L 201 343 L 181 339":"M 225 303 L 198 344 L 179 339",Trim,1.7f);
            if(!side){Shape(g,"M 280 297 L 290 296 L 338 340 L 317 351 L 282 320 Z",Dark,2.2f);Line(g,"M 289 305 L 330 339 L 317 345",Trim,1.8f);}
        }
        string edge=side?"M 167 340 L 205 350 L 229 333 L 253 322 L 285 333 L 302 329":"M 168 340 L 199 351 L 230 332 L 257 323 L 285 332 L 316 352 L 344 341";
        Line(g,edge,Trim,3);
        if(Theme==2) {
            for(int i=0;i<(side?6:8);i++){
                int x=174+i*23,yy=i<2?339:i<5?326:337;
                if(side&&x>280)continue;
                Shape(g,"M "+x+" "+yy+" L "+(x+5)+" "+(yy+9)+" L "+(x+9)+" "+(yy-2)+" Z","#F7FFFF",1.2f);Spark(g,x+4,yy-10,.5f);
            }
            Line(g,side?"M 216 304 C 206 312 213 326 197 333 M 263 304 L 279 325":"M 222 303 C 209 311 221 327 201 337 M 285 306 C 297 307 295 327 319 337","#FFFFFF",2);
        } else if(Theme==1){Butterfly(g,side?204:211,325,.36f,-25);if(!side)Butterfly(g,307,330,.3f,28);}
        else Line(g,side?"M 212 310 L 202 327 M 270 311 L 280 326":"M 216 311 L 201 331 M 296 312 L 314 333",Glow,1.8f);
        g.Restore(skSt);Line(g,side?"M 219 289 L 273 289":"M 220 289 C 240 300 274 300 291 289",Dark,7);
        if(Theme==1){Coffin(g,side?267:256,293,.55f);Butterfly(g,side?254:276,299,.36f);}
        else Signature(g,side?267:256,295,.34f);
    }
    static void Coffin(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M -5 -10 L 5 -10 L 8 -4 L 5 10 L -5 10 L -8 -4 Z",Trim,1.7f);
        Line(g,"M 0 -6 L 0 6 M -3 -2 L 3 -2",Dark,1.6f);g.Restore(st);
    }
    static void BodiceDetail(Graphics g,bool side,bool thin) {
        if(Theme==0) {
            for(int i=0;i<3;i++){
                if(side)Oval(g,Trim,269-i*2,265+i*8,3.6f,3.6f);
                else{Oval(g,Trim,232,244+i*15,4,4);Oval(g,Trim,276,244+i*15,4,4);}
            }
            Line(g,side?"M 263 269 L 262 285":"M 238 264 L 242 286 M 273 264 L 269 286",Trim,1.3f);
        } else if(Theme==1){Coffin(g,side?269:237,276,.5f);if(!side)Coffin(g,275,276,.5f);Butterfly(g,side?278:237,287,.32f,-18);}
        else {
            Line(g,side?"M 265 269 L 264 285 M 280 276 L 276 287":"M 233 265 L 243 288 M 277 265 L 268 288 M 249 274 L 253 287 M 263 274 L 259 287","#65A7CA",2);
            Spark(g,side?278:256,280,.65f);
        }
    }
    static void Garter(Graphics g,bool side) {
        Shape(g,side?"M 199 347 L 230 351 L 229 356 L 199 352 Z":"M 212 346 C 224 353 235 355 244 353 L 245 359 C 233 362 220 356 214 353 Z",Dark,1.3f);
        Line(g,side?"M 201 349 L 228 353":"M 216 350 C 227 356 235 358 242 356",Theme==1?Trim:Glow,1.6f);
        if(Theme==1)Butterfly(g,side?216:230,side?352:355,.22f);
        else if(Theme==2)Crystal(g,side?216:230,side?352:355,.23f);
        else for(int i=0;i<4;i++){int x=(side?204:218)+i*6,y=350+i*(side?1:2);Line(g,"M "+x+" "+y+" L "+(x+2)+" "+(y+4)+" L "+(x+4)+" "+y,Glow,1);}
    }

    static void Boots(Graphics g,string dir) {
        bool side=dir=="east";var bSt=g.Save();if(side){g.TranslateTransform(216.5f,396);g.ScaleTransform(0.92f,1.00f);g.TranslateTransform(-218,-396);}
        if(side) {
            Shape(g,"M 237 362 L 270 356 C 268 382 253 399 246 413 L 242 441 C 229 448 211 446 205 436 L 211 408 Z",Boot);
            Shape(g,"M 197 359 C 207 371 222 374 244 363 C 243 384 228 399 226 416 C 227 426 240 435 242 443 C 227 450 203 448 196 436 C 190 421 187 402 191 388 Z",Boot);
            Line(g,"M 202 380 C 197 406 200 427 216 438 M 252 375 L 231 424",Main,4);
            Line(g,"M 204 383 C 202 402 205 418 211 426",Light,1.3f);
            Line(g,"M 198 365 C 213 376 228 372 240 368 M 245 364 L 265 360",Trim,5);
            Buckle(g,218,389,-10);Buckle(g,243,389,25);
        } else {
            Shape(g,"M 204 357 C 215 369 234 374 250 366 L 260 396 L 260 439 C 251 448 240 446 234 436 C 221 416 211 395 204 357 Z",Boot);
            Shape(g,"M 252 365 C 278 373 295 368 305 355 C 307 384 290 412 279 433 C 271 442 263 447 250 445 C 242 438 246 425 251 412 Z",Boot);
            Line(g,"M 218 378 C 228 396 235 418 247 435 M 291 375 C 281 400 267 421 261 436",Main,4);
            Line(g,"M 220 379 L 236 414 M 289 379 L 276 406",Light,1.3f);
            Line(g,"M 208 365 C 221 376 236 378 249 372 M 255 372 C 275 377 294 370 302 362",Trim,5);
            
            Buckle(g,230,388,-20);Buckle(g,281,386,23);
        }
        Line(g,side?"M 199 437 C 210 448 230 447 239 443":"M 237 440 L 255 442 M 253 442 L 274 436",Trim,2);g.Restore(bSt);
    }
    static void Front(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Fabric(g,"M 224 214 C 234 211 278 211 288 218 C 309 235 310 262 294 280 L 286 291 C 302 303 309 319 313 337 L 200 337 C 200 315 210 299 223 284 C 205 267 202 237 224 214 Z");Skirt(g,false,false);
        Fabric(g,thin?"M 222 229 C 234 225 246 234 254 242 C 267 230 279 226 290 233 L 287 266 C 276 277 266 276 255 270 C 242 277 229 274 222 263 Z":"M 221 229 C 235 222 248 232 254 244 C 266 225 282 225 292 236 C 308 251 302 269 284 275 C 270 278 259 272 254 262 C 247 276 226 279 215 266 C 205 254 210 239 221 229 Z",true);
        Line(g,thin?"M 224 257 C 235 267 246 268 253 262 M 260 263 L 285 257":"M 216 258 C 225 273 244 271 251 258 M 260 259 C 273 274 291 266 296 254",Dark,2.4f);
        BodiceDetail(g,false,thin);
        Collar(g,false);Signature(g,256,254,.85f);Garter(g,false);
    }
    static void Back(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Fabric(g,"M 224 208 C 240 199 270 200 288 210 C 303 230 301 263 290 283 C 302 298 310 316 313 337 L 200 337 C 201 317 211 295 221 281 C 210 256 211 230 224 208 Z");
        Fabric(g,"M 229 190 L 248 204 L 265 204 L 282 190 C 287 208 300 219 308 236 L 291 258 L 256 270 L 218 257 L 202 237 C 216 219 224 206 229 190 Z",true);
        Line(g,"M 207 238 L 220 253 L 255 265 L 290 254 L 305 238",Trim,4);
        Line(g,"M 255 210 L 255 282",Dark,thin?3:5);
        Signature(g,256,245,.7f);
        Skirt(g,false,true);Garter(g,false);
    }
    static void Side(Graphics g,bool thin) {
        Fabric(g,"M 221 216 L 265 210 C 276 220 280 229 "+(thin?"287 242 C 292 257 290 275 287 288":"306 237 C 318 252 314 276 291 288")+" C 286 298 282 315 280 337 L 191 337 C 192 317 204 297 219 282 C 224 265 223 240 221 216 Z");Skirt(g,true,false);
        Fabric(g,thin?"M 261 229 C 289 232 296 253 287 272 L 270 280 L 256 261 Z":"M 263 227 C 289 230 312 243 312 256 C 319 273 300 289 274 280 L 258 259 Z",true);
        Line(g,thin?"M 267 263 L 284 259":"M 277 268 C 293 274 307 263 307 255",Dark,2.5f);
        BodiceDetail(g,true,thin);
        Sleeve(g,false,true);Collar(g,true);Signature(g,thin?280:290,254,.63f);Garter(g,true);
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
    static void Review(string root,string workshop,string review) {
        // Exact PSD stack: behind -> naked body -> apparel -> above (hair).
        // Each row: Female S/N/E, Thin E, standalone S/N/E, native 270px icon.
        const int cell=300,row=550;
        using(var sheet=new Bitmap(cell*8,row*3,PixelFormat.Format32bppArgb))
        using(var g=Graphics.FromImage(sheet))using(var title=new Font("Arial",19,FontStyle.Bold))
        using(var label=new Font("Arial",12))using(var brush=new SolidBrush(Col("#F0EDF7"))) {
            g.Clear(Col("#211D29"));g.InterpolationMode=InterpolationMode.HighQualityBicubic;g.PixelOffsetMode=PixelOffsetMode.HighQuality;
            for(Theme=0;Theme<Sets.Length;Theme++) {
                int y=Theme*row;
                string dest=System.IO.Path.Combine(root,@"Cont\Textures\Anomaly",Sets[Theme],@"Miho\Apparel");
                g.DrawString(Sets[Theme]+"  /  GROUP C",title,brush,14,y+12);
                for(int i=0;i<8;i++) {
                    int x=i*cell;
                    using(var panel=new SolidBrush(Col(Theme==2?"#918FA8":"#B6ADBB")))g.FillRectangle(panel,x+7,y+53,286,452);
                    string dir=i==1||i==5?"north":i==2||i==3||i==6?"east":"south";
                    if(i<4)using(var b=Composite(root,workshop,dest,i==3?"Thin":"Female",dir))
                        g.DrawImage(b,new Rectangle(x+7,y+55,286,446),new Rectangle(94,13,310,484),GraphicsUnit.Pixel);
                    else if(i<7)using(var b=new Bitmap(System.IO.Path.Combine(dest,Sets[Theme]+"Suit_Female_"+dir+".png")))
                        g.DrawImage(b,new Rectangle(x+30,y+105,240,300),new Rectangle(148,182,216,270),GraphicsUnit.Pixel);
                    else using(var b=new Bitmap(System.IO.Path.Combine(dest,"Icon.png")))g.DrawImageUnscaled(b,x+15,y+138);
                    string caption=i<4?(i==3?"Thin":"Female")+" "+(dir=="south"?"S":dir=="north"?"N":"E")+" (PSD)":i<7?"Standalone "+(dir=="south"?"S":dir=="north"?"N":"E"):"270px Icon";
                    g.DrawString(caption,label,brush,x+18,y+516);
                }
            }
            sheet.Save(review,ImageFormat.Png);
        }
    }
    public static void Run(string root,string review,string workshop) {
        
        if(String.IsNullOrEmpty(workshop))workshop=System.IO.Path.GetFullPath(System.IO.Path.Combine(root,@"..\..\..\..\workshop\content\294100\2816826107\Cont\Textures\Miho\Body"));
        int failures=0;
        for(Theme=0;Theme<Sets.Length;Theme++) {
            string dest=System.IO.Path.Combine(root,@"Cont\Textures\Anomaly",Sets[Theme],@"Miho\Apparel");Directory.CreateDirectory(dest);
            foreach(string body in new[]{"Female","Thin"})foreach(string dir in new[]{"south","north","east"}) {
                string name=Sets[Theme]+"Suit_"+body+"_"+dir+".png";
                using(var b=Draw(dir,body=="Thin")) {
                    b.Save(System.IO.Path.Combine(dest,name),ImageFormat.Png);Stats(name,b);
                    string naked=System.IO.Path.Combine(workshop,"Naked_"+body+"_"+dir+".png");
                    if(File.Exists(naked))using(var n=new Bitmap(naked)){failures+=Verify(b,n,215,336,"torso/pelvis y215..336");failures+=Verify(b,n,370,445,"boots y370..445");failures+=Window(b,n,dir);}
                    else throw new FileNotFoundException("Required coverage reference missing",naked);
                    if(body=="Female"&&dir=="south")using(var icon=Icon(b)){icon.Save(System.IO.Path.Combine(dest,"Icon.png"),ImageFormat.Png);Stats("Icon.png",icon);}
                }
            }
        }
        Review(root,workshop,review);
        Console.WriteLine("REVIEW "+review);Console.WriteLine("VERIFICATION failures="+failures);
        if(failures>0)throw new Exception("Coverage/window verification failed: "+failures);
    }
}
'@
$review = Join-Path $env:TEMP 'Miho-GroupC-review.png'
[MihoGroupCArt]::Run($Root, $review, $WorkshopBodyRoot)
