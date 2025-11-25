//
//  ViewController.h
//  AnimeWaifi
//
//  Created by lzy on 2025/11/20.
//

#import <UIKit/UIKit.h>

@interface ViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray *imagesArray;
@property (nonatomic, strong) NSMutableArray *versatileTags;
@property (nonatomic, strong) NSMutableArray *nsfwTags;

@end

