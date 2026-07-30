# ElvUI 1.12 天涯助手移植维护版

面向《魔兽世界》1.12.1 客户端的 ElvUI 系列整合移植项目。项目以早期 ElvUI Vanilla 版本为基础，参考 ElvUI-WotLK 等后续版本的功能设计，由天涯助手针对 Lua 5.0、WoW 1.12 FrameXML 和 ClassicAPI 环境持续进行兼容、修复与功能补全。

> 当前版本为公开测试版。它不适用于官方怀旧服、正式服或其他采用现代插件 API 的客户端。使用前请备份 `Interface` 与 `WTF`。

## 发布信息

- 整合发布版本：`v1.0.0-beta.1`
- ElvUI 游戏内版本：`1.00`
- 目标接口版本：`11200`
- 目标 Lua 版本：`Lua 5.0`
- 维护仓库：<https://github.com/z980944038-dev/ElvUI-1.12-Tianya>
- 问题反馈：<https://github.com/z980944038-dev/ElvUI-1.12-Tianya/issues>

## 天涯助手

天涯助手为经典旧世客户端提供插件管理、配置部署、环境维护与相关辅助能力。本仓库中的 ElvUI 系列由天涯助手团队负责 1.12 端移植维护。

- 下载地址：<https://wwbhr.lanzoup.com/b01d6zw69e>
- 访问密码：`5ty5`

请仅从上述正式链接或本仓库 Releases 获取发布内容。程序运行前建议使用安全软件检查下载文件，并保留本地配置备份。

## 包含组件

| 目录 | 游戏内版本 | 说明 |
| --- | ---: | --- |
| `!Compatibility` | 1.10 | 为 WoW 1.12 补充本项目所需的兼容 API |
| `!DebugTools` | 1.10 | Lua 错误记录、查看和完整导出工具 |
| `ElvUI` | 1.00 | 核心界面替换、单位框架、动作条、聊天、地图、皮肤等 |
| `ElvUI_Config` | 1.10 | ElvUI 游戏内设置界面 |
| `ElvUI_AddOnSkins` | 1.10 | 第三方插件皮肤适配 |
| `ElvUI_BagControl` | 2.20 | 背包控制扩展 |
| `ElvUI_Enhanced` | 1.10 | ElvUI 综合增强模块 |
| `ElvUI_EnhancedFriendsList` | 1.20 | 好友列表增强 |
| `ElvUI_LocPlus` | 2.30 | 区域、坐标和信息文字增强 |
| `ElvUI_MicrobarEnhancement` | 1.80 | 微型菜单增强 |

所有插件在游戏插件列表中均标注“（天涯助手移植）”。原作者信息保留在各插件的 TOC 元数据中。

## 本版主要修复

- 适配 Lua 5.0 语法和 WoW 1.12 的全局事件参数模型。
- 增加 ClassicAPI/兼容层加载支持，减少新旧 API 差异导致的启动错误。
- 修复设置界面、移动器、皮肤按钮、聊天历史、公会信息文字和单位框架中的多项空值错误。
- 修复旧版 AceConfig 对部分配置项、插件页和控件类型的兼容问题。
- 为缺失的 1.12 Blizzard 框体或控件增加存在性检查，避免皮肤模块中断初始化。
- 增加“战斗时间”和“坐标”信息文字。
- 完善 `!DebugTools` 错误去重、持久记录和完整导出能力。

详细变更见 [CHANGELOG.md](CHANGELOG.md)。移植范围和技术原则见 [docs/PORTING.md](docs/PORTING.md)。

## 安装方法

### 使用天涯助手

1. 下载并启动天涯助手。
2. 在插件管理或整合包功能中选择对应的 WoW 1.12 客户端目录。
3. 安装前备份现有 `Interface` 与 `WTF`。
4. 安装 ElvUI 天涯助手移植维护版并启动游戏。

### 手动安装

1. 关闭游戏。
2. 下载本仓库 Release 压缩包并解压。
3. 将下列目录复制到游戏的 `Interface\AddOns`：

   ```text
   !Compatibility
   !DebugTools
   ElvUI
   ElvUI_Config
   ElvUI_AddOnSkins
   ElvUI_BagControl
   ElvUI_Enhanced
   ElvUI_EnhancedFriendsList
   ElvUI_LocPlus
   ElvUI_MicrobarEnhancement
   ```

