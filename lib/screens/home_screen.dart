import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/product_provider.dart';
import '../providers/category_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/banner_provider.dart';
import '../screens/basket_page.dart';
import '../screens/search_screen.dart';
import '../screens/filter_screen.dart';
import '../screens/location_page.dart';
import 'category_products_screen.dart';
import 'profile_page.dart';
import '../providers/mini_banner_provider.dart';

const Color kPrimary = Color(0xFFD100BC);
const Color kPrimaryLight = Color(0xFFfce8f9);
const Color kPrimaryDark = Color(0xFF8a007a);
const Color kGreenLight = Color(0xFFE8F5E9);
const Color kGreenDark = Color(0xFF2E7D32);

const double kBannerHeight = 220.0;
const double kMiniBannerHeight = 110.0;
const double kMiniBannerWidth = 220.0;
const double kPopularCardWidth = 165.0;
const double kPopularCardHeight = 230.0;
const double kHeaderTopPadding = 12.0;
const double kHeaderBottomPadding = 12.0;
const double kHeaderAddressSize = 14.0;
const double kSearchBarHeight = 44.0;
const double kSearchBarRadius = 25.0;
const double kSearchIconSize = 20.0;
const double kSearchFontSize = 13.0;
const double kBannerRadius = 20.0;
const double kBannerViewport = 0.92;
const double kMiniBannerRadius = 14.0;
const double kPopularCardRadius = 16.0;
const double kPopularNameSize = 12.0;
const double kPopularPriceSize = 12.0;
const double kPopularAddBtnSize = 26.0;
const int kCategoryColumns = 3;
const double kCategoryAspectRatio = 0.70;
const double kCategorySpacing = 4.0;
const double kCategoryRadius = 14.0;
const double kCategoryNameSize = 12.0;
const double kCategoryImageScale = 1.3;
const double kCategoryImageAlignY = 0.2;
const double kNavIconSize = 24.0;
const double kNavLabelSize = 9.0;
const double kNavIndicatorWidth = 20.0;

class _DeliveryZone {
  final String name;
  final double latMin, latMax, lngMin, lngMax;
  const _DeliveryZone(
      this.name, this.latMin, this.latMax, this.lngMin, this.lngMax);
}

const List<_DeliveryZone> kDeliveryZones = [
  _DeliveryZone('حدائق أكتوبر', 29.82, 29.96, 30.85, 31.10),
  _DeliveryZone('6 أكتوبر', 29.88, 30.00, 30.88, 31.00),
  _DeliveryZone('الشيخ زايد', 29.97, 30.08, 30.93, 31.07),
  _DeliveryZone('حدائق الأهرام', 29.92, 30.02, 31.05, 31.18),
];

bool isInDeliveryZone(double lat, double lng) {
  for (final zone in kDeliveryZones) {
    if (lat >= zone.latMin &&
        lat <= zone.latMax &&
        lng >= zone.lngMin &&
        lng <= zone.lngMax) {
      return true;
    }
  }
  return false;
}

String getZoneName(double lat, double lng) {
  for (final zone in kDeliveryZones) {
    if (lat >= zone.latMin &&
        lat <= zone.latMax &&
        lng >= zone.lngMin &&
        lng <= zone.lngMax) {
      return zone.name;
    }
  }
  return '';
}

class HomeScreen extends StatefulWidget {
  final String address;
  final double? lat;
  final double? lng;

