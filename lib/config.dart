// config.dart
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class IniConfigManager {
  static final IniConfigManager _instance = IniConfigManager._internal();
  factory IniConfigManager() => _instance;
  IniConfigManager._internal();

  Map<String, String> _config = {};
  String _configPath = '';

  Future<void> loadConfig() async {
    // 使用应用文档目录
    final directory = await getApplicationDocumentsDirectory();
    final configDir = Directory('${directory.path}/ezWorkConfig');
    // 确保目录存在
    // final directory = Directory('/Users/xw.zhu/ezWork');
    if (!await configDir.exists()) {
      await configDir.create(recursive: true);
    }

    final file = File('${configDir.path}/config.ini');
    _configPath = '${configDir.path}/config.ini';
    log('${configDir.path}/config.ini');
    if (await file.exists()) {
      final content = await file.readAsString();
      _parseIniContent(content);
    } else {
      // 创建默认配置
      _createDefaultConfig();
      await saveConfig();
    }
  }

  void _parseIniContent(String content) {
    final lines = content.split('\n');
    for (var line in lines) {
      line = line.trim();
      // 跳过空行和注释行
      if (line.isEmpty || line.startsWith('#') || line.startsWith(';')) {
        continue;
      }

      // 解析 key=value 格式
      if (line.contains('=')) {
        final parts = line.split('=');
        if (parts.length >= 2) {
          final key = parts[0].trim();
          final value = parts.sublist(1).join('=').trim(); // 处理值中包含等号的情况
          _config[key] = value;
        }
      }
    }
  }

  void _createDefaultConfig() {
    _config = {
      'theme.backgroundColor': "0xff212121",
      'theme.textColor': '0xff616161',
      'theme.opacity': '0.7',
      'theme.fontSize': '16',
      'reading.bookPath': '',
    };
  }

  Future<void> saveConfig() async {
    final file = File(_configPath);
    final StringBuffer content = StringBuffer();

    // 添加注释
    content.writeln('# Easy Work Configuration File');
    content.writeln('# Generated automatically');
    content.writeln('');

    _config.forEach((key, value) {
      content.writeln('$key=$value');
    });

    await file.writeAsString(content.toString());
  }

  // 获取配置值的方法
  String getString(String key, [String defaultValue = '']) {
    return _config[key] ?? defaultValue;
  }

  int getInt(String key, [int defaultValue = 0]) {
    final value = _config[key];
    if (value == null) return defaultValue;
    return int.tryParse(value) ?? defaultValue;
  }

  double getDouble(String key, [double defaultValue = 0.0]) {
    final value = _config[key];
    if (value == null) return defaultValue;
    return double.tryParse(value) ?? defaultValue;
  }

  bool getBool(String key, [bool defaultValue = false]) {
    final value = _config[key];
    if (value == null) return defaultValue;
    return value.toLowerCase() == 'true';
  }

  // 设置配置值的方法
  void setString(String key, String value) {
    _config[key] = value;
    saveConfig();
  }

  void setInt(String key, int value) {
    _config[key] = value.toString();
    saveConfig();
  }

  void setDouble(String key, double value) {
    _config[key] = value.toString();
    saveConfig();
  }

  void setBool(String key, bool value) {
    _config[key] = value.toString();
    saveConfig();
  }

  // 特定配置获取方法
  Color getBackgroundColor() {
    final colorHex = getString('theme.backgroundColor', "0xff212121");
    try {
      return Color(int.parse(colorHex));
    } catch (e) {
      return Colors.black; // 默认黑色
    }
  }

  Color getTextColor() {
    final colorHex = getString('theme.textColor', '0xff616161');
    try {
      return Color(int.parse(colorHex));
    } catch (e) {
      return Colors.white; // 默认白色
    }
  }

  double getOpacity() {
    return getDouble('theme.opacity', 0.7);
  }

  double getFontSize() {
    return getDouble('theme.fontSize', 16.0);
  }

  String getBookPath() {
    return getString('reading.bookPath', '');
  }

  bool getShowFloatingButton() {
    return getBool('ui.showFloatingButton', true);
  }
}
