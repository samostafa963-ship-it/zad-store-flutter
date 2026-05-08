import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildSection(
                    "مقدمة",
                    "تلتزم زاد ستور بحماية خصوصية مستخدميها. توضح هذه السياسة كيفية جمع بياناتك واستخدامها وحمايتها عند استخدامك لتطبيقنا.",
                  ),
                  _buildSection(
                    "البيانات التي نجمعها",
                    "• الاسم والبريد الإلكتروني\n• رقم الهاتف\n• عنوان التوصيل\n• بيانات الطلبات والمشتريات\n• بيانات الموقع الجغرافي (عند السماح)",
                  ),
                  _buildSection(
                    "كيف نستخدم بياناتك",
                    "• معالجة الطلبات والتوصيل\n• التواصل معك بخصوص طلباتك\n• تحسين خدماتنا وتجربة المستخدم\n• إرسال عروض وإشعارات (مع إمكانية إلغاء الاشتراك)",
                  ),
                  _buildSection(
                    "حماية بياناتك",
                    "نستخدم أحدث تقنيات التشفير والحماية لضمان أمان بياناتك. لا نشارك بياناتك الشخصية مع أطراف ثالثة إلا بموافقتك أو عند الضرورة القانونية.",
                  ),
                  _buildSection(
                    "ملفات تعريف الارتباط",
                    "يستخدم التطبيق ملفات تعريف الارتباط لتحسين تجربتك وتذكر تفضيلاتك. يمكنك التحكم في هذه الملفات من إعدادات جهازك.",
                  ),
                  _buildSection(
                    "حقوقك",
                    "• الحق في الاطلاع على بياناتك\n• الحق في تصحيح بياناتك\n• الحق في حذف حسابك وبياناتك\n• الحق في الاعتراض على معالجة بياناتك",
                  ),
                  _buildSection(
                    "التواصل معنا",
                    "إذا كان لديك أي استفسار حول سياسة الخصوصية، يمكنك التواصل معنا عبر واتساب: 01030496174",
                  ),
                  _buildSection(
                    "تحديثات السياسة",
                    "نحتفظ بحق تحديث هذه السياسة في أي وقت. سيتم إخطارك بأي تغييرات جوهرية عبر التطبيق.",
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      "آخر تحديث: أبريل 2026",
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                          fontFamily: 'Tajawal'),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Stack(
      children: [
        Container(height: 130, color: const Color(0xFF1A1A1A)),
        Positioned(
          right: 0,
          top: 0,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.42,
            height: 130,
            color: const Color(0xFFFF7A00),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  top: -20,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.08),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 16,
                    right: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: const [
                      Icon(Icons.lock_outline_rounded,
                          color: Colors.white, size: 32),
                      SizedBox(height: 6),
                      Text("خصوصيتك",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Tajawal')),
                      Text("أولويتنا",
                          style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontFamily: 'Tajawal')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            right: MediaQuery.of(context).size.width * 0.42 + 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_forward_ios_rounded,
                      color: Colors.white, size: 16),
                ),
              ),
              const SizedBox(height: 12),
              const Text("سياسة",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Tajawal')),
              const Text("الخصوصية",
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                      fontFamily: 'Tajawal')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSection(String title, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Tajawal',
                  color: Color(0xFF1A1A1A))),
          const SizedBox(height: 8),
          Text(content,
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontFamily: 'Tajawal',
                  height: 1.8)),
        ],
      ),
    );
  }
}
