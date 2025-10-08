// import 'dart:io';
// import 'package:flutter/material.dart';
// // ignore: depend_on_referenced_packages
// import 'package:hive/hive.dart';

// class ImageDisplay extends StatelessWidget {
//   const ImageDisplay({super.key, required String imagePath});

//   @override
//   Widget build(BuildContext context) {
//     final box = Hive.box<String>('imagesBox');
//     final imagePaths = box.values.toList();

//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.blue,
//         title: const Text(
//           'Photos',
//           style: TextStyle(color: Colors.black),
//         ),
//       ),
//       body: SizedBox(
//         width: double.infinity,
//         height: double.infinity,
//         child: imagePaths.isEmpty
//             ? const Center(
//                 child: Text(
//                   'No photos to display',
//                   style: TextStyle(fontSize: 18),
//                 ),
//               )
//             : GridView.builder(
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 3,
//                   crossAxisSpacing: 8.0,
//                   mainAxisSpacing: 8.0, 
//                   childAspectRatio: 1, 
//                 ),
//                 itemCount: imagePaths.length,
//                 itemBuilder: (context, index) {
//                   return Padding(
//                     padding: const EdgeInsets.all(4.0),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(8),
//                       child: Image.file(
//                         File(imagePaths[index]),
//                         fit: BoxFit.cover, 
//                       ),
//                     ),
//                   );
//                 },
//               ),
              
//       ),
//     );
//   }
// }
