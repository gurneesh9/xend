import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../theme/colors.dart';

class ContactAvatar extends StatelessWidget {
  final Contact contact;
  final double size;
  final bool showName;
  final bool showStatus;

  const ContactAvatar({
    super.key,
    required this.contact,
    this.size = 48,
    this.showName = false,
    this.showStatus = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              child: Text(
                contact.initials,
                style: TextStyle(
                  fontSize: size * 0.35,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            if (showStatus)
              Positioned(
                bottom: 0,
                left: size * 0.3,
                child: _StatusDot(isOnline: contact.isOnline, parentSize: size),
              ),
          ],
        ),
        if (showName) ...[
          const SizedBox(height: 6),
          Text(
            contact.name.split(' ').first,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _StatusDot extends StatelessWidget {
  final bool isOnline;
  final double parentSize;

  const _StatusDot({required this.isOnline, required this.parentSize});

  @override
  Widget build(BuildContext context) {
    final dotSize = parentSize * 0.28;
    return Container(
      width: dotSize,
      height: dotSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isOnline ? AppColors.onlineDot : Colors.transparent,
        border: isOnline ? null : Border.all(color: AppColors.textSecondary, width: 1.5),
      ),
    );
  }
}

class ContactListTile extends StatelessWidget {
  final Contact contact;
  final VoidCallback? onTap;

  const ContactListTile({super.key, required this.contact, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.cardBorder),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: ContactAvatar(contact: contact, size: 44),
          title: Text(
            contact.name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: contact.isOnline ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          trailing: Icon(
            Icons.chevron_right,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ),
      ),
    );
  }
}
