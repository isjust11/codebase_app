import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:scale_size/scale_size.dart';

import 'package:codebase_app/core/theme/resources.dart';
import 'base_motion.dart';
import 'base_platform.dart';
import 'custom_text_label.dart';

class BaseAppBar extends BasePlatformWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBackButton;
  final Widget? customLeading;
  final List<Widget>? actions;
  final Widget? customTitle;
  final Color? backgroundColor;
  final VoidCallback? onBackTap;
  final bool? centerTitle;
  final bool animateOnInit;
  final bool enableHaptics;

  const BaseAppBar({
    super.key,
    this.title,
    this.showBackButton = true,
    this.customLeading,
    this.actions,
    this.backgroundColor,
    this.customTitle,
    this.onBackTap,
    this.centerTitle = true,
    this.animateOnInit = true,
    this.enableHaptics = true,
  });

  @override
  Widget build(BuildContext context) {
    return BaseEnter(
      animateOnInit: animateOnInit,
      begin: const Offset(0, -0.35),
      child: super.build(context),
    );
  }

  @override
  Widget buildAndroid(BuildContext context) {
    return AppBar(
      title: _buildTitle(context),
      centerTitle: centerTitle,
      backgroundColor: backgroundColor ?? tokensOf(context).secondary,
      elevation: 0,
      automaticallyImplyLeading: false,
      leadingWidth: AppDimens.size_40,
      leading: _buildLeading(context),
      actions: actions,
    );
  }

  @override
  Widget buildIos(BuildContext context) {
    return CupertinoNavigationBar(
      backgroundColor: backgroundColor ?? tokensOf(context).secondary,
      border: null,
      automaticallyImplyLeading: false,
      middle: _buildTitle(context),
      leading: _buildLeading(context),
      trailing: actions == null || actions!.isEmpty
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: actions!),
    );
  }

  Widget? _buildTitle(BuildContext context) {
    if (customTitle != null) {
      return customTitle;
    }
    return SizedBox(
      width: 250.sw,
      child: CustomTextLabel(
        title,
        color: tokensOf(context).onPrimary,
        fontSize: AppDimens.size_14,
        fontWeight: FontWeight.w700,
        maxLines: 1,
      ),
    );
  }

  Widget? _buildLeading(BuildContext context) {
    if (customLeading != null) {
      return customLeading;
    }

    if (showBackButton) {
      return InkWell(
        borderRadius: BorderRadius.circular(AppDimens.size_10),
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        onTap: () {
          if (enableHaptics) {
            HapticFeedback.selectionClick();
          }
          (onBackTap ?? () => Navigator.pop(context))();
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.size_10),
          ),
          child: Icon(
            Icons.arrow_back_ios_new,
            color: tokensOf(context).onPrimary,
            size: AppDimens.size_16,
          ),
        ),
      );
    }
    return null;
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

class SearchAction extends StatelessWidget {
  final VoidCallback? onPressed;

  const SearchAction({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.bottomCenter,
      // color: Colors.green,
      padding: EdgeInsets.only(
        bottom: AppDimens.size_16,
        right: AppDimens.size_16,
      ),
      child: InkWell(
        onTap: () {
          onPressed?.call();
        },
        child: Icon(
          Icons.search,
          color: AppColors.white,
          size: AppDimens.size_16,
        ),
      ),
    );
  }
}

class SearchAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBackButton;
  final Widget? customLeading;
  final Color? backgroundColor;
  final VoidCallback? onBackTap;
  final bool? centerTitle;
  final Function(String)? onSearchChanged;
  final VoidCallback? onSearchSubmitted;
  final VoidCallback? onSearchCanceled;
  final String? searchHint;
  final TextEditingController? searchController;

  const SearchAppBar({
    super.key,
    this.title,
    this.showBackButton = true,
    this.customLeading,
    this.backgroundColor,
    this.onBackTap,
    this.centerTitle = true,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onSearchCanceled,
    this.searchHint,
    this.searchController,
  });

  @override
  State<SearchAppBar> createState() => _SearchAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

class _SearchAppBarState extends State<SearchAppBar>
    with SingleTickerProviderStateMixin {
  bool _isSearchMode = false;
  late TextEditingController _searchController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _searchController = widget.searchController ?? TextEditingController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    if (widget.searchController == null) {
      _searchController.dispose();
    }
    _animationController.dispose();
    super.dispose();
  }

  void _toggleSearchMode() {
    setState(() {
      _isSearchMode = !_isSearchMode;
      if (_isSearchMode) {
        _animationController.forward();
        // Focus vào search field sau khi animation bắt đầu
        Future.delayed(const Duration(milliseconds: 150), () {
          FocusScope.of(context).requestFocus();
        });
      } else {
        _animationController.reverse();
        _searchController.clear();
        widget.onSearchCanceled?.call();
        // Ẩn keyboard
        FocusScope.of(context).unfocus();
      }
    });
  }

  void _onSearchSubmitted() {
    widget.onSearchSubmitted?.call();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: _buildTitle(context),
      centerTitle: widget.centerTitle,
      backgroundColor: widget.backgroundColor ?? AppColors.secondaryBrand,
      elevation: 0,
      automaticallyImplyLeading: false,
      leadingWidth: AppDimens.size_40,
      leading: _buildLeading(context),
      actions: _buildActions(context),
    );
  }

  Widget? _buildTitle(BuildContext context) {
    if (_isSearchMode) {
      return AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              height: AppDimens.size_32,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppDimens.size_20),
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: AppDimens.size_16,
                ),
                decoration: InputDecoration(
                  hintText: widget.searchHint ?? 'Tìm kiếm...',
                  hintStyle: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.7),
                    fontSize: AppDimens.size_16,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: AppDimens.size_16,
                    vertical: AppDimens.size_8,
                  ),
                ),
                onChanged: widget.onSearchChanged,
                onSubmitted: (_) => _onSearchSubmitted(),
                autofocus: true,
              ),
            ),
          );
        },
      );
    }

    return CustomTextLabel(
      widget.title,
      color: AppColors.white,
      fontSize: AppDimens.size_14,
      fontWeight: FontWeight.w700,
    );
  }

  Widget? _buildLeading(BuildContext context) {
    if (widget.customLeading != null) {
      return widget.customLeading;
    }

    if (widget.showBackButton) {
      return InkWell(
        borderRadius: BorderRadius.circular(AppDimens.size_10),
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        onTap:
            widget.onBackTap ??
            () {
              Navigator.pop(context);
            },
        child: Container(
          padding: EdgeInsets.only(bottom: AppDimens.size_4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.size_10),
          ),
          child: Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.white,
            size: AppDimens.size_14,
          ),
        ),
      );
    }

    return null;
  }

  List<Widget>? _buildActions(BuildContext context) {
    if (_isSearchMode) {
      return [
        Container(
          alignment: Alignment.bottomCenter,
          padding: EdgeInsets.only(
            bottom: AppDimens.size_20,
            right: AppDimens.size_16,
          ),
          child: InkWell(
            onTap: _toggleSearchMode,
            child: Icon(
              Icons.close,
              color: AppColors.white,
              size: AppDimens.size_16,
            ),
          ),
        ),
      ];
    }

    return [
      Container(
        alignment: Alignment.bottomCenter,
        padding: EdgeInsets.only(
          bottom: AppDimens.size_20,
          right: AppDimens.size_16,
        ),
        child: InkWell(
          onTap: _toggleSearchMode,
          child: Icon(
            Icons.search,
            color: AppColors.white,
            size: AppDimens.size_16,
          ),
        ),
      ),
    ];
  }
}
