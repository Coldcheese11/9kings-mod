#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <mach-o/dyld.h>
#import <dlfcn.h>
#import <stdint.h>

// ===== DIA CHI RVA TU IL2CPP.JSON (9 KINGS v1.0.7) =====
#define VA_PTR_TO_STR          0x681b29c
#define VA_RES_LOAD            0x7e29c54
#define VA_OBJ_INSTANTIATE     0x7e3db60
#define VA_OBJ_DESTROY         0x7e3e6d8
#define VA_SET_TIMESCALE       0x7e46dbc

#define VA_UNLOCK_ALL_KINGS    0x02208F20
#define VA_UNLOCK_ALL_PERKS    0x02209414
#define VA_ENABLE_GODLIKE      0x022A7BA0
#define VA_INF_LIFES           0x022A7DFC
#define VA_INSTANT_WIN         0x022A7EB8
#define VA_MODIFY_CURRENCY     0x023DF8CC
#define VA_CONSOLE_GET_ONSCR   0x0227AAB4
#define VA_CONSOLE_SET_ONSCR   0x0227AB30

#define HAS_STATIC_GOLD        0

static const char *kConsolePaths[] = {
    "console_mobile",
    "GameConsoleMobile",
    "console",
    "Console",
    "GameConsole",
    "GameConsoleCommandRegistry",
    "Prefabs/GameConsoleMobile",
    "Console/GameConsoleMobile",
    "UI/GameConsoleMobile",
    "Prefabs/UI/GameConsoleMobile",
    "Prefabs/Console/GameConsoleMobile",
    NULL
};

static uintptr_t getUnitySlide(void) {
    static uintptr_t slide = 0;
    if (slide != 0) return slide;
    uint32_t count = _dyld_image_count();
    for (uint32_t i = 0; i < count; i++) {
        const char *name = _dyld_get_image_name(i);
        if (name && strstr(name, "UnityFramework.framework/UnityFramework")) {
            slide = (uintptr_t)_dyld_get_image_vmaddr_slide(i);
            break;
        }
    }
    return slide;
}

static void *makeIl2CppString(const char *cstr) {
    typedef void *(*fn_il2cpp_string_new)(const char *);
    static fn_il2cpp_string_new sym = NULL;
    static BOOL checked = NO;
    if (!checked) {
        checked = YES;
        sym = (fn_il2cpp_string_new)dlsym(RTLD_DEFAULT, "il2cpp_string_new");
    }
    if (sym) return sym(cstr);

    uintptr_t base = getUnitySlide();
    if (base && VA_PTR_TO_STR != 0) {
        typedef void *(*fn_ptr_to_str)(const char *, void *);
        return ((fn_ptr_to_str)(base + VA_PTR_TO_STR))(cstr, NULL);
    }
    return NULL;
}

static UIWindow *getActiveWindow(void) {
    UIApplication *app = [UIApplication sharedApplication];
    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in app.connectedScenes) {
            if (scene.activationState == UISceneActivationStateForegroundActive &&
                [scene isKindOfClass:[UIWindowScene class]]) {
                UIWindowScene *ws = (UIWindowScene *)scene;
                for (UIWindow *w in ws.windows) {
                    if (w.isKeyWindow) return w;
                }
                if (ws.windows.count > 0) return ws.windows.firstObject;
            }
        }
    }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    return app.keyWindow ?: app.windows.firstObject;
#pragma clang diagnostic pop
}

@interface NineKingsModManager : NSObject
@property (nonatomic, strong) UIButton *homeBtn;
@property (nonatomic, strong) UIView *panelView;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *godBtn;
@property (nonatomic, strong) UIButton *livesBtn;
@property (nonatomic, strong) UIButton *speedBtn;
@property (nonatomic, assign) BOOL godOn;
@property (nonatomic, assign) BOOL livesOn;
@property (nonatomic, assign) int speedIdx;
@property (nonatomic, assign) void *spawnedConsole;
+ (instancetype)shared;
- (void)setupUI;
@end

