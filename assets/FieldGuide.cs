// Original pixel art for the manual, its projected pages and short spell accents.
// Coordinates and pivot are in game pixels. The HUD and held item share one book.
using System;
using System.Collections.Generic;

public static class FieldGuide {
    static readonly Dictionary<char,int> Pigments = new Dictionary<char,int> {
        {'#',0x1b132e}, {'d',0x30254c}, {'n',0x33406c}, {'v',0x536396},
        {'s',0x8197c3}, {'a',0xd5faff}, {'w',0xfffdf1}, {'p',0xf8e3b7},
        {'t',0xb98e7e}, {'b',0x72516b}, {'g',0xf0ae55}, {'y',0xffeb8d},
        {'o',0xaa563d}, {'r',0xed4359}, {'l',0x8f213d}, {'c',0x49edec},
        {'m',0x1988ae}, {'u',0x3a88da}, {'h',0x57ffc0}, {'j',0x18887b}
    };

    static void Emit(string name, int x, int y, params string[] lines) {
        int w=lines[0].Length;
        var bytes=new byte[w*lines.Length*4];
        int i=0;
        foreach (string line in lines) {
            if (line.Length!=w) throw new FormatException("Bad row in "+name+": "+line);
            foreach (char ch in line) {
                if (ch!='.') {
                    int rgb=Pigments[ch];
                    bytes[i]=(byte)(rgb>>16);
                    bytes[i+1]=(byte)(rgb>>8);
                    bytes[i+2]=(byte)rgb;
                    bytes[i+3]=255;
                }
                i+=4;
            }
        }
        Console.WriteLine("{0} {1} {2} {3} {4} 1 {5}",name,w,lines.Length,x,y,Convert.ToBase64String(bytes));
    }

    public static void Export() {
        // Shared soft falloff, tinted by the page, the strings or the heal.
        var halo=new byte[41*41*4];
        for (int y=-20;y<=20;y++) for (int x=-20;x<=20;x++) {
            double amount=Math.Max(0,1-Math.Sqrt(x*x+y*y)/20);
            int p=4*((y+20)*41+x+20);
            halo[p]=halo[p+1]=halo[p+2]=255;
            halo[p+3]=(byte)(255*amount*amount);
        }
        Console.WriteLine("halo 41 41 20 20 1 "+Convert.ToBase64String(halo));
        Emit("manual",8,8,
            "....##########..",
            "...#vgnyyyggog#.",
            "..#gdnvvvvvngg#.",
            "..#yndnnncnndn#.",
            "..#vdnnncamnnn#.",
            "..#vdngcaawmgn#.",
            "..#gdnnmcacnnn#.",
            "..#yndnnmmnnvn#.",
            "..#vdnvnngnnvn#.",
            "..#vdngyvnvngg#.",
            "..#g#dddddddd#..",
            "..#twwwwpprwpp#.",
            "..#bptppttrppt#.",
            "...#dnnnn#rlnd#.",
            "....######r###..",
            ".........#l#....");
        Emit("openBook",10,7,
            "..#ttt........ttt#..",
            ".#wwwwtt....ttwwww#.",
            ".#wppwwwt..twwwppw#.",
            "#nwtttppwttwppcttwv#",
            "#nwpppppwtpwpcpppwv#",
            "#nwttpppwtpwccacpwv#",
            "#nwpppppwtpwpcpppwv#",
            "#vwwwwppwtpwppwwwwn#",
            "#yndddwwwppwwwdddng#",
            ".####ngnnrrnngn####.",
            ".....####rl####.....",
            ".........r#.........");
        Emit("feather",5,5,
            ".......ccm",
            ".....caawm",
            "....cawwwm",
            "...cawwwcm",
            "..caawwmm.",
            ".cawwcsm..",
            ".cwwcm....",
            ".acm......",
            "cm........");
        Emit("wisp",11,5,
            ".........ccc...........",
            ".......caawaac.........",
            "......cawwwwwac........",
            ".....cawwccawac........",
            "....cawwcaacwwc..ccc...",
            "..ccawwwcwwwwaccaawac..",
            ".caawwwwwaaacwwwwwwwaac",
            "cwwwwaaaaaaaaaaaaacccc.",
            ".cccccmmmmmmcccccc.....");
        Emit("star",4,4,
            "....a....",
            "....c....",
            "....w....",
            "...awa...",
            "acwwywwca",
            "...awa...",
            "....w....",
            "....c....",
            "....a....");
        Emit("cross",4,4,
            "...jjj...",
            "..jwhhj..",
            "..jwhhj..",
            "jjjwhhjjj",
            "jwwwwwhhj",
            "jhhhhhhhj",
            "..jwhhj..",
            "..jhhhj..",
            "...jjj...");
        Emit("note",4,5,
            ".....ya.",
            "...yyyc.",
            "..yg..c.",
            "..g...c.",
            "..g..acc",
            ".yy..cc.",
            "agg.....",
            "cg......");
        Emit("sword",5,5,
            ".......##.",
            "......#aw#",
            ".....#aw#.",
            "....#aw#..",
            ".#.#ac#...",
            "#yguc#....",
            ".#yg#.....",
            ".#ngy#....",
            "#g#.#.....",
            ".#........");
    }
}
