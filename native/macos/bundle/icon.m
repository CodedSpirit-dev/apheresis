// Draws the icon of the program: an aperture of six blades. It obeys the grid of Apple, a tile of 824 points in 1024.
// `make_app.sh` runs this code, which is not part of the program.

#import <AppKit/AppKit.h>

enum { CANVAS = 1024, TILE = 824, BLADES = 6 };

static NSColor *grey(CGFloat white) { return [NSColor colorWithSRGBRed:white green:white blue:white * 1.02 alpha:1]; }

static NSPoint around(CGFloat radius, CGFloat degrees) {
    CGFloat angle = degrees * M_PI / 180;
    return NSMakePoint(CANVAS / 2 + radius * cos(angle), CANVAS / 2 + radius * sin(angle));
}

static void draw_tile(void) {
    CGFloat edge = (CANVAS - TILE) / 2.0;
    NSBezierPath *tile = [NSBezierPath bezierPathWithRoundedRect:NSMakeRect(edge, edge, TILE, TILE) xRadius:185 yRadius:185];
    [NSGraphicsContext saveGraphicsState];
    NSShadow *shadow = [NSShadow new];
    shadow.shadowColor = [NSColor colorWithWhite:0 alpha:0.3];
    shadow.shadowBlurRadius = 20;
    shadow.shadowOffset = NSMakeSize(0, -10);
    [shadow set];
    [grey(0.12) setFill];
    [tile fill];
    [NSGraphicsContext restoreGraphicsState];
    [[[NSGradient alloc] initWithStartingColor:grey(0.10) endingColor:grey(0.24)] drawInBezierPath:tile angle:90];
}

/// Each blade goes from the rim to one side of the opening, and covers the next blade.
static void draw_aperture(CGFloat rim, CGFloat opening) {
    NSRect circle = NSMakeRect(CANVAS / 2 - rim, CANVAS / 2 - rim, rim * 2, rim * 2);
    [NSGraphicsContext saveGraphicsState];
    [[NSBezierPath bezierPathWithOvalInRect:circle] addClip];
    for (int i = 0; i < BLADES; i++) {
        CGFloat turn = i * 360.0 / BLADES;
        NSBezierPath *blade = [NSBezierPath bezierPath];
        [blade moveToPoint:around(opening, turn)];
        [blade lineToPoint:around(opening, turn + 60)];
        [blade lineToPoint:around(rim * 1.6, turn + 88)];
        [blade lineToPoint:around(rim * 1.6, turn + 28)];
        [blade closePath];
        [grey(0.95 - 0.07 * (i % 3)) setFill];
        [blade fill];
        [grey(0.14) setStroke];
        blade.lineWidth = 12;
        blade.lineJoinStyle = NSLineJoinStyleRound;
        [blade stroke];
    }
    [NSGraphicsContext restoreGraphicsState];
}

/// The color of the stars of the program, visible through the opening.
static void draw_opening(CGFloat opening) {
    NSBezierPath *hole = [NSBezierPath bezierPath];
    for (int i = 0; i < BLADES; i++) {
        NSPoint corner = around(opening, i * 60);
        if (i == 0) [hole moveToPoint:corner]; else [hole lineToPoint:corner];
    }
    [hole closePath];
    [[NSColor colorWithSRGBRed:0.89 green:0.70 blue:0.25 alpha:1] setFill];
    [hole fill];
}

static bool write_png(NSString *folder, int points, int scale) {
    int side = points * scale;
    NSBitmapImageRep *image = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:side pixelsHigh:side
        bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
    NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithBitmapImageRep:image];
    NSAffineTransform *fit = [NSAffineTransform transform];
    [fit scaleBy:side / (CGFloat)CANVAS];
    [fit concat];
    draw_tile();
    draw_opening(118);
    draw_aperture(290, 110);
    NSString *name = [NSString stringWithFormat:@"icon_%dx%d%@.png", points, points, scale == 2 ? @"@2x" : @""];
    NSData *png = [image representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
    return [png writeToFile:[folder stringByAppendingPathComponent:name] atomically:YES];
}

int main(int argc, char **argv) {
    if (argc != 2) return 2;
    @autoreleasepool {
        int sizes[] = {16, 32, 128, 256, 512};
        for (int i = 0; i < 5; i++) {
            for (int scale = 1; scale <= 2; scale++) if (!write_png(@(argv[1]), sizes[i], scale)) return 1;
        }
    }
    return 0;
}
