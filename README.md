# Steam Launcher AppImage

从 [Steam launcher deb](https://repo.steampowered.com/steam/pool/steam/s/steam/steam-launcher_1.0.0.87_amd64.deb) 打包启动脚本和 `bootstraplinux_ubuntu12_32.tar.xz`。源包信息参考 `~/dev/soar-bucket/packages/steam/`。

只包含 launcher 和 bootstrap，不打包宿主桌面库或额外的 32 位系统依赖。首次启动时，launcher 将 bootstrap 解压到用户的 Steam 数据目录，再由 Steam 自行更新。系统仍需提供 Steam 客户端运行所需的库、图形环境和工具；启动脚本的提示窗口使用宿主 `zenity`，失败时回退到 `xterm`。

```sh
./update-steam.sh
git add .
git commit -m 'Update Steam launcher to 1.0.0.87'
git tag v1.0.0.87
git push origin master
git push origin v1.0.0.87
```

版本号以脚本生成的文件名为准。推送版本标签后，GitHub Action 将仓库根目录中的 AppImage 上传至 Release。
