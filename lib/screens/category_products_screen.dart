import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../models/product.dart';

const Color kPrimary = Color(0xFFD100BC);
const Color kPrimaryLight = Color(0xFFfce8f9);

class CategoryProductsScreen extends StatefulWidget {
  final String categoryName;
  final String categoryKey;

  const CategoryProductsScreen({
    super.key,
    required this.categoryName,
    required this.categoryKey,
  });

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  final ScrollController _scrollController = ScrollController();
  final ScrollController _chipsController = ScrollController();
  int _selectedChip = -1;
  final Set<String> _favorites = {};
  bool _isScrollingToSection = false;
  List<Map<String, dynamic>> _sortedGroups = [];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: kPrimary,
      statusBarIconBrightness: Brightness.light,
    ));
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    FocusManager.instance.primaryFocus?.unfocus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false)
          .fetchGroupedProducts(widget.categoryKey);
    });

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _chipsController.dispose();
    super.dispose();
  }

  // ✅ ترتيب الأقسام بـ sub_category_order
  List<Map<String, dynamic>> _getSortedGroups(
      List<Map<String, dynamic>> groups) {
    final sorted = List<Map<String, dynamic>>.from(groups);
    sorted.sort((a, b) {
      final aProds = a['products'] as List;
      final bProds = b['products'] as List;
      final aOrder =
          aProds.isNotEmpty ? (aProds.first['sub_category_order'] ?? 999) : 999;
      final bOrder =
          bProds.isNotEmpty ? (bProds.first['sub_category_order'] ?? 999) : 999;
      return (aOrder as num).compareTo(bOrder as num);
    });
    return sorted;
  }

  void _onScroll() {
    if (_isScrollingToSection || _sortedGroups.isEmpty) return;
    // نحدد الـ chip بناءً على الـ scroll position
    _updateChipFromScroll();
  }

  void _updateChipFromScroll() {
    if (_sortedGroups.isEmpty) return;
    // نحسب الـ offset لكل section
    double offset = 8.0; // padding top
    final scrollOffset = _scrollController.offset;

    for (int i = 0; i < _sortedGroups.length; i++) {
      final productCount = (_sortedGroups[i]['products'] as List).length;
      final rows = (productCount / 3).ceil();
      final sectionHeight = 54.0 + (rows * _cardHeight()) + ((rows - 1) * 16.0);

      if (scrollOffset < offset + sectionHeight - 80) {
        if (_selectedChip != i) {
          setState(() => _selectedChip = i);
          _scrollChipIntoView(i);
        }
        return;
      }
      offset += sectionHeight;
    }
  }

  double _cardHeight() {
    // childAspectRatio 0.62 مع عرض = (screenWidth - 24 - 16) / 3
    final screenWidth = WidgetsBinding.instance.window.physicalSize.width /
        WidgetsBinding.instance.window.devicePixelRatio;
    final cardWidth = (screenWidth - 24 - 16) / 3;
    return cardWidth / 0.62;
  }

  void _scrollChipIntoView(int index) {
    _chipsController.animateTo(
      index * 110.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  // ✅ حساب الـ offset لكل section بدقة
  double _getSectionOffset(int targetIndex) {
    double offset = 8.0;
    for (int i = 0; i < targetIndex; i++) {
      final productCount = (_sortedGroups[i]['products'] as List).length;
      final rows = (productCount / 3).ceil();
      final sectionHeight = 54.0 + (rows * _cardHeight()) + ((rows - 1) * 16.0);
      offset += sectionHeight;
    }
    return offset;
  }

  void _scrollToSection(int index) {
    setState(() {
      _selectedChip = index;
      _isScrollingToSection = true;
    });
    _scrollChipIntoView(index);

    if (index == -1) {
      _scrollController
          .animateTo(0,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut)
          .then((_) {
        if (mounted) setState(() => _isScrollingToSection = false);
      });
      return;
    }

    if (index >= _sortedGroups.length) {
      setState(() => _isScrollingToSection = false);
      return;
    }

    final targetOffset = _getSectionOffset(index);
    final maxOffset = _scrollController.position.maxScrollExtent;

    _scrollController
        .animateTo(
      targetOffset.clamp(0.0, maxOffset),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    )
        .then((_) {
      if (mounted) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) setState(() => _isScrollingToSection = false);
        });
      }
    });
  }

  void _showProductPopup(BuildContext context, ProductModel product) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          final qty = cart.getQuantity(product.id);
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(top: 12, bottom: 16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFDDDDDD),
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                  ),
                ),
                SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: product.image.isNotEmpty
                      ? Image.network(product.image,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                              Icons.fastfood_outlined,
                              color: kPrimary,
                              size: 80))
                      : const Icon(Icons.fastfood_outlined,
                          color: kPrimary, size: 80),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(product.name,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Tajawal',
                              color: Color(0xFF1A1A1A))),
                      const SizedBox(height: 6),
                      if (product.description.isNotEmpty)
                        Text(product.description,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                                fontFamily: 'Tajawal')),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          qty == 0
                              ? ElevatedButton.icon(
                                  onPressed: () {
                                    cart.addToCart(product);
                                    setModalState(() {});
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.add,
                                      color: Colors.white, size: 18),
                                  label: const Text("أضف للسلة",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontFamily: 'Tajawal',
                                          fontWeight: FontWeight.w800)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: kPrimary,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 12),
                                  ),
                                )
                              : Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        cart.removeFromCart(product.id);
                                        setModalState(() {});
                                        setState(() {});
                                      },
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: const BoxDecoration(
                                          color: kPrimaryLight,
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(10)),
                                        ),
                                        child: const Icon(Icons.remove,
                                            color: kPrimary, size: 18),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      child: Text("$qty",
                                          style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF1A1A1A),
                                              fontFamily: 'Tajawal')),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        cart.addToCart(product);
                                        setModalState(() {});
                                        setState(() {});
                                      },
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: const BoxDecoration(
                                          color: kPrimary,
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(10)),
                                        ),
                                        child: const Icon(Icons.add,
                                            color: Colors.white, size: 18),
                                      ),
                                    ),
                                  ],
                                ),
                          Text(
                            "${product.price.toStringAsFixed(2)} ج",
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: kPrimary,
                                fontFamily: 'Tajawal'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<ProductProvider>(
        builder: (context, provider, _) {
          final rawGroups = provider.groupedProducts;
          _sortedGroups = _getSortedGroups(rawGroups);
          final totalProducts = _sortedGroups.fold<int>(
              0, (sum, g) => sum + (g['products'] as List).length);

          return Column(
            children: [
              _buildHeader(totalProducts),
              if (_sortedGroups.isNotEmpty) _buildChips(),
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: kPrimary))
                    : _sortedGroups.isEmpty
                        ? const Center(
                            child: Text("لا توجد منتجات",
                                style: TextStyle(
                                    fontFamily: 'Tajawal', color: Colors.grey)))
                        : _buildProductsList(),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cart, _) =>
            cart.itemCount > 0 ? _buildCartBar(cart) : const SizedBox(),
      ),
    );
  }

  Widget _buildHeader(int totalProducts) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) => Container(
        color: kPrimary,
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 12,
          bottom: 12,
          left: 14,
          right: 14,
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.white, size: 18),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.categoryName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Tajawal',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    "$totalProducts منتج",
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ],
              ),
            ),
            Stack(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color.fromRGBO(255, 255, 255, 0.18),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: const Icon(Icons.shopping_cart_outlined,
                      color: Colors.white, size: 18),
                ),
                if (Provider.of<CartProvider>(context).itemCount > 0)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 15,
                      height: 15,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF3B30),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                          "${Provider.of<CartProvider>(context).itemCount}",
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChips() {
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: Colors.white,
        border:
            Border(bottom: BorderSide(color: Color(0xFFF0E0EC), width: 0.5)),
      ),
      child: ListView.builder(
        controller: _chipsController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        itemCount: _sortedGroups.length + 1,
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final isSelected =
              isAll ? _selectedChip == -1 : _selectedChip == index - 1;
          final label =
              isAll ? 'الكل' : (_sortedGroups[index - 1]['_id'] ?? '');
          return GestureDetector(
            onTap: () => _scrollToSection(isAll ? -1 : index - 1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: isSelected ? kPrimary : const Color(0xFFF7F7F7),
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                border: Border.all(
                  color: isSelected ? kPrimary : const Color(0xFFEEEEEE),
                  width: 0.5,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Tajawal',
                    color: isSelected ? Colors.white : const Color(0xFF555555)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductsList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      itemCount: _sortedGroups.length,
      itemBuilder: (context, groupIndex) {
        final group = _sortedGroups[groupIndex];
        final subCategoryName = group['_id'] ?? '';
        final rawProducts = group['products'] as List;

        // لو القسم فاضي — مكتوب "لم يتم العثور"
        if (rawProducts.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
                child: Text(subCategoryName,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Tajawal',
                        color: Color(0xFF1A1A1A))),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 16, right: 4),
                child: Text("لم يتم العثور على منتجات في هذه الفئة",
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        fontFamily: 'Tajawal')),
              ),
            ],
          );
        }

        final products = rawProducts
            .map((p) => ProductModel(
                  id: p['_id']?.toString() ?? '',
                  name: p['name'] ?? '',
                  description: p['sub_category'] ?? '',
                  price: (p['price'] ?? 0).toDouble(),
                  image: p['image'] ?? '',
                ))
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // ✅ اسم القسم الفرعي كبير على اليمين
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 14),
              child: Text(
                subCategoryName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Tajawal',
                  color: Color(0xFF1A1A1A),
                ),
                textAlign: TextAlign.right,
              ),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.62,
                crossAxisSpacing: 8,
                mainAxisSpacing: 16,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) =>
                  _buildProductCard(products[index]),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductCard(ProductModel product) {
    final isFav = _favorites.contains(product.id);
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        final qty = cart.getQuantity(product.id);
        return GestureDetector(
          onTap: () => _showProductPopup(context, product),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // ✅ صورة عايمة مع قلب
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Center(
                      child: product.image.isNotEmpty
                          ? Image.network(
                              product.image,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                  Icons.fastfood_outlined,
                                  color: kPrimary,
                                  size: 52),
                            )
                          : const Icon(Icons.fastfood_outlined,
                              color: kPrimary, size: 52),
                    ),
                    // ✅ قلب المفضلة
                    Positioned(
                      top: 0,
                      left: 0,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isFav) {
                              _favorites.remove(product.id);
                            } else {
                              _favorites.add(product.id);
                            }
                          });
                        },
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? kPrimary : Colors.grey.shade300,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              // ✅ اسم المنتج
              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Tajawal',
                  color: Color(0xFF1A1A1A),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              // ✅ السعر
              Text(
                "${product.price.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A1A),
                  fontFamily: 'Tajawal',
                ),
              ),
              const SizedBox(height: 5),
              // ✅ زرار + دائري بنفسجي
              qty == 0
                  ? GestureDetector(
                      onTap: () {
                        cart.addToCart(product);
                        setState(() {});
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: kPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add,
                            color: Colors.white, size: 20),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            cart.removeFromCart(product.id);
                            setState(() {});
                          },
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: kPrimary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.remove,
                                color: Colors.white, size: 14),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Text("$qty",
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: kPrimary,
                                  fontFamily: 'Tajawal')),
                        ),
                        GestureDetector(
                          onTap: () {
                            cart.addToCart(product);
                            setState(() {});
                          },
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: kPrimary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add,
                                color: Colors.white, size: 14),
                          ),
                        ),
                      ],
                    ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCartBar(CartProvider cart) {
    return Container(
      padding: EdgeInsets.only(
        left: 14,
        right: 14,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF0E0EC), width: 0.5)),
      ),
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          minimumSize: const Size(double.infinity, 52),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: const BoxDecoration(
                color: Color.fromRGBO(255, 255, 255, 0.18),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Text("${cart.itemCount} منتج",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Tajawal')),
            ),
            const Text("عرض السلة",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Tajawal')),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: const BoxDecoration(
                color: Color.fromRGBO(255, 255, 255, 0.18),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Text("${cart.totalPrice.toStringAsFixed(0)} ج",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Tajawal')),
            ),
          ],
        ),
      ),
    );
  }
}
