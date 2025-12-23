import 'dart:convert';
import 'dart:io';
import 'dart:io' as io;
import 'package:flutter/material.dart';
import '../models/device.dart';
import '../models/message.dart';
import '../services/network_service.dart';

class AppProvider extends ChangeNotifier {
  String? _userName;
  List<Device> _devices = [];
  Device? _selectedDevice;
  List<Message> _messages = [];
  NetworkService? _networkService;

  String? get userName => _userName;
  List<Device> get devices => _devices;
  Device? get selectedDevice => _selectedDevice;
  List<Message> get messages => _messages;

  // 设置用户名并初始化网络服务
  Future<void> setUsername(String username) async {
    _userName = username;
    _initializeNetworkService();
    notifyListeners();
  }

  // 初始化网络服务
  void _initializeNetworkService() {
    if (_userName == null) return;

    _networkService = NetworkService(
      userName: _userName!,
      onDeviceDiscovered: _onDeviceDiscovered,
      onMessageReceived: _onMessageReceived,
    );

    _networkService!.initialize();
  }

  // 处理发现的设备
  void _onDeviceDiscovered(Device device) {
    // 检查设备是否已存在
    final existingIndex = _devices.indexWhere(
      (d) => d.ipAddress == device.ipAddress && d.port == device.port,
    );

    if (existingIndex != -1) {
      // 更新已存在的设备
      _devices[existingIndex] = device;
    } else {
      // 添加新设备
      _devices.add(device);
    }

    notifyListeners();
  }

  // 处理接收到的消息
  void _onMessageReceived(Datagram datagram) {
    try {
      final data = utf8.decode(datagram.data);
      final messageJson = json.decode(data);

      if (messageJson['type'] == 'message') {
        final message = Message(
          content: messageJson['content'],
          senderName: messageJson['senderName'],
          isSent: false,
          timestamp: DateTime.now(),
        );

        _messages.add(message);
        notifyListeners();
      } else if (messageJson['type'] == 'file') {
        // 处理文件接收逻辑
        final fileName = messageJson['fileName'];
        final fileSize = messageJson['fileSize'];

        // 创建文件消息
        final message = Message(
          content: fileName,
          senderName: messageJson['senderName'] ?? 'Unknown',
          isSent: false,
          timestamp: DateTime.now(),
          isFile: true,
          fileSize: fileSize,
        );

        _messages.add(message);
        notifyListeners();

        // TODO: 处理文件内容保存
        // 这里需要实现文件保存逻辑
        print('Received file: $fileName ($fileSize bytes)');
        // 示例：保存到下载目录
        // final directory = await getExternalStorageDirectory();
        // final savedFile = File('${directory?.path}/$fileName');
        // await savedFile.writeAsBytes(fileData);
      }
    } catch (e) {
      print('Error handling message: $e');
    }
  }

  // 选择设备
  void selectDevice(Device device) {
    _selectedDevice = device;
    _messages = []; // 清空历史消息
    notifyListeners();
  }

  // 发送消息
  Future<void> sendMessage(String content) async {
    if (_selectedDevice == null || _userName == null) return;

    final message = Message(
      content: content,
      senderName: _userName!,
      isSent: true,
      timestamp: DateTime.now(),
    );

    _messages.add(message);
    notifyListeners();

    // 发送到网络
    final messageJson = {
      'type': 'message',
      'content': content,
      'senderName': _userName,
    };

    _networkService?.sendMessage(
      _selectedDevice!.ipAddress,
      _selectedDevice!.port,
      json.encode(messageJson),
    );
  }

  // 发送文件
  Future<void> sendFile(String filePath) async {
    if (_selectedDevice == null || _userName == null) return;

    final file = File(filePath);
    final fileName = file.path.split(io.Platform.pathSeparator).last;
    final fileSize = await file.length();

    // 创建文件消息
    final message = Message(
      content: fileName,
      senderName: _userName!,
      isSent: true,
      timestamp: DateTime.now(),
      isFile: true,
      filePath: filePath,
      fileSize: fileSize,
    );

    _messages.add(message);
    notifyListeners();

    // 读取文件内容并发送
    try {
      final fileData = await file.readAsBytes();
      
      // 发送文件数据
      _networkService?.sendFileData(
        _selectedDevice!.ipAddress,
        _selectedDevice!.port,
        fileData,
        fileName,
        fileSize,
      );
    } catch (e) {
      print('Error reading or sending file: $e');
    }
  }

  @override
  void dispose() {
    _networkService?.dispose();
    super.dispose();
  }
}
