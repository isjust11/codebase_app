import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_appbar.dart';
import 'package:codebase_app/core/widgets/base_dropdown.dart';
import 'package:codebase_app/core/widgets/bottom_sheet_dialog_util.dart';
import 'package:codebase_app/core/widgets/widget.dart';

/// Dev-only catalog of base widgets, feedback, and motion.
/// Registered only when [kDebugMode] is true.
class UiGalleryScreen extends StatefulWidget {
  const UiGalleryScreen({super.key});

  @override
  State<UiGalleryScreen> createState() => _UiGalleryScreenState();
}

class _UiGalleryScreenState extends State<UiGalleryScreen> {
  int _index = 0;

  static const _sections = [
    'Colors',
    'Type',
    'Buttons',
    'Inputs',
    'Platform',
    'Feedback',
    'States',
    'Motion',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        // backgroundColor: AppColors.baseColor,
        foregroundColor: AppColors.white,
        title: const Text(
          'UI Gallery',
          style: TextStyle(color: AppColors.white),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'DEV',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.SIZE_12,
                vertical: AppDimens.SIZE_8,
              ),
              itemCount: _sections.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final selected = i == _index;
                return ChoiceChip(
                  label: Text(_sections[i]),
                  selected: selected,
                  selectedColor: AppColors.baseColor,
                  labelStyle: TextStyle(
                    color: selected ? AppColors.white : AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _index = i),
                );
              },
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _index,
              children: const [
                _ColorsSection(),
                _TypeSection(),
                _ButtonsSection(),
                _InputsSection(),
                _PlatformSection(),
                _FeedbackSection(),
                _StatesSection(),
                _MotionSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final List<Widget> children;
  const _Section({required this.children});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: children,
    );
  }
}

