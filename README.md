# 铁影轨迹 CR RailFan

铁影轨迹是一款面向中国铁路爱好者的 HarmonyOS 原生应用，基于 ArkTS、ArkUI、Navigation、RDB Store 与 Account Kit 开发。

## 已实现

- 中国铁路主题地图、主要线路和车站点
- 车站、线路、车型、铁路术语图鉴
- 乘车记录新增、查看、删除和足迹统计
- 车站打卡、线路乘坐标记与资料收藏
- 华为账号可选登录，游客可使用全部本地功能
- 固定使用内置深海铁路蓝主题，采用半透明玻璃卡片、模糊背景和高对比文字
- 地图首页包含玻璃搜索栏、图层按钮、站线选择面板和玻璃底部导航
- 离线铁路资料为学习与展示数据，线路图及车站列表均为主要节点示意，不作为实时出行依据
- 手机和平板响应式页面

本应用不提供购票、抢票、余票查询或 12306 登录服务。

## 扩充资料

资料存放在 `entry/src/main/resources/rawfile/data/`：

```text
data/
├─ stations/
├─ railway_lines/
├─ train_models/
├─ railway_terms/
└─ articles/
```

每条资料独占一个 JSON 文件。新增资料后，将文件登记到同目录的 `index.json`。

运行数据校验：

```powershell
& 'D:\HarmonyDevelop\DevEco Studio\tools\node\node.exe' tools\validate_catalog_data.mjs
```

## 华为账号配置

代码已通过 `@kit.AccountKit` 接入官方登录按钮及 `openid`、`profile` 授权。真机登录前仍需：

1. 在华为开发者平台创建或关联应用；
2. 将 `com.example.crrailfan` 替换为正式 Bundle Name；
3. 开通 Account Kit；
4. 配置正式签名证书及指纹；
5. 配置应用名称、图标、用户协议和隐私政策；
6. 确保控制台信息与工程签名一致。

登录身份仅保存在本机，不会上传铁路记录，也不提供云同步。

## 构建

```powershell
$env:DEVECO_SDK_HOME='D:\HarmonyDevelop\DevEco Studio\sdk'
$env:JAVA_HOME='D:\HarmonyDevelop\DevEco Studio\jbr'
& 'D:\HarmonyDevelop\DevEco Studio\tools\hvigor\bin\hvigorw.bat' --mode module -p product=default -p module=entry@default -p buildMode=debug assembleHap --no-daemon
```

未配置签名时会生成 `entry-default-unsigned.hap`。
