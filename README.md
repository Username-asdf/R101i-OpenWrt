# R101i FW28 RAM-only diagnostic v2
仅实验源码，不是 BIN，不可刷机。基于用户原厂镜像的分区参数；所有固定 Flash 分区声明只读，取消 LuCI/拨号应用，保留候选 USB 驱动用于第一轮识别。设备树尚未实际编译，分区只读声明不代表绝对防写保护。不要运行 mtd/sysupgrade 等命令。测试时仅连接一台隔离电脑，不连接外网，网口全部暂作 LAN。GPIO、UART 编号、实际 USB ID 待确认。

## GitHub Actions（无需本地 Linux）
1. 新建自己的 GitHub 仓库，可选 Private。解压本 ZIP 到本地，将整个目录内容（包括隐藏的 .github/workflows/build.yml）上传到仓库根目录。不要上传原厂 r101i.bin 或启动日志中的个人信息。可用 git 或 GitHub Desktop。
2. Actions -> R101i RAM diagnostic build -> Run workflow。若找不到工作流，确认 .github/workflows/build.yml 已在默认分支。
3. 成功后在本次运行的 Artifacts 下载 R101i-FW28-RAM-ONLY。若失败，下载日志。GitHub 配额、磁盘空间和超时均可能导致失败；脚本没有在实际 CI 运行验证。
4. 本工程也可在 Ubuntu 24.04 / WSL2 普通用户运行，依赖见 workflow，执行 JOBS=2 bash build.sh。output/ 仅含 RAM 测试镜像及 SHA256。源码目录可能生成其他镜像，均不要刷。

## 实机准备
先记录 57600 8N1 启动日志、help 和 printenv；勿保存环境或擦写。确认菜单中 RAM-only TFTP 项、可用内存及加载地址后再测试。路由器默认 192.168.188.1，PC 默认 192.168.188.103，以实际日志为准。原厂系统仍可启动时，若 TTL 出现可用 shell，直接执行 collect-info.sh 中的命令即可。不要尝试未知账号密码。
