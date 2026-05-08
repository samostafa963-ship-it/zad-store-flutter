import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'home_screen.dart';

const Color _kRed = Color(0xFFEA4335);

class LocationPage extends StatefulWidget {
  const LocationPage({super.key});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage>
    with TickerProviderStateMixin {
  GoogleMapController? _mapController;
  LatLng _currentPosition = const LatLng(29.9527, 30.9215);
  String _addressLine1 = "جاري تحديد موقعك...";
  String _addressLine2 = "";
  bool _isLoadingAddress = true;
  bool _permissionDenied = false;
  bool _isConfirming = false;
  bool _isUpdating = false;
  bool _isCameraMovingByUser = false;
  bool _isSearching = false;
  bool _isAutoLocating = false; // ✅ هل التحديد تلقائي
  List<Map<String, dynamic>> _searchResults = [];
  Timer? _debounceTimer;
  Timer? _searchDebounce;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));

    _slideController.forward();
    _handleLocationPermission();

    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchDebounce?.cancel();
    _slideController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    _mapController?.dispose();
    _mapController = null;
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();

    // ✅ لو التحديد تلقائي — مش بيعمل بحث
    if (_isAutoLocating) return;

    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 600), () {
      _searchPlace(query);
    });
  }

  Future<void> _searchPlace(String query) async {
    if (!mounted) return;
    setState(() => _isSearching = true);

    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search'
        '?q=${Uri.encodeComponent(query)}'
        '&format=json'
        '&accept-language=ar'
        '&limit=5'
        '&countrycodes=eg',
      );

      final response = await http.get(
        url,
        headers: {'User-Agent': 'ZadStore/1.0'},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 && mounted) {
        final List data = json.decode(response.body);
        setState(() {
          _searchResults = data
              .map((e) => {
                    'name': e['display_name'] ?? '',
                    'lat': double.parse(e['lat']),
                    'lng': double.parse(e['lon']),
                  })
              .toList();
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  void _selectSearchResult(Map<String, dynamic> result) {
    final position = LatLng(result['lat'], result['lng']);
    _searchFocus.unfocus();
    setState(() {
      _searchResults = [];
      _isAutoLocating = false;
      _searchController.text = result['name'].toString().split(',').first;
    });
    _updateLocation(position, moveCamera: true);
  }

  Future<void> _handleLocationPermission() async {
    setState(() {
      _permissionDenied = false;
      _isLoadingAddress = true;
      _isAutoLocating = true; // ✅ تحديد تلقائي
    });

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        setState(() {
          _isLoadingAddress = false;
          _permissionDenied = true;
          _isAutoLocating = false;
          _addressLine1 = "خدمات الموقع معطلة";
        });
      }
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          setState(() {
            _isLoadingAddress = false;
            _permissionDenied = true;
            _isAutoLocating = false;
            _addressLine1 = "لم يتم السماح بالوصول للموقع";
          });
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() {
          _isLoadingAddress = false;
          _permissionDenied = true;
          _isAutoLocating = false;
          _addressLine1 = "الوصول للموقع محظور";
        });
        _showPermissionDialog();
      }
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      await _updateLocation(
        LatLng(position.latitude, position.longitude),
        moveCamera: true,
        isAuto: true, // ✅
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingAddress = false;
          _isAutoLocating = false;
          _addressLine1 = "تعذر تحديد الموقع";
        });
      }
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("إذن الموقع مطلوب",
            style: TextStyle(
                fontFamily: 'Tajawal',
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        content: const Text(
            "التطبيق يحتاج إذن الموقع للعمل. برجاء تفعيله من الإعدادات.",
            style: TextStyle(fontFamily: 'Tajawal', color: Colors.grey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء",
                style: TextStyle(color: Colors.grey, fontFamily: 'Tajawal')),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await Geolocator.openAppSettings();
              await Future.delayed(const Duration(seconds: 2));
              if (mounted) _handleLocationPermission();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text("فتح الإعدادات",
                style: TextStyle(color: Colors.white, fontFamily: 'Tajawal')),
          ),
        ],
      ),
    );
  }

  void _onCameraMove(CameraPosition pos) {
    if (!_isUpdating) {
      _isCameraMovingByUser = true;
      _isAutoLocating = false; // ✅ لما يحرك يدوياً — مش تلقائي
      _currentPosition = pos.target;
    }
  }

  void _onCameraIdle() {
    if (_permissionDenied || _isUpdating || !_isCameraMovingByUser) return;
    _isCameraMovingByUser = false;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 800), () {
      if (mounted && !_isUpdating) {
        _updateLocation(_currentPosition, moveCamera: false);
      }
    });
  }

  Future<void> _updateLocation(
    LatLng position, {
    bool moveCamera = false,
    bool isAuto = false,
  }) async {
    if (!mounted || _isUpdating) return;
    _isUpdating = true;

    if (mounted) {
      setState(() {
        _currentPosition = position;
        _isLoadingAddress = true;
        _permissionDenied = false;
      });
    }

    if (moveCamera) {
      _isCameraMovingByUser = false;
      await _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: position, zoom: 15),
        ),
      );
    }

    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?lat=${position.latitude}'
        '&lon=${position.longitude}'
        '&format=json'
        '&accept-language=ar'
        '&addressdetails=1',
      );

      final response = await http.get(
        url,
        headers: {'User-Agent': 'ZadStore/1.0'},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 && mounted) {
        final data = json.decode(response.body);
        final address = data['address'] as Map<String, dynamic>?;

        if (address != null) {
          final neighborhood = address['neighbourhood'] ??
              address['suburb'] ??
              address['quarter'] ??
              address['residential'] ??
              address['village'] ??
              address['town'] ??
              address['city_district'] ??
              '';

          final city = address['city'] ??
              address['county'] ??
              address['state_district'] ??
              '';

          final governorate = address['state'] ?? '';

          final line1 = neighborhood.isNotEmpty ? neighborhood : city;
          final line2 = [city, governorate]
              .where((e) => e.isNotEmpty && e != line1)
              .join('، ');

          if (mounted) {
            setState(() {
              _addressLine1 = line1.isNotEmpty ? line1 : 'موقع غير معروف';
              _addressLine2 = line2;
              _isLoadingAddress = false;
              _isAutoLocating = isAuto;
              // ✅ بيحط الموقع في شريط البحث بس مش بيبعت request
              _isAutoLocating = true;
              _searchController.text = _addressLine1;
              _isAutoLocating = isAuto;
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _addressLine1 = 'موقع غير معروف';
              _addressLine2 = '';
              _isLoadingAddress = false;
              _isAutoLocating = false;
            });
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _addressLine1 = 'موقع غير معروف';
          _addressLine2 = '';
          _isLoadingAddress = false;
          _isAutoLocating = false;
        });
      }
    }

    _isUpdating = false;
  }

  void _confirmLocation() async {
    if (_isConfirming || _isLoadingAddress) return;
    setState(() => _isConfirming = true);
    if (!mounted) return;

    FocusManager.instance.primaryFocus?.unfocus();

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => HomeScreen(
          address: _addressLine1,
          lat: _currentPosition.latitude,
          lng: _currentPosition.longitude,
        ),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            // ── الخريطة ──
            GoogleMap(
              initialCameraPosition:
                  CameraPosition(target: _currentPosition, zoom: 15),
              onMapCreated: (controller) {
                if (mounted) _mapController = controller;
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              onCameraMove: _onCameraMove,
              onCameraIdle: _onCameraIdle,
            ),

            // ── PIN ──
            const Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 40),
                child: Icon(Icons.location_on, color: _kRed, size: 48),
              ),
            ),

            // ── Search bar + Results ──
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 12,
              right: 12,
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.15),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back,
                              size: 18, color: Color(0xFF444444)),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(24)),
                            boxShadow: [
                              BoxShadow(
                                color: Color.fromRGBO(0, 0, 0, 0.15),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 14),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  focusNode: _searchFocus,
                                  textAlign: TextAlign.right,
                                  textAlignVertical: TextAlignVertical.center,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF333333),
                                    fontFamily: 'Tajawal',
                                  ),
                                  onTap: () {
                                    // ✅ لما يضغط على البحث — يمسح ويبدأ يكتب
                                    if (_isAutoLocating) {
                                      setState(() {
                                        _isAutoLocating = false;
                                        _searchController.clear();
                                      });
                                    }
                                  },
                                  decoration: const InputDecoration(
                                    hintText: "ابحث عن موقع...",
                                    hintStyle: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                      fontFamily: 'Tajawal',
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                    isDense: true,
                                  ),
                                ),
                              ),
                              // ✅ علامة التحديد التلقائي أو زرار المسح
                              if (_isAutoLocating && !_isLoadingAddress)
                                const Padding(
                                  padding: EdgeInsets.only(left: 10),
                                  child: Icon(Icons.my_location,
                                      size: 18, color: kPrimary),
                                )
                              else if (_searchController.text.isNotEmpty &&
                                  !_isAutoLocating)
                                GestureDetector(
                                  onTap: () {
                                    _searchController.clear();
                                    setState(() => _searchResults = []);
                                  },
                                  child: const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 8),
                                    child: Icon(Icons.close,
                                        size: 16, color: Colors.grey),
                                  ),
                                )
                              else
                                const SizedBox(width: 14),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // ✅ نتائج البحث — بس لو مش تحديد تلقائي
                  if (!_isAutoLocating &&
                      (_isSearching || _searchResults.isNotEmpty))
                    Container(
                      margin: const EdgeInsets.only(top: 4, right: 48),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            const BorderRadius.all(Radius.circular(12)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.15),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: _isSearching
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: kPrimary),
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _searchResults.length,
                              separatorBuilder: (_, __) => const Divider(
                                  height: 0.5, color: Color(0xFFEEEEEE)),
                              itemBuilder: (context, index) {
                                final result = _searchResults[index];
                                final name =
                                    result['name'].toString().split(',').first;
                                final sub = result['name']
                                    .toString()
                                    .split(',')
                                    .skip(1)
                                    .take(2)
                                    .join(',');
                                return ListTile(
                                  dense: true,
                                  leading: const Icon(
                                      Icons.location_on_outlined,
                                      color: Colors.grey,
                                      size: 18),
                                  title: Text(name,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontFamily: 'Tajawal',
                                        color: Color(0xFF1a1a1a),
                                      ),
                                      textAlign: TextAlign.right),
                                  subtitle: sub.isNotEmpty
                                      ? Text(sub,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                            fontFamily: 'Tajawal',
                                          ),
                                          textAlign: TextAlign.right,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis)
                                      : null,
                                  onTap: () => _selectSearchResult(result),
                                );
                              },
                            ),
                    ),
                ],
              ),
            ),

            // ── ✅ علامة التحديد التلقائي فوق وكبيرة ──
            if (_isAutoLocating && !_isLoadingAddress)
              Positioned(
                bottom: 185,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.all(Radius.circular(24)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.12),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.my_location,
                            color: kPrimary, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          _addressLine1,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1a1a1a),
                            fontFamily: 'Tajawal',
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.check_circle,
                            color: kPrimary, size: 18),
                      ],
                    ),
                  ),
                ),
              ),

            // ── My Location Button ──
            Positioned(
              bottom: 170,
              right: 12,
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.2),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  icon:
                      const Icon(Icons.my_location, size: 28, color: kPrimary),
                  onPressed: _handleLocationPermission,
                  padding: EdgeInsets.zero,
                ),
              ),
            ),

            // ── Bottom Sheet ──
            Align(
              alignment: Alignment.bottomCenter,
              child: SlideTransition(
                position: _slideAnimation,
                child: _buildBottomSheet(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheet() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 14,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.1),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 32,
            height: 3,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: const BoxDecoration(
              color: Color(0xFFE0E0E0),
              borderRadius: BorderRadius.all(Radius.circular(2)),
            ),
          ),

          // ✅ نص "حرك الخريطة" بس
          if (!_isLoadingAddress && !_permissionDenied)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                "حرك الخريطة لتغيير موقعك",
                style: TextStyle(
                    fontSize: 12, color: Colors.grey, fontFamily: 'Tajawal'),
                textAlign: TextAlign.center,
              ),
            ),

          if (_permissionDenied)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _addressLine1,
                style: const TextStyle(
                    fontSize: 13, color: Colors.red, fontFamily: 'Tajawal'),
                textAlign: TextAlign.center,
              ),
            ),

          // ✅ زرار التأكيد بس — بدون اسم الموقع
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoadingAddress || _permissionDenied
                  ? null
                  : _confirmLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary,
                disabledBackgroundColor: Colors.grey.shade300,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: _isConfirming
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text(
                      "تأكيد الموقع",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Tajawal',
                      ),
                    ),
            ),
          ),

          if (_permissionDenied) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _handleLocationPermission,
              child: const Text(
                "اضغط هنا للمحاولة مجدداً",
                style: TextStyle(
                    fontSize: 12, color: kPrimary, fontFamily: 'Tajawal'),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
