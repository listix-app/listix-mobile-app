import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'generated/app_localizations.dart';

enum AppLanguage { es, en }

class AppStrings {
  final AppLocalizations _l10n;

  AppStrings(AppLanguage language)
    : _l10n = lookupAppLocalizations(Locale(language.name));

  const AppStrings.fromLocalizations(this._l10n);

  AppLanguage get language =>
      _l10n.localeName == 'en' ? AppLanguage.en : AppLanguage.es;

  String get localeName => _l10n.localeName;

  bool get isSpanish => language == AppLanguage.es;

  String get appName => _l10n.appName;
  String get appTagline => _l10n.appTagline;

  String get myLists => _l10n.myLists;
  String get emptyListsTitle => _l10n.emptyListsTitle;
  String get emptyListsMessage => _l10n.emptyListsMessage;
  String get createFirstList => _l10n.createFirstList;
  String get newList => _l10n.newList;
  String get deleteListTitle => _l10n.deleteListTitle;
  String deleteListMessage(String name) => _l10n.deleteListMessage(name);
  String get cancel => _l10n.cancel;
  String get delete => _l10n.delete;
  String get editAction => _l10n.editAction;
  String get listCountSuffix => _l10n.listCountSuffix;
  String get noItemsBadge => _l10n.noItemsBadge;
  String get allDoneBadge => _l10n.allDoneBadge;
  String pendingBadge(String progress) => _l10n.pendingBadge(progress);

  String get rename => _l10n.rename;
  String get shareList => _l10n.shareList;
  String get noItemsYet => _l10n.noItemsYet;
  String pendingCountText(int pending, int total) =>
      _l10n.pendingCountText(pending, total);
  String percentCompleted(int percent) => _l10n.percentCompleted(percent);
  String completedGroup(int count) => _l10n.completedGroup(count);
  String get emptyItemsTitle => _l10n.emptyItemsTitle;
  String get emptyItemsMessage => _l10n.emptyItemsMessage;
  String get quickAddHint => _l10n.quickAddHint;
  String get quickAddTooltip => _l10n.quickAddTooltip;
  String get back => _l10n.back;
  String get listNotFound => _l10n.listNotFound;

  String get renameListTitle => _l10n.renameListTitle;
  String get newListTitle => _l10n.newListTitle;
  String get editListHeading => _l10n.editListHeading;
  String get createListHeading => _l10n.createListHeading;
  String get editListSubheading => _l10n.editListSubheading;
  String get createListSubheading => _l10n.createListSubheading;
  String get listNameLabel => _l10n.listNameLabel;
  String get listNameHint => _l10n.listNameHint;
  String get listNameValidation => _l10n.listNameValidation;
  String get saveChanges => _l10n.saveChanges;
  String get createListAction => _l10n.createListAction;
  String get createItemAction => _l10n.createItemAction;

  String get shareHeading => _l10n.shareHeading;
  String get shareListSubheading => _l10n.shareListSubheading;
  String get shareWhatsApp => _l10n.shareWhatsApp;
  String get shareWhatsAppDesc => _l10n.shareWhatsAppDesc;
  String get shareGmail => _l10n.shareGmail;
  String get shareGmailDesc => _l10n.shareGmailDesc;
  String get copyListText => _l10n.copyListText;
  String get copyListTextDesc => _l10n.copyListTextDesc;
  String get listCopied => _l10n.listCopied;
  String shareSubject(String name) => _l10n.shareSubject(name);
  String get sharedWithListix => _l10n.sharedWithListix;
  String get offlineNotice => _l10n.offlineNotice;
  String get offlineNoticeDesc => _l10n.offlineNoticeDesc;
  String get copyInviteLink => _l10n.copyInviteLink;
  String get linkCopied => _l10n.linkCopied;
  String get inviteByEmail => _l10n.inviteByEmail;
  String get emailHint => _l10n.emailHint;
  String get inviteAction => _l10n.inviteAction;
  String get enterEmailError => _l10n.enterEmailError;
  String get invalidEmailError => _l10n.invalidEmailError;
  String get collaboratorsHeading => _l10n.collaboratorsHeading;
  String get noCollaboratorsYet => _l10n.noCollaboratorsYet;
  String get removeCollaborator => _l10n.removeCollaborator;
  String get ownerBadge => _l10n.ownerBadge;
  String get adminBadge => _l10n.adminBadge;
  String get memberBadge => _l10n.memberBadge;
  String get roleOwner => _l10n.roleOwner;
  String get roleAdmin => _l10n.roleAdmin;
  String get roleMember => _l10n.roleMember;
  String get makeAdmin => _l10n.makeAdmin;
  String get makeMember => _l10n.makeMember;
  String get inviteAsRole => _l10n.inviteAsRole;
  String inviteSent(String email) => _l10n.inviteSent(email);

