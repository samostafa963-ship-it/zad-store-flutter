import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/auth_service.dart';
import '../models/user.dart';
import 'login_page.dart';
import 'privacy_policy_screen.dart';
import 'terms_screen.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _authService = AuthService();
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Color(0xFF1A1A1A),
      statusBarIconBrightness: Brightness.light,
    ));
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await _authService.getSavedUser();
    setState(() {
      _user = user;
      _isLoading = false;
    });
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text("تسجيل الخروج",
            style:
                TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold)),
        content: const Text("هتخرج من حسابك؟",
            style: TextStyle(fontFamily: 'Tajawal', color: Colors.grey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("لا",
                style: TextStyle(color: Colors.grey, fontFamily: 'Tajawal')),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _authService.logout();
              setState(() => _user = null);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("نعم اخرج",
                style: TextStyle(color: Colors.white, fontFamily: 'Tajawal')),
          ),
        ],
      ),
    );
  }

  void _goToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    ).then((_) => _loadUser());
  }

  Future<void> _rateApp() async {
    final inAppReview = InAppReview.instance;
    if (await inAppReview.isAvailable()) {
      inAppReview.requestReview();
    } else {
      inAppReview.openStoreListing();
    }
  }

  Future<void> _openWhatsApp() async {
    final url = Uri.parse('https://wa.me/201030496174');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      _showSnack('تعذر فتح واتساب');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'Tajawal')),
        backgroundColor: const Color(0xFFFF7A00),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showComingSoon() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text("🚀", style: TextStyle(fontSize: 40)),
            SizedBox(height: 12),
            Text("قريباً",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Tajawal')),
            SizedBox(height: 8),
            Text("هذه الميزة ستكون متاحة قريباً",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, color: Colors.grey, fontFamily: 'Tajawal')),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A00),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("حسناً",
                style: TextStyle(color: Colors.white, fontFamily: 'Tajawal')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        body:
            Center(child: CircularProgressIndicator(color: Color(0xFFFF7A00))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildRewardsRow(),
            const SizedBox(height: 12),
            _buildOrdersCard(),
            const SizedBox(height: 20),
            _buildSectionLabel("الإعدادات والمزيد"),
            const SizedBox(height: 12),
            _buildSettingsSection(),
            const SizedBox(height: 16),
            const Text("زاد ستور — الإصدار 1.0.0",
                style: TextStyle(
                    fontSize: 11, color: Colors.grey, fontFamily: 'Tajawal')),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 200,
          color: const Color(0xFF1A1A1A),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.42,
            height: 200,
            color: const Color(0xFFFF7A00),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  top: -20,
                  child: Container(
                    width: 140,
                    height: 140,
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
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.15),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.3), width: 2),
                        ),
                        child: _user != null
                            ? Center(
                                child: Text(
                                  _user!.name.isNotEmpty
                                      ? _user!.name[0].toUpperCase()
                                      : "؟",
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Tajawal'),
                                ),
                              )
                            : const Icon(Icons.person_rounded,
                                color: Colors.white70, size: 32),
                      ),
                      const SizedBox(height: 8),
                      if (_user != null) ...[
                        Text(
                          _user!.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Tajawal'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text("✓ مسجل",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontFamily: 'Tajawal')),
                        ),
                      ] else ...[
                        const Text("زائر",
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontFamily: 'Tajawal')),
                      ],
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
            left: 20,
            right: MediaQuery.of(context).size.width * 0.42 + 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_user != null)
                GestureDetector(
                  onTap: _logout,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text("خروج",
                        style: TextStyle(
                            color: Colors.red,
                            fontSize: 11,
                            fontFamily: 'Tajawal')),
                  ),
                )
              else
                const SizedBox(height: 28),
              const SizedBox(height: 16),
              const Text("حسابي",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Tajawal')),
              const SizedBox(height: 8),
              if (_user == null)
                GestureDetector(
                  onTap: _goToLogin,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7A00),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text("سجل الآن",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Tajawal')),
                  ),
                )
              else
                Text(_user!.email,
                    style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontFamily: 'Tajawal'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRewardsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (_user == null) ...[
            Expanded(
              child: GestureDetector(
                onTap: _goToLogin,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E6),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(Icons.lock_outline_rounded,
                            color: Color(0xFFFF7A00), size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("تسجيل الدخول",
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Tajawal',
                                    color: Color(0xFF1A1A1A))),
                            Text("بجوجل أو بريدك الإلكتروني",
                                style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                    fontFamily: 'Tajawal')),
                          ],
                        ),
                      ),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7A00),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ] else ...[
            Expanded(
              child: GestureDetector(
                onTap: _showComingSoon,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5EE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.card_giftcard_rounded,
                            color: Color(0xFF0F6E56), size: 24),
                      ),
                      const SizedBox(height: 10),
                      const Text("مكافآتي",
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Tajawal',
                              color: Color(0xFF1A1A1A))),
                      const Text("0 نقطة",
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                              fontFamily: 'Tajawal')),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: const LinearProgressIndicator(
                          value: 0,
                          backgroundColor: Color(0xFFF0F0F0),
                          color: Color(0xFF0F6E56),
                          minHeight: 5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: _showComingSoon,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.confirmation_number_rounded,
                            color: Color(0xFFFF7A00), size: 24),
                      ),
                      const SizedBox(height: 10),
                      const Text("قسائمي",
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Tajawal',
                              color: Color(0xFF1A1A1A))),
                      const Text("لا توجد قسائم",
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                              fontFamily: 'Tajawal')),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: const LinearProgressIndicator(
                          value: 0,
                          backgroundColor: Color(0xFFF0F0F0),
                          color: Color(0xFFFF7A00),
                          minHeight: 5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrdersCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: _showComingSoon,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.inventory_2_outlined,
                    color: Color(0xFF3B5BDB), size: 24),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("طلباتي",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Tajawal',
                            color: Color(0xFF1A1A1A))),
                    Text("تابع حالة طلباتك السابقة",
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            fontFamily: 'Tajawal')),
                  ],
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Color(0xFF3B5BDB), size: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                fontFamily: 'Tajawal',
                color: Color(0xFF1A1A1A))),
      ),
    );
  }

  Widget _buildSettingsSection() {
    final items = [
      {
        "icon": Icons.star_rounded,
        "label": "قيّم التطبيق",
        "subtitle": "ساعدنا بتقييمك على المتجر",
        "bg": const Color(0xFFFFF8E6),
        "color": const Color(0xFFB8860B),
        "onTap": _rateApp,
        "showDivider": true,
        "trailing": Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
              5,
              (i) => const Icon(Icons.star_rounded,
                  color: Color(0xFFFFC107), size: 14)),
        ),
      },
      {
        "icon": Icons.lock_outline_rounded,
        "label": "سياسة الخصوصية",
        "subtitle": "اعرف كيف نحمي بياناتك",
        "bg": const Color(0xFFEEF0FF),
        "color": Colors.indigo,
        "onTap": () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
        "showDivider": true,
        "trailing": const Icon(Icons.arrow_back_ios_rounded,
            color: Colors.grey, size: 14),
      },
      {
        "icon": Icons.description_outlined,
        "label": "الشروط والأحكام",
        "subtitle": "اقرأ شروط استخدام التطبيق",
        "bg": const Color(0xFFE8F5EE),
        "color": const Color(0xFF0F6E56),
        "onTap": () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const TermsScreen())),
        "showDivider": true,
        "trailing": const Icon(Icons.arrow_back_ios_rounded,
            color: Colors.grey, size: 14),
      },
      {
        "icon": Icons.chat_bubble_outline_rounded,
        "label": "تواصل معنا",
        "subtitle": "نحن هنا لمساعدتك دائماً",
        "bg": const Color(0xFFFFF0E6),
        "color": const Color(0xFFFF7A00),
        "onTap": _openWhatsApp,
        "showDivider": false,
        "trailing": const Icon(Icons.arrow_back_ios_rounded,
            color: Colors.grey, size: 14),
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: items.map((item) {
            return Column(
              children: [
                InkWell(
                  onTap: item["onTap"] as VoidCallback,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        item["trailing"] as Widget,
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(item["label"] as String,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Tajawal',
                                    color: Color(0xFF1A1A1A))),
                            const SizedBox(height: 3),
                            Text(item["subtitle"] as String,
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                    fontFamily: 'Tajawal')),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: item["bg"] as Color,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(item["icon"] as IconData,
                              color: item["color"] as Color, size: 22),
                        ),
                      ],
                    ),
                  ),
                ),
                if (item["showDivider"] as bool)
                  const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: Color(0xFFF0F0F0)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
