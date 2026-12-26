// Lớp phủ giọt mưa cho iOS. Chạm 2 lần bằng 3 ngón để bật/tắt.
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

static const CGFloat kVungKinh = 0.7;   // mưa phủ 70% phía trên màn hình
static const int kGiotDung = 140;
static const int kGiotChay = 12;

static CGFloat Rnd(CGFloat a, CGFloat b) {
    return a + (b - a) * (arc4random_uniform(10000) / 10000.0);
}

// Vẽ một giọt nước: viền tối, đáy sáng, đốm phản chiếu
static UIImage *AnhGiot(void) {
    CGSize s = CGSizeMake(64, 64);
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:s];
    return [r imageWithActions:^(UIGraphicsImageRendererContext *c) {
        CGContextRef g = c.CGContext;
        CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
        CGFloat mau[] = { 1,1,1,0.05,  0.2,0.25,0.3,0.25,  0,0,0,0.5,  0,0,0,0 };
        CGFloat vt[] = { 0, 0.7, 0.92, 1 };
        CGGradientRef gr = CGGradientCreateWithColorComponents(cs, mau, vt, 4);
        CGContextDrawRadialGradient(g, gr, CGPointMake(32, 28), 0, CGPointMake(32, 32), 31, 0);
        [[UIColor colorWithWhite:1 alpha:0.35] setFill];
        CGContextFillEllipseInRect(g, CGRectMake(20, 42, 24, 10));
        [[UIColor colorWithWhite:1 alpha:0.9] setFill];
        CGContextFillEllipseInRect(g, CGRectMake(18, 14, 11, 8));
        CGGradientRelease(gr);
        CGColorSpaceRelease(cs);
    }];
}

@interface MKXView : UIView
@end

@implementation MKXView

- (CALayer *)themGiot:(CGFloat)d tai:(CGPoint)p anh:(UIImage *)img {
    CALayer *l = [CALayer layer];
    l.contents = (__bridge id)img.CGImage;
    l.bounds = CGRectMake(0, 0, d, d * 1.15);
    l.position = p;
    l.opacity = 0;
    [self.layer addSublayer:l];
    return l;
}

- (void)taoMua {
    self.layer.sublayers = nil;
    UIImage *img = AnhGiot();
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height * kVungKinh;
    CFTimeInterval now = CACurrentMediaTime();

    for (int i = 0; i < kGiotDung; i++) {
        CALayer *l = [self themGiot:Rnd(4, 15) tai:CGPointMake(Rnd(0, w), Rnd(0, h)) anh:img];
        CAKeyframeAnimation *a = [CAKeyframeAnimation animationWithKeyPath:@"opacity"];
        a.values = @[@0, @1, @0.9, @0];
        a.keyTimes = @[@0, @0.03, @0.7, @1];
        a.duration = Rnd(6, 16);
        a.beginTime = now - Rnd(0, 16);
        a.repeatCount = HUGE_VALF;
        a.removedOnCompletion = NO;
        [l addAnimation:a forKey:@"mo"];
    }

    for (int i = 0; i < kGiotChay; i++) {
        CGFloat x = Rnd(0, w), y = Rnd(0, h * 0.4);
        CALayer *l = [self themGiot:Rnd(14, 22) tai:CGPointMake(x, y) anh:img];
        UIBezierPath *path = [UIBezierPath bezierPath];
        [path moveToPoint:CGPointMake(x, y)];
        for (int k = 0; k < 4; k++) {
            y += (h - y) * 0.3;
            x += Rnd(-9, 9);
            [path addLineToPoint:CGPointMake(x, y)];
        }
        CAKeyframeAnimation *m = [CAKeyframeAnimation animationWithKeyPath:@"position"];
        m.path = path.CGPath;
        CAKeyframeAnimation *o = [CAKeyframeAnimation animationWithKeyPath:@"opacity"];
        o.values = @[@0, @1, @1, @0];
        o.keyTimes = @[@0, @0.1, @0.85, @1];
        CAAnimationGroup *nhom = [CAAnimationGroup animation];
        nhom.animations = @[m, o];
        nhom.duration = Rnd(2, 6);
        nhom.beginTime = now - Rnd(0, 6);
        nhom.repeatCount = HUGE_VALF;
        nhom.removedOnCompletion = NO;
        [l addAnimation:nhom forKey:@"chay"];
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self taoMua];
}

- (void)batTat {
    self.hidden = !self.hidden;
}

@end

static void GanLopPhu(void) {
    UIWindow *win = nil;
    for (UIWindow *w in UIApplication.sharedApplication.windows)
        if (w.isKeyWindow) { win = w; break; }

    if (!win) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1 * NSEC_PER_SEC),
                       dispatch_get_main_queue(), ^{ GanLopPhu(); });
        return;
    }

    MKXView *v = [[MKXView alloc] initWithFrame:win.bounds];
    v.userInteractionEnabled = NO;
    v.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    v.layer.zPosition = 9999;
    [win addSubview:v];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:v action:@selector(batTat)];
    tap.numberOfTouchesRequired = 3;
    tap.numberOfTapsRequired = 2;
    tap.cancelsTouchesInView = NO;
    [win addGestureRecognizer:tap];
}

__attribute__((constructor)) static void KhoiDong(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 4 * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{ GanLopPhu(); });
}
