import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'golf_card.dart';

class StatWidget extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  
  const StatWidget({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GolfCard(
      child: Column(
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: 8),
          Text(
            label, 
            style: TextStyle(fontSize: 14, color: Colors.grey[600])
          ),
          Text(
            value, 
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)
          ),
        ],
      ),
    );
  }
} 