class Message {
  final String content;
  final String senderName;
  final bool isSent;
  final DateTime timestamp;
  final bool isFile;
  final String? filePath;
  final int? fileSize;

  Message({
    required this.content,
    required this.senderName,
    required this.isSent,
    required this.timestamp,
    this.isFile = false,
    this.filePath,
    this.fileSize,
  });
}
