# ShotSort · 截图归类

**按应用自动分类截图，自动创建相簿。** ShotSort 是一款面向 iOS 15 / iPadOS 15 的 Rootless 越狱插件。截图保存后，插件将原图加入以当前 App 命名的相簿。例如，微信截图会加入 `微信-Screenshot`，Safari 截图会加入 `Safari-Screenshot`。

[下载 ShotSort 安装包 / Download the latest deb](https://github.com/8Dcool/ShotSort/releases/latest)

## 使用与安装

1. 如果安装过 Screenshot Albums，先在 Sileo 中卸载，避免两个插件同时处理截图。
2. 用 Sileo 打开下载的 `com.8dcool.shotsort` 安装包，安装后重启 SpringBoard。
3. 在同一个应用中连续截图两次，再切换应用截图。打开「照片」查看相簿，前两张截图应在同一相簿，第三张应在另一个相簿。

无需设置。插件自动创建或复用同名相簿，不复制原图，也不整理历史截图。分屏时优先选择拥有键盘焦点的应用。无法获取应用标识时使用 `主屏幕-Screenshot`。

针对 iPadOS 15.1 和 Dopamine Rootless 开发，包含 arm64 和 arm64e。尚未实机验证，其他系统版本的私有接口可能存在差异。

## Automatically sort screenshots into albums by app

ShotSort is a rootless jailbreak tweak for iOS 15 and iPadOS 15. It adds each new screenshot to an album in Photos named after the current app, such as `Safari-Screenshot`. It creates the album if needed and keeps the original in your library without duplicating it. Existing screenshots are left untouched.

Remove Screenshot Albums if installed, open the deb in Sileo, and restart SpringBoard. No configuration is required. Built for iPadOS 15.1 with Dopamine Rootless. On-device testing is pending.

## 构建 / Build

使用 Theos 和 iPhoneOS 15.6 SDK，配置环境变量 `THEOS` 后运行以下命令。安装包位于 `packages/`。

With Theos and the iPhoneOS 15.6 SDK installed, set `THEOS` and run the following command. The deb is written to `packages/`.

```sh
make clean package FINALPACKAGE=1
```
