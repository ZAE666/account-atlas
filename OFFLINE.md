# Atlas 离线版（本地修改）

基于 Ckxkx/account-atlas commit `9fef701`（3.0.1）修改，目标是彻底不联网。

## 改了什么

- 删除全部 `URLSession` 网络请求：源码里已无网络调用点。
- 禁用加密同步（GitHub Gist / Gitee / WebDAV）：入口保留，但会直接提示离线版已禁用，不发请求。
- 禁用自动检查更新和软件更新页的联网检查，不打开外部下载页。
- 禁用 App Store 搜索、远程图标下载和 favicon 抓取，只用内置图标和本机自选图片。
- 域名标签不再打开浏览器；设置里的外部链接已移除。
- 移除 Info.plist 里的局域网 ATS 放行。

数据只保存在设备本机（密码在 iOS 钥匙串）。备份/恢复走本地文件导入导出。

## 在 Mac 上编译未签名 IPA

需要 macOS + Xcode（原项目 workflow 使用 Xcode 26.3 / iOS 26 SDK，最低系统 iOS 17）。

```bash
./scripts/build-offline-ipa.sh
```

产物是仓库根目录的 `Atlas-offline.ipa`（未签名）。再用你自己的 Apple ID 自签安装（SideStore / Sideloadly / 爱思助手等）。不要把 Apple ID 密码发给任何人。

## 说明

- 这份修改没有在 Linux 上编译验证过（Linux 没有 Xcode / iOS SDK）；改动刻意保持最小，只把网络函数改成本地空结果/报错，不动数据模型和界面结构。
- 原项目代码为 GPL-3.0；Logo 和应用图标不在 GPL 范围内，二次分发前请按原仓库 NOTICE 更换。
