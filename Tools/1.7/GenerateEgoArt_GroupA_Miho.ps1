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

public static class MihoGroupAArt {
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
    static readonly string[] Sets={"BurrowingHeaven","FairyFestival","WellCheers"};
    static string Dark { get { return Theme==0?"#36121F":Theme==1?"#207B67":"#10244E"; } }
    static string Main { get { return Theme==0?"#831F37":Theme==1?"#75DFB7":"#2254AD"; } }
    static string Light { get { return Theme==0?"#D34C5C":Theme==1?"#E4FFF0":"#6795E9"; } }
    static string Trim { get { return Theme==0?"#ECDDC0":Theme==1?"#EBC875":"#F44358"; } }
    const string White="#F7F0E6", Gold="#E9BC60";
    static void Fabric(Graphics g,string path,bool bright=false) {
        using(var p=Path(path))using(var b=new LinearGradientBrush(new Point(188,212),new Point(310,346),Col(Light),Col(Dark))) {
            var blend=new ColorBlend();blend.Positions=new float[]{0,.3f,.7f,1};
            blend.Colors=new Color[]{Col(bright?Light:Main),Col(Main),Col(Main),Col(Dark)};b.InterpolationColors=blend;
            g.FillPath(b,p);using(var pen=new Pen(Ink,4.2f)){pen.LineJoin=LineJoin.Round;g.DrawPath(pen,p);}
        }
    }
    static void Thorn(Graphics g,float x,float y,float size,bool flip=false) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(flip?-size:size,size);
        Shape(g,"M -2 4 L 4 -13 L 5 -3 L 13 -6 L 7 4 L 0 8 Z",Trim,1.4f);g.Restore(st);
    }
    static void Vine(Graphics g,string path,float width=3) {
        Line(g,path,"#140A0C",width+2);Line(g,path,Main,width);Line(g,path,Light,.8f);
    }
    static void Eye(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Shape(g,"M -26 0 C -13 -19 11 -19 26 0 C 12 19 -12 19 -26 0 Z","#D49E43",3);
        Shape(g,"M -21 0 C -9 -11 10 -11 21 0 C 10 11 -9 11 -21 0 Z","#FFE7A0",1.2f);
        Oval(g,"#CF7418",-10,-11,20,22);Oval(g,"#FFC743",-7,-9,14,18);
        Shape(g,"M 0 -11 C 5 -3 5 3 0 12 C -4 3 -4 -3 0 -11 Z","#140A0C",.8f);
        Oval(g,"#FFFFFF",-6,-8,4,5);Oval(g,"#FFF8CE",5,4,2,2);
        Line(g,"M -25 -2 L -29 -8 M 24 -2 L 29 -8",Trim,2);g.Restore(st);
    }
    static void Wings(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        for(int i=0;i<2;i++){
            var mirror=g.Save();if(i==1)g.ScaleTransform(-1,1);
            Shape(g,"M -2 1 C -15 -27 -32 -24 -29 -9 C -28 0 -17 4 -4 6 C -17 4 -29 10 -21 19 C -12 26 -3 13 0 5 Z","#6AF5B2",2.2f);
            Shape(g,"M -5 1 C -17 -18 -27 -18 -25 -11 C -22 -4 -14 -2 -5 1 Z","#C9FFE4",.8f);
            Line(g,"M -2 3 L -25 -15 M -3 5 L -20 16 M -14 -5 L -15 -17 M -13 -5 L -25 -7",Gold,1);
            g.Restore(mirror);
        }
        Shape(g,"M 0 -9 L 7 0 L 0 12 L -6 0 Z","#00AE77",1.6f);
        Oval(g,"#F8FFE8",-2,-5,3,5);g.Restore(st);
    }
    static void Anchor(Graphics g,float x,float y,float size) {
        var st=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(size,size);
        Oval(g,"#140A0C",-16,-17,32,34);Oval(g,Gold,-13,-14,26,28);Oval(g,"#123C79",-10,-11,20,22);
        using(var pen=new Pen(Col(Gold),2.5f))g.DrawEllipse(pen,-3,-10,6,6);
        Line(g,"M 0 -3 L 0 10 M -6 0 L 6 0 M -10 4 C -8 14 8 14 10 4",Gold,2.5f);
        Shape(g,"M -12 5 L -11 -1 L -5 5 Z",Gold,.7f);Shape(g,"M 12 5 L 11 -1 L 5 5 Z",Gold,.7f);
        Oval(g,"#FFFFFF",5,-9,2,2);Oval(g,"#FFFFFF",10,-16,3,3);Oval(g,"#FFFFFF",15,-21,2,2);g.Restore(st);
    }
    static void Signature(Graphics g,float x,float y,float size) {
        if(Theme==0)Eye(g,x,y,size);else if(Theme==1)Wings(g,x,y,size);else Anchor(g,x,y,size);
    }
    static void Sleeve(Graphics g,bool right,bool side) {
        var st=g.Save();if(right){g.TranslateTransform(512,0);g.ScaleTransform(-1,1);}
        if(side){g.TranslateTransform(234,218);g.ScaleTransform(0.62f,0.88f);g.TranslateTransform(-234,-218);}
        Fabric(g,side?"M 236 216 C 214 215 203 233 196 252 C 184 265 166 278 164 293 L 174 320 L 201 337 L 231 316 C 241 290 245 249 236 216 Z":"M 224 216 C 208 213 199 231 193 252 C 178 265 159 279 161 298 L 178 323 L 205 335 L 231 304 C 228 271 236 242 224 216 Z");
        if(Theme==0) {
            Fabric(g,"M 201 242 L 225 264 L 214 290 L 225 313 L 205 336 L 178 324 L 155 300 L 181 277 Z",true);
            Shape(g,"M 158 296 L 172 299 L 176 292 L 185 308 L 198 305 L 199 319 L 213 318 L 204 338 L 181 328 L 159 309 Z",Dark,3);
            Vine(g,"M 200 247 C 187 279 204 294 180 310");
            for(int i=0;i<4;i++)Thorn(g,167+i*10,310+i*5,.8f);
            Shape(g,"M 222 224 L 203 220 L 189 205 L 208 211 L 208 197 L 224 216 Z",Trim,2.4f);
        } else if(Theme==1) {
            // Opaque fitted lining preserves coverage; translucent overlays create sheer petals.
            Shape(g,"M 204 242 C 211 265 227 275 228 297 L 217 330 C 200 340 168 322 155 302 C 173 288 176 260 204 242 Z","#D9FBEA",3);
            using(var p=Path("M 202 246 C 183 274 167 287 158 301 C 170 318 194 329 214 329 C 222 310 224 283 202 246 Z"))using(var b=new SolidBrush(Color.FromArgb(135,58,203,151)))g.FillPath(b,p);
            Line(g,"M 202 250 C 193 271 188 299 166 302 M 202 250 C 208 283 201 309 193 322 M 189 279 L 175 283 M 203 293 L 215 291",Gold,1.6f);
            Shape(g,"M 157 301 C 170 300 165 313 179 314 C 192 309 187 326 202 325 L 214 330 L 203 338 C 180 331 165 321 157 309 Z",White,2);
        } else {
            Shape(g,"M 218 220 C 228 238 226 256 214 266 C 194 270 183 254 191 235 C 197 224 204 218 218 220 Z",White,3);
            Line(g,"M 202 229 C 195 244 198 254 205 259 M 214 229 L 218 251","#B6CBE1",2);
            Fabric(g,"M 199 252 C 211 262 222 272 227 294 L 211 329 L 202 336 C 180 330 166 318 157 301 Z",true);
            Shape(g,"M 159 295 C 176 304 190 317 214 319 L 204 338 C 181 332 166 320 157 307 Z",White,2.5f);
            Line(g,"M 160 302 C 176 316 188 324 207 328 M 162 309 C 176 322 188 329 204 333",Trim,3);
        }
        Line(g,"M 185 277 C 175 289 172 293 168 298",Light,2);
        g.Restore(st);
    }
    static void BootDetail(Graphics g,float x,float y,float slope) {
        var st=g.Save();g.TranslateTransform(x,y);g.RotateTransform(slope);
        Line(g,"M -11 0 L 11 0 M -9 16 L 9 16",Trim,4);
        if(Theme==1) {
            for(int i=0;i<6;i++){int yy=3+i*7;Line(g,"M -4 "+yy+" L 4 "+(yy+5)+" M 4 "+yy+" L -4 "+(yy+5),Main,1.6f);}
        } else {
            Shape(g,"M -4 -4 L 5 -4 L 5 4 L -4 4 Z",Gold,1.2f);
            Shape(g,"M -3 -2 L 3 -2 L 3 2 L -3 2 Z",Dark,.6f);
            if(Theme==0){Thorn(g,8,13,.65f);Thorn(g,5,29,.5f);}
            else {Shape(g,"M -10 34 L 9 34 L 11 44 L -7 44 Z",Trim,1.3f);Oval(g,Gold,-3,36,4,4);}
        }
        g.Restore(st);
    }
    static void Boots(Graphics g,string dir) {
        bool side=dir=="east";string boot=Theme==1?White:Dark;
        if(side) {
            var bSt=g.Save();g.TranslateTransform(216.5f,396);g.ScaleTransform(0.92f,1.00f);g.TranslateTransform(-218,-396);
            Shape(g,"M 237 362 L 270 356 C 268 382 253 399 246 413 L 242 441 C 229 448 211 446 205 436 L 211 408 Z",boot);
            Line(g,"M 251 375 L 231 424",Main,8);BootDetail(g,250,383,28);
            Shape(g,"M 197 359 C 207 371 222 374 244 363 C 243 384 228 399 226 416 C 227 426 240 435 242 443 C 227 450 203 448 196 436 C 190 421 187 402 191 388 Z",boot);
            Line(g,"M 201 380 C 197 406 200 427 216 438",Main,8);
            Line(g,"M 204 383 C 202 402 205 418 211 426",Theme==1?"#FFFFFF":"#94A2B8",1.7f);
            Line(g,"M 198 365 C 213 376 228 372 240 368 M 245 364 L 265 360",Trim,4);BootDetail(g,219,386,-10);
            Line(g,"M 199 437 C 210 448 230 447 239 443",Theme==1?Main:Trim,2.4f);
            g.Restore(bSt);
        } else {
            Shape(g,"M 204 357 C 215 369 234 374 250 366 L 260 396 L 260 439 C 251 448 240 446 234 436 C 221 416 211 395 204 357 Z",boot);
            Shape(g,"M 252 365 C 278 373 295 368 305 355 C 307 384 290 412 279 433 C 271 442 263 447 250 445 C 242 438 246 425 251 412 Z",boot);
            Line(g,"M 218 378 C 228 396 235 418 247 435 M 291 375 C 281 400 267 421 261 436",Main,8);
            Line(g,"M 220 379 L 236 414 M 289 379 L 276 406",Theme==1?"#FFFFFF":"#94A2B8",1.6f);
            Line(g,"M 208 365 C 221 376 236 378 249 372 M 255 372 C 275 377 294 370 302 362",Trim,4);
            BootDetail(g,229,385,-21);BootDetail(g,282,383,24);
            Line(g,"M 237 440 L 255 442 M 253 442 L 274 436",Theme==1?Main:Trim,2.4f);
        }
    }
    static void Collar(Graphics g,bool side) {
        if(Theme==0) {
            Fabric(g,side?"M 227 219 L 235 190 L 251 205 L 270 211 L 287 232 L 255 236 Z":"M 220 224 L 230 190 L 248 209 L 264 209 L 282 190 L 293 224 L 276 238 L 237 238 Z");
            Line(g,side?"M 238 199 L 247 217 L 267 225":"M 233 201 L 245 220 M 278 201 L 267 220",Trim,1.6f);
            Shape(g,side?"M 264 216 L 270 219 L 282 240 L 275 246 L 268 232 Z":"M 251 216 L 260 216 L 263 223 L 258 229 L 262 242 L 255 250 L 249 241 L 253 229 L 248 223 Z",White,1.8f);
        } else if(Theme==1) {
            Fabric(g,side?"M 227 219 L 235 190 L 251 205 L 270 211 L 287 232 L 255 236 Z":"M 220 224 L 230 190 L 248 209 L 264 209 L 282 190 L 293 224 L 276 238 L 237 238 Z",true);
            Shape(g,side?"M 240 207 C 254 208 274 220 282 231 C 280 241 269 237 267 231 C 258 237 250 224 250 220 C 241 224 232 216 240 207 Z":"M 232 204 L 255 215 L 279 204 L 287 220 C 284 230 276 231 272 224 C 269 237 258 235 255 226 C 249 237 240 237 238 226 C 227 231 222 219 232 204 Z",White,2.4f);
            Line(g,side?"M 245 212 L 273 229":"M 234 210 L 255 220 L 278 210",Gold,1.4f);
        } else {
            Shape(g,side?"M 228 214 L 236 190 L 254 207 L 274 214 L 286 233 L 265 242 L 243 229 Z":"M 218 225 L 230 190 L 248 209 L 264 209 L 282 190 L 295 225 L 276 241 L 255 223 L 235 241 Z",Dark,4);
            Line(g,side?"M 237 202 L 249 220 L 266 236 L 281 230":"M 232 202 L 225 224 L 235 233 L 255 218 L 276 233 L 288 223 L 280 203",White,3);
            Line(g,side?"M 239 207 L 253 222 L 266 232":"M 232 211 L 230 222 L 236 227 M 274 227 L 282 221 L 280 212",Trim,1.6f);
            Shape(g,side?"M 267 221 L 279 232 L 302 241 L 288 244 L 291 254 L 275 240 L 268 232 Z":"M 250 218 L 261 218 L 266 228 L 258 236 L 271 256 L 257 251 L 251 260 L 249 238 L 244 229 Z",Trim,2);
            Line(g,side?"M 277 235 L 289 242":"M 255 234 L 259 249","#FF9A9E",1.4f);
        }
    }
    static void Skirt(Graphics g,bool side,bool back) {
        // Identical opaque foundation and clear central window to the reviewed Laetitia fit.
        Fabric(g,side?"M 216 283 L 288 282 C 286 298 283 318 280 337 L 191 337 C 192 318 204 298 216 283 Z":"M 220 283 C 242 294 273 293 290 282 C 303 300 310 318 313 337 L 200 337 C 201 316 210 298 220 283 Z");
        var skSt=g.Save();
        if(side){g.TranslateTransform(238,286);g.ScaleTransform(0.74f,0.96f);g.TranslateTransform(-238,-286);}
        string hem=side?"M 219 284 C 238 296 260 293 275 282 C 276 300 288 315 305 329 L 285 337 L 253 326 L 228 337 L 207 354 L 163 340 C 185 320 205 299 219 284 Z":"M 221 282 C 241 296 273 296 290 282 C 307 304 331 322 348 341 L 316 356 L 284 336 L 257 327 L 229 337 L 200 355 L 164 340 C 184 322 207 301 221 282 Z";
        Fabric(g,hem,true);
        if(Theme==0) {
            Shape(g,side?"M 219 290 L 241 300 L 213 334 L 190 346 L 171 339 Z":"M 221 289 L 244 303 L 218 337 L 199 350 L 171 338 Z",Dark,2.5f);
            Vine(g,side?"M 222 298 C 207 309 215 326 181 338":"M 224 299 C 211 314 220 327 185 339");
            Vine(g,side?"M 264 298 L 287 327":"M 280 298 C 295 319 301 330 329 340");
            for(int i=0;i<5;i++){Thorn(g,192+i*8,335-i*7,.6f);if(!side)Thorn(g,288+i*10,312+i*7,.65f,true);}
            Line(g,side?"M 230 305 L 207 339 M 272 309 L 285 329":"M 237 306 L 218 332 M 277 307 L 304 340",Trim,1.5f);
        } else if(Theme==1) {
            Shape(g,side?"M 220 298 C 208 312 198 331 177 338 L 204 347 C 218 334 230 317 235 303 Z":"M 220 298 C 206 316 195 334 176 339 L 200 348 C 217 335 232 314 237 304 Z",White,2);
            Shape(g,side?"M 246 300 C 245 310 248 319 254 324 L 273 330 C 267 316 266 305 264 298 Z":"M 245 301 C 247 312 250 322 257 326 L 284 334 C 277 320 273 310 268 300 Z","#BDFADE",2);
            if(!side)Shape(g,"M 285 300 C 307 313 327 337 341 340 L 319 350 C 302 338 287 316 280 306 Z",White,2);
            using(var p=Path(hem))using(var b=new SolidBrush(Color.FromArgb(43,87,255,183)))g.FillPath(b,p);
            Line(g,side?"M 220 306 L 190 337 M 251 305 L 259 320":"M 222 306 L 192 337 M 252 305 L 260 321 M 288 306 L 325 339",Gold,1.4f);
            for(int i=0;i<5;i++)Oval(g,"#FFFFFF",212+i*19,308+(i%2)*12,2.5f,2.5f);
        } else {
            for(int i=0;i<7;i++){
                int x=(side?178:177)+i*(side?18:26),yy=i<2?337:i>4?339:327;
                Line(g,"M "+(220+i*10)+" 302 L "+x+" "+yy,Dark,3);
                Line(g,"M "+(223+i*10)+" 305 L "+(x+4)+" "+(yy-3),Light,1.4f);
            }
        }
        string edge=side?"M 167 340 L 205 350 L 229 333 L 253 322 L 285 333 L 302 329":"M 168 340 L 199 351 L 230 332 L 257 323 L 285 332 L 316 352 L 344 341";
        Line(g,edge,Theme==2?White:Trim,Theme==2?7:3);
        if(Theme==2)Line(g,edge,Trim,3);
        g.Restore(skSt);
        Line(g,side?"M 219 289 L 273 289":"M 220 289 C 240 300 274 300 291 289",Dark,7);
        Shape(g,side?"M 258 287 L 271 287 L 271 294 L 258 294 Z":"M 248 291 L 264 291 L 264 299 L 248 299 Z",Gold,1.4f);
        if(back)Signature(g,256,303,.5f);
    }
    static void Garter(Graphics g,bool side) {
        Shape(g,side?"M 199 347 L 230 351 L 229 356 L 199 352 Z":"M 212 346 C 224 353 235 355 244 353 L 245 359 C 233 362 220 356 214 353 Z",Theme==1?Gold:Theme==2?Trim:Main,1.3f);
        if(Theme==0){Vine(g,side?"M 200 350 L 228 354":"M 216 350 C 228 356 237 358 242 356",1.4f);Thorn(g,side?216:229,side?352:355,.4f);}
        else if(Theme==1){Line(g,side?"M 200 349 L 228 353":"M 216 350 C 228 356 237 358 242 356",White,1);Wings(g,side?216:229,side?352:355,.19f);}
        else for(int i=0;i<5;i++){int x=(side?201:216)+i*5,y=(side?348:348)+i*(side?1:2);Line(g,"M "+x+" "+y+" L "+(x-1)+" "+(y+4),White,2);}
    }
    static void Front(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Fabric(g,"M 224 214 C 234 211 278 211 288 218 C 309 235 310 262 294 280 L 286 291 C 302 303 309 319 313 337 L 200 337 C 200 315 210 299 223 284 C 205 267 202 237 224 214 Z");Skirt(g,false,false);
        Fabric(g,thin?"M 222 229 C 234 225 246 234 254 242 C 267 230 279 226 290 233 L 287 266 C 276 277 266 276 255 270 C 242 277 229 274 222 263 Z":"M 221 229 C 235 222 248 232 254 244 C 266 225 282 225 292 236 C 308 251 302 269 284 275 C 270 278 259 272 254 262 C 247 276 226 279 215 266 C 205 254 210 239 221 229 Z",true);
        Line(g,thin?"M 224 257 C 235 267 246 268 253 262 M 260 263 L 285 257":"M 216 258 C 225 273 244 271 251 258 M 260 259 C 273 274 291 266 296 254",Dark,2.8f);
        if(Theme==0){
            for(int i=0;i<3;i++){int y=252+i*12;Vine(g,"M 250 "+y+" C 236 "+(y+4)+" 229 "+(y-3)+" 221 "+(y-7));Vine(g,"M 262 "+y+" C 275 "+(y+4)+" 282 "+(y-3)+" 291 "+(y-7));Thorn(g,225,y-3,.5f);Thorn(g,287,y-3,.5f,true);}
        } else {
            Shape(g,"M 239 269 L 253 277 L 272 269 L 269 289 L 243 289 Z",Theme==1?White:Dark,1.8f);
            for(int i=0;i<3;i++){int y=274+i*5;Line(g,"M 246 "+y+" L 265 "+(y+4)+" M 265 "+y+" L 246 "+(y+4),Trim,1.2f);}
        }
        Collar(g,false);Signature(g,256,Theme==0?257:249,Theme==0?.88f:Theme==1?.83f:.85f);Garter(g,false);
    }
    static void Back(Graphics g,bool thin) {
        Sleeve(g,false,false);Sleeve(g,true,false);
        Fabric(g,"M 224 208 C 240 199 270 200 288 210 C 303 230 301 263 290 283 C 302 298 310 316 313 337 L 200 337 C 201 317 211 295 221 281 C 210 256 211 230 224 208 Z");
        Shape(g,"M 229 190 L 248 204 L 265 204 L 282 190 C 287 208 300 219 308 236 L 291 258 L 256 270 L 218 257 L 202 237 C 216 219 224 206 229 190 Z",Theme==1?White:Dark,4);
        Line(g,"M 207 238 L 220 253 L 255 265 L 290 254 L 305 238",Theme==2?White:Trim,4);
        Line(g,"M 255 209 L 255 284",Main,thin?3:5);
        if(Theme==0)for(int i=0;i<4;i++){int y=232+i*13;Vine(g,"M 255 "+y+" L 230 "+(y-6)+" M 255 "+y+" L 281 "+(y-6));Thorn(g,248,y,.5f);}
        else if(Theme==1)Wings(g,256,245,.95f);
        else {Line(g,"M 210 236 L 223 249 L 255 261 L 288 250 L 301 236",Trim,2);Anchor(g,256,242,.65f);}
        Skirt(g,false,true);Garter(g,false);
    }
    static void Side(Graphics g,bool thin) {
        Fabric(g,"M 221 216 L 265 210 C 276 220 280 229 "+(thin?"287 242 C 292 257 290 275 287 288":"306 237 C 318 252 314 276 291 288")+" C 286 298 282 315 280 337 L 191 337 C 192 317 204 297 219 282 C 224 265 223 240 221 216 Z");Skirt(g,true,false);
        Fabric(g,thin?"M 261 229 C 289 232 296 253 287 272 L 270 280 L 256 261 Z":"M 263 227 C 289 230 312 243 312 256 C 319 273 300 289 274 280 L 258 259 Z",true);
        Line(g,thin?"M 267 263 L 284 259":"M 277 268 C 293 274 307 263 307 255",Dark,2.6f);
        if(Theme==0){Vine(g,"M 268 271 C 276 281 282 277 289 272");Thorn(g,272,280,.5f);}
        else {Line(g,"M 267 275 L 280 282 M 266 281 L 276 286",Trim,2);}
        Sleeve(g,false,true);Collar(g,true);
        // Symbols sit on the exposed forward bust, clear of the PSD's silver hair.
        Signature(g,thin?276:290,Theme==0?257:252,thin?(Theme==0?.50f:Theme==1?.48f:.58f):(Theme==0?.64f:Theme==1?.59f:.65f));Garter(g,true);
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
            string[] titles={"BURROWING HEAVEN / CRIMSON THORN QUEEN","FAIRY FESTIVAL / EMERALD PETAL PRINCESS","WELL CHEERS / COBALT SAILOR OFFICER"};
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
$review = Join-Path $env:TEMP 'Miho-GroupA-review.png'
[MihoGroupAArt]::Run($Root, $review, $WorkshopBodyRoot)