@implementation NineKingsModManager

+ (instancetype)shared {
    static NineKingsModManager *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[NineKingsModManager alloc] init];
    });
    return inst;
}

- (void)showStatus:(NSString *)msg {
    self.statusLabel.text = msg;
}

- (UIButton *)makeMenuButton:(NSString *)title color:(UIColor *)bg action:(SEL)sel y:(CGFloat)y width:(CGFloat)w {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = CGRectMake(12, y, w - 24, 38);
    btn.backgroundColor = bg;
    btn.layer.cornerRadius = 10;
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont boldSystemFontOfSize:13.5];
    [btn addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    return btn;
}

- (void)setupUI {
    UIWindow *win = getActiveWindow();
    if (!win) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self setupUI];
        });
        return;
    }

    if (self.homeBtn) {
        if (self.homeBtn.superview != win) {
            [win addSubview:self.homeBtn];
            [win addSubview:self.panelView];
        }
        [win bringSubviewToFront:self.homeBtn];
        if (!self.panelView.hidden) [win bringSubviewToFront:self.panelView];
        return;
    }

    // 1. Nut tron noi kieu nut Home (AssistiveTouch)
    CGFloat btnSize = 52.0;
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = CGRectMake(24, 90, btnSize, btnSize);
    btn.backgroundColor = [UIColor colorWithRed:0.08 green:0.08 blue:0.11 alpha:0.84];
    btn.layer.cornerRadius = btnSize / 2.0;
    btn.layer.borderWidth = 2.0;
    btn.layer.borderColor = [UIColor colorWithRed:0.95 green:0.76 blue:0.25 alpha:0.95].CGColor;
    btn.layer.shadowColor = [UIColor blackColor].CGColor;
    btn.layer.shadowOpacity = 0.55;
    btn.layer.shadowRadius = 6.0;
    btn.layer.shadowOffset = CGSizeMake(0, 2);
    [btn setTitle:@"9K" forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor colorWithRed:1.0 green:0.84 blue:0.32 alpha:1.0] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [btn addTarget:self action:@selector(togglePanel) forControlEvents:UIControlEventTouchUpInside];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [btn addGestureRecognizer:pan];
    self.homeBtn = btn;

    // 2. Bang Menu Mod noi
    CGFloat pw = 330.0;
    CGFloat ph = 310.0;
    UIView *panel = [[UIView alloc] initWithFrame:CGRectMake(0, 0, pw, ph)];
    panel.center = CGPointMake(win.bounds.size.width / 2.0, win.bounds.size.height / 2.0);
    panel.backgroundColor = [UIColor colorWithRed:0.09 green:0.09 blue:0.13 alpha:0.95];
    panel.layer.cornerRadius = 16;
    panel.layer.borderWidth = 1.6;
    panel.layer.borderColor = [UIColor colorWithRed:0.95 green:0.76 blue:0.25 alpha:0.9].CGColor;
    panel.hidden = YES;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(14, 10, pw - 60, 26)];
    title.text = @"9 KINGS MOD MENU";
    title.textColor = [UIColor colorWithRed:1.0 green:0.84 blue:0.32 alpha:1.0];
    title.font = [UIFont boldSystemFontOfSize:15];
    [panel addSubview:title];

    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    closeBtn.frame = CGRectMake(pw - 40, 8, 30, 30);
    [closeBtn setTitle:@"✕" forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor lightGrayColor] forState:UIControlStateNormal];
    closeBtn.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [closeBtn addTarget:self action:@selector(togglePanel) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:closeBtn];

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 42, pw, ph - 74)];
    scroll.showsVerticalScrollIndicator = YES;
    [panel addSubview:scroll];

    CGFloat y = 4;
    CGFloat gap = 45;

    [scroll addSubview:[self makeMenuButton:@"Mở / Đóng Bảng Mod Gốc (Full Chức Năng)"
                                      color:[UIColor colorWithRed:0.78 green:0.55 blue:0.10 alpha:1.0]
                                     action:@selector(onToggleGameConsole) y:y width:pw]];
    y += gap;

    [scroll addSubview:[self makeMenuButton:@"Mở Khóa Toàn Bộ Các Vị Vua (Lưu Save)"
                                      color:[UIColor colorWithRed:0.20 green:0.48 blue:0.78 alpha:1.0]
                                     action:@selector(onUnlockAllKings) y:y width:pw]];
    y += gap;

    [scroll addSubview:[self makeMenuButton:@"Mở Khóa Toàn Bộ Perk (Lưu Save)"
                                      color:[UIColor colorWithRed:0.20 green:0.48 blue:0.78 alpha:1.0]
                                     action:@selector(onUnlockAllPerks) y:y width:pw]];
    y += gap;