class _Block extends StatelessWidget {
  final String title;
  final Widget child;
  const _Block({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextLabel(
            title,
            fontSize: AppDimens.SIZE_14,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _ColorsSection extends StatelessWidget {
  const _ColorsSection();

  static const _swatches = <String, Color>{
    'base': AppColors.baseColor,
    'primaryBrand': AppColors.primaryBrand,
    'secondaryBrand': AppColors.secondaryBrand,
    'primaryBlue': AppColors.primaryBlue,
    'success': AppColors.successGreen,
    'error': AppColors.errorRed,
    'yellow': AppColors.yellowMaterial,
    'textDark': AppColors.textDark,
    'textGrey': AppColors.textMediumGrey,
    'hint': AppColors.hintTextColor,
    'bg': AppColors.lightBackground,
    'card': AppColors.cardBackground,
  };

  @override
  Widget build(BuildContext context) {
    return _Section(
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final entry in _swatches.entries)
              SizedBox(
                width: 104,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: entry.value,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.lightDividingLine),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(entry.key, style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TypeSection extends StatelessWidget {
  const _TypeSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      children: const [
        CustomTextLabel(
          'Display 24 / Bold',
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
        SizedBox(height: 8),
        CustomTextLabel(
          'Title 18 / SemiBold',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
        SizedBox(height: 8),
        CustomTextLabel(
          'Body 14 — nội dung mặc định của CustomTextLabel.',
          fontSize: AppDimens.SIZE_14,
          color: AppColors.textMediumGrey,
        ),
        SizedBox(height: 8),
        CustomTextLabel(
          'Required label',
          fontSize: AppDimens.SIZE_14,
          isRequired: true,
        ),
      ],
    );
  }
}

class _ButtonsSection extends StatelessWidget {
  const _ButtonsSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      children: [
        _Block(
          title: 'BaseButton',
          child: Column(
            children: [
              BaseButton(
                title: 'Primary gradient',
                onTap: () {},
                borderRadius: 12,
              ),
              const SizedBox(height: 8),
              BaseButton(
                title: 'Brand',
                backgroundColor: AppColors.primaryBrand,
                onTap: () {},
                borderRadius: 12,
              ),
              const SizedBox(height: 8),
              BaseButton(
                backgroundColor: AppColors.white,
                borderColor: AppColors.baseColor,
                onTap: () {},
                borderRadius: 12,
                child: const Text(
                  'Outline',
                  style: TextStyle(
                    color: AppColors.baseColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlatformSection extends StatelessWidget {
  const _PlatformSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      children: [
        _lane(context, 'Android', TargetPlatform.android),
        const SizedBox(height: 20),
        _lane(context, 'iOS', TargetPlatform.iOS),
      ],
    );
  }

  Widget _lane(BuildContext context, String label, TargetPlatform platform) {
    return Theme(
      data: Theme.of(context).copyWith(platform: platform),
      child: _Block(
        title: label,
        child: Builder(
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: SizedBox(
                    height: kToolbarHeight,
                    child: BaseAppBar(
                      title: 'Tiêu đề',
                      onBackTap: () {},
                      actions: const [
                        Icon(Icons.more_horiz, color: AppColors.white),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const BaseButton(title: 'Tiếp tục'),
              const SizedBox(height: 12),
              const CustomTextInput(title: 'Email', hintText: 'name@mail.com'),
              const SizedBox(height: 12),
              CustomDropDown(
                title: 'Dropdown',
                hintText: 'Chọn mục',
                listValues: const ['Một', 'Hai', 'Ba'],
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: BaseProgressIndicator(size: 28),
              ),
              const SizedBox(height: 12),
              BaseButton(
                title: 'Dialog',
                backgroundColor: AppColors.secondaryBrand,
                onTap: () {
                  CustomDialogUtil.showDialogConfirm(
                    context,
                    title: label,
                    content: 'Hộp thoại theo nền tảng của theme.',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputsSection extends StatelessWidget {
  const _InputsSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      children: [
        const CustomTextInput(title: 'Email', hintText: 'name@mail.com'),
        SizedBox(height: 12),
        CustomTextInput(
          title: 'Password',
          hintText: '••••••',
          isPasswordTF: true,
          obscureText: true,
        ),
        SizedBox(height: 12),
        CustomTextInput(
          title: 'Disabled',
          hintText: 'Không sửa được',
          enabled: false,
        ),
        SizedBox(height: 16),
        CustomDropDown(
          title: 'Dropdown',
          hintText: 'Chọn mục',
          listValues: ['Một', 'Hai', 'Ba'],
        ),
      ],
    );
  }
}

class _FeedbackSection extends StatelessWidget {
  const _FeedbackSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      children: [
        _Block(
          title: 'Dialog',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              BaseButton(
                title: 'Success',
                width: 140,
                backgroundColor: AppColors.successGreen,
                borderRadius: 12,
                onTap: () => CustomDialogUtil.showDialogSuccess(
                  context,
                  title: 'Đã lưu',
                  content: 'Thay đổi được ghi nhận.',
                ),
              ),
              BaseButton(
                title: 'Confirm',
                width: 140,
                borderRadius: 12,
                onTap: () => CustomDialogUtil.showDialogConfirm(
                  context,
                  title: 'Xác nhận',
                  content: 'Tiếp tục thao tác này?',
                ),
              ),
              BaseButton(
                title: 'Error',
                width: 140,
                backgroundColor: AppColors.errorRed,
                borderRadius: 12,
                onTap: () => CustomDialogUtil.showDialogError(
                  context,
                  title: 'Lỗi',
                  content: 'Không kết nối được máy chủ.',
                ),
              ),
            ],
          ),
        ),
        _Block(
          title: 'Snackbar & sheet',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              BaseButton(
                title: 'SnackBar',
                width: 140,
                backgroundColor: AppColors.primaryBlue,
                borderRadius: 12,
                onTap: () {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Tin nhắn mẫu')));
                },
              ),
              BaseButton(
                title: 'Bottom sheet',
                width: 140,
                backgroundColor: AppColors.secondaryBrand,
                borderRadius: 12,
                onTap: () {
                  BottomSheetDialogUtil.showBaseBottomSheetDialog(
                    context,
                    builder: (ctx) => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Nội dung bottom sheet'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatesSection extends StatelessWidget {
  const _StatesSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      children: [
        _Block(
          title: 'Empty',
          child: const SizedBox(height: 160, child: EmptyData()),
        ),
        _Block(
          title: 'Error',
          child: SizedBox(
            height: 120,
            child: ErrorTemplate(
              message: 'Không tải được dữ liệu',
              onRetry: () {},
            ),
          ),
        ),
        _Block(
          title: 'Loaders',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final item in _loaders)
                SizedBox(
                  width: 88,
                  child: Column(
                    children: [
                      item.$2,
                      const SizedBox(height: 6),
                      Text(item.$1, style: const TextStyle(fontSize: 10)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

final _loaders = <(String, Widget)>[
  (
    'wave',
    LoadingAnimationWidget.waveDots(color: AppColors.baseColor, size: 32),
  ),
  ('ink', LoadingAnimationWidget.inkDrop(color: AppColors.baseColor, size: 32)),
  (
    'stagger',
    LoadingAnimationWidget.staggeredDotsWave(
      color: AppColors.baseColor,
      size: 32,
    ),
  ),
  ('beat', LoadingAnimationWidget.beat(color: AppColors.baseColor, size: 32)),
  (
    'newton',
    LoadingAnimationWidget.newtonCradle(color: AppColors.baseColor, size: 32),
  ),
  (
    'hex',
    LoadingAnimationWidget.hexagonDots(color: AppColors.baseColor, size: 32),
  ),
];

class _MotionSection extends StatefulWidget {
  const _MotionSection();

  @override
  State<_MotionSection> createState() => _MotionSectionState();
}

class _MotionSectionState extends State<_MotionSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _expanded = false;
  int _staggerKey = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _replay() {
    _controller.forward(from: 0);
    setState(() => _staggerKey++);
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    final slide = Tween<Offset>(
      begin: const Offset(0.25, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    final scale = Tween<double>(
      begin: 0.86,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    return _Section(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _replay,
            icon: const Icon(Icons.replay),
            label: const Text('Replay'),
          ),
        ),
        _Block(
          title: 'Fade + slide',
          child: FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: slide,
              child: _motionCard('FadeTransition + SlideTransition'),
            ),
          ),
        ),
        _Block(
          title: 'Scale',
          child: ScaleTransition(
            scale: scale,
            child: _motionCard('ScaleTransition'),
          ),
        ),
        _Block(
          title: 'AnimatedContainer',
          child: GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              height: _expanded ? 120 : 64,
              width: double.infinity,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _expanded ? AppColors.baseColor : AppColors.primaryBrand,
                borderRadius: BorderRadius.circular(_expanded ? 24 : 12),
              ),
              child: Text(
                _expanded ? 'Chạm để thu lại' : 'Chạm để nở ra',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
        _Block(
          title: 'Stagger list',
          child: Column(
            key: ValueKey(_staggerKey),
            children: [
              for (var i = 0; i < 4; i++)
                _StaggerTile(index: i, label: 'Item ${i + 1}'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _motionCard(String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightDividingLine),
      ),
      child: Text(label),
    );
  }
}

class _StaggerTile extends StatefulWidget {
  final int index;
  final String label;
  const _StaggerTile({required this.index, required this.label});

  @override
  State<_StaggerTile> createState() => _StaggerTileState();
}

class _StaggerTileState extends State<_StaggerTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    Future<void>.delayed(Duration(milliseconds: 80 * widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.4),
          end: Offset.zero,
        ).animate(animation),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(widget.label),
        ),
      ),
    );
  }
}
