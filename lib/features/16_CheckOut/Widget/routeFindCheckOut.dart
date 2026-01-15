// lib/features/14_Find/widget/NameFind.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class routeFindCheckOut extends StatelessWidget {
  const routeFindCheckOut({Key? key}) : super(key: key);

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
            'Giỏ hàng',
            style: TextStyle(
              fontSize: 18,
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
