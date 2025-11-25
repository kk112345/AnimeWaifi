//  DetailViewController.h
//  AnimeWaifi
//
//  Created by lzy on 2025/11/20.
//


#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DetailViewController : UIViewController <UIScrollViewDelegate>
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) UIActivityIndicatorView *activityIndicator;

- (void)setImage:(UIImage *)image;
@end

NS_ASSUME_NONNULL_END
