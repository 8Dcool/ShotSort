# ShotSort for JinSB · 0.1.0 预览版

按应用归类新截图。此版本面向 JinSB 2.1 和 iOS 27.0.1，尚未实机验证。它会在截图后切换到助手 App，无法静默运行。原有 Sileo 越狱版独立运行，无需此助手。

## 安装

1. [下载 ShotSort Helper](https://github.com/8Dcool/ShotSort/releases/tag/jinsb-v0.1.0)。公开 IPA 未签名，需要使用你自己的开发者签名安装。请确保没有其他 App 注册同名 URL scheme。
2. 打开助手，点「照片权限」并选择完整访问。助手需要读取近期截图并更改相簿。若不愿授权，请勿打开插件开关。
3. 在 JinSB 的 Sources 中添加 `https://8dcool.github.io/jinsb/`，安装并启用 ShotSort，再打开「截图后打开助手」。此开关默认关闭。
4. 在 Safari 截图并保存到照片。助手应打开并显示归类结果。在「照片」中检查 `Safari-Screenshot`，再用另一款应用复测。

## 限制与隐私

- 使用 JinSB 提供的 SpringBoard 脚本接口。脚本无法传递 PhotoKit 写操作需要的 block，故由独立助手在用户授权后写入相簿。脚本不读取图片。
- 自定义 URL 传递应用显示名和截图时间，不含图片。URL scheme 不提供可靠的来源认证，请勿安装注册同一 scheme 的其他应用，也不要打开他人发来的助手链接。
- 助手只查询截图时间前后 1.5 秒内的图像，按截图类型和时间挑选，不复制原图，不上传数据。时间匹配可能出错，连拍时间接近会跳过；编辑后延迟保存、取消保存、JinSB 被系统暂停或系统阻止打开助手，均可能导致归类失败。
- 关闭「截图后打开助手」可停止跳转。系统设置中可随时撤销照片权限。

## Build and test

From the project root on macOS with Xcode, Python 3 and Node.js installed:

```sh
node JinSB/test.js
mkdir -p .theos
clang JinSB/test-match.c -o .theos/match-test && .theos/match-test
bash JinSB/build-helper.sh
python3 JinSB/build.py packages/jinsb
```

The generated IPA requires signing before installation. The JS tests use a simulated JinSB API. They do not verify on-device callbacks or PhotoKit permissions.

[JinSB source format and script limitations](https://github.com/34306/jinsb/blob/ba4130563fb262e80749a5036da1551508c91255/source_template/README.md)
