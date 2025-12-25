--adb打开抖音
device.start_app('com.ss.android.ugc.aweme',true)
sleep(3000)  -- 等待抖音启动


-- 检查是否登录
local is_logged_in = false

-- 检查是否在个人页面
local my_tab = device.find_node("我", "text", "exact", 3)
if my_tab then
    device.tap_node(my_tab)
    sleep(2000)
    
    -- 检查个人页面特征
    local profile_elements = {
        device.find_node("编辑主页", "text", "exact", 2),
        device.find_node("抖音号", "text", "contains", 2),
        device.find_node("关注", "text", "exact", 2)
    }
    
    for _, element in ipairs(profile_elements) do
        if element then
            is_logged_in = true
            break
        end
    end
end
log_info("登录状态检查完成，登录状态:", is_logged_in)
-- 如果未登录，尝试切换到首页
if not is_logged_in then
    log_error('未登录账号')
    return
end

--回到首页，判断是否在推荐，如果不在点击推荐
local home_tab = device.find_node("首页", "text", "exact", 3)
if home_tab then
    device.tap_node(home_tab)
    sleep(2000)
end

-- 检查是否在推荐页面
local recommend_tab = device.find_node("已选中，推荐", "desc", "contains", 3)
if not recommend_tab then
    -- 如果不在推荐页面，尝试点击推荐
    recommend_tab = device.find_node("推荐", "text", "exact", 3)
    if recommend_tab then
        device.tap_node(recommend_tab)
        sleep(2000)
    else
        log_error("找不到推荐选项")
        return
    end
end

log_info("已切换到推荐页面")


-- 初始化计数器
local played_count = 0
local liked_count = 0

-- 获取参数
local play_count = tonumber(params.play_count) or 10
local like_count = tonumber(params.like_count) or 3

log_info("开始刷抖音，计划观看", play_count, "个视频，点赞", like_count, "个视频")

-- 主循环
while played_count < play_count do
    -- 等待视频加载
    sleep(3000)
    
    -- 记录当前视频
    played_count = played_count + 1
    log_info("正在观看第", played_count, "个视频")
    
    -- 随机观看时间 (5-15秒)
    local watch_time = math.random(5000, 15000)
    sleep(watch_time)
    
    -- 随机决定是否点赞
    if liked_count < like_count and math.random() < 0.5 then
        -- 查找点赞按钮
        local like_btn = device.find_node("未点赞", "desc", "contains")
        if like_btn then
            device.tap_node(like_btn)
            liked_count = liked_count + 1
            log_success("已点赞，当前点赞数:", liked_count)
            sleep(1000)
        end
    end
    
    -- 上滑切换到下一个视频
    if played_count < play_count then
        device.swipe(device.screen_width / 2, device.screen_height * 0.7, 
                    device.screen_width / 2, device.screen_height * 0.3, 
                    300)
    end
end

log_success("任务完成！共观看了", played_count, "个视频，点赞了", liked_count, "个视频")



-- 关闭抖音
device.run_adb('am force-stop com.ss.android.ugc.aweme')
log_info("已关闭抖音")