4. 登录角色选择界面，打开“插件”，确认 `ElvUI`、`ElvUI_Config` 和 `!Compatibility` 已启用。
5. 首次进入游戏后按照安装向导设置。已有配置用户建议先执行 `/reload`，确认无错误后再逐项启用扩展插件。

不要将仓库根目录本身直接放入 `AddOns`，也不要同时保留同名插件的其他版本。

## 常用命令

| 命令 | 功能 |
| --- | --- |
| `/ec` 或 `/elvui` | 打开或关闭 ElvUI 设置界面 |
| `/moveui` | 打开移动器 |
| `/reload` 或 `/rl` | 重载界面 |
| `/luaerror on` | 开启 Lua 错误显示 |
| `/luaerror off` | 关闭 Lua 错误显示 |
| `/frame` | 查看鼠标指向框体的信息 |
| `/framestack` | 打开动态框体层级查看器 |

## 错误反馈

本项目附带 `!DebugTools`。出现问题时，请保留完整错误记录，不要只截取最后一行。

提交 Issue 时请提供：

1. 客户端版本和构建号。
2. 本项目发布版本。
3. 是否安装 ClassicAPI，以及其版本。
4. 可稳定复现问题的操作步骤。
5. 仅启用本仓库插件时是否仍会发生。
6. `!DebugTools` 导出的完整错误文本。
7. 必要时附界面截图，但请先遮盖账号、角色或服务器隐私信息。

## 已知限制

- 本项目仍处于分批移植阶段，部分较新 ElvUI 功能尚未实现。
- 现代 ElvUI 的战斗日志、容器、光环条、姓名板和安全模板实现不能直接用于 1.12，需要单独重写。
- `ElvUI_AddOnSkins` 只会处理当前 1.12 客户端中实际存在的插件和 Blizzard 框体。
- 同时启用会接管整套界面的插件（例如其他完整 UI 替换包）可能产生布局或事件冲突。
- 私服客户端可能修改 FrameXML 或暴露额外 API；兼容性问题应附带具体客户端信息报告。

## 开发与验证

开发环境使用 Lua 5.0.3：

```powershell
luac.exe -p path\to\file.lua
lua.exe tests\classicapi_compat_spec.lua
lua.exe tools\read-debugtools-errors.lua path\to\DebugToolsErrorHistory.lua
```

提交代码前应至少完成：Lua 5.0 全量语法检查、TOC/XML 加载文件存在性检查、兼容层测试以及游戏内 `/reload` 验证。贡献说明见 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 上游来源与署名

本项目是社区项目的兼容移植与维护分支，不代表 ElvUI、Tukui、暴雪娱乐或其他上游作者的官方版本。

主要参考来源：

- [ElvUI-Vanilla/ElvUI](https://github.com/ElvUI-Vanilla/ElvUI)
- [ElvUI-WotLK/ElvUI](https://github.com/ElvUI-WotLK/ElvUI)
- [ElvUI-WotLK/ElvUI_Enhanced](https://github.com/ElvUI-WotLK/ElvUI_Enhanced)
- [ElvUI-WotLK/ElvUI_AddOnSkins](https://github.com/ElvUI-WotLK/ElvUI_AddOnSkins)
- [ElvUI-WotLK/ElvUI_AuraBarsMovers](https://github.com/ElvUI-WotLK/ElvUI_AuraBarsMovers)
- [brues-code/ClassicAPI](https://github.com/brues-code/ClassicAPI)

ElvUI 名称、原始代码、素材和各内置库的权利归各自作者及权利人所有。天涯助手的署名仅表示本仓库所做的 1.12 适配、错误修复、整合测试和后续维护。各组件继续遵循其原有许可和版权声明；未明确许可的内容不因本仓库公开而获得额外授权。

World of Warcraft、Warcraft 与 Blizzard Entertainment 是 Blizzard Entertainment, Inc. 在美国及其他国家或地区的商标或注册商标。本项目与 Blizzard Entertainment 无隶属、授权或背书关系。
