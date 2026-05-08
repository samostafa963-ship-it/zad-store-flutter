import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import 'home_screen.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  String? _selectedCategory;
  double _minPrice = 0;
  double _maxPrice = 500;
  bool _onlyWithImage = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('فلتر البحث', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1A1A1A), fontFamily: 'Tajawal')),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => setState(() {
              _selectedCategory = null;
              _minPrice = 0;
              _maxPrice = 500;
              _onlyWithImage = false;
            }),
            child: const Text('إعادة تعيين', style: TextStyle(color: kPrimary, fontFamily: 'Tajawal', fontSize: 13)),
          ),
        ],
      ),
      body: Consumer<CategoryProvider>(
        builder: (context, catProvider, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('القسم', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, fontFamily: 'Tajawal')),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _selectedCategory = null),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedCategory == null ? kPrimary : kPrimaryLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('الكل', style: TextStyle(fontSize: 12, color: _selectedCategory == null ? Colors.white : kPrimary, fontFamily: 'Tajawal', fontWeight: FontWeight.w700)),
                    ),
                  ),
                  ...catProvider.categories.map((cat) => GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat.categoryKey),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedCategory == cat.categoryKey ? kPrimary : kPrimaryLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(cat.name, style: TextStyle(fontSize: 12, color: _selectedCategory == cat.categoryKey ? Colors.white : kPrimary, fontFamily: 'Tajawal', fontWeight: FontWeight.w700)),
                    ),
                  )),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('نطاق السعر', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, fontFamily: 'Tajawal')),
                  Text('${_minPrice.toInt()} - ${_maxPrice.toInt()} ج', style: const TextStyle(fontSize: 12, color: kPrimary, fontFamily: 'Tajawal', fontWeight: FontWeight.w700)),
                ],
              ),
              RangeSlider(
                values: RangeValues(_minPrice, _maxPrice),
                min: 0, max: 1000,
                divisions: 100,
                activeColor: kPrimary,
                inactiveColor: kPrimaryLight,
                onChanged: (v) => setState(() { _minPrice = v.start; _maxPrice = v.end; }),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('منتجات بصور فقط', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, fontFamily: 'Tajawal')),
                  Switch(value: _onlyWithImage, onChanged: (v) => setState(() => _onlyWithImage = v), activeColor: kPrimary),
                ],
              ),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(14)),
                  child: const Text('تطبيق الفلتر', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Tajawal'), textAlign: TextAlign.center),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
