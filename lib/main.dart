import 'package:camera/camera.dart';
import 'package:camera_app/display.dart'; 
import 'package:flutter/material.dart';
  
late List<CameraDescription> cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
 
  
  cameras = await availableCameras(); 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomePage(cameras: [],), 
    );
  }
}
