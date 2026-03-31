import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models.dart';
import '../../services/local_storage.dart';
import '../../services/materials_service.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class StudyMaterialsPage extends StatefulWidget {
  const StudyMaterialsPage({super.key});

  @override
  State<StudyMaterialsPage> createState() => _StudyMaterialsPageState();
}

class _StudyMaterialsPageState extends State<StudyMaterialsPage>
    with SingleTickerProviderStateMixin {
  final _search = TextEditingController();
  final _service = MaterialsService();
  final _storage = LocalStorage();
  String _selectedClass = 'All';
  String _selectedSubject = 'All';
  String _activeTab = 'All';
  bool _loading = true;
  String? _error;
  List<StudyMaterial> _materials = const [];
  Set<String> _bookmarkedIds = {};

  static const _classes = ['All', '6', '7', '8', '9', '10', '11', '12'];
  static const _subjects = ['All', 'Math', 'Physics', 'Chemistry', 'Biology', 'English', 'History', 'CS'];
  static const _tabs = ['All', 'Bookmarks', 'Recent'];

  @override
  void initState() {
    super.initState();
    _load();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait([
        _service.fetchMaterials(),
        _storage.getBookmarkedIds(),
      ]);
      if (mounted) {
        setState(() {
          _materials = results[0] as List<StudyMaterial>;
          _bookmarkedIds = results[1] as Set<String>;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleBookmark(StudyMaterial m) async {
    HapticFeedback.selectionClick();
    await _storage.toggleBookmark(m.id);
    final ids = await _storage.getBookmarkedIds();
    if (mounted) setState(() => _bookmarkedIds = ids);
    if (mounted) {
      showAppSnack(
        context,
        _bookmarkedIds.contains(m.id) ? 'Bookmarked!' : 'Bookmark removed',
        isSuccess: true,
      );
    }
  }

  List<StudyMaterial> get _filtered {
    List<StudyMaterial> items;

    if (_activeTab == 'Bookmarks') {
      items = _materials.where((m) => _bookmarkedIds.contains(m.id)).toList();
    } else {
      items = _materials;
    }

    final q = _search.text.toLowerCase();
    return items.where((m) {
      final matchSearch = q.isEmpty ||
          m.title.toLowerCase().contains(q) ||
          m.subject.toLowerCase().contains(q) ||
          m.description.toLowerCase().contains(q);
      final matchClass = _selectedClass == 'All' || m.className == _selectedClass;
      final matchSubject = _selectedSubject == 'All' || m.subject == _selectedSubject;
      return matchSearch && matchClass && matchSubject;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'Study Materials',
            subtitle: 'Browse notes, PDFs and resources',
            icon: Icons.menu_book_rounded,
            colors: AppColors.gradientMaterials,
            trailing: IconButton(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                // Tabs
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: FilterChipRow(
                    items: _tabs,
                    selected: _activeTab,
                    onSelect: (v) => setState(() => _activeTab = v),
                  ),
                ),

                // Search
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: AppSearchField(
                    controller: _search,
                    hint: 'Search materials...',
                    onChanged: () => setState(() {}),
                  ),
                ),

                // Filters
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilterChipRow(
                          items: _classes,
                          selected: _selectedClass,
                          onSelect: (v) => setState(() => _selectedClass = v),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: FilterChipRow(
                    items: _subjects,
                    selected: _selectedSubject,
                    onSelect: (v) => setState(() => _selectedSubject = v),
                  ),
                ),
                const SizedBox(height: 8),

                // List
                Expanded(child: _buildBody()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return _MaterialsShimmer();
    if (_error != null) return ErrorState(message: _error!, onRetry: _load);

    final items = _filtered;
    if (items.isEmpty) {
      return EmptyState(
        icon: _activeTab == 'Bookmarks' ? Icons.bookmark_border_rounded : Icons.search_off_rounded,
        title: _activeTab == 'Bookmarks' ? 'No bookmarks yet' : 'No materials found',
        message: _activeTab == 'Bookmarks'
            ? 'Tap the bookmark icon on any material to save it here.'
            : 'Try adjusting your search or filters.',
        iconColor: AppColors.info,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: items.length,
      itemBuilder: (_, i) => _MaterialCard(
        material: items[i],
        isBookmarked: _bookmarkedIds.contains(items[i].id),
        onBookmark: () => _toggleBookmark(items[i]),
        onTap: () => _openMaterial(items[i]),
      ),
    );
  }

  void _openMaterial(StudyMaterial m) {
    _storage.addRecentMaterial(m.id);
    _storage.incrementStat('materialsViewed');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _MaterialDetailSheet(
        material: m,
        isBookmarked: _bookmarkedIds.contains(m.id),
        onBookmark: () => _toggleBookmark(m),
      ),
    );
  }
}

// ─── Material Card ─────────────────────────────────────────────────────────────
class _MaterialCard extends StatelessWidget {
  final StudyMaterial material;
  final bool isBookmarked;
  final VoidCallback onBookmark;
  final VoidCallback onTap;

  const _MaterialCard({
    required this.material,
    required this.isBookmarked,
    required this.onBookmark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final typeColor = _typeColor(material.type);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Type icon
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: typeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(material.typeIcon, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    material.title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      TagBadge(label: material.subject, color: typeColor, small: true),
                      const SizedBox(width: 6),
                      TagBadge(label: 'Class ${material.className}', color: AppColors.textMuted, small: true),
                    ],
                  ),
                  if (material.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      material.description,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onBookmark,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Icon(
                  isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  key: ValueKey(isBookmarked),
                  color: isBookmarked ? AppColors.primary : AppColors.textMuted,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type.toUpperCase()) {
      case 'PDF': return AppColors.error;
      case 'VIDEO': return AppColors.secondary;
      case 'IMAGE': return AppColors.success;
      case 'LINK': return AppColors.info;
      default: return AppColors.textMuted;
    }
  }
}

// ─── Material Detail Sheet ────────────────────────────────────────────────────
class _MaterialDetailSheet extends StatelessWidget {
  final StudyMaterial material;
  final bool isBookmarked;
  final VoidCallback onBookmark;

  const _MaterialDetailSheet({
    required this.material,
    required this.isBookmarked,
    required this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (_, ctrl) => Column(
        children: [
          Container(
            width: 36, height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.textMuted.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: ctrl,
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(material.typeIcon, style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(material.title,
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      GestureDetector(
                        onTap: onBookmark,
                        child: Icon(
                          isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                          color: isBookmarked ? AppColors.primary : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      TagBadge(label: material.subject, color: AppColors.primary),
                      const SizedBox(width: 8),
                      TagBadge(label: 'Class ${material.className}', color: AppColors.info),
                      const SizedBox(width: 8),
                      TagBadge(label: material.typeLabel, color: AppColors.success),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (material.description.isNotEmpty) ...[
                    Text('Description', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 6),
                    Text(material.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6)),
                    const SizedBox(height: 24),
                  ],
                  if (material.fileUrl != null)
                    GradientButton(
                      label: 'Open ${material.typeLabel}',
                      onPressed: () {},
                      colors: AppColors.gradientInfo,
                      icon: Icons.open_in_new_rounded,
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 18),
                          SizedBox(width: 10),
                          Expanded(child: Text('No file URL available for this material.',
                              style: TextStyle(color: AppColors.warning, fontSize: 13))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shimmer Loader ────────────────────────────────────────────────────────────
class _MaterialsShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: 6,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          height: 82,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkCard
                : AppColors.lightCard,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkBorder
                  : AppColors.lightBorder,
            ),
          ),
          child: Row(
            children: [
              ShimmerBox(width: 50, height: 50, borderRadius: BorderRadius.circular(14)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ShimmerBox(width: double.infinity, height: 14, borderRadius: BorderRadius.circular(7)),
                    const SizedBox(height: 8),
                    ShimmerBox(width: 120, height: 12, borderRadius: BorderRadius.circular(6)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
