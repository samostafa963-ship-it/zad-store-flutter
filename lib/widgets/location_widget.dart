import 'package:flutter/material.dart';

class LocationWidget extends StatelessWidget {
  final String address; // ده العنوان اللي هيتغير ديناميكيًا

  const LocationWidget({super.key, required this.address});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // الأيقونة باللون البرتقالي الجديد
          const Icon(Icons.location_on, color: Color(0xFFFF7A00), size: 35),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "اختر موقعك الجغرافي",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Tajawal', // لو مستخدم الخط ده لبراند زاد
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  address, // هنا هيظهر العنوان الفعلي زي "حدائق أكتوبر، الجيزة"
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
