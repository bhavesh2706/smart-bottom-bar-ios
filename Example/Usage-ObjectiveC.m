#import <UIKit/UIKit.h>
@import SmartBottomBar;

/// Drop-in Objective-C usage.
@interface DemoObjCViewController : UIViewController
@property (nonatomic, strong) SBBSmartBottomBarView *bar;
@property (nonatomic, copy) NSString *tab;
@end

@implementation DemoObjCViewController

- (void)viewDidLoad {
  [super viewDidLoad];
  self.view.backgroundColor = UIColor.systemBackgroundColor;
  self.tab = @"home";

  SBBBottomBarItem *home = [[SBBBottomBarItem alloc] initWithKey:@"home"
                                                           label:@"Home"
                                                     systemImage:@"house"
                                               activeSystemImage:@"house.fill"];
  home.badgeValue = @3;

  SBBBottomBarItem *search = [[SBBBottomBarItem alloc] initWithKey:@"search"
                                                             label:@"Search"
                                                       systemImage:@"magnifyingglass"
                                                 activeSystemImage:nil];

  SBBBottomBarItem *add = [[SBBBottomBarItem alloc] initWithKey:@"add"
                                                          label:@"Add"
                                                    systemImage:@"plus"
                                              activeSystemImage:nil];
  add.isFab = YES;

  SBBBottomBarItem *profile = [[SBBBottomBarItem alloc] initWithKey:@"profile"
                                                              label:@"Profile"
                                                        systemImage:@"person.circle"
                                                  activeSystemImage:nil];

  SBBSmartBottomBarConfiguration *config = [SBBSmartBottomBarConfiguration new];
  config.items = @[ home, search, add, profile ];
  config.variant = SBBBottomBarVariantFloating;
  config.activeKey = self.tab;
  config.safeArea = YES;

  __weak typeof(self) weakSelf = self;
  config.onChange = ^(NSString *key, NSInteger index) {
    weakSelf.tab = key;
    weakSelf.bar.configuration.activeKey = key;
    [weakSelf.bar reload];
  };

  self.bar = [[SBBSmartBottomBarView alloc] initWithConfiguration:config];
  self.bar.translatesAutoresizingMaskIntoConstraints = NO;
  [self.view addSubview:self.bar];

  [NSLayoutConstraint activateConstraints:@[
    [self.bar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
    [self.bar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
    [self.bar.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
  ]];
}

- (void)viewDidLayoutSubviews {
  [super viewDidLayoutSubviews];
  UIEdgeInsets safe = self.view.safeAreaInsets;
  self.bar.configuration.insets = [[SBBEdgeInsets alloc] initWithTop:0
                                                                left:safe.left
                                                              bottom:safe.bottom
                                                               right:safe.right];
  [self.bar reload];
}

@end
