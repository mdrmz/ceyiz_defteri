import '../../data/models/space_sharing.dart';
import '../../l10n/app_localizations.dart';

String sharingErrorMessage(AppLocalizations l10n, SharingError error) =>
    switch (error) {
      SharingError.unavailable => l10n.sharingErrorUnavailable,
      SharingError.notSignedIn => l10n.sharingErrorNotSignedIn,
      SharingError.invalidCode => l10n.sharingErrorInvalidCode,
      SharingError.expiredCode => l10n.sharingErrorExpiredCode,
      SharingError.network => l10n.sharingErrorNetwork,
      SharingError.ownerCannotLeave => l10n.sharingErrorOwnerCannotLeave,
    };
