# 极米 H1S（GMUI 3.7.79，Android 5.1.1）

## 控制中心的设置按钮

这台设备的固件标识含 `guava_H1Pro`，没有 Activity 响应 `android.settings.SETTINGS`。
系统设置是浮窗。用以下命令已在实机打开原厂面板，按返回键可回到 Aerial。

```sh
adb -s "$TV" shell am startservice -a com.xgimi.settings.SETTINGS -n com.android.newsettings/.SettingService
```

Aerial 优先使用新版极米服务。若只有上述旧服务，会直接启动它，不需要单独的设置转接应用。旧服务只用于设置主页，未验证网络和信号源深链。实机验证使用了原厂服务及转接应用，源码集成版仍需在未安装转接应用的机器上复测。

## Home 键

已安装 Aerial 标准版、已开启极米语音无障碍服务时，可以只切换桌面守护。先连接 ADB，将 `TV` 设为 `adb devices` 显示的序列号。

```sh
export TV='<adb-serial>'
tools/h1s-home.sh status
tools/h1s-home.sh enable
# 如需恢复原厂 Home 键
tools/h1s-home.sh restore
```

脚本保留其他无障碍服务，不卸载原厂桌面。2.36 标准版启用守护后，在优酷和 ASLauncher 中发送 Home 键都能返回 Aerial，期间可能短暂显示极米桌面。未验证冷启动和待机唤醒。
