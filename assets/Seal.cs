using System;

// The radius and four broken strings are the same for every use of the book.
// Lay out 51 positions (ticks 0..50) in a single texture, including both ends.
public static class Seal {
    const int Columns = 9, W = 70, H = 26;
    const int Width = Columns * W;
    const double Radians = Math.PI / 180;

    static void Arc(byte[] rgba, int x, int y, double radius, double angle,
                    double sweep, int rgb, byte alpha) {
        int steps = (int)Math.Ceiling(sweep / 12);
        int px = 0, py = 0;
        for (int i = 0; i <= steps; i++) {
            double a = (angle + sweep * i / steps) * Radians;
            int nx = x + (int)Math.Round(radius * Math.Cos(a));
            int ny = y + (int)Math.Round(radius * .32 * Math.Sin(a));
            int length = Math.Max(Math.Abs(nx - px), Math.Abs(ny - py));
            if (i > 0) for (int j = 0; j <= length; j++) {
                double t = length == 0 ? 0 : (double)j / length;
                int xx = px + (int)Math.Round((nx - px) * t);
                int yy = py + (int)Math.Round((ny - py) * t);
                int p = 4 * (yy * Width + xx);
                rgba[p] = (byte)(rgb >> 16);
                rgba[p+1] = (byte)(rgb >> 8);
                rgba[p+2] = (byte)rgb;
                rgba[p+3] = alpha;
            }
            px = nx;
            py = ny;
        }
    }

    public static void Export() {
        const int height = H * 6;
        byte[] rgba = new byte[Width * height * 4];
        for (int frame = 0; frame <= 50; frame++) {
            int x = frame % Columns * W + W / 2;
            int y = frame / Columns * H + H / 2;
            double t = frame / 50.0, open = Math.Min(1, t * 3.5);
            double r = 8 + 21 * open * open * (3 - 2 * open) + 5 * t;
            for (int i = 0; i < 3; i++) {
                double outer = 110 * t + 120 * i, inner = 60 - 110 * t + 120 * i;
                Arc(rgba, x, y+1, r, outer, 103, 0x312662, 219);
                Arc(rgba, x, y, r, outer, 102, 0x54d3ff, 255);
                Arc(rgba, x, y, r-5, inner, 76, 0xffc762, 255);
                Arc(rgba, x, y-1, r-6, inner, 65, 0xe9ffff, 204);
            }
        }
        Console.WriteLine("seal {0} {1} 0 0 1 {2}", Width, height, Convert.ToBase64String(rgba));
    }
}