#if HAS_STATIC_GOLD
    [scroll addSubview:[self makeMenuButton:@"+10.000 Vàng (Trong trận)"
                                      color:[UIColor colorWithRed:0.18 green:0.58 blue:0.32 alpha:1.0]
                                     action:@selector(onAddGold10k) y:y width:pw]];
    y += gap;

    [scroll addSubview:[self makeMenuButton:@"+999.999 Vàng (Vô hạn tiền)"
                                      color:[UIColor colorWithRed:0.15 green:0.50 blue:0.28 alpha:1.0]
                                     action:@selector(onAddGoldMax) y:y width:pw]];
    y += gap;
#endif

    self.godBtn = [self makeMenuButton:@"Bất Tử (Godlike): TẮT"
                                 color:[UIColor colorWithRed:0.28 green:0.28 blue:0.34 alpha:1.0]
                                action:@selector(onToggleGodlike) y:y width:pw];
    [scroll addSubview:self.godBtn];
    y += gap;

    self.livesBtn = [self makeMenuButton:@"Vô Hạn Mạng: TẮT"
                                   color:[UIColor colorWithRed:0.28 green:0.28 blue:0.34 alpha:1.0]
                                  action:@selector(onToggleLives) y:y width:pw];
    [scroll addSubview:self.livesBtn];
    y += gap;

    [scroll addSubview:[self makeMenuButton:@"Thắng Trận Ngay Lập Tức"
                                      color:[UIColor colorWithRed:0.65 green:0.22 blue:0.24 alpha:1.0]
                                     action:@selector(onInstantWin) y:y width:pw]];
    y += gap;

    self.speedBtn = [self makeMenuButton:@"Tốc Độ Game: 1x (Bấm để đổi)"
                                   color:[UIColor colorWithRed:0.35 green:0.28 blue:0.55 alpha:1.0]
                                  action:@selector(onCycleSpeed) y:y width:pw];
    [scroll addSubview:self.speedBtn];
    y += gap + 4;

    scroll.contentSize = CGSizeMake(pw, y);

    UILabel *st = [[UILabel alloc] initWithFrame:CGRectMake(12, ph - 28, pw - 24, 22)];
    st.text = @"Sẵn sàng — Kéo nút 9K ra góc tùy ý";
    st.textColor = [UIColor colorWithWhite:0.78 alpha:1.0];
    st.font = [UIFont systemFontOfSize:11.5];
    st.textAlignment = NSTextAlignmentCenter;
    [panel addSubview:st];
    self.statusLabel = st;
    self.panelView = panel;

    [win addSubview:panel];
    [win addSubview:btn];
}

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    UIWindow *win = self.homeBtn.superview ? (UIWindow *)self.homeBtn.superview : getActiveWindow();
    if (!win) return;
    CGPoint tr = [pan translationInView:win];
    CGPoint c = CGPointMake(self.homeBtn.center.x + tr.x, self.homeBtn.center.y + tr.y);
    [pan setTranslation:CGPointZero inView:win];

    UIEdgeInsets inset = win.safeAreaInsets;
    CGFloat half = self.homeBtn.bounds.size.width / 2.0;
    CGFloat minX = inset.left + half + 6;
    CGFloat maxX = win.bounds.size.width - inset.right - half - 6;
    CGFloat minY = inset.top + half + 6;
    CGFloat maxY = win.bounds.size.height - inset.bottom - half - 6;

    c.x = MAX(minX, MIN(maxX, c.x));
    c.y = MAX(minY, MIN(maxY, c.y));
    self.homeBtn.center = c;

    if (pan.state == UIGestureRecognizerStateEnded || pan.state == UIGestureRecognizerStateCancelled) {
        CGFloat snapX = (c.x < win.bounds.size.width / 2.0) ? minX : maxX;
        [UIView animateWithDuration:0.22 animations:^{
            self.homeBtn.center = CGPointMake(snapX, c.y);
        }];
    }
}

