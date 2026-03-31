import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/home_controller.dart';
import '../../../utils/animation_utils.dart';
import '../../../widgets/glass_surface.dart';
import '../../../widgets/file_item_widgets.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    developer.log('🏠 [HOME_VIEW] Building premium home screen');
    return Obx(() {
      final scheme = Theme.of(context).colorScheme;
      final horizontal = MediaQuery.of(context).size.width >= 520 ? 24.0 : 16.0;
      final loading = controller.isLoading.value;

      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final handled = await controller.goBackFolder();
          if (!handled && Get.key.currentState?.canPop() == true) {
            Get.back();
          }
        },
        child: DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const Text('FileX'),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Browse'),
                  Tab(text: 'Recents'),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: PremiumGlass(
                    depth: GlassDepth.subtle,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    borderRadius: BorderRadius.circular(14),
                    onTap: controller.toggleLayout,
                    child: Icon(
                      controller.isGrid.value ? Icons.view_list : Icons.grid_4x4,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            body: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          scheme.surface,
                          scheme.surface.withValues(alpha: 0.88),
                          scheme.surface.withValues(alpha: 0.92),
                        ],
                        stops: const [0, 0.5, 1],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 0),
                    child: TabBarView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _BrowseTab(loading: loading),
                        const _RecentsTab(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _BrowseTab extends GetView<HomeController> {
  const _BrowseTab({required this.loading});
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final err = controller.error.value.trim();
      final items = controller.visibleItems;
      final isGrid = controller.isGrid.value;
      final isIndexing = controller.isIndexing.value;
      final scheme = Theme.of(context).colorScheme;

      return Column(
        children: [
          FadeSlideInWidget(
            delay: const Duration(milliseconds: 150),
            child: Row(
              children: [
                Expanded(
                  child: PremiumGlass(
                    depth: GlassDepth.medium,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    borderRadius: BorderRadius.circular(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search,
                          size: 18,
                          color: scheme.onSurface.withValues(alpha: 0.7),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: controller.updateQuery,
                            decoration: InputDecoration(
                              isCollapsed: true,
                              hintText: 'Search files…',
                              hintStyle: TextStyle(
                                color: scheme.onSurface.withValues(alpha: 0.5),
                              ),
                              border: InputBorder.none,
                            ),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        if (isIndexing)
                          const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedLoadingIndicator(size: 16, strokeWidth: 2.5),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: loading
                  ? const _PremiumLoadingState(key: ValueKey('loading'))
                  : err.isNotEmpty
                      ? _PremiumErrorState(key: const ValueKey('error'), error: err)
                      : items.isEmpty
                          ? const _PremiumEmptyState(key: ValueKey('empty'))
                          : _PremiumFileListView(
                              key: const ValueKey('list'),
                              items: items,
                              isGrid: isGrid,
                              onItemTap: (item) => controller.openItem(item),
                              onItemLongPress: (item) => controller.shareFile(item),
                            ),
            ),
          ),
        ],
      );
    });
  }
}

class _RecentsTab extends GetView<HomeController> {
  const _RecentsTab();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final recents = controller.recentFiles;
      final isGrid = controller.isGrid.value;
      final err = controller.error.value.trim();
      final loading = controller.isLoading.value;

      if (recents.isEmpty && !loading && err.isEmpty) {
        return const _PremiumEmptyState();
      }

      return _PremiumFileListView(
        items: recents,
        isGrid: isGrid,
        onItemTap: (item) => controller.openItem(item),
        onItemLongPress: (item) => controller.shareFile(item),
      );
    });
  }
}

/// Premium loading state with smooth animation
class _PremiumLoadingState extends StatelessWidget {
  const _PremiumLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedLoadingIndicator(size: 48),
            const SizedBox(height: 16),
            Text(
              'Loading files…',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Premium error state
class _PremiumErrorState extends StatelessWidget {
  const _PremiumErrorState({super.key, required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: PremiumGlass(
        depth: GlassDepth.medium,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_rounded, size: 48, color: scheme.error),
            const SizedBox(height: 16),
            Text('Error', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Premium empty state
class _PremiumEmptyState extends StatelessWidget {
  const _PremiumEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: ScaleInWidget(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.folder_open_rounded,
              size: 64,
              color: scheme.primary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'Empty Folder',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'No files here',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Premium file list/grid view
class _PremiumFileListView extends StatelessWidget {
  const _PremiumFileListView({
    super.key,
    required this.items,
    required this.isGrid,
    required this.onItemTap,
    required this.onItemLongPress,
  });

  final List<dynamic> items;
  final bool isGrid;
  final Function(dynamic) onItemTap;
  final Function(dynamic) onItemLongPress;

  @override
  Widget build(BuildContext context) {
    return isGrid
        ? GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.9,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              return FileItemCard(
                item: items[index],
                onTap: () => onItemTap(items[index]),
                onLongPress: () => onItemLongPress(items[index]),
              );
            },
          )
        : ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(left: 68, right: 12),
              child: Divider(
                height: 1,
                thickness: 0.8,
                color: Theme.of(context).dividerColor.withValues(alpha: 0.6),
              ),
            ),
            itemBuilder: (context, index) {
              return FileItemTile(
                item: items[index],
                onTap: () => onItemTap(items[index]),
                onLongPress: () => onItemLongPress(items[index]),
              );
            },
          );
  }
}
