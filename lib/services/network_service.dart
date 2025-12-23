import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:udp/udp.dart';
import 'package:network_info_plus/network_info_plus.dart';
import '../models/device.dart';

class NetworkService {
  static const int broadcastPort = 45678;
  static const int receivePort = 45679;
  static const String broadcastAddress = '255.255.255.255';
  static const Duration broadcastInterval = Duration(seconds: 3);

  late UDP _broadcastSocket;
  late UDP _receiveSocket;
  late Timer _broadcastTimer;
  late StreamSubscription<Datagram?> _receiveSubscription;

  final String userName;
  final Function(Device) onDeviceDiscovered;
  final Function(Datagram) onMessageReceived;

  NetworkService({
    required this.userName,
    required this.onDeviceDiscovered,
    required this.onMessageReceived,
  });

  Future<void> initialize() async {
    // Initialize broadcast socket
    _broadcastSocket = await UDP.bind(Endpoint.any(port: const Port(0)));
    if (_broadcastSocket.socket != null) {
      _broadcastSocket.socket!.broadcastEnabled = true;
    }

    // Initialize receive socket
    _receiveSocket = await UDP.bind(Endpoint.any(port: Port(receivePort)));
    _receiveSubscription = _receiveSocket.asStream().listen((datagram) {
      if (datagram != null) {
        _handleReceivedDatagram(datagram);
      }
    });

    // Start broadcasting
    _startBroadcasting();
  }

  void _startBroadcasting() {
    _broadcastTimer = Timer.periodic(broadcastInterval, (timer) {
      _broadcastDeviceInfo();
    });
    // Broadcast immediately
    _broadcastDeviceInfo();
  }

  void _broadcastDeviceInfo() {
    try {
      final networkInfo = NetworkInfo();
      networkInfo.getWifiIP().then((ip) {
        if (ip == null) return;

        final deviceInfo = {
          'type': 'discovery',
          'name': userName,
          'ip': ip,
          'port': receivePort,
        };

        final data = utf8.encode(json.encode(deviceInfo));
        _broadcastSocket.send(
          data,
          Endpoint.unicast(InternetAddress(broadcastAddress), port: Port(broadcastPort)),
        );
      });
    } catch (e) {
      print('Error broadcasting device info: $e');
    }
  }

  void _handleReceivedDatagram(Datagram datagram) {
    try {
      final data = utf8.decode(datagram.data);
      final message = json.decode(data);

      if (message['type'] == 'discovery') {
        final device = Device(
          name: message['name'],
          ipAddress: message['ip'],
          port: message['port'],
          lastSeen: DateTime.now(),
        );
        onDeviceDiscovered(device);
      } else {
        onMessageReceived(datagram);
      }
    } catch (e) {
      print('Error handling received datagram: $e');
    }
  }

  void sendMessage(String recipientIp, int recipientPort, String message) {
    try {
      final data = utf8.encode(message);
      _broadcastSocket.send(
        data,
        Endpoint.unicast(InternetAddress(recipientIp), port: Port(recipientPort)),
      );
    } catch (e) {
      print('Error sending message: $e');
    }
  }

  // 发送文件数据
  void sendFileData(String recipientIp, int recipientPort, List<int> fileData, String fileName, int fileSize) {
    try {
      // 发送文件元数据
      final fileMeta = {
        'type': 'file',
        'fileName': fileName,
        'fileSize': fileSize,
      };
      _broadcastSocket.send(
        utf8.encode(json.encode(fileMeta)),
        Endpoint.unicast(InternetAddress(recipientIp), port: Port(recipientPort)),
      );
      
      // 发送文件内容
      _broadcastSocket.send(
        fileData,
        Endpoint.unicast(InternetAddress(recipientIp), port: Port(recipientPort)),
      );
    } catch (e) {
      print('Error sending file: $e');
    }
  }

  Future<void> dispose() async {
    _broadcastTimer.cancel();
    await _receiveSubscription.cancel();
    _broadcastSocket.close();
    _receiveSocket.close();
  }
}
