#import <UIKit/UIKit.h>

extern void KMount(void);
extern void KFeatStart(void);

static void boot(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2ull * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{ KFeatStart(); KMount(); });
}

%ctor {
    %init;
    [[NSNotificationCenter defaultCenter]
        addObserverForName:UIApplicationDidFinishLaunchingNotification
                    object:nil queue:nil
                usingBlock:^(NSNotification *n){ boot(); }];
}