  String get syncStatusTitle => _l10n.syncStatusTitle;
  String get syncStatusDescription => _l10n.syncStatusDescription;
  String get simulateOffline => _l10n.simulateOffline;
  String get simulateOfflineSubtitle => _l10n.simulateOfflineSubtitle;
  String get close => _l10n.close;
  String get syncNow => _l10n.syncNow;
  String get statusSyncing => _l10n.statusSyncing;
  String get statusOffline => _l10n.statusOffline;
  String get statusPending => _l10n.statusPending;
  String get statusSynced => _l10n.statusSynced;

  String get settings => _l10n.settings;
  String get themeTitle => _l10n.themeTitle;
  String get themeSystem => _l10n.themeSystem;
  String get themeLight => _l10n.themeLight;
  String get themeDark => _l10n.themeDark;

  String get notificationsTitle => _l10n.notificationsTitle;
  String get notificationsSubtitle => _l10n.notificationsSubtitle;
  String get weeklyReminderTitle => _l10n.weeklyReminderTitle;
  String get weeklyReminderSubtitle => _l10n.weeklyReminderSubtitle;
  String get weeklyReminderNotificationTitle =>
      _l10n.weeklyReminderNotificationTitle;
  String get weeklyReminderNotificationBody =>
      _l10n.weeklyReminderNotificationBody;

  String get undo => _l10n.undo;
  String listDeleted(String name) => _l10n.listDeleted(name);
  String itemDeleted(String title) => _l10n.itemDeleted(title);
  String get starred => _l10n.starred;
  String get starList => _l10n.starList;
  String get unstarList => _l10n.unstarList;
  String get reorder => _l10n.reorder;

  String get aboutApp => _l10n.aboutApp;
  String get version => _l10n.version;
  String versionLabel(String version, String build) =>
      _l10n.versionLabel(version, build);
  String get languageTitle => _l10n.languageTitle;
  String get spanish => _l10n.spanish;
  String get english => _l10n.english;
  String get offlineFirstTitle => _l10n.offlineFirstTitle;
  String get privacyPolicy => _l10n.privacyPolicy;
  String get termsOfService => _l10n.termsOfService;
  String get privacyStatement => _l10n.privacyStatement;
  String get offlineFirstStatement => _l10n.offlineFirstStatement;
  String get termsStatement => _l10n.termsStatement;
  String copyrightFooter(int year) => _l10n.copyrightFooter(year);
  String errorPrefix(String error) => _l10n.errorPrefix(error);
  String get retry => _l10n.retry;
  String get goHome => _l10n.goHome;
  String get openList => _l10n.openList;
  String get changeRole => _l10n.changeRole;
  String get authenticationFailed => _l10n.authenticationFailed;
  String get generatingInviteLink => _l10n.generatingInviteLink;
  String get shareLinkAction => _l10n.shareLinkAction;
  String get copyLinkAction => _l10n.copyLinkAction;
  String inviteLinkCreateError(String error) =>
      _l10n.inviteLinkCreateError(error);
  String inviteLinkError(String error) => _l10n.inviteLinkError(error);