  const HomeScreen({
    super.key,
    required this.address,
    this.lat,
    this.lng,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late String _currentAddress;
  late bool _isOutOfZone;
  final PageController _bannerController =
      PageController(viewportFraction: kBannerViewport);
  final ScrollController _scrollController = ScrollController();
  int _currentBanner = 0;
  bool _pageReady = false;

  @override
  void initState() {
    super.initState();
    _currentAddress = widget.address;

    if (widget.lat != null && widget.lng != null) {
      _isOutOfZone = !isInDeliveryZone(widget.lat!, widget.lng!);
    } else {
      _isOutOfZone = false;
    }

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
    ));

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // ✅ إخفاء لوحة المفاتيح فور دخول الهوم
      FocusManager.instance.primaryFocus?.unfocus();
      SystemChannels.textInput.invokeMethod('TextInput.hide');

      Provider.of<ProductProvider>(context, listen: false).fetchAllProducts();
      Provider.of<CategoryProvider>(context, listen: false).fetchCategories();
      Provider.of<BannerProvider>(context, listen: false).fetchBanners();
      Provider.of<MiniBannerProvider>(context, listen: false)
          .fetchMiniBanners();
      await Future.delayed(const Duration(milliseconds: 1800));
      if (mounted) setState(() => _pageReady = true);
    });

    _scrollController.addListener(_onScroll);
    _startBannerAutoScroll();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      Provider.of<ProductProvider>(context, listen: false).loadMoreProducts();
    }
  }

  void _goToLocationPage() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => const LocationPage(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _startBannerAutoScroll() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) return false;
      final banners =
          Provider.of<BannerProvider>(context, listen: false).banners;
      if (banners.isEmpty) return true;
      final next = (_currentBanner + 1) % banners.length;
      _bannerController.animateToPage(next,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      return true;
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  final List<Color> _categoryBgColors = const [
    Color(0xFFfce8f9),
    Color(0xFFD8EEDD),
    Color(0xFFCFE3F5),
    Color(0xFFF5E6E8),
    Color(0xFFE8D8F5),
    Color(0xFFD8EEF5),
    Color(0xFFFFF3E0),
    Color(0xFFE8F5E9),
    Color(0xFFFCE4EC),
    Color(0xFFE3F2FD),
    Color(0xFFF3E5F5),
    Color(0xFFE0F7FA),
  ];

  Widget _shimmerBox({
    double width = double.infinity,
    double height = 20,
    double radius = 12,
  }) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade50,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }

  Widget _buildFullPageShimmer() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            color: Colors.white,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + kHeaderTopPadding,
              left: 16,
              right: 16,
              bottom: kHeaderBottomPadding,
            ),
            child: Column(children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _shimmerBox(width: 38, height: 38, radius: 11),
                  _shimmerBox(width: 140, height: 38, radius: 11),
                ],
              ),
              const SizedBox(height: 6),
              _shimmerBox(width: 130, height: 22, radius: 8),
              const SizedBox(height: 10),
              _shimmerBox(height: kSearchBarHeight, radius: kSearchBarRadius),
            ]),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _shimmerBox(height: kBannerHeight, radius: kBannerRadius),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: kMiniBannerHeight,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 3,
              itemBuilder: (_, __) => Container(
                width: kMiniBannerWidth,
                margin: const EdgeInsets.only(left: 10),
                child: _shimmerBox(
                    height: kMiniBannerHeight, radius: kMiniBannerRadius),
              ),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildCategoriesShimmer() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: kCategoryColumns,
          childAspectRatio: kCategoryAspectRatio,
          crossAxisSpacing: kCategorySpacing,
          mainAxisSpacing: kCategorySpacing,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => Shimmer.fromColors(
          baseColor: Colors.grey.shade200,
          highlightColor: Colors.grey.shade50,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(kCategoryRadius)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Offstage(
              offstage: _selectedIndex != 0,
              child: _buildHomeContent(),
            ),
            Offstage(
              offstage: _selectedIndex != 1,
              child: BasketPage(
                onGoHome: () => setState(() => _selectedIndex = 0),
              ),
            ),
            Offstage(
              offstage: _selectedIndex != 2,
              child: const SearchScreen(),
            ),
            Offstage(
              offstage: _selectedIndex != 3,
              child: const ProfilePage(),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildHomeContent() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Column(
        children: [
          if (_isOutOfZone)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 16),
              color: Colors.red.shade600,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_off_rounded,
                      color: Colors.white, size: 13),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'منطقتك خارج نطاق التوصيل حالياً',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Tajawal',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  GestureDetector(
                    onTap: _goToLocationPage,
                    child: const Text(
                      'تغيير ←',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              child: _pageReady ? _buildRealContent() : _buildFullPageShimmer(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRealContent() {
    return Consumer<CategoryProvider>(
      builder: (context, categoryProvider, _) {
        return CustomScrollView(
          key: const ValueKey('real'),
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 14),
                  _buildBannerSlider(),
                  const SizedBox(height: 10),
                  _buildMiniBanners(),
                  const SizedBox(height: 20),
                  _buildSectionTitle("الأكثر شيوعاً", "عرض الكل"),
                  const SizedBox(height: 12),
                  _buildPopularProducts(),
                  const SizedBox(height: 20),
                  _buildSectionTitle("الأقسام", "الكل"),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            if (categoryProvider.isLoading)
              SliverToBoxAdapter(child: _buildCategoriesShimmer())
            else if (categoryProvider.categories.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: kCategoryColumns,
                    childAspectRatio: kCategoryAspectRatio,
                    crossAxisSpacing: kCategorySpacing,
                    mainAxisSpacing: kCategorySpacing,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final cat = categoryProvider.categories[index];
                      final bg =
                          _categoryBgColors[index % _categoryBgColors.length];
                      return GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CategoryProductsScreen(
                              categoryName: cat.name,
                              categoryKey: cat.categoryKey,
                            ),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(kCategoryRadius),
                          ),
                          child: Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                height: double.infinity,
                                color: bg,
                              ),
                              if (cat.imageUrl.isNotEmpty)
                                Transform.scale(
                                  scale: kCategoryImageScale,
                                  child: Image.network(
                                    cat.imageUrl,
                                    fit: BoxFit.contain,
                                    width: double.infinity,
                                    height: double.infinity,
                                    alignment: const Alignment(
                                        0.0, kCategoryImageAlignY),
                                    loadingBuilder: (context, child, progress) {
                                      if (progress == null) return child;
                                      return Shimmer.fromColors(
                                        baseColor: Colors.grey.shade200,
                                        highlightColor: Colors.grey.shade50,
                                        child: const ColoredBox(
                                            color: Colors.white),
                                      );
                                    },
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.category_outlined,
                                      color: kPrimary,
                                      size: 40,
                                    ),
                                  ),
                                ),
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 6,
                                  ),
                                  child: Text(
                                    cat.name,
                                    style: const TextStyle(
                                      fontSize: kCategoryNameSize,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Tajawal',
                                      color: Color(0xFF2A2A2A),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: categoryProvider.categories.length,
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Consumer<ProductProvider>(
                builder: (context, provider, _) => provider.isLoadingMore
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: CircularProgressIndicator(color: kPrimary),
                        ),
                      )
                    : const SizedBox(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + kHeaderTopPadding,
        left: 16,
        right: 16,
        bottom: kHeaderBottomPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {},
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: kPrimaryLight,
                    borderRadius: BorderRadius.all(Radius.circular(11)),
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: kPrimary,
                    size: 20,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _goToLocationPage,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: kPrimaryLight,
                        borderRadius: BorderRadius.all(Radius.circular(11)),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: kPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 150),
                      child: Text(
                        _currentAddress,
                        style: const TextStyle(
                          fontSize: kHeaderAddressSize,
                          fontWeight: FontWeight.w800,
                          color: kPrimary,
                          fontFamily: 'Tajawal',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: kPrimary,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: const BoxDecoration(
              color: kGreenLight,
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.access_time_rounded, size: 11, color: kGreenDark),
                SizedBox(width: 4),
                Text(
                  'التوصيل خلال 30 - 45 د',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: kGreenDark,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
            child: Container(
              height: kSearchBarHeight,
              decoration: const BoxDecoration(
                color: Color(0xFFF5F5F5),
                borderRadius:
                    BorderRadius.all(Radius.circular(kSearchBarRadius)),
                border: Border.fromBorderSide(
                  BorderSide(color: Color(0xFFE8E8E8), width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  const Icon(
                    Icons.search_rounded,
                    color: kPrimary,
                    size: kSearchIconSize,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      "ابحث في زورا...",
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: kSearchFontSize,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FilterScreen()),
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(6),
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: kPrimaryLight,
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: kPrimary,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isOutOfZone) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                border: Border.all(color: Colors.red.shade200, width: 0.5),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: Colors.red.shade500,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'التوصيل غير متاح لهذه المنطقة حالياً',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red.shade700,
                        fontFamily: 'Tajawal',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _goToLocationPage,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: const BoxDecoration(
                        color: kPrimary,
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      child: const Text(
                        'تغيير الموقع',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBannerSlider() {
    return Consumer<BannerProvider>(
      builder: (context, bannerProvider, _) {
        if (bannerProvider.isLoading) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _shimmerBox(height: kBannerHeight, radius: kBannerRadius),
          );
        }
        final banners = bannerProvider.banners;
        if (banners.isEmpty) return const SizedBox();

        return Column(
          children: [
            SizedBox(
              height: kBannerHeight,
              child: PageView.builder(
                controller: _bannerController,
                itemCount: banners.length,
                onPageChanged: (i) => setState(() => _currentBanner = i),
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(
                          Radius.circular(kBannerRadius)),
                      child: Image.network(
                        banners[index].image,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return _shimmerBox(
                              height: kBannerHeight, radius: kBannerRadius);
                        },
                        errorBuilder: (_, __, ___) =>
                            const ColoredBox(color: kPrimaryLight),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(banners.length, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _currentBanner == i ? 16 : 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color:
                        _currentBanner == i ? kPrimary : Colors.grey.shade300,
                    borderRadius: const BorderRadius.all(Radius.circular(2)),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMiniBanners() {
    return Consumer<MiniBannerProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return SizedBox(
            height: kMiniBannerHeight,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 3,
              itemBuilder: (_, __) => Container(
                width: kMiniBannerWidth,
                margin: const EdgeInsets.only(left: 10),
                child: _shimmerBox(
                    height: kMiniBannerHeight, radius: kMiniBannerRadius),
              ),
            ),
          );
        }
        final banners = provider.banners;
        if (banners.isEmpty) return const SizedBox();
        return SizedBox(
          height: kMiniBannerHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: banners.length,
            itemBuilder: (context, index) {
              return Container(
                width: kMiniBannerWidth,
                margin: const EdgeInsets.only(left: 10),
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(
                      Radius.circular(kMiniBannerRadius)),
                  child: Image.network(
                    banners[index].image,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return _shimmerBox(
                          height: kMiniBannerHeight, radius: kMiniBannerRadius);
                    },
                    errorBuilder: (_, __, ___) =>
                        const ColoredBox(color: kPrimaryLight),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, String action) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            action,
            style: const TextStyle(
                fontSize: 12, color: kPrimary, fontFamily: 'Tajawal'),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              fontFamily: 'Tajawal',
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularProducts() {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return SizedBox(
            height: kPopularCardHeight,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 4,
              itemBuilder: (_, __) => Container(
                width: kPopularCardWidth,
                margin: const EdgeInsets.only(left: 10),
                child: _shimmerBox(
                    height: kPopularCardHeight, radius: kPopularCardRadius),
              ),
            ),
          );
        }
        if (provider.products.isEmpty) return const SizedBox();

        final products = provider.products.take(6).toList();

        return SizedBox(
          height: kPopularCardHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Consumer<CartProvider>(
                builder: (context, cart, _) {
                  final qty = cart.getQuantity(product.id);
                  return Container(
                    width: kPopularCardWidth,
                    margin: const EdgeInsets.only(left: 10),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(
                        Radius.circular(kPopularCardRadius),
                      ),
                      border: Border.fromBorderSide(
                        BorderSide(color: kPrimaryLight, width: 0.5),
                      ),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(kPopularCardRadius),
                              topRight: Radius.circular(kPopularCardRadius),
                            ),
                            child: product.image.isNotEmpty
                                ? Image.network(
                                    product.image,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.fastfood_outlined,
                                      color: kPrimary,
                                      size: 36,
                                    ),
                                  )
                                : const Icon(
                                    Icons.fastfood_outlined,
                                    color: kPrimary,
                                    size: 36,
                                  ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                          child: Column(
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontSize: kPopularNameSize,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Tajawal',
                                  color: Color(0xFF1A1A1A),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "${product.price.toStringAsFixed(0)} ج",
                                    style: const TextStyle(
                                      fontSize: kPopularPriceSize,
                                      fontWeight: FontWeight.bold,
                                      color: kPrimary,
                                      fontFamily: 'Tajawal',
                                    ),
                                  ),
                                  qty == 0
                                      ? GestureDetector(
                                          onTap: () => cart.addToCart(product),
                                          child: Container(
                                            width: kPopularAddBtnSize,
                                            height: kPopularAddBtnSize,
                                            decoration: const BoxDecoration(
                                              color: kPrimary,
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(8),
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.add,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                          ),
                                        )
                                      : Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            GestureDetector(
                                              onTap: () => cart
                                                  .removeFromCart(product.id),
                                              child: Container(
                                                width: 22,
                                                height: 22,
                                                decoration: const BoxDecoration(
                                                  color: Color.fromRGBO(
                                                      209, 0, 188, 0.1),
                                                  borderRadius:
                                                      BorderRadius.all(
                                                    Radius.circular(6),
                                                  ),
                                                ),
                                                child: const Icon(
                                                  Icons.remove,
                                                  color: kPrimary,
                                                  size: 13,
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4),
                                              child: Text(
                                                "$qty",
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: kPrimary,
                                                  fontFamily: 'Tajawal',
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () =>
                                                  cart.addToCart(product),
                                              child: Container(
                                                width: 22,
                                                height: 22,
                                                decoration: const BoxDecoration(
                                                  color: kPrimary,
                                                  borderRadius:
                                                      BorderRadius.all(
                                                    Radius.circular(6),
                                                  ),
                                                ),
                                                child: const Icon(
                                                  Icons.add,
                                                  color: Colors.white,
                                                  size: 13,
                                                ),
                                              ),
                                            ),
                                          ],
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
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildBottomNav() {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        final items = [
          {"icon": Icons.home_rounded, "label": "الرئيسية", "index": 0},
          {"icon": Icons.search_rounded, "label": "بحث", "index": 2},
          {"icon": Icons.shopping_cart_outlined, "label": "السلة", "index": 1},
          {"icon": Icons.menu_rounded, "label": "المزيد", "index": 3},
        ];

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: kPrimaryLight, width: 0.5),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: items.map((item) {
                  final idx = item["index"] as int;
                  final isSelected = _selectedIndex == idx;
                  final icon = item["icon"] as IconData;
                  final label = item["label"] as String;
                  return GestureDetector(
                    onTap: () {
                      FocusManager.instance.primaryFocus?.unfocus(); // ✅
                      setState(() => _selectedIndex = idx);
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: isSelected ? kNavIndicatorWidth : 0,
                          height: 3,
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: const BoxDecoration(
                            color: kPrimary,
                            borderRadius: BorderRadius.all(Radius.circular(2)),
                          ),
                        ),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(icon,
                                color: isSelected ? kPrimary : Colors.grey,
                                size: kNavIconSize),
                            if (idx == 1 && cart.itemCount > 0)
                              Positioned(
                                top: -4,
                                right: -6,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFF3B30),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    "${cart.itemCount}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: kNavLabelSize,
                            fontFamily: 'Tajawal',
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected ? kPrimary : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  } // إغلاق _buildBottomNav
} // إغلاق _HomeScreenState
