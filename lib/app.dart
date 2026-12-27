import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_colors.dart';
import 'package:flingstation2/core/localization/app_translations.dart';
import 'package:flingstation2/core/storage/storage_service.dart';
import 'package:flingstation2/core/theme/app_theme.dart';
import 'package:flingstation2/core/widgets/dotted_wave_background.dart';
import 'package:flingstation2/core/widgets/gradient_app_bar.dart';
import 'package:flingstation2/features/home/presentation/pages/home_page.dart';
import 'package:flingstation2/features/printer/presentation/controllers/printer_controller.dart';
import 'package:flingstation2/features/printer/presentation/pages/printer_settings_page.dart';
import 'package:flingstation2/features/sales_history/presentation/pages/sales_list_page.dart';
import 'package:flingstation2/features/settings/presentation/pages/settings_page.dart';
import 'package:flingstation2/features/splash/presentation/pages/splash_page.dart';

class FillingStationApp extends StatelessWidget {
  const FillingStationApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Get.find<StorageService>();

    final appTitle = storage.languageCode == 'en'
        ? 'Prodhan Filling Station'
        : 'প্রধান ফিলিং স্টেশন';

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: appTitle,
      translations: AppTranslations(),
      locale: storage.currentLocale,
      fallbackLocale: const Locale('bn', 'BD'),
      defaultTransition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 260),
      theme: AppTheme.lightTheme,
      home: const SplashPage(),
    );
  }
}

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 1;
  late final PageController _pageController;

  final List<Widget> _pages = const [
    SettingsPage(),
    HomePage(),
    SalesListPage(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final storage = Get.find<StorageService>();
    final printerController = Get.find<PrinterController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.primaryDark,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        appBar: GradientAppBar(
          title: storage.stationName,
          actions: [
            Obx(() {
              final connected = printerController.isConnected.value;
              return IconButton(
                icon: Icon(
                  connected ? Icons.print : Icons.print_disabled_outlined,
                  color: connected ? AppColors.cream : Colors.white70,
                ),
                tooltip: connected ? 'connected'.tr : 'bluetooth_printer'.tr,
                onPressed: () => Get.to(() => const PrinterSettingsPage()),
              );
            }),
          ],
        ),
        body: DottedWaveBackground(
          child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: _pages,
          ),
        ),
        bottomNavigationBar: CurvedNavigationBar(
          index: _currentIndex,
          height: 60.0,
          items: [
            Tooltip(
              message: 'nav_settings'.tr,
              child: const Icon(Icons.settings_rounded,
                  size: 25, color: Colors.white),
            ),
            Tooltip(
              message: 'nav_home'.tr,
              child:
                  const Icon(Icons.home_rounded, size: 27, color: Colors.white),
            ),
            Tooltip(
              message: 'nav_sales'.tr,
              child: const Icon(Icons.analytics_rounded,
                  size: 25, color: Colors.white),
            ),
          ],
          color: AppColors.primaryDark,
          buttonBackgroundColor: AppColors.primaryLight,
          backgroundColor: Colors.transparent,
          animationCurve: Curves.easeOutCubic,
          animationDuration: const Duration(milliseconds: 280),
          onTap: _onTabSelected,
        ),
      ),
    );
  }
}
