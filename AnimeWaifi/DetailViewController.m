
//  DetailViewController.m
//  AnimeWaifi
//
//  Created by [Your Name] on [Date].
//  Copyright © [Year] YourCompany. All rights reserved.
//

#import "DetailViewController.h"

@implementation DetailViewController

// 设置图片并配置滚动视图
- (void)setImage:(UIImage *)image {
    if (image) {
        self.imageView.image = image;
        
        if (self.scrollView) {
            // 计算适应屏幕的缩放比例
            CGFloat screenWidth = self.view.bounds.size.width;
            CGFloat screenHeight = self.view.bounds.size.height;
            CGFloat scaleWidth = screenWidth / image.size.width;
            CGFloat scaleHeight = screenHeight / image.size.height;
            CGFloat scale = MIN(scaleWidth, scaleHeight); // 取较小值确保图片完全可见
            
            // 设置内容大小和初始缩放
            self.scrollView.contentSize = image.size;
            self.scrollView.zoomScale = scale;
            
            // 重新居中图片
            [self scrollViewDidZoom:self.scrollView];
        }
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    // 确保背景色为黑色，更好地展示图片
    self.view.backgroundColor = [UIColor blackColor];
    
    // 创建滚动视图
    self.scrollView = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    self.scrollView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.scrollView.maximumZoomScale = 3.0; // 允许缩放
    self.scrollView.minimumZoomScale = 1.0;  // 最小缩放比例
    self.scrollView.delegate = self;
    [self.view addSubview:self.scrollView];
    
    // 创建图片视图
    self.imageView = [[UIImageView alloc] initWithFrame:self.view.bounds];
    self.imageView.contentMode = UIViewContentModeScaleAspectFit;
    self.imageView.clipsToBounds = YES;
    [self.scrollView addSubview:self.imageView];
    
    // 创建加载指示器
    self.activityIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhiteLarge];
    self.activityIndicator.center = self.view.center;
    self.activityIndicator.autoresizingMask = UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleBottomMargin | UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
    [self.view addSubview:self.activityIndicator];
}

// 实现UIScrollViewDelegate方法以支持缩放
- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView {
    return self.imageView;
}

// 当缩放结束时居中图片
- (void)scrollViewDidZoom:(UIScrollView *)scrollView {
    CGFloat offsetX = (scrollView.bounds.size.width > scrollView.contentSize.width) ? 
    (scrollView.bounds.size.width - scrollView.contentSize.width) * 0.5 : 0.0;
    CGFloat offsetY = (scrollView.bounds.size.height > scrollView.contentSize.height) ? 
    (scrollView.bounds.size.height - scrollView.contentSize.height) * 0.5 : 0.0;
    self.imageView.center = CGPointMake(scrollView.contentSize.width * 0.5 + offsetX, 
                                       scrollView.contentSize.height * 0.5 + offsetY);
}

// 当视图布局改变时重新居中图片
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    
    if (self.imageView.image && self.view.subviews.count > 0 && [self.view.subviews[0] isKindOfClass:[UIScrollView class]]) {
        UIScrollView *scrollView = (UIScrollView *)self.view.subviews[0];
        
        // 计算适应屏幕的缩放比例
        CGFloat screenWidth = self.view.bounds.size.width;
        CGFloat screenHeight = self.view.bounds.size.height;
        CGFloat imageRatio = self.imageView.image.size.width / self.imageView.image.size.height;
        
        // 确保图片大小正确
        self.scrollView.contentSize = self.imageView.image.size;
          
        // 重新居中图片
        [self scrollViewDidZoom:scrollView];
    }
    
    // 确保加载指示器居中
    self.activityIndicator.center = self.view.center;
}

@end