- (void)togglePanel {
    UIWindow *win = getActiveWindow();
    if (!win) return;
    self.panelView.hidden = !self.panelView.hidden;
    if (!self.panelView.hidden) {
        self.panelView.center = CGPointMake(win.bounds.size.width / 2.0, win.bounds.size.height / 2.0);
        [win bringSubviewToFront:self.panelView];
        [win bringSubviewToFront:self.homeBtn];
    }
}

// ===== CAC HAM GOI THANG VAO UNITYFRAMEWORK =====
- (void)onToggleGameConsole {
    uintptr_t base = getUnitySlide();
    if (!base || VA_RES_LOAD == 0 || VA_OBJ_INSTANTIATE == 0 || VA_OBJ_DESTROY == 0) {
        [self showStatus:@"Lỗi: Chưa nạp đủ địa chỉ Unity!"];
        return;
    }
    typedef bool (*fn_get_onscreen)(void *);
    typedef void (*fn_set_onscreen)(bool, void *);
    typedef void *(*fn_res_load)(void *, void *);
    typedef void *(*fn_instantiate)(void *, void *);
    typedef void (*fn_destroy)(void *, void *);

    bool onScreen = ((fn_get_onscreen)(base + VA_CONSOLE_GET_ONSCR))(NULL);
    if (onScreen && self.spawnedConsole != NULL) {
        ((fn_destroy)(base + VA_OBJ_DESTROY))(self.spawnedConsole, NULL);
        ((fn_set_onscreen)(base + VA_CONSOLE_SET_ONSCR))(false, NULL);
        self.spawnedConsole = NULL;
        [self showStatus:@"Đã đóng Bảng Mod Gốc!"];
        return;
    }

    for (int i = 0; kConsolePaths[i] != NULL; i++) {
        void *ilStr = makeIl2CppString(kConsolePaths[i]);
        if (!ilStr) break;
        void *prefab = ((fn_res_load)(base + VA_RES_LOAD))(ilStr, NULL);
        if (prefab != NULL) {
            self.spawnedConsole = ((fn_instantiate)(base + VA_OBJ_INSTANTIATE))(prefab, NULL);
            self.panelView.hidden = YES;
            [self showStatus:[NSString stringWithFormat:@"Đã mở: %s", kConsolePaths[i]]];
            return;
        }
    }
    [self showStatus:@"Không tải được Prefab, hãy dùng các nút bên dưới!"];
}

- (void)onUnlockAllKings {
    uintptr_t base = getUnitySlide();
    if (!base) return;
    typedef void (*fn_unlock_kings)(bool, void *);
    ((fn_unlock_kings)(base + VA_UNLOCK_ALL_KINGS))(true, NULL);
    [self showStatus:@"Đã mở khóa TOÀN BỘ VUA & lưu Save!"];
}

