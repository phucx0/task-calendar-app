import 'dart:io';
import 'package:path_provider/path_provider.dart';

Future<void> writeLog(String message) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/app_log.txt');

  final time = DateTime.now().toString();

  await file.writeAsString(
    "[$time] $message\n",
    mode: FileMode.append,
  );

  // print("LOG PATH: ${file.path}");
}