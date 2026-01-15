// lib/features/14_Find/widget/NameFind.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NameFind extends StatelessWidget {
  final String productName;

  const NameFind({Key? key, required this.productName}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
      child: Row(
        children: [
          // Home link
          InkWell(
            onTap: () {
              context.go('/');
            },
            child: const Text(
              'Trang chủ',
              style: TextStyle(
                fontSize: 19,
                color: Color.fromARGB(255, 0, 0, 0),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Arrow
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.chevron_right, size: 17, color: Colors.grey),
          ),

          // Search text
          const Text(
            'Tìm kiếm',
            style: TextStyle(
              fontSize: 18,
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),

          // Arrow
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.chevron_right, size: 17, color: Colors.grey),
          ),

          // Product name
          Flexible(
            child: Text(
              '"' + productName + '"',
              style: const TextStyle(
                fontSize: 17.5,
                color: Color.fromARGB(221, 50, 50, 50),
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
