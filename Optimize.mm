#import <UIKit/UIKit.h>

@interface VoidstrapMenu : UIView
@property (nonatomic, strong) UIButton *circleButton;
@property (nonatomic, strong) UIScrollView *panel;
@property (nonatomic, strong) UILabel *infoLabel;
@end

@implementation VoidstrapMenu

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.userInteractionEnabled = NO;
        [self createUI];
    }
    return self;
}

// Logic: Write to the Roblox ClientSettings file
- (void)saveFlag:(NSString *)key value:(id)val {
    NSString *libPath = [NSSearchPathForDirectoriesInDomains(NSLibraryDirectory, NSUserDomainMask, YES) firstObject];
    NSString *settingsDir = [libPath stringByAppendingPathComponent:@"ClientSettings"];
    NSString *filePath = [settingsDir stringByAppendingPathComponent:@"ClientAppSettings.json"];

    NSFileManager *fm = [NSFileManager defaultManager];
    if (![fm fileExistsAtPath:settingsDir]) {
        [fm createDirectoryAtPath:settingsDir withIntermediateDirectories:YES attributes:nil error:nil];
    }

    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    if ([fm fileExistsAtPath:filePath]) {
        NSData *data = [NSData dataWithContentsOfFile:filePath];
        dict = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil] ?: [NSMutableDictionary dictionary];
    }
    
    dict[key] = val;
    NSData *finalData = [NSJSONSerialization dataWithJSONObject:dict options:NSJSONWritingPrettyPrinted error:nil];
    [finalData writeToFile:filePath atomically:YES];
}

- (void)addSwitch:(NSString *)title y:(CGFloat)y action:(SEL)selector {
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(20, y, 160, 30)];
    lbl.text = title;
    lbl.textColor = [UIColor whiteColor];
    lbl.font = [UIFont boldSystemFontOfSize:13];
    [self.panel addSubview:lbl];

    UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectMake(200, y, 0, 0)];
    sw.onTintColor = [UIColor systemPurpleColor];
    sw.transform = CGAffineTransformMakeScale(0.8, 0.8);
    [sw addTarget:self action:selector forControlEvents:UIControlEventValueChanged];
    [self.panel addSubview:sw];
}

- (void)createUI {
    // Purple 𝔅 Button
    self.circleButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.circleButton.frame = CGRectMake(50, 150, 55, 55);
    self.circleButton.backgroundColor = [UIColor systemPurpleColor];
    self.circleButton.layer.cornerRadius = 27.5;
    [self.circleButton setTitle:@"𝔅" forState:UIControlStateNormal];
    [self.circleButton addTarget:self action:@selector(toggle) forControlEvents:UIControlEventTouchUpInside];
    [self.circleButton addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pan:)]];
    [self addSubview:self.circleButton];

    // Main Panel
    self.panel = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, 270, 380)];
    self.panel.center = self.center;
    self.panel.backgroundColor = [UIColor colorWithRed:0.03 green:0.03 blue:0.05 alpha:0.98];
    self.panel.layer.cornerRadius = 15;
    self.panel.layer.borderColor = [UIColor systemPurpleColor].CGColor;
    self.panel.layer.borderWidth = 2;
    self.panel.alpha = 0;
    
    UILabel *t = [[UILabel alloc] initWithFrame:CGRectMake(0, 10, 270, 30)];
    t.text = @"VOIDSTRAP MOBILE";
    t.textAlignment = NSTextAlignmentCenter;
    t.textColor = [UIColor systemPurpleColor];
    t.font = [UIFont fontWithName:@"Courier-Bold" size:20];
    [self.panel addSubview:t];

    [self addSwitch:@"999 FPS UNLOCK" y:60 action:@selector(fps:)];
    [self addSwitch:@"NO TEXTURES" y:100 action:@selector(tex:)];
    [self addSwitch:@"VRS (PERF BOOST)" y:140 action:@selector(vrs:)];
    [self addSwitch:@"DISABLE GUI" y:180 action:@selector(gui:)];

    // Kill/Apply Button
    UIButton *apply = [UIButton buttonWithType:UIButtonTypeSystem];
    apply.frame = CGRectMake(35, 230, 200, 40);
    apply.backgroundColor = [UIColor systemPurpleColor];
    [apply setTitle:@"APPLY & RESTART" forState:UIControlStateNormal];
    [apply setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    apply.layer.cornerRadius = 10;
    [apply addTarget:self action:@selector(killApp) forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:apply];

    [self addSubview:self.panel];
}

- (void)fps:(UISwitch *)s { [self saveFlag:@"DFIntTaskSchedulerTargetFps" value:s.isOn ? @999 : @60]; }
- (void)tex:(UISwitch *)s { [self saveFlag:@"DFFlagDebugDisableOptimizedTextureTarget" value:s.isOn ? @"True" : @"False"]; }
- (void)vrs:(UISwitch *)s { [self saveFlag:@"FFlagVariableRateShadingEnabled" value:s.isOn ? @"True" : @"False"]; }
- (void)gui:(UISwitch *)s { [self saveFlag:@"FFlagDebugDisableGui" value:s.isOn ? @"True" : @"False"]; }

- (void)killApp { exit(0); }
- (void)toggle { [UIView animateWithDuration:0.2 animations:^{ self.panel.alpha = (self.panel.alpha == 0) ? 1 : 0; }]; }
- (void)pan:(UIPanGestureRecognizer *)p { self.circleButton.center = [p locationInView:self]; }

@end

__attribute__((constructor)) static void init() {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 4 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        UIWindow *w = [[UIApplication sharedApplication] keyWindow];
        [w addSubview:[[VoidstrapMenu alloc] initWithFrame:w.bounds]];
    });
}
