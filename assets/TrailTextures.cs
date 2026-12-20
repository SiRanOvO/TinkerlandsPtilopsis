// Atlas reader for the supplied model screenshots and outfit illustration.
// Positions are in source pixels. The files stay intact. Only the selected
// character samples become RGBA buffers for GameMaker.
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
using System.Linq;

public static class TrailTextures {
    // The light fabric is nearly the same color as the viewer. Use silhouette
    // coordinates instead of a white color key, including the holes by the legs.
    static readonly string[] Standing = {
        "264,316 269,315 300,338 316,332 334,330 353,334 378,320 379,343 377,356 385,354 381,365 389,366 383,373 376,378 389,392 386,408 379,415 366,416 369,426 381,436 389,451 375,456 370,466 375,478 375,494 394,546 372,544 359,519 362,557 366,571 329,572 303,572 303,557 309,514 296,534 289,534 277,550 262,545 265,537 234,540 258,514 271,495 266,490 278,466 288,456 257,447 262,420 276,405 256,414 247,408 243,396 245,387 254,378 263,375 250,364 263,362 255,349 270,356 264,343",
        "278,406 284,419 299,424 294,431 272,430",
        "362,418 372,431 371,436 359,432"
    };
    static readonly string[] Playing = {
        "252,352 258,351 291,371 306,366 321,364 338,368 361,356 360,384 353,395 363,391 359,403 371,406 361,416 370,428 365,443 355,449 344,446 348,453 364,457 370,474 378,481 376,495 400,500 444,504 452,507 449,522 429,531 409,528 434,584 419,585 402,546 395,584 384,584 389,550 394,535 371,530 386,567 369,566 374,583 343,584 340,589 301,584 257,584 266,559 250,584 238,584 239,573 206,574 228,552 239,530 231,526 235,508 246,498 268,496 266,493 239,485 248,452 258,436 241,442 230,428 233,410 249,403 236,393 253,394 245,383 257,388 251,377",
        "271,439 282,451 288,456 268,463 257,466",
        "357,532 369,536 377,553 363,554",
        "254,553 265,531 270,542"
    };

    static GraphicsPath Outline(string[] loops) {
        var path=new GraphicsPath(FillMode.Alternate);
        foreach (string loop in loops) {
            Point[] points=loop.Split(' ').Select(pair => {
                var v=pair.Split(',');
                return new Point(int.Parse(v[0]), int.Parse(v[1]));
            }).ToArray();
            path.AddPolygon(points);
        }
        return path;
    }

    // Offsets deform only the moving parts of the model. The feet stay on
    // the same baseline, and the instrument and its stands stay stationary.
    static void Pose(string part, int frame, ref double x, ref double y) {
        if (part=="walk") {
            double step=Math.Sin(frame*Math.PI/3);
            double lift=Math.Cos(frame*Math.PI/3);
            double leg=Math.Max(0, Math.Min(1, (y-503)/53));
            double side=x<332 ? 1 : -1;
            if (y>502 && x>292 && x<377) {
                x-=side*step*leg*15;
                y+=Math.Max(0,side*lift)*leg*12;
            }
            if (y>457 && x<300) x+=11*step*(y-457)/93;
            y+=(1-leg)*Math.Abs(step)*9;
        } else if (part=="play") {
            double beat=Math.Sin(frame*Math.PI/2);
            if (y>460 && y<495 && x>268 && x<383) {
                double hand=x<326 ? beat : -beat;
                y+=hand*7;
                x-=Math.Cos(frame*Math.PI/2)*8;
            } else if (y<462) y+=Math.Abs(beat)*4;
        } else if (part=="idle" && frame==1) {
            y+=Math.Max(0, Math.Min(1, (y-310)/85))*Math.Max(0,Math.Min(1,(529-y)/66))*5;
        }
    }

    static byte Channel(double v) {
        return (byte)Math.Max(0,Math.Min(255,Math.Round(v)));
    }

    static void Ink(byte[] pixels, int width, int x, int y, int rgb) {
        int offset=(width*y+x)*4;
        pixels[offset]=(byte)(rgb>>16);
        pixels[offset+1]=(byte)(rgb>>8);
        pixels[offset+2]=(byte)rgb;
        pixels[offset+3]=255;
    }

