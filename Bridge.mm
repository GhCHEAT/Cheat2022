#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "Features.hpp"

extern UIViewController *KMakeOverlay(void);

@interface KWindow : UIWindow @end
@implementation KWindow
- (UIView *)hitTest:(CGPoint)p withEvent:(UIEvent *)e {
    UIView *v = [super hitTest:p withEvent:e];
    return (v == self.rootViewController.view) ? nil : v;
}
@end

static KWindow *gW;

void KMount(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindowScene *sc = nil;
        for (UIScene *s in UIApplication.sharedApplication.connectedScenes)
            if ([s isKindOfClass:UIWindowScene.class] &&
                s.activationState == UISceneActivationStateForegroundActive) sc = (UIWindowScene *)s;
        if (!sc) { dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC),
                    dispatch_get_main_queue(), ^{ KMount(); }); return; }
        if (gW) return;
        gW = [[KWindow alloc] initWithWindowScene:sc];
        gW.frame = sc.coordinateSpace.bounds;
        gW.windowLevel = UIWindowLevelAlert + 1;
        gW.backgroundColor = UIColor.clearColor;
        gW.rootViewController = KMakeOverlay();
        gW.hidden = NO;
    });
}