  String get developer => _l10n.developer;
  String get developerName => _l10n.developerName;
  String get developerEmail => _l10n.developerEmail;
  String get contactDeveloper => _l10n.contactDeveloper;
  String get buyMeACoffee => _l10n.buyMeACoffee;
  String get buyMeACoffeeSubtitle => _l10n.buyMeACoffeeSubtitle;
  String get sendFeedback => _l10n.sendFeedback;
  String get sendFeedbackSubtitle => _l10n.sendFeedbackSubtitle;
  String get rateApp => _l10n.rateApp;
  String get rateAppSubtitle => _l10n.rateAppSubtitle;
  String get layoutTitle => _l10n.layoutTitle;
  String get layoutList => _l10n.layoutList;
  String get layoutGrid => _l10n.layoutGrid;
  String get switchLayout => _l10n.switchLayout;
  String get notificationTimeTitle => _l10n.notificationTimeTitle;
  String notificationTimeSubtitle(String time) =>
      _l10n.notificationTimeSubtitle(time);
  String get shareSystem => _l10n.shareSystem;
  String get shareSystemDesc => _l10n.shareSystemDesc;

  String get realtimeLive => _l10n.realtimeLive;
  String get realtimeConnecting => _l10n.realtimeConnecting;
  String get realtimeDisconnected => _l10n.realtimeDisconnected;
  String get realtimeCollaborating => _l10n.realtimeCollaborating;
  String realtimeOnlineUsers(int count) => _l10n.realtimeOnlineUsers(count);
  String get joinList => _l10n.joinList;
  String get joinListTitle => _l10n.joinListTitle;
  String get joinListPrompt => _l10n.joinListPrompt;
  String get joinListHint => _l10n.joinListHint;
  String get joinAction => _l10n.joinAction;
  String get yourNicknameLabel => _l10n.yourNicknameLabel;
  String get yourNicknameHint => _l10n.yourNicknameHint;
  String get yourNicknamePrompt => _l10n.yourNicknamePrompt;
  String get yourNicknameValidation => _l10n.yourNicknameValidation;
  String listJoined(String name) => _l10n.listJoined(name);
  String get invalidInviteCode => _l10n.invalidInviteCode;
  String get alreadyJoined => _l10n.alreadyJoined;
  String get collaborators => _l10n.collaborators;
  String get inviteColleague => _l10n.inviteColleague;
  String get inviteColleagueSubtitle => _l10n.inviteColleagueSubtitle;
  String get simulateColleagueAction => _l10n.simulateColleagueAction;
  String get simulateColleagueTooltip => _l10n.simulateColleagueTooltip;
  String get simulatedItemAdded => _l10n.simulatedItemAdded;
  String get listIsShared => _l10n.listIsShared;
  String get listIsLocalOnly => _l10n.listIsLocalOnly;
  String get listSharedSyncEnabled => _l10n.listSharedSyncEnabled;
  String get listSharedWaitingInvite => _l10n.listSharedWaitingInvite;
  String get listLocalOnlyDescription => _l10n.listLocalOnlyDescription;
  String get enableSharingAction => _l10n.enableSharingAction;
  String shareInviteLinkPrompt(String url) => _l10n.shareInviteLinkPrompt(url);
  String get sharePendingSection => _l10n.sharePendingSection;
  String get shareCompletedSection => _l10n.shareCompletedSection;
  String get shareEmptyListNotice => _l10n.shareEmptyListNotice;
  String get supportAndFeedback => _l10n.supportAndFeedback;
  String get inactiveShareInviteTitle => _l10n.inactiveShareInviteTitle;
  String get inactiveShareInviteDescription =>
      _l10n.inactiveShareInviteDescription;
  String get activateAndShare => _l10n.activateAndShare;
  String get enableCollaboration => _l10n.enableCollaboration;
  String get realtimeSyncFeature => _l10n.realtimeSyncFeature;
  String get collaboratorsFeature => _l10n.collaboratorsFeature;
  String get backupAndExport => _l10n.backupAndExport;
  String get backupAndExportSubtitle => _l10n.backupAndExportSubtitle;
  String get backupTitle => _l10n.backupTitle;
  String get exportData => _l10n.exportData;
  String get exportJsonBackup => _l10n.exportJsonBackup;
  String get exportJsonBackupDesc => _l10n.exportJsonBackupDesc;
  String get importBackup => _l10n.importBackup;
  String get importBackupDesc => _l10n.importBackupDesc;
  String get exportTextSummary => _l10n.exportTextSummary;
  String get exportTextSummaryDesc => _l10n.exportTextSummaryDesc;
  String get saveToDevice => _l10n.saveToDevice;
  String get shareBackupFile => _l10n.shareBackupFile;
  String get openFromFileSystem => _l10n.openFromFileSystem;
  String get backupSuccess => _l10n.backupSuccess;
  String restoreSuccess(int lists, int items) =>
      _l10n.restoreSuccess(lists, items);
  String get restoreConfirmTitle => _l10n.restoreConfirmTitle;
  String restoreConfirmMessage(int lists, int items) =>
      _l10n.restoreConfirmMessage(lists, items);
  String get restoreMerge => _l10n.restoreMerge;
  String get restoreReplace => _l10n.restoreReplace;
  String get backupInvalidFile => _l10n.backupInvalidFile;
  String get backupEmpty => _l10n.backupEmpty;
  String get listsSummaryTitle => _l10n.listsSummaryTitle;
  String totalListsCount(int count) => _l10n.totalListsCount(count);
  String totalItemsCount(int count) => _l10n.totalItemsCount(count);
  String get nativeFileSystemTitle => _l10n.nativeFileSystemTitle;
  String get nativeFileSystemDesc => _l10n.nativeFileSystemDesc;
  String get exportDataCsv => _l10n.exportDataCsv;
  String get exportDataCsvDesc => _l10n.exportDataCsvDesc;
  String get backupDataJson => _l10n.backupDataJson;
  String get backupDataJsonDesc => _l10n.backupDataJsonDesc;
  String get restoreJson => _l10n.restoreJson;
  String get restoreJsonDesc => _l10n.restoreJsonDesc;
  String get csvExportSuccess => _l10n.csvExportSuccess;
  String get editItemTitle => _l10n.editItemTitle;
  String get itemTitleLabel => _l10n.itemTitleLabel;
  String get itemTitleHint => _l10n.itemTitleHint;
  String get itemTitleValidation => _l10n.itemTitleValidation;
  String get searchItems => _l10n.searchItems;
  String get searchItemsHint => _l10n.searchItemsHint;
  String get closeSearch => _l10n.closeSearch;
  String get searchLists => _l10n.searchLists;
  String get searchListsHint => _l10n.searchListsHint;
  String get noSearchResults => _l10n.noSearchResults;
  String get activeLists => _l10n.activeLists;
  String get archivedLists => _l10n.archivedLists;
  String get archiveListAction => _l10n.archiveListAction;
  String get unarchiveListAction => _l10n.unarchiveListAction;
  String get emptyArchivedTitle => _l10n.emptyArchivedTitle;
  String get emptyArchivedMessage => _l10n.emptyArchivedMessage;
  String get listArchived => _l10n.listArchived;
  String get listUnarchived => _l10n.listUnarchived;
  String get appLock => _l10n.appLock;
  String get appLockSubtitle => _l10n.appLockSubtitle;
  String get appLockReason => _l10n.appLockReason;
  String get unlockApp => _l10n.unlockApp;
  String get appLocked => _l10n.appLocked;
  String get ownerOnlyAction => _l10n.ownerOnlyAction;
  String get pickColor => _l10n.pickColor;
  String get leaveListTitle => _l10n.leaveListTitle;
  String leaveListMessage(String name) => _l10n.leaveListMessage(name);
  String get leave => _l10n.leave;
  String get confirmArchiveTitle => _l10n.confirmArchiveTitle;
  String confirmArchiveMessage(String name) =>
      _l10n.confirmArchiveMessage(name);
  String get deleteAllArchivedLists => _l10n.deleteAllArchivedLists;
  String get deleteArchivedListsTitle => _l10n.deleteArchivedListsTitle;
  String deleteArchivedListsMessage(int count) =>
      _l10n.deleteArchivedListsMessage(count);
  String archivedListsDeleted(int count) => _l10n.archivedListsDeleted(count);
  String get deleteCompletedItems => _l10n.deleteCompletedItems;
  String get deleteCompletedItemsTitle => _l10n.deleteCompletedItemsTitle;
  String deleteCompletedItemsMessage(int count) =>
      _l10n.deleteCompletedItemsMessage(count);
  String completedItemsDeleted(int count) => _l10n.completedItemsDeleted(count);
  String inviteProcessError(String error) => _l10n.inviteProcessError(error);
  String get shareAsText => _l10n.shareAsText;
  String get copyListAsText => _l10n.copyListAsText;
  String get shareTextSubtitle => _l10n.shareTextSubtitle;
  String get listTextCopied => _l10n.listTextCopied;
  String get realtimeCollaboration => _l10n.realtimeCollaboration;
  String get itemActions => _l10n.itemActions;

