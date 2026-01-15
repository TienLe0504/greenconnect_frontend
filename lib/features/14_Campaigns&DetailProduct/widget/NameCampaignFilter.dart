// lib/features/14_Campaigns&DetailProduct/widget/NameCampaignFilter.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_bloc.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_event.dart';

class NameCampaignFilter extends StatelessWidget {
  final String title; // "Flash Sale", "Sản phẩm mới", etc.

  const NameCampaignFilter({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
      child: Row(
        children: [
          // Home link
          InkWell(
            onTap: () {
              context.read<SidebarBloc>().add(const ResetSidebarSelection());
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

          // Products text
          const Text(
            'Sản phẩm',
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

          // Title (campaign/filter name)
          Flexible(
            child: Text(
              title,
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
