//
//  ViewController.m
//  AnimeWaifi
//
//  Created by lzy on 2025/11/20.
//

#import "ViewController.h"
#import <AFNetworking/AFNetworking.h>
#import "DetailViewController.h"

@interface ViewController ()

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // 设置导航栏标题
    self.title = @"Anime Waifu 图片";    
    // 初始化数据源数组
    self.imagesArray = [NSMutableArray array];
    self.versatileTags = [NSMutableArray arrayWithArray:@[@"waifu",@"maid",@"marin-kitagawa",@"mori-calliope",@"raiden-shogun",@"oppai",@"selfies",@"uniform",@"kamisato-ayaka"]];
    self.nsfwTags = [NSMutableArray arrayWithArray:@[@"ero",@"ass",@"hentai",@"milf",@"oral",@"paizuri",@"ecchi"]];
    // 创建表格视图
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    // 注册自定义Cell类
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"ImageCell"];
    // 添加到视图
    [self.view addSubview:self.tableView];    
    // 配置下拉刷新
    UIRefreshControl *refreshControl = [[UIRefreshControl alloc] init];
    [refreshControl addTarget:self action:@selector(handleRefresh:) forControlEvents:UIControlEventValueChanged];
    self.tableView.refreshControl = refreshControl;
    
    // 请求图片数据
    [self fetchImagesFromAPI];
}

// 处理下拉刷新
- (void)handleRefresh:(UIRefreshControl *)refreshControl {
    // 请求新的图片数据
    [self fetchImagesFromAPI];
    
    // 刷新完成后停止刷新动画
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{        [refreshControl endRefreshing];    });
}

// 从两个数组中随机选择一个tag组合
- (NSArray *)getRandomTagCombination {
    // 从versatileTags随机选择一个
    NSInteger versatileIndex = arc4random() % self.versatileTags.count;
    NSString *versatileTag = self.versatileTags[versatileIndex];
    
    // 从nsfwTags随机选择一个
    NSInteger nsfwIndex = arc4random() % self.nsfwTags.count;
    NSString *nsfwTag = self.nsfwTags[nsfwIndex];
    
    NSLog(@"使用随机标签组合: %@, %@", versatileTag, nsfwTag);
    
    return @[versatileTag, nsfwTag];
}

// 从API获取图片数据
- (void)fetchImagesFromAPI {
    
    // 选择一个随机的versatile tag
    NSUInteger randomIndex = arc4random_uniform((u_int32_t)self.versatileTags.count);
    NSArray *randomTags = [self getRandomTagCombination];
    
    // 设置请求参数，使用随机tag
    NSMutableDictionary *parameters = [NSMutableDictionary dictionaryWithDictionary:@{
        @"height" : @">=2000",
        @"limit" : @"10"
        // 每次请求10张图片
    }];
    
    // 根据API要求正确设置多个included_tags参数
    // 手动构建URL字符串来支持多个同名参数
    NSString *urlString = @"https://api.waifu.im/search?height=>=2000&limit=10";
    
    // 添加第一个标签
    if (randomTags.count > 0) {
        urlString = [urlString stringByAppendingFormat:@"&included_tags=%@", randomTags[0]];
        
        // 添加第二个标签（如果有）
        if (randomTags.count > 1) {
            urlString = [urlString stringByAppendingFormat:@"&included_tags=%@", randomTags[1]];
        }
    }
    
    NSLog(@"完整请求URL: %@", urlString);
    
    // 使用AFNetworking发送GET请求
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.responseSerializer = [AFJSONResponseSerializer serializer];
    manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/plain", nil];
    
    // 显示加载提示
    NSLog(@"正在请求图片数据...");
    
    // 使用手动构建的完整URL字符串，parameters参数传入nil
    [manager GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        // 解析JSON数据
        if ([responseObject isKindOfClass:[NSDictionary class]]) {
            NSArray *imagesData = responseObject[@"images"];
            
            if (imagesData && [imagesData isKindOfClass:[NSArray class]] && imagesData.count > 0) {
            // 直接在数组后面添加新数据，不删除旧数据
            [self.imagesArray addObjectsFromArray:imagesData];
            
            // 刷新表格视图
            [self.tableView reloadData];
            
            NSLog(@"成功获取图片数据: %ld 张图片，累计: %ld 张", (long)imagesData.count, (long)self.imagesArray.count);
        } else {
                NSLog(@"未找到符合条件的图片");
                
                // 显示无数据提示
                UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"未找到符合条件的图片，请尝试下拉刷新" preferredStyle:UIAlertControllerStyleAlert];
                [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
                [self presentViewController:alert animated:YES completion:nil];
            }
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSLog(@"获取图片数据失败: %@", error.localizedDescription);
        
        // 显示错误提示
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"网络错误" message:[NSString stringWithFormat:@"获取图片数据失败: %@", error.localizedDescription] preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
    }];
}

