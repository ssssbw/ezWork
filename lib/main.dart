import 'dart:io';

import 'package:easy_work/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

Future<void> initFrameLess() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 必须加上这一行
  await windowManager.ensureInitialized();

  // 隐藏窗口控制按钮
  WindowOptions windowOptions = const WindowOptions(
    size: Size(200, 400),
    center: false,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    windowButtonVisibility: false,
    titleBarStyle: TitleBarStyle.hidden,
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.setAsFrameless();
  });
}

void main() async {
  initFrameLess();
  final configManager = IniConfigManager();
  await configManager.loadConfig();
  runApp(const MyApp(title: "ddddddd"));
}
// ... 省略前面的 import 和 void main() ...

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.title});
  final String title;
  @override
  State<MyApp> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyApp> {
  // 替换掉原来的计数器变量
  // int _counter = 0;
  List<String> _textContent = []; // 用于存储小说文本，按行或按章节存储
  int _currentIndex = 0; // 当前阅读到的行索引
  FocusNode _focusNode = FocusNode();

  // 模拟一些初始文本，后续会替换为从文件读取
  @override
  void initState() {
    super.initState();
    _textContent = [
      "这是一行示例文本。点击右下角的按钮或按右键翻页。",
      "这是第二行内容，Flutter开发摸鱼软件非常简单！",
      "第三行：老板来了？一键隐藏就好！",
      // ...可以多写几行...
    ];
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }
  // 替换掉原来的增加计数器函数
  void _nextPage() {
    setState(() {
      if (_currentIndex < _textContent.length - 1) {
        _currentIndex++;
      } else {
        // 如果已经是最后一页，可以循环到第一页或提示
        _currentIndex = 0;
      }
    });
  }

  void _previousPage() {
    setState(() {
      if (_currentIndex > 0) {
        _currentIndex--;
      }
    });
  }

  //
  @override
  Widget build(BuildContext context) {
    final virtualWindowFrameBuilder = VirtualWindowFrameInit();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        child = virtualWindowFrameBuilder(context, child);
        return child;
      },
      home: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanStart: (details) {
          windowManager.startDragging();
        },
        child: Container(
          // 3. 给文本区域加一个轻微的半透明黑色背景，确保文字清晰
          // padding: EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Color(0xff212121), // 70%不透明的黑色
            borderRadius: BorderRadius.circular(8.0),
          ),
          // 4. 将内容放在屏幕右上角，而不是居中
          alignment: Alignment.centerLeft,
          child:  Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _textContent.isNotEmpty ? _textContent[_currentIndex] : '请选择TXT文件',
                style: const TextStyle(
                  fontSize: 15.0,
                  color: Color(0xff616161),
                  decoration: TextDecoration.none
                ),
              ),
              // 完整的键盘监听
              RawKeyboardListener(
                focusNode: _focusNode,
                onKey: (event) {
                  if (event.isKeyPressed(LogicalKeyboardKey.arrowRight)) {
                    _nextPage();
                  } else if (event.isKeyPressed(LogicalKeyboardKey.arrowLeft)) {
                    _previousPage();
                  } else if (event.isKeyPressed(LogicalKeyboardKey.enter)) {
                    // 可以添加其他快捷键功能
                    _nextPage();
                  }
                },
                child: SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}