  String get listTypePickerHeading => _l10n.listTypePickerHeading;
  String get listTypePickerSubheading => _l10n.listTypePickerSubheading;
  String get changeListType => _l10n.changeListType;
  String get listTypeMarket => _l10n.listTypeMarket;
  String get listTypeMarketDesc => _l10n.listTypeMarketDesc;
  String get listTypeShopping => _l10n.listTypeShopping;
  String get listTypeShoppingDesc => _l10n.listTypeShoppingDesc;
  String get listTypeOptions => _l10n.listTypeOptions;
  String get listTypeOptionsDesc => _l10n.listTypeOptionsDesc;
  String get listTypeTasks => _l10n.listTypeTasks;
  String get listTypeTasksDesc => _l10n.listTypeTasksDesc;
  String get listTypeCustom => _l10n.listTypeCustom;
  String get listTypeCustomDesc => _l10n.listTypeCustomDesc;
  String get newItemTitle => _l10n.newItemTitle;
  String get itemDetailsTitle => _l10n.itemDetailsTitle;
  String get addWithDetails => _l10n.addWithDetails;
  String get quantityLabel => _l10n.quantityLabel;
  String get unitLabel => _l10n.unitLabel;
  String get categoryLabel => _l10n.categoryLabel;
  String get priorityLabel => _l10n.priorityLabel;
  String get priorityLow => _l10n.priorityLow;
  String get priorityMedium => _l10n.priorityMedium;
  String get priorityHigh => _l10n.priorityHigh;
  String get priceLabel => _l10n.priceLabel;

