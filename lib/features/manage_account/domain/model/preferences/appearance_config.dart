import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:tmail_ui_user/features/manage_account/domain/model/preferences/preferences_config.dart';

part 'appearance_config.g.dart';

@JsonSerializable()
class AppearanceConfig extends PreferencesConfig {
  static const keySuffix = 'APPEARANCE';

  @JsonKey(unknownEnumValue: ThemeMode.system)
  final ThemeMode themeMode;

  AppearanceConfig({this.themeMode = ThemeMode.system});

  @override
  String get configKey => keySuffix;

  factory AppearanceConfig.initial() => AppearanceConfig();

  factory AppearanceConfig.fromJson(Map<String, dynamic> json) =>
      _$AppearanceConfigFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$AppearanceConfigToJson(this);

  @override
  List<Object> get props => [themeMode];
}
