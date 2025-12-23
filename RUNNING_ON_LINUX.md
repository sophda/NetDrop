# 在Ubuntu上运行NetDrop应用程序

## 重要说明

Flutter应用程序必须在**目标平台**上构建。这意味着：
- 无法在Windows上直接构建Linux二进制文件
- 必须在Ubuntu/Linux系统上构建才能获得可在Ubuntu上运行的二进制文件

## 方法1：直接运行构建后的二进制文件

在Ubuntu系统上构建完成后，可以直接运行生成的二进制文件，无需安装deb包。

### 步骤1：在Ubuntu上构建应用

```bash
# 更新系统
sudo apt-get update

# 安装必要的依赖
sudo apt-get install -y \
  clang \
  cmake \
  git \
  ninja-build \
  pkg-config \
  libgtk-3-dev \
  liblzma-dev \
  libstdc++-12-dev

# 克隆或复制项目到Ubuntu
# 如果从Windows复制，确保保持文件权限

# 进入项目目录
cd net_drop

# 安装Flutter依赖
flutter pub get

# 构建Release版本
flutter build linux --release
```

### 步骤2：直接运行二进制文件

构建完成后，二进制文件位于以下位置：

```bash
# 进入构建目录
cd build/linux/x64/release/bundle

# 运行应用程序
./net_drop
```

## 方法2：创建可移植的应用程序包

可以创建一个包含所有依赖的可移植包，方便在不同Ubuntu系统上运行。

### 步骤1：构建应用（同上）

### 步骤2：打包应用程序

```bash
# 进入构建目录
cd build/linux/x64/release/bundle

# 创建压缩包
cd ..
tar -czvf net_drop_linux_x64.tar.gz bundle/
```

### 步骤3：在其他Ubuntu系统上运行

```bash
# 解压压缩包
tar -xzvf net_drop_linux_x64.tar.gz

# 进入解压目录
cd bundle

# 运行应用程序
./net_drop
```

## 方法3：安装为系统应用（使用deb包）

如果需要将应用程序安装为系统应用，可以创建并安装deb包（详见BUILD_DEB_GUIDE.md）：

```bash
# 安装deb包
sudo dpkg -i net_drop_1.0.0_amd64.deb

# 从应用菜单启动或直接运行
net_drop
```

## 故障排除

### 缺少依赖

如果运行时出现缺少依赖的错误：

```bash
# 安装所有必要的系统依赖
sudo apt-get install -y libgtk-3-0 libstdc++6 libgl1-mesa-glx libx11-xcb1
```

### 权限问题

如果出现权限错误：

```bash
# 添加执行权限
chmod +x net_drop
```

### 图形驱动问题

如果出现图形相关错误：

```bash
# 确保安装了正确的图形驱动
sudo apt-get install -y libgl1-mesa-glx
```

## 从Windows传输项目到Ubuntu

### 方法1：使用SCP（推荐）

```bash
# 在Windows上安装OpenSSH（如果尚未安装）
# 设置->应用->可选功能->添加功能->OpenSSH客户端

# 在Ubuntu上启用SSH服务
sudo apt-get install -y openssh-server
sudo systemctl start ssh

# 在Windows PowerShell中传输文件
scp -r "E:\MyProjects\NetDrop\net_drop" username@ubuntu-ip:/home/username/
```

### 方法2：使用共享文件夹（虚拟机）

如果使用虚拟机，可以设置共享文件夹：
1. 在虚拟机设置中添加共享文件夹
2. 在Ubuntu中挂载共享文件夹
3. 直接访问项目文件

### 方法3：使用USB驱动器

1. 将项目文件复制到USB驱动器
2. 将USB驱动器连接到Ubuntu系统
3. 复制文件到Ubuntu

## 性能优化

### 构建Release版本

始终使用Release版本进行生产使用，它比Debug版本更快、更小：

```bash
flutter build linux --release
```

### 启用AOT编译

Flutter默认使用AOT编译，可以进一步优化：

```bash
flutter build linux --release --split-debug-info=debug_info --obfuscate
```

## 总结

要在Ubuntu上运行NetDrop应用程序，您需要：
1. 在Ubuntu系统上构建应用
2. 直接运行构建后的二进制文件，或
3. 创建可移植包，或
4. 安装deb包

所有方法都需要在Ubuntu系统上执行构建步骤。构建完成后，应用程序将能够在Ubuntu上正常运行，支持所有功能，包括局域网设备发现、聊天和文件传输。