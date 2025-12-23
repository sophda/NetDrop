# Linux (Ubuntu) Deb包构建指南

由于Flutter需要在目标平台上构建应用程序，您需要在Ubuntu系统上执行以下步骤来构建deb包。

## 前提条件

1. **Ubuntu系统**：需要Ubuntu 20.04或更高版本
2. **Flutter SDK**：已安装并配置好Flutter开发环境
3. **构建依赖**：需要安装必要的系统依赖

## 步骤1：安装系统依赖

打开终端并运行以下命令安装必要的依赖：

```bash
sudo apt-get update
sudo apt-get install -y \
  clang \
  cmake \
  git \
  ninja-build \
  pkg-config \
  libgtk-3-dev \
  liblzma-dev \
  libstdc++-12-dev
```

## 步骤2：克隆项目并安装Flutter依赖

```bash
# 克隆项目（如果尚未克隆）
git clone <您的项目仓库地址>
cd net_drop

# 获取Flutter依赖
flutter pub get

# 生成必要的文件
flutter create --platforms=linux .
```

## 步骤3：构建Release版本

```bash
# 构建Linux Release版本
flutter build linux --release
```

## 步骤4：创建Deb包

### 方法1：使用`cpack`（推荐）

Flutter生成的Linux项目包含CMake配置，可以使用cpack创建deb包：

```bash
cd build/linux/x64/release/bundle

# 创建DEBIAN目录结构
mkdir -p DEBIAN

# 创建控制文件
cat > DEBIAN/control <<EOF
Package: net-drop
Version: 1.0.0
Section: utils
Priority: optional
Architecture: amd64
Depends: libgtk-3-0, libstdc++6, libgl1-mesa-glx
Maintainer: Your Name <your.email@example.com>
Description: A cross-platform LAN file transfer and chat application
EOF

# 复制应用程序文件
mkdir -p usr/local/bin
cp -r * usr/local/bin/
rm -rf usr/local/bin/DEBIAN

# 使用dpkg-deb创建deb包
dpkg-deb --build . net-drop_1.0.0_amd64.deb
```

### 方法2：使用`fpm`（更灵活）

如果需要更多控制，可以使用fpm工具：

```bash
# 安装fpm
sudo gem install fpm

# 构建deb包
fpm -s dir -t deb \
  -n net-drop \
  -v 1.0.0 \
  -d libgtk-3-0 \
  -d libstdc++6 \
  -d libgl1-mesa-glx \
  --prefix /usr/local/bin \
  build/linux/x64/release/bundle/
```

## 步骤5：安装和测试

```bash
# 安装deb包
sudo dpkg -i net-drop_1.0.0_amd64.deb

# 运行应用程序
net-drop
```

## 故障排除

### 依赖问题

如果安装时出现依赖错误，可以运行以下命令修复：

```bash
sudo apt-get install -f
```

### 构建错误

如果构建过程中出现错误，确保：
1. 已安装所有必要的系统依赖
2. Flutter SDK版本与项目兼容
3. 已正确配置Flutter环境变量

## 注意事项

1. **架构**：以上命令构建的是amd64架构的deb包，适用于64位Ubuntu系统
2. **版本号**：根据需要修改控制文件中的版本号
3. **维护者信息**：替换为您自己的姓名和邮箱

## 从Windows传输到Ubuntu

您可以使用以下方法将构建好的deb包传输到Ubuntu系统：

1. 使用SCP命令：
   ```bash
   scp net-drop_1.0.0_amd64.deb username@ubuntu-ip:/path/to/destination
   ```

2. 使用共享文件夹（如果使用虚拟机）

3. 使用USB驱动器

4. 使用我们开发的NetDrop应用程序！（如果已经有可用版本）