    // Sharpen landmark details lost at one world pixel per ten source pixels.
    static void Details(byte[] pixels, string part, int width, int height, int frames) {
        for (int f=0;f<frames;f++) {
            int top=f*height;
            int eyeY=top+(part=="head" ? 8 : 9);
            int eyeX=part=="head" ? 9 : 10;
            bool blink=part=="idle" && f==2;
            if (part=="walk" && f%3!=0) eyeY--;
            if (part=="idle" && f==1) eyeY--;
            foreach (int x in new[]{eyeX,eyeX+3}) {
                Ink(pixels,width,x,eyeY-1,blink ? 0xffddcf : 0x48263e);
                Ink(pixels,width,x,eyeY,blink ? 0x582d4b : 0xff8b10);
                Ink(pixels,width,x,eyeY+1,blink ? 0xffeee1 : 0xffec81);
            }
            Ink(pixels,width,eyeX-1,blink ? eyeY : eyeY-1,0x402741);
            Ink(pixels,width,eyeX+1,blink ? eyeY : eyeY-1,0x663343);
            Ink(pixels,width,eyeX+2,eyeY-2,0xcb484a);
            int ornament=part=="play" ? 8 : eyeX-3;
            Ink(pixels,width,ornament,eyeY-3,0xcc7d32);
            Ink(pixels,width,ornament+1,eyeY-3,0xfed588);
            Ink(pixels,width,ornament,eyeY-2,0xd5aa5b);
            Ink(pixels,width,ornament,eyeY,0xc82e3e);
            Ink(pixels,width,ornament,eyeY+1,0xa21942);
            if (part!="head") Ink(pixels,width,ornament,eyeY+2,0x7b1334);
            if (part=="idle" || part=="walk") {
                int sash=top+18;
                for (int x=8;x<=13;x++) Ink(pixels,width,x,sash,0x454378);
                Ink(pixels,width,11,sash,0xc58236);
                Ink(pixels,width,12,sash-1,0xffde7d);
                Ink(pixels,width,6,sash+2,0x35649d);
                Ink(pixels,width,6,sash+3,0xc03a51);
                Ink(pixels,width,8,sash+1,0xf6f4fc);
                Ink(pixels,width,9,sash+2,0xcdd5fb);
            }
            if (part=="play") {
                // String highlights move under the hands, not with the stand.
                for (int x=7;x<=19;x++) {
                    Ink(pixels,width,x,top+15,0x268cad);
                    Ink(pixels,width,x,top+16,0xb1e2ed);
                    Ink(pixels,width,x,top+17,0x343355);
                }
                Ink(pixels,width,9+2*f,top+15,0xffffff);
                Ink(pixels,width,8+(f%3),top+14,0xffdec2);
                Ink(pixels,width,16-(f%3),top+14,0xffdec2);
            }
        }
    }

    static void Contour(byte[] pixels, int w, int h, int frames) {
        var mask=(byte[])pixels.Clone();
        for (int y=0;y<h*frames;y++) for (int x=0;x<w;x++) {
            int a=4*(y*w+x)+3;
            if (mask[a]!=0) continue;
            if (x>0 && mask[a-4]!=0 || x+1<w && mask[a+4]!=0 ||
                y%h>0 && mask[a-4*w]!=0 || y%h+1<h && mask[a+4*w]!=0)
                Ink(pixels,w,x,y,0x241c39);
        }
    }

    // The native layout measures the portrait sprite, so keep its 43 px
    // footprint and sample the original illustration for the visible inset.
    static void Portrait(Bitmap sheet, bool detail) {
        int size=detail ? 164 : 43, inset=detail ? 0 : 1;
        using (var frame=new Bitmap(size,size)) {
            using (var canvas=Graphics.FromImage(frame)) {
                canvas.Clear(Color.FromArgb(39,25,42));
                canvas.InterpolationMode=InterpolationMode.HighQualityBicubic;
                canvas.PixelOffsetMode=PixelOffsetMode.Half;
                var dest=new Rectangle(inset,inset,size-2*inset,size-2*inset);
                canvas.DrawImage(sheet,dest,911,253,164,164,GraphicsUnit.Pixel);
            }
            var rgba=new byte[size*size*4];
            for (int y=0;y<size;y++) for (int x=0;x<size;x++)
                Ink(rgba,size,x,y,frame.GetPixel(x,y).ToArgb());
            var header=detail ? "portraitDetail 164 164 0 0 1 " : "portrait 43 43 21 21 1 ";
            Console.WriteLine(header+Convert.ToBase64String(rgba));
        }
    }

