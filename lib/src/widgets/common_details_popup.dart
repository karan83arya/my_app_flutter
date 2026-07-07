import 'package:flutter/material.dart';

const primaryColor = Color(0xFF5B2EFF);
const textPrimary = Color(0xFF2E2E2E);
const textSecondary = Color(0xFF6B7280);

class DetailItem {

  final IconData icon;
  final String label;
  final String value;

  DetailItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}

class CommonDetailsPopup extends StatelessWidget {

  final String title;

  final String subtitle;

  final String? imageUrl;

  final List<DetailItem> details;

  const CommonDetailsPopup({
    super.key,
    required this.title,
    required this.subtitle,
    required this.details,
    this.imageUrl,
  });

  Widget buildInfoTile(
    DetailItem item,
  ) {

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Container(
            padding: const EdgeInsets.all(10),

            decoration: BoxDecoration(
              color:
                  primaryColor.withOpacity(0.08),

              borderRadius:
                  BorderRadius.circular(14),
            ),

            child: Icon(
              item.icon,
              color: primaryColor,
              size: 20,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(
                  item.label,

                  style: const TextStyle(
                    color: textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  item.value.isEmpty
                      ? "-"
                      : item.value,

                  style: const TextStyle(
                    color: textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Dialog(

      backgroundColor: Colors.transparent,

      insetPadding:
          const EdgeInsets.all(20),

      child: Container(

        padding: const EdgeInsets.all(22),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(32),

          boxShadow: [
            BoxShadow(
              color:
                  Colors.black.withOpacity(0.08),

              blurRadius: 20,

              offset: const Offset(0, 10),
            ),
          ],
        ),

        child: SingleChildScrollView(

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [

              // ==========================
              // TOP BAR
              // ==========================

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                children: [

                  const Text(
                    "Details",

                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),

                  GestureDetector(

                    onTap: () {
                      Navigator.pop(context);
                    },

                    child: Container(

                      padding:
                          const EdgeInsets.all(8),

                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.close,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ==========================
              // IMAGE
              // ==========================

              CircleAvatar(
                radius: 46,

                backgroundImage:
                    imageUrl != null &&
                            imageUrl!
                                .isNotEmpty

                        ? NetworkImage(imageUrl!)

                        : null,

                child: imageUrl == null

                    ? const Icon(
                        Icons.person,
                        size: 42,
                      )

                    : null,
              ),

              const SizedBox(height: 16),

              Text(
                title,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                subtitle,

                style: const TextStyle(
                  color: textSecondary,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 28),

              // ==========================
              // DETAILS
              // ==========================

              ...details.map(
                (item) =>
                    buildInfoTile(item),
              ),
            ],
          ),
        ),
      ),
    );
  }
}