import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class BannerWidget extends StatefulWidget {
  const BannerWidget({super.key});
  @override
  State<BannerWidget> createState() => _BannerWidgetState();
}

class _BannerWidgetState extends State<BannerWidget> {
  final PageController _pc = PageController(viewportFraction: 0.9);
  int _curr = 0;
  Timer? _t;

  final List<String> _bannerImages = [
    'https://via.placeholder.com/600x300',
    'https://via.placeholder.com/600x300',
    'https://via.placeholder.com/600x300',
    'https://via.placeholder.com/600x300',
  ];

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 5), (t) {
      if (_pc.hasClients) {
        _curr = (_curr + 1) % _bannerImages.length;
        _pc.animateToPage(_curr,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut);
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pc,
            itemCount: _bannerImages.length,
            onPageChanged: (i) => setState(() => _curr = i),
            itemBuilder: (_, i) => AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.1),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
                image: DecorationImage(
                  image: NetworkImage(_bannerImages[i]),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _bannerImages.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _curr == i ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: _curr == i ? AppColors.orangeBrand : Colors.grey[300],
                borderRadius: const BorderRadius.all(Radius.circular(10)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
