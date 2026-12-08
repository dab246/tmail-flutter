
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';
import 'package:jmap_dart_client/jmap/core/unsigned_int.dart';
import 'package:jmap_dart_client/jmap/quotas/quota.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';
import 'package:tmail_ui_user/main/utils/localized_file_size_formatter.dart';

extension QuotasExtensions on Quota {

  UnsignedInt? get presentationHardLimit => hardLimit ?? limit;

  String get usedStorageAsString => used != null ? LocalizedFileSizeFormatter.format(used!.value) : '';

  String get hardLimitStorageAsString => presentationHardLimit != null
    ? LocalizedFileSizeFormatter.format(presentationHardLimit!.value)
    : '';

  String get quotaAvailableStorageAsString {
    if (storageAvailable && presentationHardLimit!.value > used!.value) {
      return LocalizedFileSizeFormatter.format(presentationHardLimit!.value - used!.value);
    }
    return LocalizedFileSizeFormatter.format(0);
  }

  bool get isWarnLimitReached {
    if (used != null && warnLimit != null) {
      return used!.value >= warnLimit!.value;
    } else {
      return false;
    }
  }

  bool get isHardLimitReached {
    if (storageAvailable) {
      return used!.value >= presentationHardLimit!.value;
    } else {
      return false;
    }
  }

  double get usedStoragePercent {
    if (storageAvailable && presentationHardLimit!.value > 0) {
      return used!.value / presentationHardLimit!.value;
    } else {
      return 0;
    }
  }

  bool get allowedDisplayToQuotaBanner => storageAvailable && (isHardLimitReached || isWarnLimitReached);

  bool get storageAvailable => used != null && presentationHardLimit != null;

  bool get isStorageUsageIndicatorAppear {
    if (storageAvailable) {
      return used!.value > presentationHardLimit!.value * 0.8;
    } else {
      return false;
    }
  }

  String getQuotasStateTitle(BuildContext context) {
    if (isHardLimitReached) {
      return '${AppLocalizations.of(context).textQuotasOutOfStorage}'
        '\n${AppLocalizations.of(context).quotaStateLabel(usedStorageAsString, hardLimitStorageAsString)}';
    } else {
      return AppLocalizations.of(context).quotaAvailableLabel(quotaAvailableStorageAsString);
    }
  }

  Color getQuotasStateTitleColor(BuildContext context) {
    if (isHardLimitReached) {
      return context.colors.error.main;
    } else {
      return context.colors.text.secondary;
    }
  }

  Color getQuotasStateProgressBarColor(BuildContext context, {bool fromSetting = false}) {
    if (isHardLimitReached) {
      return context.colors.error.main;
    } else if (isWarnLimitReached) {
      return context.colors.warning.main;
    } else {
      return fromSetting ? context.colors.primary.main : context.colors.primary.light;
    }
  }

  String getQuotaBannerTitle(BuildContext context) {
    if (isHardLimitReached) {
      return AppLocalizations.of(context).quotaErrorBannerTitle;
    } else if (isWarnLimitReached) {
      return AppLocalizations.of(context).quotaBannerWarningTitle;
    } else {
      return '';
    }
  }
}