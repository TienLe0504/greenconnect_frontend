// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../7_support_chat/bloc/chat_bloc.dart';
// import '../../7_support_chat/screens/chat/chat_screen.dart';

// class FormChatSupport extends StatelessWidget {
//   final VoidCallback onBack;

//   const FormChatSupport({Key? key, required this.onBack}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         // Breadcrumb Navigation
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
//           decoration: BoxDecoration(color: Colors.white),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   GestureDetector(
//                     onTap: onBack,
//                     child: MouseRegion(
//                       cursor: SystemMouseCursors.click,
//                       child: const Text(
//                         'Trung tâm giúp đỡ',
//                         style: TextStyle(
//                           fontSize: 30,
//                           fontWeight: FontWeight.w900,
//                           color: Color.fromARGB(255, 0, 0, 0),
//                           fontFamily: 'Montserrat',
//                         ),
//                       ),
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                     child: Icon(
//                       Icons.chevron_right,
//                       size: 20,
//                       color: Colors.grey.shade600,
//                     ),
//                   ),
//                   const Text(
//                     'Hỗ trợ trực tuyến',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w900,
//                       color: Color.fromARGB(221, 0, 0, 0),
//                       fontFamily: 'Montserrat',
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         // Chat Screen
//         Expanded(
//           child: BlocProvider(
//             create: (context) => ChatBloc(),
//             child: const ChatScreen(conversationId: 'conv_1'),
//           ),
//         ),
//       ],
//     );
//   }
// }