- (void)onUnlockAllPerks {
    uintptr_t base = getUnitySlide();
    if (!base) return;
    typedef int32_t (*fn_unlock_perks)(void *);
    int32_t cnt = ((fn_unlock_perks)(base + VA_UNLOCK_ALL_PERKS))(NULL);
    [self showStatus:[NSString stringWithFormat:@"Đã mở khóa TOÀN BỘ PERK (%d)!", cnt]];
}

#if HAS_STATIC_GOLD
- (void)addGold:(int64_t)amount {
    uintptr_t base = getUnitySlide();
    if (!base) return;
    typedef void (*fn_mod_gold)(int64_t, void *);
    ((fn_mod_gold)(base + VA_MODIFY_CURRENCY))(amount, NULL);
    [self showStatus:[NSString stringWithFormat:@"Đã cộng +%lld Vàng!", amount]];
}
- (void)onAddGold10k { [self addGold:10000]; }
- (void)onAddGoldMax { [self addGold:999999]; }
#endif

- (void)onToggleGodlike {
    uintptr_t base = getUnitySlide();
    if (!base) return;
    self.godOn = !self.godOn;
    typedef void (*fn_god)(bool, void *);
    ((fn_god)(base + VA_ENABLE_GODLIKE))(self.godOn, NULL);
    [self.godBtn setTitle:(self.godOn ? @"Bất Tử (Godlike): ĐANG BẬT" : @"Bất Tử (Godlike): TẮT") forState:UIControlStateNormal];
    self.godBtn.backgroundColor = self.godOn
        ? [UIColor colorWithRed:0.16 green:0.60 blue:0.30 alpha:1.0]
        : [UIColor colorWithRed:0.28 green:0.28 blue:0.34 alpha:1.0];
    [self showStatus:(self.godOn ? @"Đã BẬT Bất Tử!" : @"Đã TẮT Bất Tử!")];
}

- (void)onToggleLives {
    uintptr_t base = getUnitySlide();
    if (!base) return;
    self.livesOn = !self.livesOn;
    typedef void (*fn_lives)(bool, void *);
    ((fn_lives)(base + VA_INF_LIFES))(self.livesOn, NULL);
    [self.livesBtn setTitle:(self.livesOn ? @"Vô Hạn Mạng: ĐANG BẬT" : @"Vô Hạn Mạng: TẮT") forState:UIControlStateNormal];
    self.livesBtn.backgroundColor = self.livesOn
        ? [UIColor colorWithRed:0.16 green:0.60 blue:0.30 alpha:1.0]
        : [UIColor colorWithRed:0.28 green:0.28 blue:0.34 alpha:1.0];
    [self showStatus:(self.livesOn ? @"Đã BẬT Vô Hạn Mạng!" : @"Đã TẮT Vô Hạn Mạng!")];
}

- (void)onInstantWin {
    uintptr_t base = getUnitySlide();
    if (!base) return;
    typedef void (*fn_win)(void *);
    ((fn_win)(base + VA_INSTANT_WIN))(NULL);
    [self showStatus:@"Đã kích hoạt Thắng Trận Ngay!"];
}

- (void)onCycleSpeed {
    uintptr_t base = getUnitySlide();
    if (!base || VA_SET_TIMESCALE == 0) return;
    static const float speeds[3] = {1.0f, 2.0f, 4.0f};
    self.speedIdx = (self.speedIdx + 1) % 3;
    float s = speeds[self.speedIdx];
    typedef void (*fn_speed)(float, void *);
    ((fn_speed)(base + VA_SET_TIMESCALE))(s, NULL);
    [self.speedBtn setTitle:[NSString stringWithFormat:@"Tốc Độ Game: %.0fx (Bấm để đổi)", s] forState:UIControlStateNormal];
    [self showStatus:[NSString stringWithFormat:@"Đã đặt tốc độ %.0fx!", s]];
}

@end

__attribute__((constructor))
static void initNineKingsMod(void) {
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [[NineKingsModManager shared] setupUI];
        });
    }];
}
