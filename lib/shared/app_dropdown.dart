import 'package:dropdown_search/dropdown_search.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';

enum _DropdownPresentation { formField, button, search }

/// A labelled, theme-aware selection field shared by the app's feature pages.
/// Long lists can use the searchable popup; short lists retain Material menus.
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.helperText,
  }) : _presentation = _DropdownPresentation.formField,
       _buttonKey = null,
       _showSearchBox = false;

  const AppDropdown.button({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.helperText,
    Key? buttonKey,
  }) : _presentation = _DropdownPresentation.button,
       _buttonKey = buttonKey,
       _showSearchBox = false;

  const AppDropdown.search({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.helperText,
    bool showSearchBox = true,
  }) : _presentation = _DropdownPresentation.search,
       _buttonKey = null,
       _showSearchBox = showSearchBox;

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T?>? onChanged;
  final String? helperText;

  final _DropdownPresentation _presentation;
  final Key? _buttonKey;
  final bool _showSearchBox;

  bool get _enabled => onChanged != null;

  static const _fieldRadius = BorderRadius.all(Radius.circular(14));
  static const _optionRadius = BorderRadius.all(Radius.circular(10));
  static const _menuHeight = 384.0;

  Color _fill(AppPalette palette) => _enabled
      ? Color.alphaBlend(
          palette.accentSurface.withValues(alpha: palette.dark ? 0.22 : 0.18),
          palette.panel,
        )
      : palette.canvas;

  TextStyle _valueStyle(BuildContext context, {bool enabled = true}) =>
      (Theme.of(context).textTheme.bodyLarge ?? const TextStyle(fontSize: 16))
          .copyWith(
            color: enabled
                ? AppPalette.of(context).text
                : AppPalette.of(context).muted,
            fontWeight: FontWeight.w600,
            height: 1.3,
          );

  InputDecoration _decoration(BuildContext context) {
    final palette = AppPalette.of(context);
    final border = OutlineInputBorder(
      borderRadius: _fieldRadius,
      borderSide: BorderSide(color: palette.border),
    );
    return InputDecoration(
      enabled: _enabled,
      filled: true,
      fillColor: _fill(palette),
      hoverColor: palette.accent.withValues(alpha: 0.06),
      isDense: true,
      constraints: const BoxConstraints(minHeight: 52),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
      border: border,
      enabledBorder: border,
      disabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: palette.accent, width: 2),
      ),
    );
  }

  Widget _selectedLabel(BuildContext context, String text) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 26),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        style: _valueStyle(context, enabled: _enabled),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );

  Widget _option(
    BuildContext context,
    String text,
    bool selected, {
    bool disabled = false,
  }) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Ink(
        decoration: BoxDecoration(
          color: selected ? palette.accentSurface : Colors.transparent,
          borderRadius: _optionRadius,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: disabled
                          ? palette.muted
                          : selected
                          ? palette.scheme.onSecondaryContainer
                          : palette.text,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 20,
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: palette.accent,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<DropdownMenuItem<T>> _items(BuildContext context) => [
    for (final entry in options.entries)
      DropdownMenuItem<T>(
        value: entry.key,
        child: _option(context, entry.value, entry.key == value),
      ),
  ];

  List<Widget> _selectedItems(BuildContext context) => [
    for (final text in options.values) _selectedLabel(context, text),
  ];

  Widget _formField(BuildContext context) {
    final palette = AppPalette.of(context);
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      isDense: false,
      itemHeight: null,
      decoration: _decoration(context),
      items: _items(context),
      selectedItemBuilder: _selectedItems,
      style: _valueStyle(context),
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      iconEnabledColor: palette.accent,
      iconDisabledColor: palette.muted,
      dropdownColor: palette.panel,
      borderRadius: _fieldRadius,
      menuMaxHeight: _menuHeight,
      elevation: 8,
      onChanged: onChanged,
    );
  }

  Widget _button(BuildContext context) {
    final palette = AppPalette.of(context);
    return InputDecorator(
      decoration: _decoration(context).copyWith(
        contentPadding: const EdgeInsetsDirectional.fromSTEB(0, 0, 8, 0),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          key: _buttonKey,
          value: value,
          isExpanded: true,
          itemHeight: null,
          padding: const EdgeInsets.symmetric(vertical: 12),
          items: _items(context),
          selectedItemBuilder: _selectedItems,
          style: _valueStyle(context),
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          iconEnabledColor: palette.accent,
          iconDisabledColor: palette.muted,
          dropdownColor: palette.panel,
          borderRadius: _fieldRadius,
          focusColor: palette.accent.withValues(alpha: 0.1),
          menuMaxHeight: _menuHeight,
          elevation: 8,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _nativeMenuTheme(BuildContext context, Widget child) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    return Theme(
      data: theme.copyWith(
        focusColor: palette.accent.withValues(alpha: 0.09),
        hoverColor: palette.accent.withValues(alpha: 0.06),
        scrollbarTheme: theme.scrollbarTheme.copyWith(
          thumbColor: WidgetStatePropertyAll(
            palette.muted.withValues(alpha: 0.5),
          ),
          thickness: const WidgetStatePropertyAll(4.0),
          radius: const Radius.circular(4),
          crossAxisMargin: 2,
        ),
      ),
      child: ButtonTheme.fromButtonThemeData(
        data: ButtonTheme.of(context).copyWith(alignedDropdown: true),
        child: child,
      ),
    );
  }

  Widget _search(BuildContext context) {
    final palette = AppPalette.of(context);
    return DropdownSearch<T>(
      enabled: _enabled,
      selectedItem: value,
      items: (_, _) => options.keys.toList(),
      itemAsString: (item) => options[item] ?? item.toString(),
      compareFn: (left, right) => left == right,
      onChanged: onChanged,
      decoratorProps: DropDownDecoratorProps(
        baseStyle: _valueStyle(context),
        decoration: _decoration(context).copyWith(
          contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 10, 4, 10),
        ),
      ),
      dropdownBuilder: (context, item) =>
          _selectedLabel(context, options[item] ?? item?.toString() ?? ''),
      suffixProps: DropdownSuffixProps(
        dropdownButtonProps: DropdownButtonProps(
          iconClosed: const Icon(Icons.keyboard_arrow_down_rounded),
          iconOpened: const Icon(Icons.keyboard_arrow_up_rounded),
          color: palette.accent,
          disabledColor: palette.muted,
        ),
      ),
      popupProps: PopupProps<T>.menu(
        showSearchBox: _showSearchBox,
        showSelectedItems: true,
        cacheItems: true,
        searchDelay: const Duration(milliseconds: 120),
        fit: FlexFit.loose,
        constraints: const BoxConstraints(maxHeight: _menuHeight),
        menuProps: MenuProps(
          backgroundColor: palette.panel,
          surfaceTintColor: Colors.transparent,
          shadowColor: palette.scheme.shadow.withValues(alpha: 0.24),
          elevation: 8,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: _fieldRadius,
            side: BorderSide(color: palette.border),
          ),
        ),
        listViewProps: const ListViewProps(
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        ),
        itemClickProps: ClickProps(
          borderRadius: _optionRadius,
          containedInkWell: true,
          highlightShape: BoxShape.rectangle,
          hoverColor: palette.accent.withValues(alpha: 0.06),
          focusColor: palette.accent.withValues(alpha: 0.09),
        ),
        scrollbarProps: ScrollbarProps(
          thumbVisibility: _showSearchBox,
          thumbColor: palette.muted.withValues(alpha: 0.5),
          thickness: 4,
          radius: const Radius.circular(4),
          mainAxisMargin: 4,
          crossAxisMargin: 2,
        ),
        searchFieldProps: TextFieldProps(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: palette.text),
          cursorColor: palette.accent,
          decoration: _decoration(context).copyWith(
            hintText: 'Settings_Dropdown_Search'.tr(),
            hintStyle: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: palette.muted),
            prefixIcon: Icon(Icons.search_rounded, color: palette.accent),
          ),
        ),
        itemBuilder: (context, item, disabled, selected) =>
            _option(context, options[item] ?? '', selected, disabled: disabled),
        emptyBuilder: (context, _) => Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Settings_Dropdown_No_Results'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.muted),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final control = switch (_presentation) {
      _DropdownPresentation.formField => _nativeMenuTheme(
        context,
        _formField(context),
      ),
      _DropdownPresentation.button => _nativeMenuTheme(
        context,
        _button(context),
      ),
      _DropdownPresentation.search => _search(context),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: palette.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Semantics(label: label, child: control),
        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            helperText!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: palette.muted, height: 1.4),
          ),
        ],
      ],
    );
  }
}
