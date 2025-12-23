import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:desktop_drop/desktop_drop.dart';
import '../models/device.dart';
import '../models/message.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final List<Device> devices;
  final List<Message> messages;
  final Device? selectedDevice;
  final Function(Device) onDeviceSelected;
  final Function(String) onMessageSent;
  final Function() onFileSelected;
  final Function(String) onFileDropped;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.devices,
    required this.messages,
    required this.selectedDevice,
    required this.onDeviceSelected,
    required this.onMessageSent,
    required this.onFileSelected,
    required this.onFileDropped,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _messageController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NetDrop'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Chip(
              label: Text(widget.userName),
              avatar: const Icon(Icons.person),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          // 设备区
          SizedBox(
            width: 250,
            child: Column(
              children: [
                AppBar(
                  automaticallyImplyLeading: false,
                  title: const Text('设备列表'),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () {},
                    ),
                  ],
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.devices.length,
                    itemBuilder: (context, index) {
                      final device = widget.devices[index];
                      final isSelected = widget.selectedDevice?.ipAddress == device.ipAddress;
                      return ListTile(
                        leading: const Icon(Icons.devices),
                        title: Text(device.name),
                        subtitle: Text(device.ipAddress),
                        trailing: Text(
                          '${DateTime.now().difference(device.lastSeen).inSeconds}s ago',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        selected: isSelected,
                        selectedTileColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        onTap: () => widget.onDeviceSelected(device),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          // 传输区
          Expanded(
            child: Column(
              children: [
                AppBar(
                  automaticallyImplyLeading: false,
                  title: widget.selectedDevice != null
                      ? Text('与 ${widget.selectedDevice!.name} 聊天')
                      : const Text('请选择设备'),
                ),
                Expanded(
                  child: DropTarget(
                    onDragDone: (details) async {
                      if (widget.selectedDevice != null && details.files.isNotEmpty) {
                        final filePath = details.files.first.path;
                        if (filePath != null) {
                          // 调用父组件的文件拖放回调
                          widget.onFileDropped(filePath);
                        }
                      }
                    },
                    onDragEntered: (details) {
                      // 可以添加拖放进入时的视觉反馈
                    },
                    onDragExited: (details) {
                      // 可以添加拖放离开时的视觉反馈
                    },
                    child: widget.selectedDevice != null
                        ? ListView.builder(
                            itemCount: widget.messages.length,
                            reverse: true,
                            itemBuilder: (context, index) {
                              final message = widget.messages[widget.messages.length - 1 - index];
                              return _buildMessageItem(message);
                            },
                          )
                        : const Center(
                            child: Text('请从左侧选择一个设备开始聊天'),
                          ),
                  ),
                ),
                // 输入区
                if (widget.selectedDevice != null)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.attach_file),
                          onPressed: widget.onFileSelected,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: const InputDecoration(
                              hintText: '输入消息...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(20)),
                              ),
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            ),
                            onSubmitted: (value) {
                              if (value.trim().isNotEmpty) {
                                widget.onMessageSent(value.trim());
                                _messageController.clear();
                              }
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.send),
                          onPressed: () {
                            final message = _messageController.text.trim();
                            if (message.isNotEmpty) {
                              widget.onMessageSent(message);
                              _messageController.clear();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageItem(Message message) {
    final isSent = message.isSent;
    return Align(
      alignment: isSent ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSent ? Theme.of(context).colorScheme.primary : Colors.grey[300],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isSent ? const Radius.circular(16) : Radius.zero,
            bottomRight: isSent ? Radius.zero : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (message.isFile) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.attach_file,
                    color: isSent ? Colors.white : Colors.black,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.content,
                        style: TextStyle(
                          color: isSent ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (message.fileSize != null) Text(
                        _formatFileSize(message.fileSize!),
                        style: TextStyle(
                          fontSize: 12,
                          color: isSent ? Colors.white.withOpacity(0.8) : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ] else ...[
              Text(
                message.content,
                style: TextStyle(
                  color: isSent ? Colors.white : Colors.black,
                ),
              ),
            ],
            Text(
              '${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 12,
                color: isSent ? Colors.white.withOpacity(0.8) : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    else if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    else if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    else return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
