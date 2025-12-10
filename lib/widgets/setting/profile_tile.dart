import 'package:flutter/material.dart';

class ProfileTile extends StatelessWidget {
  final dynamic userProfile;
  final VoidCallback onTap;

  const ProfileTile({
    Key? key,
    this.userProfile,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color cardColor = Theme.of(context).cardColor;
    final Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black87;
    final Color subtitleColor = Theme.of(context).hintColor;
    final Color errorColor = Theme.of(context).colorScheme.error;
    // ---

    return Container(
      decoration: BoxDecoration(
        color: cardColor, // GANTI: Menggunakan cardColor
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: errorColor.withOpacity(0.2), // GANTI
          child:
              userProfile?.picture == null || userProfile!.picture.isEmpty
                  ? Icon(Icons.person, color: errorColor) // GANTI
                  : ClipOval(
                      child: Image.network(
                        userProfile!.picture,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.person, color: errorColor); // GANTI
                        },
                      ),
                    ),
        ),
        title: Text(
          userProfile?.name ?? '',
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor), // GANTI
        ),
        subtitle: Text(
          userProfile?.email ?? '',
          style: TextStyle(color: subtitleColor), // GANTI
        ),
        trailing: Icon(Icons.chevron_right, color: subtitleColor), // GANTI
        onTap: onTap,
      ),
    );
  }
}