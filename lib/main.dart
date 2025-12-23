import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'providers/app_provider.dart';
import 'screens/username_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AppProvider(),
      child: MaterialApp(
        title: 'NetDrop',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const AppRouter(),
      ),
    );
  }
}

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    
    // 根据是否设置了用户名来决定显示哪个界面
    if (appProvider.userName == null) {
      return UsernameScreen(
        onUsernameSubmitted: (username) {
          appProvider.setUsername(username);
        },
      );
    } else {
      return HomeScreen(
        userName: appProvider.userName!,
        devices: appProvider.devices,
        selectedDevice: appProvider.selectedDevice,
        messages: appProvider.messages,
        onDeviceSelected: (device) {
          appProvider.selectDevice(device);
        },
        onMessageSent: (content) {
          appProvider.sendMessage(content);
        },
        onFileSelected: () async {
          final result = await FilePicker.platform.pickFiles(
            type: FileType.any,
            allowMultiple: false,
          );
          if (result != null && result.files.single.path != null) {
            await appProvider.sendFile(result.files.single.path!);
          }
        },
        onFileDropped: (filePath) async {
          await appProvider.sendFile(filePath);
        },
      );
    }
  }
}