  String formatPrice(double value) => NumberFormat.decimalPatternDigits(
    locale: _l10n.localeName,
    decimalDigits: 2,
  ).format(value);
  String get linkLabel => _l10n.linkLabel;
  String get linkInvalid => _l10n.linkInvalid;
  String get numberInvalid => _l10n.numberInvalid;
  String get notesLabel => _l10n.notesLabel;
  String get favoriteLabel => _l10n.favoriteLabel;
  String get chosenBadge => _l10n.chosenBadge;
  String get markChosen => _l10n.markChosen;
  String get unmarkChosen => _l10n.unmarkChosen;
  String get addFavorite => _l10n.addFavorite;
  String get removeFavorite => _l10n.removeFavorite;
  String get dueDateLabel => _l10n.dueDateLabel;
  String get noDueDate => _l10n.noDueDate;
  String get clearDate => _l10n.clearDate;
  String get inProgressLabel => _l10n.inProgressLabel;
  String get openLink => _l10n.openLink;
  String get categoryProduce => _l10n.categoryProduce;
  String get categoryDairy => _l10n.categoryDairy;
  String get categoryMeat => _l10n.categoryMeat;
  String get categoryBakery => _l10n.categoryBakery;
  String get categoryPantry => _l10n.categoryPantry;
  String get categoryBeverages => _l10n.categoryBeverages;
  String get categoryCleaning => _l10n.categoryCleaning;
  String get categoryOther => _l10n.categoryOther;
  String optionsCount(int count) => _l10n.optionsCount(count);
  String shoppingTotal(String amount) => _l10n.shoppingTotal(amount);

