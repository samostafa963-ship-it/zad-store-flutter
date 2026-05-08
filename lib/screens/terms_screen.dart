import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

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
                    "القبول بالشروط",
                    "باستخدامك لتطبيق زاد ستور، فأنت توافق على الالتزام بهذه الشروط والأحكام. إذا كنت لا توافق على هذه الشروط، يرجى عدم استخدام التطبيق.",
                  ),
                  _buildSection(
                    "الخدمات المقدمة",
                    "تقدم زاد ستور خدمة توصيل المنتجات الغذائية والاحتياجات المنزلية. نحتفظ بحق تعديل الخدمات المتاحة في أي وقت.",
                  ),
                  _buildSection(
                    "حساب المستخدم",
                    "• يجب أن تكون المعلومات المقدمة صحيحة ودقيقة\n• أنت مسؤول عن الحفاظ على سرية بيانات حسابك\n• يجب إخطارنا فوراً في حالة الاشتباه بأي استخدام غير مصرح به",
                  ),
                  _buildSection(
                    "الطلبات والتوصيل",
                    "• نسعى لتوصيل طلباتك في أسرع وقت ممكن\n• قد تتأثر أوقات التوصيل بظروف خارجة عن إرادتنا\n• نحتفظ بحق رفض أو إلغاء أي طلب في حالات استثنائية",
                  ),
                  _buildSection(
                    "الأسعار والدفع",
                    "• الأسعار المعروضة شاملة الضريبة\n• نحتفظ بحق تغيير الأسعار دون إشعار مسبق\n• في حالة وجود خطأ في السعر، سيتم إخطارك قبل تنفيذ الطلب",
                  ),
                  _buildSection(
                    "الإلغاء والاسترداد",
                    "• يمكن إلغاء الطلب قبل بدء التحضير\n• سيتم استرداد المبالغ وفقاً لسياسة الاسترداد المعتمدة\n• للاستفسار تواصل معنا عبر واتساب: 01030496174",
                  ),
                  _buildSection(
                    "المسؤولية",
                    "لا تتحمل زاد ستور المسؤولية عن أي أضرار غير مباشرة ناتجة عن استخدام التطبيق أو تعذر استخدامه.",
                  ),
                  _buildSection(
                    "التعديلات",
                    "نحتفظ بحق تعديل هذه الشروط في أي وقت. استمرارك في استخدام التطبيق بعد التعديلات يعني موافقتك عليها.",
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
                      Icon(Icons.description_outlined,
                          color: Colors.white, size: 32),
                      SizedBox(height: 6),
                      Text("اقرأها",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Tajawal')),
                      Text("وافهمها كويس",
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
              const Text("الشروط",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Tajawal')),
              const Text("والأحكام",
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
