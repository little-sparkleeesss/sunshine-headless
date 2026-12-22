# sunshine-headless

Sunshine 无头 Wayland 串流镜像: Fedora 45 + sway/Xwayland + waybar/thunar/fuzzel + PipeWire 音频 + Wine + Steam, 面向 NVIDIA GPU (wlr 捕获 + NVENC).

## 运行时约定

- 以 uid/gid 1000 (`user`) 运行, 需要 `runAsNonRoot: true`、`fsGroup: 1000`、只读根文件系统
- 可写挂载: `/home/user` (Wine prefix / Steam / 配置), `/data` (Wine `D:`), `/tmp`, `/run`
- 配置模板: `/etc/sunshine-config/sunshine.conf` 与 `/etc/sunshine-config/apps.json`
- 设备: NVIDIA CDI (`/dev/nvidia*`, `/dev/dri/*`), `/dev/uinput`, `/dev/uhid`, `/dev/ntsync`
- 端口: TCP 47984/47989/47990/48010, UDP 47998/47999/48000/48002/48010
