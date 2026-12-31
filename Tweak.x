#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

static char kCC26RimLayerKey;

@interface CCUIContentModuleContainerView : UIView
@end

@interface CCUIContinuousSliderView : UIView
@end

@interface CCUIControlCenterMaterialView : UIView
@end

static void applyCC26LiquidGlass(UIView *view, CGFloat radius) {
    if (!view || CGRectIsEmpty(view.bounds)) return;

    CALayer *layer = view.layer;
    layer.cornerRadius = radius;
    layer.cornerCurve = kCACornerCurveContinuous;
    layer.masksToBounds = NO;

    // Đổ bóng mềm tối ưu GPU bằng shadowPath để giữ 60fps trên iPhone 7
    layer.shadowColor = [UIColor blackColor].CGColor;
    layer.shadowOpacity = 0.24;
    layer.shadowRadius = 12.0;
    layer.shadowOffset = CGSizeMake(0, 5);
    layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:view.bounds cornerRadius:radius].CGPath;

    // Lớp viền sáng phản chiếu kiểu kính lỏng (Specular Rim Light)
    CAGradientLayer *rimLayer = objc_getAssociatedObject(view, &kCC26RimLayerKey);
    if (!rimLayer) {
        rimLayer = [CAGradientLayer layer];
        rimLayer.colors = @[
            (id)[[UIColor whiteColor] colorWithAlphaComponent:0.55].CGColor,
            (id)[[UIColor whiteColor] colorWithAlphaComponent:0.12].CGColor,
            (id)[[UIColor whiteColor] colorWithAlphaComponent:0.05].CGColor,
            (id)[[UIColor whiteColor] colorWithAlphaComponent:0.32].CGColor
        ];
        rimLayer.startPoint = CGPointMake(0.0, 0.0);
        rimLayer.endPoint = CGPointMake(1.0, 1.0);

        CAShapeLayer *mask = [CAShapeLayer layer];
        mask.fillColor = [UIColor clearColor].CGColor;
        mask.strokeColor = [UIColor whiteColor].CGColor;
        mask.lineWidth = 1.1;
        rimLayer.mask = mask;

        [layer addSublayer:rimLayer];
        objc_setAssociatedObject(view, &kCC26RimLayerKey, rimLayer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    rimLayer.frame = view.bounds;
    CAShapeLayer *mask = (CAShapeLayer *)rimLayer.mask;
    CGRect insetBounds = CGRectInset(view.bounds, 0.55, 0.55);
    mask.path = [UIBezierPath bezierPathWithRoundedRect:insetBounds cornerRadius:MAX(0, radius - 0.55)].CGPath;
}

static void animateSpringScale(UIView *view, CGFloat scale, CGFloat duration, CGFloat damping, CGFloat velocity) {
    [UIView animateWithDuration:duration
                          delay:0
         usingSpringWithDamping:damping
          initialSpringVelocity:velocity
                        options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction
                     animations:^{
        view.transform = (scale == 1.0) ? CGAffineTransformIdentity : CGAffineTransformMakeScale(scale, scale);
    } completion:nil];
}

%hook CCUIContentModuleContainerView

- (void)layoutSubviews {
    %orig;
    CGFloat minSide = MIN(self.bounds.size.width, self.bounds.size.height);
    CGFloat targetRadius = MIN(minSide * 0.36, 34.0);
    applyCC26LiquidGlass(self, targetRadius);
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    %orig;
    animateSpringScale(self, 0.91, 0.22, 0.62, 0.9);
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    %orig;
    animateSpringScale(self, 1.0, 0.48, 0.46, 1.25);
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    %orig;
    animateSpringScale(self, 1.0, 0.42, 0.52, 0.9);
}

%end

%hook CCUIContinuousSliderView

- (void)layoutSubviews {
    %orig;
    CGFloat radius = MIN(self.bounds.size.width, self.bounds.size.height) * 0.48;
    self.layer.cornerRadius = radius;
    self.layer.cornerCurve = kCACornerCurveContinuous;
    self.layer.borderWidth = 0.8;
    self.layer.borderColor = [[UIColor whiteColor] colorWithAlphaComponent:0.28].CGColor;
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    %orig;
    animateSpringScale(self, 1.04, 0.24, 0.58, 0.9);
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    %orig;
    animateSpringScale(self, 1.0, 0.45, 0.50, 1.1);
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    %orig;
    animateSpringScale(self, 1.0, 0.40, 0.55, 0.9);
}

%end
