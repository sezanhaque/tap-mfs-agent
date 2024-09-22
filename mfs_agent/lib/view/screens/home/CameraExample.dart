import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraExample extends StatefulWidget {
  @override
  _CameraExampleState createState() => _CameraExampleState();
}

class _CameraExampleState extends State<CameraExample> {
  CameraController? _cameraController;
  List<CameraDescription>? cameras;
  bool isCameraPermissionGranted = false;
  bool isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    checkCameraPermission();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  // Check and request camera permission
  Future<void> checkCameraPermission() async {
    print('Checking camera permission...');
    var status = await Permission.camera.status;

    if (status.isGranted) {
      print('Camera permission already granted');
      initializeCamera();
    } else if (status.isDenied || status.isPermanentlyDenied) {
      print('Camera permission denied, requesting permission...');
      var result = await Permission.camera.request();

      if (result.isGranted) {
        print('Camera permission granted');
        initializeCamera();
      } else {
        print('Camera permission denied');
        // Handle the case where permission is denied
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Camera permission is required to use this feature.')),
        );
      }
    }
  }

  // Initialize the camera
  Future<void> initializeCamera() async {
    try {
      cameras = await availableCameras();
      _cameraController =
          CameraController(cameras!.first, ResolutionPreset.high);
      await _cameraController!.initialize();
      setState(() {
        isCameraInitialized = true;
      });
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Camera Example')),
      body: isCameraInitialized
          ? Column(
              children: [
                AspectRatio(
                  aspectRatio: _cameraController!.value.aspectRatio,
                  child: CameraPreview(_cameraController!),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      final image = await _cameraController!.takePicture();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Picture saved to ${image.path}')),
                      );
                    } catch (e) {
                      print('Error capturing image: $e');
                    }
                  },
                  child: Text('Take Picture'),
                )
              ],
            )
          : Center(child: CircularProgressIndicator()),
    );
  }
}
