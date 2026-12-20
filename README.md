# 植记 PlantLog

HarmonyOS 植物养护记录应用，使用 ArkTS、ArkUI 和 Stage 应用模型。

## 功能

- 管理植物档案，按名称、品种或位置搜索，支持相册、相机和插画封面。
- 记录浇水、施肥、修剪、换盆，查看成长日记、养护日历和七日统计。
- 支持周期提醒、桌面服务卡片及离线养护贴士。

## 运行

用 DevEco Studio 6.0.2 打开仓库根目录，同步依赖，配置本机调试签名后运行 entry。兼容 API 20，目标 API 22。

应用代码位于 `entry/src/main/ets`，单元测试位于 `entry/src/test`，网络贴士位于 `data/tips.json`。
