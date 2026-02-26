import 'package:flutter/material.dart';
import '../models/user.dart';

class DoctorHeader extends StatelessWidget {
  final User doctor;
  final Color primaryColor;

  const DoctorHeader({
    super.key,
    required this.doctor,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor,
            primaryColor.withOpacity(0.7)
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 45,
            backgroundColor: Colors.white,
            child: Icon(Icons.person,
                size: 50, color: Colors.blue),
          ),
          const SizedBox(height: 12),
          Text(
            doctor.name,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
          Text(
            doctor.email,
            style:
            const TextStyle(color: Colors.white70),
          )
        ],
      ),
    );
  }
}

class SettingMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;

  const SettingMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon,
          color: color ?? Colors.blue),
      title: Text(
        title,
        style: const TextStyle(
            fontWeight: FontWeight.w600),
      ),
      trailing:
      const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
