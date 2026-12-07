import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_platform.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';

class CustomDropDown extends StatefulWidget {
  final double? heightOfBox;
  final EdgeInsets margin;
  final String title;
  final String hintText;
  final List<String>? listValues;
  final int? selectedIndex;
  final Function? didSelected;
  final bool isRequired;
  final Color? titleColor;
  final Color? valueColor;
  final Color? bgColorDropdownSelect;
  final BoxBorder? border;
  final bool enabled;
  final String? errorRequired;

  const CustomDropDown({
    this.heightOfBox,
    this.margin = EdgeInsets.zero,
    this.title = "",
    this.hintText = "",
    required this.listValues,
    this.selectedIndex,
    this.didSelected,
    this.isRequired = false,
    this.titleColor,
    this.valueColor,
    super.key,
    this.bgColorDropdownSelect,
    this.enabled = true,
    this.border,
    this.errorRequired,
  });

  @override
  State<StatefulWidget> createState() {
    return CustomDropDownState();
  }
}

class CustomDropDownState extends BasePlatformState<CustomDropDown> {
  int? selectedIndex;
  String errorText = "";

  int? get _safeIndex {
    final length = widget.listValues?.length ?? 0;
    if (selectedIndex == null ||
        selectedIndex! < 0 ||
        selectedIndex! >= length) {
      return null;
    }
    return selectedIndex;
  }

  @override
  void initState() {
    super.initState();
    _syncIndex(widget.selectedIndex);
  }

  @override
  void didUpdateWidget(covariant CustomDropDown oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncIndex(widget.selectedIndex);
  }

  void _syncIndex(int? index) {
    final length = widget.listValues?.length ?? 0;
    selectedIndex = (index != null && index >= 0 && index < length)
        ? index
        : null;
  }

  bool get isValid => _validate();

  bool _validate() {
    String error = "";
    if (widget.isRequired == true && selectedIndex == null) {
      error = widget.errorRequired ?? "dropdown.error_required";
    }
    setState(() {
      errorText = error;
    });
    return error.isEmpty;
  }

  void _select(int index) {
    setState(() {
      selectedIndex = index;
      errorText = "";
    });
    widget.didSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.title.isNotEmpty)
            CustomTextLabel.renderBaseTitle(
              title: widget.title,
              isRequired: widget.isRequired,
              titleColor: widget.titleColor ?? AppColors.colorTitle,
            ),
          isCupertino ? buildIos(context) : buildAndroid(context),
          if (errorText.isNotEmpty) ErrorTextWidget(errorText: errorText),
        ],
      ),
    );
  }

  @override
  Widget buildIos(BuildContext context) {
    return _cupertinoField(context);
  }

  @override
  Widget buildAndroid(BuildContext context) {
    return _materialField(context);
  }

  Widget _materialField(BuildContext context) {
    return Container(
      height: widget.heightOfBox ?? 45,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: _fieldDecoration(),
      child: DropdownButtonHideUnderline(
        child: Theme(
          data: Theme.of(context).copyWith(
            canvasColor: widget.bgColorDropdownSelect ?? AppColors.white,
          ),
          child: DropdownButton<int>(
            items: _menuItems(),
            value: _safeIndex,
            onChanged: widget.enabled
                ? (index) {
                    if (index != null) _select(index);
                  }
                : null,
            style: TextStyle(
              color: widget.valueColor ?? AppColors.colorTitle,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            hint: _hint(),
            icon: const Icon(Icons.arrow_drop_down_sharp),
            isExpanded: true,
          ),
        ),
      ),
    );
  }

  Widget _cupertinoField(BuildContext context) {
    final index = _safeIndex;
    final values = widget.listValues ?? const <String>[];
    final hasValue = index != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(5),
        onTap: widget.enabled && values.isNotEmpty
            ? () => _openCupertinoPicker(context)
            : null,
        child: Container(
          height: widget.heightOfBox ?? 45,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: _fieldDecoration(),
          child: Row(
            children: [
              Expanded(
                child: hasValue
                    ? CustomTextLabel(
                        values[index],
                        color: widget.valueColor ?? AppColors.colorTitle,
                        fontSize: 14,
                        maxLines: 1,
                      )
                    : _hint(),
              ),
              Icon(
                CupertinoIcons.chevron_down,
                size: 16,
                color: widget.enabled
                    ? AppColors.textMediumGrey
                    : AppColors.disabledGrey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openCupertinoPicker(BuildContext context) async {
    final values = widget.listValues ?? const <String>[];
    if (values.isEmpty) return;
    var pending = _safeIndex ?? 0;

    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) {
        return Container(
          height: 280,
          color: CupertinoColors.systemBackground.resolveFrom(popupContext),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.pop(popupContext),
                    child: const Text('Hủy'),
                  ),
                  CupertinoButton(
                    onPressed: () {
                      _select(pending);
                      Navigator.pop(popupContext);
                    },
                    child: const Text('Xong'),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(
                    initialItem: pending,
                  ),
                  itemExtent: 36,
                  onSelectedItemChanged: (index) => pending = index,
                  children: [
                    for (final value in values)
                      Center(
                        child: Text(
                          value,
                          style: TextStyle(
                            color: widget.valueColor ?? AppColors.colorTitle,
                            fontSize: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  BoxDecoration _fieldDecoration() {
    return BoxDecoration(
      color: widget.enabled ? AppColors.white : AppColors.disable,
      borderRadius: BorderRadius.circular(5),
      border: widget.border ?? Border.all(width: 1, color: AppColors.border),
    );
  }

  Widget _hint() {
    return CustomTextLabel(
      widget.hintText,
      color: AppColors.hintTextColor,
      fontSize: 14,
    );
  }

  List<DropdownMenuItem<int>> _menuItems() {
    final values = widget.listValues ?? const <String>[];
    return [
      for (var i = 0; i < values.length; i++)
        DropdownMenuItem<int>(
          value: i,
          child: CustomTextLabel(
            values[i],
            color: widget.valueColor ?? AppColors.colorTitle,
            maxLines: 1,
          ),
        ),
    ];
  }
}