// UITableView DataSource Methods
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.imagesArray.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    // 日志记录
    NSLog(@"Cell created for index: %ld", (long)indexPath.row);
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ImageCell" forIndexPath:indexPath];    
    
    // 完全清空cell内容视图，确保没有任何可能阻止点击的视图
    [cell.contentView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    // 确保cell可点击
    cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    cell.userInteractionEnabled = YES;
    
    // 获取当前图片数据
    if (indexPath.row < self.imagesArray.count) {
        NSDictionary *imageDict = self.imagesArray[indexPath.row];    
        
        // 隐藏文本标签
        cell.textLabel.hidden = YES;
        
        // 创建图片视图，占据整个cell
        UIImageView *imageView = [[UIImageView alloc] initWithFrame:cell.contentView.bounds];
        imageView.contentMode = UIViewContentModeScaleAspectFill;
        imageView.clipsToBounds = YES;
        imageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        imageView.userInteractionEnabled = NO; // 确保不会阻止cell的点击事件
        imageView.tag = 100; // 设置tag以便于后续查找
        [cell.contentView addSubview:imageView];    
        
        // 异步加载图片（使用url字段获取cdn格式的图片URL）
        NSURL *imageURL = [NSURL URLWithString:imageDict[@"url"]];    
        NSURLSessionDataTask *imageTask = [[NSURLSession sharedSession] dataTaskWithURL:imageURL completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
            dispatch_async(dispatch_get_main_queue(), ^{            // 检查Cell是否仍然可见和有效
                UITableViewCell *updateCell = [tableView cellForRowAtIndexPath:indexPath];
                if (updateCell) {
                    UIImageView *updateImageView = [updateCell.contentView viewWithTag:100];
                    if (updateImageView) {
                        if (data && !error) {
                            UIImage *image = [UIImage imageWithData:data];
                            updateImageView.image = image;
                        } else {                        // 加载失败时显示占位图或提示
                            updateImageView.backgroundColor = [UIColor lightGrayColor];
                        }
                    }
                }
            });
        }];
        [imageTask resume];
    }
    return cell;
}



// UITableView Delegate Method - 处理cell点击
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSLog(@"Cell clicked at index: %ld", (long)indexPath.row);
    
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *imageData = self.imagesArray[indexPath.row];
    // 获取被点击的图片数据
    if (indexPath.row < self.imagesArray.count) {
        
        NSLog(@"Image data: %@", imageData);
    }
    
    // 创建自定义详情页视图控制器
    DetailViewController *detailVC = [[DetailViewController alloc] init];
    detailVC.title = @"图片详情";
    
    // 检查导航控制器
    NSLog(@"Navigation controller exists: %@", (self.navigationController ? @"YES" : @"NO"));
    
    // 异步加载图片
    NSString *imageUrlString = imageData[@"url"];
    NSURL *imageUrl = [NSURL URLWithString:imageUrlString];
    
    // 显示DetailViewController中已有的加载指示器
    [detailVC.activityIndicator startAnimating];
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        NSData *imageData = [NSData dataWithContentsOfURL:imageUrl];
        UIImage *image = [UIImage imageWithData:imageData];
        dispatch_async(dispatch_get_main_queue(), ^{
            // 停止加载指示器
            [detailVC.activityIndicator stopAnimating];
            if (image) {
                detailVC.imageView.image = image;
                // 计算并设置适当的缩放比例以适应屏幕
                CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
                CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;
                
                CGFloat imageRatio = image.size.width / image.size.height;
                CGFloat screenRatio = screenWidth / screenHeight;
                
                // 直接使用detailVC的scrollView属性
                // 使用DetailViewController的setImage方法设置图片并配置滚动视图
                [detailVC setImage:image];
                    
                    // 调用代理方法来居中图片
                [detailVC scrollViewDidZoom:detailVC.scrollView];
                }
            }
        );
    });
    // 导航到详情页
    [self.navigationController pushViewController:detailVC animated:YES];
}

// UITableView Delegate Method - 设置行高
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    // 返回固定行高100，确保表格行有足够空间显示图片和文字
    return 100.0f;
}


@end