    // Keep the uploaded pixels intact, including fine lines and transparency.
    static void Sheet(string dir, string key, int w, int h, params string[] files) {
        var rgba=new byte[files.Length*w*h*4];
        int offset=0;
        foreach (string file in files) {
            using (var badge=new Bitmap(Path.Combine(dir,file))) {
                if (badge.Width!=w || badge.Height!=h)
                    throw new InvalidDataException("Unexpected image size for "+file);
                for (int y=0;y<h;y++) for (int x=0;x<w;x++) {
                    var pixel=badge.GetPixel(x,y);
                    rgba[offset++]=pixel.R;
                    rgba[offset++]=pixel.G;
                    rgba[offset++]=pixel.B;
                    rgba[offset++]=pixel.A;
                }
            }
        }
        Console.WriteLine("{0} {1} {2} {3} {4} {5} {6}",key,w,h,w/2,h/2,files.Length,Convert.ToBase64String(rgba));
    }

    static void Frame(Bitmap sheet, GraphicsPath mask, string part, int frames,
                      int left, int top, int width, int height, int w, int h, int ox, int oy) {
        const int steps=7;
        var rgba=new byte[frames*w*h*4];
        int dst=0;
        for (int f=0;f<frames;f++) {
            for (int v=0;v<h;v++) for (int u=0;u<w;u++) {
                double red=0, green=0, blue=0, weight=0, coverage=0;
                for (int b=0;b<steps;b++) for (int a=0;a<steps;a++) {
                    double x=left+(u+(a+.5)/steps)*width/w;
                    double y=top+(v+(b+.5)/steps)*height/h;
                    Pose(part,f,ref x,ref y);
                    if (!mask.IsVisible((float)x,(float)y)) continue;
                    Color sample=sheet.GetPixel((int)x,(int)y);
                    // Retain small saturated details such as the eyes and tassel.
                    int max=Math.Max(Math.Max(sample.R,sample.G),sample.B);
                    int min=Math.Min(Math.Min(sample.R,sample.G),sample.B);
                    double k=1+(max-min)/65.0;
                    red+=sample.R*k; green+=sample.G*k; blue+=sample.B*k;
                    weight+=k;
                    coverage++;
                }
                if (coverage>=steps*steps*.27) {
                    double edge=Math.Min(1,coverage/(steps*steps*.80));
                    double avg=(red+green+blue)/(weight*3);
                    double mid=(avg-168)*1.55+152;
                    rgba[dst]=Channel((mid+1.6*(red/weight-avg))*edge);
                    rgba[dst+1]=Channel((mid+1.6*(green/weight-avg))*edge);
                    rgba[dst+2]=Channel((mid+1.6*(blue/weight-avg)+5)*edge);
                    rgba[dst+3]=255;
                }
                dst+=4;
            }
        }
        // Collapse near-neutral JPEG shades into connected pixel-art clusters.
        // Keep the source colors for warm skin, gold, ribbons and the instrument.
        int[] silk={0x221d39,0x343251,0x4f4f77,0x71739a,0x989cc2,0xbfc3e2,0xe0e2f6,0xfffcff};
        for (int i=0;i<rgba.Length;i+=4) {
            if (rgba[i+3]==0) continue;
            int red=rgba[i], green=rgba[i+1], blue=rgba[i+2];
            if (red-green>12 || red-blue>10 || blue-red>58 || green-red>25) continue;
            int level=Math.Min(7,(red+2*green+blue)/128);
            Ink(rgba,w,i/4%w,i/4/w,silk[level]);
        }
        Details(rgba,part,w,h,frames);
        Contour(rgba,w,h,frames);
        Console.WriteLine("{0} {1} {2} {3} {4} {5} {6}",part,w,h,ox,oy,frames,Convert.ToBase64String(rgba));
    }

    public static void Export(string dir) {
        using (var stand=new Bitmap(Path.Combine(dir,"standing.jpg")))
        using (var play=new Bitmap(Path.Combine(dir,"playing.jpg")))
        using (var body=Outline(Standing))
        using (var seated=Outline(Playing)) {
            if (stand.Size!=new Size(1280,824) || play.Size!=stand.Size)
                throw new InvalidDataException("Expected the supplied 1280x824 screenshots.");
            Frame(stand,body,"idle",3,218,304,190,280,19,28,11,27);
            Frame(stand,body,"walk",6,218,304,190,280,19,28,11,27);
            Frame(play,seated,"play",4,198,342,260,250,26,25,11,24);
            Frame(stand,body,"head",1,236,311,160,124,16,13,8,7);
        }
        using (var art=new Bitmap(Path.Combine(dir,"illustration.png"))) {
            if (art.Width!=1920 || art.Height!=1080)
                throw new InvalidDataException("Expected the supplied 1920x1080 outfit illustration.");
            Portrait(art,false);
            Portrait(art,true);
        }
        Sheet(dir,"mastery",50,45,"mastery-0.png","mastery-1.png","mastery-2.png","mastery-3.png");
        Sheet(dir,"skillIcons",128,128,"first-aid.png","enkephalin.png");
    }
}
