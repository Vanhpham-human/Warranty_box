import "package:material_ui/material_ui.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../providers/app_providers.dart";
import "../theme/app_theme.dart";
import "../widgets/empty_state.dart";
import "claim_screen.dart";
import "dashboard_screen.dart";
import "device_list_screen.dart";
import "scan_screen.dart";

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(warrantyProvider);

    return async.when(
      loading: () => const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Đang mở hộp bảo hành..."),
            ],
          ),
        ),
      ),
      error: (error, _) => Scaffold(
        body: ErrorState(
          title: "Không tải được dữ liệu",
          message: error.toString(),
          onRetry: () => ref.read(warrantyProvider.notifier).refresh(),
        ),
      ),
      data: (_) {
        final pages = [
          const DashboardScreen(),
          const DeviceListScreen(),
          const ClaimScreen(),
        ];
        return Scaffold(
          body: pages[_index],
          bottomNavigationBar: _BottomBar(
            index: _index,
            onSelect: (value) => setState(() => _index = value),
            onScan: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ScanScreen()),
              );
            },
          ),
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.index,
    required this.onSelect,
    required this.onScan,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: SizedBox(
          height: 86,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 68,
                decoration: BoxDecoration(
                  color: WbColors.ink,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    _NavItem(
                      icon: Icons.home_rounded,
                      label: "Trang chủ",
                      selected: index == 0,
                      onTap: () => onSelect(0),
                    ),
                    _NavItem(
                      icon: Icons.devices_other_rounded,
                      label: "Thiết bị",
                      selected: index == 1,
                      onTap: () => onSelect(1),
                    ),
                    const SizedBox(width: 84),
                    _NavItem(
                      icon: Icons.assignment_outlined,
                      label: "Yêu cầu",
                      selected: index == 2,
                      onTap: () => onSelect(2),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: GestureDetector(
                  onTap: onScan,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: WbColors.scan,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: WbColors.scan.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.document_scanner_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : Colors.white70;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