  String get descriptionLabel => _l10n.descriptionLabel;
  String get estimatedPriceLabel => _l10n.estimatedPriceLabel;
  String get evaluationLabel => _l10n.evaluationLabel;
  String get evaluationPending => _l10n.evaluationPending;
  String get evaluationEvaluated => _l10n.evaluationEvaluated;
  String get evaluationDiscarded => _l10n.evaluationDiscarded;
  String get manageAttributes => _l10n.manageAttributes;
  String get attributeNameLabel => _l10n.attributeNameLabel;
  String get attributeNameHint => _l10n.attributeNameHint;
  String get addAttribute => _l10n.addAttribute;
  String get removeAttribute => _l10n.removeAttribute;
  String get attributesEmpty => _l10n.attributesEmpty;
  String get compareOptions => _l10n.compareOptions;
  String get compareNeedsTwo => _l10n.compareNeedsTwo;
  String get optionColumn => _l10n.optionColumn;
  String get sortItems => _l10n.sortItems;
  String get sortManual => _l10n.sortManual;
  String get sortPrice => _l10n.sortPrice;
  String get sortPriority => _l10n.sortPriority;
  String get sortDueDate => _l10n.sortDueDate;
  String get sortRating => _l10n.sortRating;
  String get favoritesOnly => _l10n.favoritesOnly;
  String get emptyMarketMessage => _l10n.emptyMarketMessage;
  String get emptyShoppingMessage => _l10n.emptyShoppingMessage;
  String get emptyOptionsMessage => _l10n.emptyOptionsMessage;
  String get emptyTasksMessage => _l10n.emptyTasksMessage;
  String get prosLabel => _l10n.prosLabel;
  String get consLabel => _l10n.consLabel;
  String get ratingLabel => _l10n.ratingLabel;
  String get subtasksLabel => _l10n.subtasksLabel;
  String get subtaskHint => _l10n.subtaskHint;
  String get addSubtask => _l10n.addSubtask;
  String get removeSubtask => _l10n.removeSubtask;
  String get duplicateListAction => _l10n.duplicateListAction;
  String get confirmDuplicateTitle => _l10n.confirmDuplicateTitle;
  String confirmDuplicateMessage(String name) =>
      _l10n.confirmDuplicateMessage(name);
  String get listDuplicated => _l10n.listDuplicated;
  String get templatesHeading => _l10n.templatesHeading;
  String get filterAllTypes => _l10n.filterAllTypes;
  String get filterCompletedLists => _l10n.filterCompletedLists;
  String get decreaseQuantity => _l10n.decreaseQuantity;
  String get increaseQuantity => _l10n.increaseQuantity;
  String get statusPurchased => _l10n.statusPurchased;
  String get statusDiscarded => _l10n.statusDiscarded;
  String get validatingInviteLink => _l10n.validatingInviteLink;
  String get validatingInviteSubtitle => _l10n.validatingInviteSubtitle;
  String get couldNotJoinList => _l10n.couldNotJoinList;
  String get joinedSuccessfully => _l10n.joinedSuccessfully;
  String joinedListSummary(int items, int members) =>
      _l10n.joinedListSummary(items, members);
  String get apiServiceUnavailable => _l10n.apiServiceUnavailable;
  String get shareLinkHint => _l10n.shareLinkHint;
  String get pendingSyncTooltip => _l10n.pendingSyncTooltip;
}
