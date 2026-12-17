import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_pa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
    Locale('pa'),
  ];

  /// No description provided for @documentLayoutRelativeWidth.
  ///
  /// In en, this message translates to:
  /// **'Relative width'**
  String get documentLayoutRelativeWidth;

  /// No description provided for @documentLayoutGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get documentLayoutGroup;

  /// No description provided for @documentLayoutInspectorLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get documentLayoutInspectorLayout;

  /// No description provided for @documentLayoutWidthMode.
  ///
  /// In en, this message translates to:
  /// **'Width mode'**
  String get documentLayoutWidthMode;

  /// No description provided for @documentLayoutColorCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get documentLayoutColorCurrent;

  /// No description provided for @documentLayoutColorNew.
  ///
  /// In en, this message translates to:
  /// **'New color'**
  String get documentLayoutColorNew;

  /// No description provided for @documentLayoutColorSpectrum.
  ///
  /// In en, this message translates to:
  /// **'Color spectrum'**
  String get documentLayoutColorSpectrum;

  /// No description provided for @documentLayoutColorHue.
  ///
  /// In en, this message translates to:
  /// **'Color hue'**
  String get documentLayoutColorHue;

  /// No description provided for @documentLayoutColorSaturation.
  ///
  /// In en, this message translates to:
  /// **'Color intensity'**
  String get documentLayoutColorSaturation;

  /// No description provided for @documentLayoutColorBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get documentLayoutColorBrightness;

  /// No description provided for @documentLayoutAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get documentLayoutAppearance;

  /// No description provided for @documentLayoutContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get documentLayoutContent;

  /// No description provided for @documentLayoutRegionSettings.
  ///
  /// In en, this message translates to:
  /// **'Region settings'**
  String get documentLayoutRegionSettings;

  /// No description provided for @documentLayoutExtent.
  ///
  /// In en, this message translates to:
  /// **'Region size (mm)'**
  String get documentLayoutExtent;

  /// No description provided for @documentLayoutFont.
  ///
  /// In en, this message translates to:
  /// **'Font size (pt)'**
  String get documentLayoutFont;

  /// No description provided for @documentLayoutBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get documentLayoutBold;

  /// No description provided for @documentLayoutItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get documentLayoutItalic;

  /// No description provided for @documentLayoutInk.
  ///
  /// In en, this message translates to:
  /// **'Text color'**
  String get documentLayoutInk;

  /// No description provided for @documentLayoutFill.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get documentLayoutFill;

  /// No description provided for @documentLayoutBorderColor.
  ///
  /// In en, this message translates to:
  /// **'Border color'**
  String get documentLayoutBorderColor;

  /// No description provided for @documentLayoutBorder.
  ///
  /// In en, this message translates to:
  /// **'Borders (mm)'**
  String get documentLayoutBorder;

  /// No description provided for @documentLayoutPadding.
  ///
  /// In en, this message translates to:
  /// **'Inner spacing (mm)'**
  String get documentLayoutPadding;

  /// No description provided for @documentLayoutMargin.
  ///
  /// In en, this message translates to:
  /// **'Outer spacing (mm)'**
  String get documentLayoutMargin;

  /// No description provided for @documentLayoutHeight.
  ///
  /// In en, this message translates to:
  /// **'Height (mm)'**
  String get documentLayoutHeight;

  /// No description provided for @documentLayoutWidth.
  ///
  /// In en, this message translates to:
  /// **'Width (%)'**
  String get documentLayoutWidth;

  /// No description provided for @documentLayoutOpacity.
  ///
  /// In en, this message translates to:
  /// **'Opacity (%)'**
  String get documentLayoutOpacity;

  /// No description provided for @documentLayoutAlign.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get documentLayoutAlign;

  /// No description provided for @documentLayoutStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get documentLayoutStart;

  /// No description provided for @documentLayoutCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get documentLayoutCenter;

  /// No description provided for @documentLayoutEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get documentLayoutEnd;

  /// No description provided for @documentLayoutLiteral.
  ///
  /// In en, this message translates to:
  /// **'Fixed text'**
  String get documentLayoutLiteral;

  /// No description provided for @documentLayoutBinding.
  ///
  /// In en, this message translates to:
  /// **'Data field'**
  String get documentLayoutBinding;

  /// No description provided for @documentLayoutPageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page number'**
  String get documentLayoutPageNumber;

  /// No description provided for @documentLayoutTextValue.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get documentLayoutTextValue;

  /// No description provided for @documentLayoutManifestNumber.
  ///
  /// In en, this message translates to:
  /// **'Manifest number'**
  String get documentLayoutManifestNumber;

  /// No description provided for @documentLayoutDriverName.
  ///
  /// In en, this message translates to:
  /// **'Driver name'**
  String get documentLayoutDriverName;

  /// No description provided for @documentLayoutVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number'**
  String get documentLayoutVehicleNumber;

  /// No description provided for @documentLayoutCargoOrigin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get documentLayoutCargoOrigin;

  /// No description provided for @documentLayoutCargoDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get documentLayoutCargoDestination;

  /// No description provided for @documentLayoutCompanyLogo.
  ///
  /// In en, this message translates to:
  /// **'Company logo (sample)'**
  String get documentLayoutCompanyLogo;

  /// No description provided for @documentLayoutLocalImage.
  ///
  /// In en, this message translates to:
  /// **'Custom image'**
  String get documentLayoutLocalImage;

  /// No description provided for @documentLayoutImageFit.
  ///
  /// In en, this message translates to:
  /// **'Image fit'**
  String get documentLayoutImageFit;

  /// No description provided for @documentLayoutContain.
  ///
  /// In en, this message translates to:
  /// **'Fit inside'**
  String get documentLayoutContain;

  /// No description provided for @documentLayoutCover.
  ///
  /// In en, this message translates to:
  /// **'Fill and crop'**
  String get documentLayoutCover;

  /// No description provided for @documentLayoutStretch.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get documentLayoutStretch;

  /// No description provided for @documentLayoutPickImage.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get documentLayoutPickImage;

  /// No description provided for @documentLayoutImageError.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable or exceeds draft limits (2 MB per image; 10 MB total).'**
  String get documentLayoutImageError;

  /// No description provided for @documentLayoutImageMissing.
  ///
  /// In en, this message translates to:
  /// **'No custom image'**
  String get documentLayoutImageMissing;

  /// No description provided for @documentLayoutClearImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get documentLayoutClearImage;

  /// No description provided for @documentLayoutHorizontal.
  ///
  /// In en, this message translates to:
  /// **'Horizontal'**
  String get documentLayoutHorizontal;

  /// No description provided for @documentLayoutVertical.
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get documentLayoutVertical;

  /// No description provided for @documentLayoutAddChild.
  ///
  /// In en, this message translates to:
  /// **'Add to group'**
  String get documentLayoutAddChild;

  /// No description provided for @documentLayoutColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get documentLayoutColumns;

  /// No description provided for @documentLayoutUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get documentLayoutUnit;

  /// No description provided for @documentLayoutDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get documentLayoutDescription;

  /// No description provided for @documentLayoutHeaderColor.
  ///
  /// In en, this message translates to:
  /// **'Table header color'**
  String get documentLayoutHeaderColor;

  /// No description provided for @documentLayoutStriped.
  ///
  /// In en, this message translates to:
  /// **'Alternating rows'**
  String get documentLayoutStriped;

  /// No description provided for @documentLayoutGridLines.
  ///
  /// In en, this message translates to:
  /// **'Grid lines'**
  String get documentLayoutGridLines;

  /// No description provided for @documentLayoutRepeatTableHeader.
  ///
  /// In en, this message translates to:
  /// **'Repeat table header'**
  String get documentLayoutRepeatTableHeader;

  /// No description provided for @documentLayoutTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get documentLayoutTop;

  /// No description provided for @documentLayoutRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get documentLayoutRight;

  /// No description provided for @documentLayoutBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get documentLayoutBottom;

  /// No description provided for @documentLayoutLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get documentLayoutLeft;

  /// No description provided for @documentLayoutTransparent.
  ///
  /// In en, this message translates to:
  /// **'Transparent'**
  String get documentLayoutTransparent;

  /// No description provided for @documentLayoutCustomColor.
  ///
  /// In en, this message translates to:
  /// **'Custom color (RRGGBB)'**
  String get documentLayoutCustomColor;

  /// No description provided for @documentLayoutInvalidColor.
  ///
  /// In en, this message translates to:
  /// **'Enter six hexadecimal digits'**
  String get documentLayoutInvalidColor;

  /// No description provided for @documentLayoutApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get documentLayoutApply;

  /// No description provided for @documentLayoutClipped.
  ///
  /// In en, this message translates to:
  /// **'Content exceeds the preview region'**
  String get documentLayoutClipped;

  /// No description provided for @documentLayoutNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get documentLayoutNone;

  /// No description provided for @documentLayoutBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get documentLayoutBlack;

  /// No description provided for @documentLayoutWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get documentLayoutWhite;

  /// No description provided for @documentLayoutEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get documentLayoutEmerald;

  /// No description provided for @documentLayoutNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get documentLayoutNavy;

  /// No description provided for @documentLayoutGray.
  ///
  /// In en, this message translates to:
  /// **'Gray'**
  String get documentLayoutGray;

  /// No description provided for @documentLayoutRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get documentLayoutRed;

  /// No description provided for @documentLayoutRepeatNote.
  ///
  /// In en, this message translates to:
  /// **'Repeat rules apply when pagination is connected.'**
  String get documentLayoutRepeatNote;

  /// No description provided for @documentLayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Document layouts'**
  String get documentLayoutTitle;

  /// No description provided for @documentLayoutDraft.
  ///
  /// In en, this message translates to:
  /// **'Sample draft · not saved'**
  String get documentLayoutDraft;

  /// No description provided for @documentLayoutElements.
  ///
  /// In en, this message translates to:
  /// **'Elements'**
  String get documentLayoutElements;

  /// No description provided for @documentLayoutProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get documentLayoutProperties;

  /// No description provided for @documentLayoutPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get documentLayoutPaper;

  /// No description provided for @documentLayoutPortrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get documentLayoutPortrait;

  /// No description provided for @documentLayoutLandscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get documentLayoutLandscape;

  /// No description provided for @documentLayoutRegions.
  ///
  /// In en, this message translates to:
  /// **'Document regions'**
  String get documentLayoutRegions;

  /// No description provided for @documentLayoutAdd.
  ///
  /// In en, this message translates to:
  /// **'Add element'**
  String get documentLayoutAdd;

  /// No description provided for @documentLayoutSelectedRegion.
  ///
  /// In en, this message translates to:
  /// **'Selected region'**
  String get documentLayoutSelectedRegion;

  /// No description provided for @documentLayoutEmpty.
  ///
  /// In en, this message translates to:
  /// **'No elements here'**
  String get documentLayoutEmpty;

  /// No description provided for @documentLayoutRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat on pages'**
  String get documentLayoutRepeat;

  /// No description provided for @documentLayoutRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove element'**
  String get documentLayoutRemove;

  /// No description provided for @documentLayoutSample.
  ///
  /// In en, this message translates to:
  /// **'Sample data'**
  String get documentLayoutSample;

  /// No description provided for @documentLayoutMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get documentLayoutMenu;

  /// No description provided for @documentLayoutLimit.
  ///
  /// In en, this message translates to:
  /// **'Draft element limit reached'**
  String get documentLayoutLimit;

  /// No description provided for @documentLayoutCompany.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get documentLayoutCompany;

  /// No description provided for @documentLayoutManifest.
  ///
  /// In en, this message translates to:
  /// **'Freight manifest'**
  String get documentLayoutManifest;

  /// No description provided for @documentLayoutFieldSample.
  ///
  /// In en, this message translates to:
  /// **'Reference · sample'**
  String get documentLayoutFieldSample;

  /// No description provided for @documentLayoutItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get documentLayoutItem;

  /// No description provided for @documentLayoutQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get documentLayoutQty;

  /// No description provided for @documentLayoutSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature / stamp'**
  String get documentLayoutSignature;

  /// No description provided for @documentLayoutRegionHeader.
  ///
  /// In en, this message translates to:
  /// **'Header'**
  String get documentLayoutRegionHeader;

  /// No description provided for @documentLayoutRegionBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get documentLayoutRegionBody;

  /// No description provided for @documentLayoutRegionFooter.
  ///
  /// In en, this message translates to:
  /// **'Footer'**
  String get documentLayoutRegionFooter;

  /// No description provided for @documentLayoutRegionTopEdge.
  ///
  /// In en, this message translates to:
  /// **'Top edge'**
  String get documentLayoutRegionTopEdge;

  /// No description provided for @documentLayoutRegionBottomEdge.
  ///
  /// In en, this message translates to:
  /// **'Bottom edge'**
  String get documentLayoutRegionBottomEdge;

  /// No description provided for @documentLayoutRegionLeftEdge.
  ///
  /// In en, this message translates to:
  /// **'Left edge'**
  String get documentLayoutRegionLeftEdge;

  /// No description provided for @documentLayoutRegionRightEdge.
  ///
  /// In en, this message translates to:
  /// **'Right edge'**
  String get documentLayoutRegionRightEdge;

  /// No description provided for @documentLayoutElementKindText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get documentLayoutElementKindText;

  /// No description provided for @documentLayoutElementKindField.
  ///
  /// In en, this message translates to:
  /// **'Data field'**
  String get documentLayoutElementKindField;

  /// No description provided for @documentLayoutElementKindImage.
  ///
  /// In en, this message translates to:
  /// **'Image / logo'**
  String get documentLayoutElementKindImage;

  /// No description provided for @documentLayoutElementKindTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get documentLayoutElementKindTable;

  /// No description provided for @documentLayoutElementKindLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get documentLayoutElementKindLine;

  /// No description provided for @documentLayoutElementKindBox.
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get documentLayoutElementKindBox;

  /// No description provided for @documentLayoutElementKindSpacer.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get documentLayoutElementKindSpacer;

  /// No description provided for @documentLayoutRepeatFirstPage.
  ///
  /// In en, this message translates to:
  /// **'First page'**
  String get documentLayoutRepeatFirstPage;

  /// No description provided for @documentLayoutRepeatEveryPage.
  ///
  /// In en, this message translates to:
  /// **'Every page'**
  String get documentLayoutRepeatEveryPage;

  /// No description provided for @documentLayoutRepeatLastPage.
  ///
  /// In en, this message translates to:
  /// **'Last page'**
  String get documentLayoutRepeatLastPage;

  /// No description provided for @portalTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Transity trip tracking'**
  String get portalTrackingTitle;

  /// No description provided for @portalTrackingText.
  ///
  /// In en, this message translates to:
  /// **'Your active trip location is being shared with your company.'**
  String get portalTrackingText;

  /// No description provided for @portalFollowVehicle.
  ///
  /// In en, this message translates to:
  /// **'Follow vehicle'**
  String get portalFollowVehicle;

  /// No description provided for @portalStopFollowing.
  ///
  /// In en, this message translates to:
  /// **'Stop following'**
  String get portalStopFollowing;

  /// No description provided for @portalStaleLocation.
  ///
  /// In en, this message translates to:
  /// **'Location is old'**
  String get portalStaleLocation;

  /// No description provided for @portalLiveLocation.
  ///
  /// In en, this message translates to:
  /// **'Location is current'**
  String get portalLiveLocation;

  /// No description provided for @portalCurrentSpeed.
  ///
  /// In en, this message translates to:
  /// **'Current speed'**
  String get portalCurrentSpeed;

  /// No description provided for @portalLastLocationTime.
  ///
  /// In en, this message translates to:
  /// **'Last location'**
  String get portalLastLocationTime;

  /// No description provided for @portalMapUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Map is available on Android and iOS.'**
  String get portalMapUnavailable;

  /// No description provided for @portalSpeedUnit.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get portalSpeedUnit;

  /// No description provided for @portalReceivable.
  ///
  /// In en, this message translates to:
  /// **'The company owes you'**
  String get portalReceivable;

  /// No description provided for @portalPayable.
  ///
  /// In en, this message translates to:
  /// **'You owe the company'**
  String get portalPayable;

  /// No description provided for @portalNoBalance.
  ///
  /// In en, this message translates to:
  /// **'No balance'**
  String get portalNoBalance;

  /// No description provided for @portalHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get portalHome;

  /// No description provided for @portalProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get portalProfile;

  /// No description provided for @portalDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get portalDriver;

  /// No description provided for @portalMerchant.
  ///
  /// In en, this message translates to:
  /// **'Merchant'**
  String get portalMerchant;

  /// No description provided for @portalUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get portalUsername;

  /// No description provided for @portalUsernameAvailable.
  ///
  /// In en, this message translates to:
  /// **'Username is available.'**
  String get portalUsernameAvailable;

  /// No description provided for @portalUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is taken. Choose another one.'**
  String get portalUsernameTaken;

  /// No description provided for @portalUsernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use 3–50 letters, digits, dots, dashes or underscores.'**
  String get portalUsernameInvalid;

  /// No description provided for @portalUsernameCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check this username. Check your connection and try again.'**
  String get portalUsernameCheckFailed;

  /// No description provided for @portalUsernameRetry.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get portalUsernameRetry;

  /// No description provided for @portalAccountEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use. Choose another one.'**
  String get portalAccountEmailTaken;

  /// No description provided for @portalTrackingActive.
  ///
  /// In en, this message translates to:
  /// **'GPS tracking is active'**
  String get portalTrackingActive;

  /// No description provided for @portalTrackingStopped.
  ///
  /// In en, this message translates to:
  /// **'GPS tracking is stopped'**
  String get portalTrackingStopped;

  /// No description provided for @portalActiveTrip.
  ///
  /// In en, this message translates to:
  /// **'Active trip'**
  String get portalActiveTrip;

  /// No description provided for @portalActiveShipments.
  ///
  /// In en, this message translates to:
  /// **'Current shipments'**
  String get portalActiveShipments;

  /// No description provided for @portalNoActiveTrip.
  ///
  /// In en, this message translates to:
  /// **'No active trip is assigned to you.'**
  String get portalNoActiveTrip;

  /// No description provided for @portalNoActiveShipments.
  ///
  /// In en, this message translates to:
  /// **'No current shipments.'**
  String get portalNoActiveShipments;

  /// No description provided for @portalVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get portalVehicle;

  /// No description provided for @portalExpectedArrival.
  ///
  /// In en, this message translates to:
  /// **'Expected arrival'**
  String get portalExpectedArrival;

  /// No description provided for @portalAverageSpeed.
  ///
  /// In en, this message translates to:
  /// **'Estimated average speed'**
  String get portalAverageSpeed;

  /// No description provided for @portalCargo.
  ///
  /// In en, this message translates to:
  /// **'Cargo'**
  String get portalCargo;

  /// No description provided for @portalTripLegs.
  ///
  /// In en, this message translates to:
  /// **'Trip legs'**
  String get portalTripLegs;

  /// No description provided for @portalVehicleLocation.
  ///
  /// In en, this message translates to:
  /// **'Vehicle location'**
  String get portalVehicleLocation;

  /// No description provided for @adminResetSend.
  ///
  /// In en, this message translates to:
  /// **'Email password reset link'**
  String get adminResetSend;

  /// No description provided for @adminResetSent.
  ///
  /// In en, this message translates to:
  /// **'A reset link was sent to this user\'s email.'**
  String get adminResetSent;

  /// No description provided for @adminResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the reset link. Try again.'**
  String get adminResetFailed;

  /// The name of the application
  ///
  /// In en, this message translates to:
  /// **'KarSaz'**
  String get abt_appName;

  /// Version label
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get abt_version;

  /// Progress message shown while preparing the workspace.
  ///
  /// In en, this message translates to:
  /// **'Preparing your workspace… {percent}%'**
  String preparingWorkspaceProgress(int percent);

  /// No description provided for @tutorialNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tutorialNext;

  /// No description provided for @tutorialPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get tutorialPrevious;

  /// No description provided for @tutorialFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get tutorialFinish;

  /// No description provided for @tutorialReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get tutorialReplay;

  /// No description provided for @tutorialWaitForAction.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your action...'**
  String get tutorialWaitForAction;

  /// No description provided for @tutorialOfflineAudio.
  ///
  /// In en, this message translates to:
  /// **'Offline audio'**
  String get tutorialOfflineAudio;

  /// No description provided for @tutorialExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get tutorialExit;

  /// No description provided for @tutorialConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get tutorialConfirm;

  /// No description provided for @customization.
  ///
  /// In en, this message translates to:
  /// **'Customization'**
  String get customization;

  /// Progress message shown while the app is being prepared.
  ///
  /// In en, this message translates to:
  /// **'Setting things up… {percent}%'**
  String settingThingsUpProgress(int percent);

  /// App bar title on the Smart Assistant settings page.
  ///
  /// In en, this message translates to:
  /// **'Smart Assistant'**
  String get smartAssistantTitle;

  /// No description provided for @smartAssistantHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Karsaz Smart Assistant'**
  String get smartAssistantHeroTitle;

  /// No description provided for @smartAssistantHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your guide at every step'**
  String get smartAssistantHeroSubtitle;

  /// No description provided for @smartAssistantPreparingAudio.
  ///
  /// In en, this message translates to:
  /// **'Preparing audio files…'**
  String get smartAssistantPreparingAudio;

  /// No description provided for @smartAssistantAudioReady.
  ///
  /// In en, this message translates to:
  /// **'Audio files are ready'**
  String get smartAssistantAudioReady;

  /// No description provided for @smartAssistantDownloadingAudio.
  ///
  /// In en, this message translates to:
  /// **'Downloading audio files…'**
  String get smartAssistantDownloadingAudio;

  /// No description provided for @smartAssistantPreparingGuide.
  ///
  /// In en, this message translates to:
  /// **'Preparing the guide…'**
  String get smartAssistantPreparingGuide;

  /// No description provided for @smartAssistantAudioMaybeCached.
  ///
  /// In en, this message translates to:
  /// **'The audio may already be downloaded'**
  String get smartAssistantAudioMaybeCached;

  /// No description provided for @smartAssistantIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Assistant guide'**
  String get smartAssistantIntroTitle;

  /// No description provided for @smartAssistantReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re ready!'**
  String get smartAssistantReadyTitle;

  /// Step counter shown in the intro dialog, e.g. 2/4.
  ///
  /// In en, this message translates to:
  /// **'{current}/{total}'**
  String smartAssistantStepCounter(int current, int total);

  /// No description provided for @smartAssistantCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get smartAssistantCancel;

  /// No description provided for @smartAssistantContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get smartAssistantContinue;

  /// No description provided for @smartAssistantStart.
  ///
  /// In en, this message translates to:
  /// **'Start!'**
  String get smartAssistantStart;

  /// No description provided for @smartAssistantEnableCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on the assistant'**
  String get smartAssistantEnableCardTitle;

  /// No description provided for @smartAssistantEnableCardDesc.
  ///
  /// In en, this message translates to:
  /// **'Turn the guided assistant on or off'**
  String get smartAssistantEnableCardDesc;

  /// No description provided for @smartAssistantEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Assistant is on'**
  String get smartAssistantEnabledLabel;

  /// No description provided for @smartAssistantDisabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Assistant is off'**
  String get smartAssistantDisabledLabel;

  /// No description provided for @smartAssistantDownloadCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Download tutorials'**
  String get smartAssistantDownloadCardTitle;

  /// No description provided for @smartAssistantDownloadCardDesc.
  ///
  /// In en, this message translates to:
  /// **'Download the audio files for offline use'**
  String get smartAssistantDownloadCardDesc;

  /// No description provided for @smartAssistantCancelDownload.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get smartAssistantCancelDownload;

  /// No description provided for @smartAssistantAudioReadyLine.
  ///
  /// In en, this message translates to:
  /// **'Audio tutorials are ready to use'**
  String get smartAssistantAudioReadyLine;

  /// No description provided for @smartAssistantUpdateTutorials.
  ///
  /// In en, this message translates to:
  /// **'Update tutorials'**
  String get smartAssistantUpdateTutorials;

  /// No description provided for @smartAssistantDownloadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Download cancelled'**
  String get smartAssistantDownloadCancelled;

  /// No description provided for @smartAssistantDownloadError.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get smartAssistantDownloadError;

  /// No description provided for @smartAssistantResumeDownload.
  ///
  /// In en, this message translates to:
  /// **'Resume download'**
  String get smartAssistantResumeDownload;

  /// No description provided for @smartAssistantDownloadTutorials.
  ///
  /// In en, this message translates to:
  /// **'Download tutorials'**
  String get smartAssistantDownloadTutorials;

  /// No description provided for @smartAssistantDownloadDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Download audio tutorials'**
  String get smartAssistantDownloadDialogTitle;

  /// No description provided for @smartAssistantDownloadDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Allow the tutorial audio files to be saved on this device for offline use?'**
  String get smartAssistantDownloadDialogBody;

  /// No description provided for @smartAssistantDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get smartAssistantDownload;

  /// No description provided for @smartAssistantDownloadInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloading audio files'**
  String get smartAssistantDownloadInfoTitle;

  /// No description provided for @smartAssistantClearCacheCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cached audio'**
  String get smartAssistantClearCacheCardTitle;

  /// No description provided for @smartAssistantClearCacheCardDesc.
  ///
  /// In en, this message translates to:
  /// **'Delete the downloaded audio files'**
  String get smartAssistantClearCacheCardDesc;

  /// No description provided for @smartAssistantClearCacheButton.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get smartAssistantClearCacheButton;

  /// No description provided for @smartAssistantClearCacheDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cached audio'**
  String get smartAssistantClearCacheDialogTitle;

  /// No description provided for @smartAssistantClearCacheDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all downloaded audio files?\n\nThey\'ll be downloaded again the next time you need them.'**
  String get smartAssistantClearCacheDialogBody;

  /// No description provided for @smartAssistantClearCacheConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get smartAssistantClearCacheConfirm;

  /// No description provided for @smartAssistantClearCacheSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared successfully'**
  String get smartAssistantClearCacheSuccess;

  /// No description provided for @smartAssistantCacheInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Managing storage'**
  String get smartAssistantCacheInfoTitle;

  /// No description provided for @smartAssistantGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get smartAssistantGotIt;

  /// No description provided for @smartAssistantUsageGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'How to use it'**
  String get smartAssistantUsageGuideTitle;

  /// No description provided for @smartAssistantUsageStep1.
  ///
  /// In en, this message translates to:
  /// **'Double-tap the bar at the top of any screen'**
  String get smartAssistantUsageStep1;

  /// No description provided for @smartAssistantUsageStep2.
  ///
  /// In en, this message translates to:
  /// **'That screen\'s audio guide starts playing'**
  String get smartAssistantUsageStep2;

  /// No description provided for @smartAssistantUsageStep3.
  ///
  /// In en, this message translates to:
  /// **'Follow the guide step by step'**
  String get smartAssistantUsageStep3;

  /// No description provided for @smartAssistantAppBarDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Try it — double-tap this bar'**
  String get smartAssistantAppBarDemoTitle;

  /// No description provided for @smartAssistantAppBarDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Double-tap'**
  String get smartAssistantAppBarDemoHint;

  /// No description provided for @smartAssistantAppBarDemoSuccess.
  ///
  /// In en, this message translates to:
  /// **'That\'s it — do this on any screen\'s app bar'**
  String get smartAssistantAppBarDemoSuccess;

  /// No description provided for @smartAssistantWalkthroughDoneBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set! Whenever you need help, double-tap the bar at the top of any screen and I\'ll guide you.'**
  String get smartAssistantWalkthroughDoneBody;

  /// No description provided for @smartAssistantCelebrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Nicely done!'**
  String get smartAssistantCelebrationTitle;

  /// No description provided for @smartAssistantCompletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to go!'**
  String get smartAssistantCompletionTitle;

  /// No description provided for @smartAssistantStartUsing.
  ///
  /// In en, this message translates to:
  /// **'Start using the app'**
  String get smartAssistantStartUsing;

  /// No description provided for @allSet.
  ///
  /// In en, this message translates to:
  /// **'All set!'**
  String get allSet;

  /// No description provided for @workspaceReady.
  ///
  /// In en, this message translates to:
  /// **'You are ready!'**
  String get workspaceReady;

  /// No description provided for @auth_stepBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get auth_stepBusiness;

  /// No description provided for @auth_stepAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get auth_stepAccount;

  /// No description provided for @auth_preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get auth_preferences;

  /// No description provided for @auth_alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get auth_alreadyHaveAccount;

  /// No description provided for @prof_inventoryCostingMethod.
  ///
  /// In en, this message translates to:
  /// **'Inventory Costing Method'**
  String get prof_inventoryCostingMethod;

  /// No description provided for @inv_costing_average.
  ///
  /// In en, this message translates to:
  /// **'Average Cost'**
  String get inv_costing_average;

  /// No description provided for @inv_costing_last_cost.
  ///
  /// In en, this message translates to:
  /// **'Last Cost'**
  String get inv_costing_last_cost;

  /// No description provided for @inv_costing_fifo.
  ///
  /// In en, this message translates to:
  /// **'FIFO'**
  String get inv_costing_fifo;

  /// No description provided for @journalAlreadyApprovedEdit.
  ///
  /// In en, this message translates to:
  /// **'This journal with this type has already been approved and cannot be edited.'**
  String get journalAlreadyApprovedEdit;

  /// No description provided for @journalAlreadyApprovedDelete.
  ///
  /// In en, this message translates to:
  /// **'This journal with this type has already been approved and cannot be deleted.'**
  String get journalAlreadyApprovedDelete;

  /// No description provided for @cashFlowDescription.
  ///
  /// In en, this message translates to:
  /// **'Cash received minus cash paid out, across every invoice type.'**
  String get cashFlowDescription;

  /// Title for the About page
  ///
  /// In en, this message translates to:
  /// **'About KarSaz'**
  String get abt_aboutTitle;

  /// Description of the app on the About page
  ///
  /// In en, this message translates to:
  /// **'KarSaz is a comprehensive business management application for managing products, sales, purchases, and customer records.'**
  String get abt_description;

  /// Label for contact support
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get abt_contactSupport;

  /// Label for developer information
  ///
  /// In en, this message translates to:
  /// **'Developed by KarSaz Team'**
  String get abt_developer;

  /// Username field label
  ///
  /// In en, this message translates to:
  /// **'User Name'**
  String get auth_username;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get auth_email;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get auth_password;

  /// Confirm password field label
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get auth_confirmPassword;

  /// Login hero category badge
  ///
  /// In en, this message translates to:
  /// **'TRANSITY FREIGHT WORKSPACE'**
  String get auth_loginHeroBadge;

  /// Login hero headline
  ///
  /// In en, this message translates to:
  /// **'Move your freight business forward.'**
  String get auth_loginHeroHeading;

  /// Login hero explanation
  ///
  /// In en, this message translates to:
  /// **'Manage shipments, trips, drivers and accounts in one place.'**
  String get auth_loginHeroDescription;

  /// Login hero shipments feature
  ///
  /// In en, this message translates to:
  /// **'Shipments'**
  String get auth_loginFeatureShipments;

  /// Login hero trips feature
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get auth_loginFeatureTrips;

  /// Login hero accounts feature
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get auth_loginFeatureAccounts;

  /// Login form welcome-back heading
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get auth_loginWelcomeBack;

  /// Login form subtitle
  ///
  /// In en, this message translates to:
  /// **'Sign in to your راه‌بار account to continue.'**
  String get auth_loginPrompt;

  /// Login submit button
  ///
  /// In en, this message translates to:
  /// **'Sign in to راه‌بار'**
  String get auth_loginButton;

  /// Sign in button
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get auth_signIn;

  /// Sign up button
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get auth_signUp;

  /// Register button
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get auth_register;

  /// Back button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get auth_back;

  /// Next button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get auth_next;

  /// Remember password checkbox
  ///
  /// In en, this message translates to:
  /// **'Remember email'**
  String get auth_rememberPassword;

  /// Forgot password link
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get auth_forgotPassword;

  /// Business information section title
  ///
  /// In en, this message translates to:
  /// **'Business Information'**
  String get auth_businessInfo;

  /// Register your business subtitle
  ///
  /// In en, this message translates to:
  /// **'Register your Business'**
  String get auth_registerBusiness;

  /// Company name field label
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get auth_companyName;

  /// Owner name field label
  ///
  /// In en, this message translates to:
  /// **'Owner Name'**
  String get auth_ownerName;

  /// Phone field label
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get auth_phone;

  /// Address field label
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get auth_address;

  /// Language field label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get auth_language;

  /// Direction field label
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get auth_direction;

  /// Date type field label
  ///
  /// In en, this message translates to:
  /// **'Date Type'**
  String get auth_dateType;

  /// LTR direction label
  ///
  /// In en, this message translates to:
  /// **'LTR'**
  String get auth_ltr;

  /// RTL direction label
  ///
  /// In en, this message translates to:
  /// **'RTL'**
  String get auth_rtl;

  /// Gregorian date type
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get auth_gregorian;

  /// Shamsi date type
  ///
  /// In en, this message translates to:
  /// **'Shamsi'**
  String get auth_shamsi;

  /// Hijri date type
  ///
  /// In en, this message translates to:
  /// **'Hijri'**
  String get auth_hijri;

  /// English language label
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get auth_english;

  /// Dari language label
  ///
  /// In en, this message translates to:
  /// **'Dari'**
  String get auth_dari;

  /// Pashto language label
  ///
  /// In en, this message translates to:
  /// **'Pashto'**
  String get auth_pashto;

  /// Welcome page title
  ///
  /// In en, this message translates to:
  /// **'Welcome to راه‌بار'**
  String get auth_welcomeTitle;

  /// Welcome page description
  ///
  /// In en, this message translates to:
  /// **'Manage freight, shipments, trips and accounts in one place.'**
  String get auth_welcomeSubtitle;

  /// Email field hint
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get auth_enterEmail;

  /// Password field hint
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get auth_enterPassword;

  /// Invalid email validation message
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get auth_invalidEmail;

  /// Password too short validation message
  ///
  /// In en, this message translates to:
  /// **'Password too short'**
  String get auth_passwordTooShort;

  /// Offline login failed error message
  ///
  /// In en, this message translates to:
  /// **'Offline login failed.'**
  String get auth_offlineLoginFailed;

  /// No internet connection error message
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Trying offline login.'**
  String get auth_noInternetConnection;

  /// Login failed error message
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please check your credentials.'**
  String get auth_loginFailed;

  /// Registration successful message
  ///
  /// In en, this message translates to:
  /// **'Registration successful'**
  String get auth_registrationSuccessful;

  /// Registration failed error message
  ///
  /// In en, this message translates to:
  /// **'Registration failed.'**
  String get auth_registrationFailed;

  /// Re-type password field label
  ///
  /// In en, this message translates to:
  /// **'Re-type password'**
  String get auth_retypePassword;

  /// Welcome to KarSaz title
  ///
  /// In en, this message translates to:
  /// **'Welcome to KarSaz'**
  String get auth_welcomeToKarSaz;

  /// KarSaz description
  ///
  /// In en, this message translates to:
  /// **'KarSaz is a simple app for managing product sales, purchases and customer records-all in one place.'**
  String get auth_karSazDescription;

  /// Business Information title
  ///
  /// In en, this message translates to:
  /// **'Business Information'**
  String get auth_businessInformation;

  /// Register your Business subtitle
  ///
  /// In en, this message translates to:
  /// **'Register your Business'**
  String get auth_registerYourBusiness;

  /// Phone number field label
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get auth_phoneNumber;

  /// Create user account title
  ///
  /// In en, this message translates to:
  /// **'Create User Account'**
  String get auth_createAccount;

  /// Register the user who wants to log in to the system here.
  ///
  /// In en, this message translates to:
  /// **'Register the user who wants to log in to the system here.'**
  String get auth_registerUser;

  /// Phone number hint
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get auth_phoneHint;

  /// Country code label
  ///
  /// In en, this message translates to:
  /// **'93'**
  String get auth_countryCode;

  /// User name field label
  ///
  /// In en, this message translates to:
  /// **'User Name'**
  String get auth_userName;

  /// Balance sheet page title
  ///
  /// In en, this message translates to:
  /// **'Balance Sheet'**
  String get bal_balanceSheet;

  /// Summary by currency section header
  ///
  /// In en, this message translates to:
  /// **'Summary by currency'**
  String get bal_summaryByCurrency;

  /// Assets label
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get bal_assets;

  /// Liabilities label
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get bal_liabilities;

  /// Equity label
  ///
  /// In en, this message translates to:
  /// **'Equity'**
  String get bal_equity;

  /// Receivables label
  ///
  /// In en, this message translates to:
  /// **'Receivables'**
  String get bal_receivables;

  /// Payables label
  ///
  /// In en, this message translates to:
  /// **'Payables'**
  String get bal_payables;

  /// Cash balance label
  ///
  /// In en, this message translates to:
  /// **'Cash Balance'**
  String get bal_cashBalance;

  /// Refresh button
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get bal_refresh;

  /// Empty balance sheet message
  ///
  /// In en, this message translates to:
  /// **'No balance sheet data'**
  String get bal_noBalanceSheetData;

  /// Error loading balance sheet
  ///
  /// In en, this message translates to:
  /// **'Error loading balance sheet'**
  String get bal_errorLoadingBalanceSheet;

  /// Quick look at balance sheet
  ///
  /// In en, this message translates to:
  /// **'Quick look at balance sheet'**
  String get bal_quickLook;

  /// Three main balance sheet indicators for quick decision
  ///
  /// In en, this message translates to:
  /// **'Three main balance sheet indicators for quick decision'**
  String get bal_threeIndicators;

  /// Categories page title
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get cat_categories;

  /// Category name field label
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get cat_categoryName;

  /// Add button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get cat_add;

  /// Edit button
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get cat_edit;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get cat_save;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cat_cancel;

  /// Delete button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get cat_delete;

  /// Actions column header
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get cat_actions;

  /// Empty list message
  ///
  /// In en, this message translates to:
  /// **'No items found.'**
  String get cat_noItemsFound;

  /// Delete confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get cat_confirmDelete;

  /// Delete confirmation dialog message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this item?'**
  String get cat_confirmDeleteMessage;

  /// Validation error for required fields
  ///
  /// In en, this message translates to:
  /// **'is required.'**
  String get cat_validatorRequired;

  /// Validation error for numeric fields
  ///
  /// In en, this message translates to:
  /// **'Must be a number > 0'**
  String get cat_validatorMustBeNumber;

  /// Search bar placeholder
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get common_search;

  /// Refresh button
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get common_refresh;

  /// Retry button
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// Clear button
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get common_clear;

  /// Apply button
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get common_apply;

  /// Filter label
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get common_filter;

  /// Sort label
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get common_sort;

  /// Date field label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get common_date;

  /// From date label
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get common_from;

  /// To date label
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get common_to;

  /// Total label
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get common_total;

  /// Discount label
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get common_discount;

  /// Description label
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get common_description;

  /// Note label
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get common_note;

  /// Quantity label
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get common_quantity;

  /// Unit price label
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get common_unitPrice;

  /// Amount label
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get common_amount;

  /// Status label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get common_status;

  /// Active status
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get common_active;

  /// Inactive status
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get common_inactive;

  /// Unknown status
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get common_unknown;

  /// Update button
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get common_update;

  /// Remove button
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get common_remove;

  /// Currencies page title
  ///
  /// In en, this message translates to:
  /// **'Currencies'**
  String get curr_currencies;

  /// Currency code field label
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get curr_currencyCode;

  /// Currency name field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get curr_currencyName;

  /// Base currency label
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get curr_baseCurrency;

  /// Error when deleting base currency
  ///
  /// In en, this message translates to:
  /// **'Cannot delete base currency. Set another currency as base first.'**
  String get curr_baseCurrencyCannotDelete;

  /// Exchange rate page title
  ///
  /// In en, this message translates to:
  /// **'Currency Exchange'**
  String get curr_exchangeRate;

  /// Add exchange rate button
  ///
  /// In en, this message translates to:
  /// **'Add Exchange Rate'**
  String get curr_addExchangeRate;

  /// Edit exchange rate button
  ///
  /// In en, this message translates to:
  /// **'Edit Exchange Rate'**
  String get curr_editExchangeRate;

  /// From currency field label
  ///
  /// In en, this message translates to:
  /// **'From Currency'**
  String get curr_fromCurrency;

  /// To currency field label
  ///
  /// In en, this message translates to:
  /// **'To Currency'**
  String get curr_toCurrency;

  /// Rate field label
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get curr_rate;

  /// Currency label
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get curr_currency;

  /// All currencies option
  ///
  /// In en, this message translates to:
  /// **'All currencies'**
  String get curr_allCurrencies;

  /// Select currency hint
  ///
  /// In en, this message translates to:
  /// **'Select currency'**
  String get curr_selectCurrency;

  /// Customer name field label
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get cus_customerName;

  /// Customer type field label
  ///
  /// In en, this message translates to:
  /// **'Customer Type'**
  String get cus_customerType;

  /// Placeholder for customer type dropdown
  ///
  /// In en, this message translates to:
  /// **'Select type…'**
  String get cus_selectCustomerType;

  /// Employee name field label
  ///
  /// In en, this message translates to:
  /// **'Employee Name'**
  String get cus_employeeName;

  /// Generic name field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get cus_name;

  /// Customer type name field label
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get cus_customerTypeName;

  /// Customer details page title
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get cus_customerDetails;

  /// Employee details page title
  ///
  /// In en, this message translates to:
  /// **'Employee Details'**
  String get cus_employeeDetails;

  /// Target currency selector label
  ///
  /// In en, this message translates to:
  /// **'Select target currency'**
  String get cus_selectTargetCurrency;

  /// Option to show each currency separately
  ///
  /// In en, this message translates to:
  /// **'Show each currency separately'**
  String get cus_showEachCurrencySeparately;

  /// Base currency indicator
  ///
  /// In en, this message translates to:
  /// **'Base currency'**
  String get cus_baseCurrencyLabel;

  /// Error when exchange rate missing
  ///
  /// In en, this message translates to:
  /// **'Exchange rate not available'**
  String get cus_currencyExchangeRateMissing;

  /// Explanation for missing exchange rates
  ///
  /// In en, this message translates to:
  /// **'To convert to the selected currency, exchange rates for the following currencies are not recorded:'**
  String get cus_convertToSelectedCurrency;

  /// Instruction to register exchange rates
  ///
  /// In en, this message translates to:
  /// **'Please register the rates in the currency management section.'**
  String get cus_pleaseRegisterRates;

  /// Later button
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get cus_later;

  /// Navigate to exchange rate page
  ///
  /// In en, this message translates to:
  /// **'Go to Exchange Rates'**
  String get cus_goToExchangeRates;

  /// Balance summary label
  ///
  /// In en, this message translates to:
  /// **'Balance summary'**
  String get cus_balanceSummary;

  /// No balance recorded message
  ///
  /// In en, this message translates to:
  /// **'No balance recorded'**
  String get cus_noBalanceRecorded;

  /// Settled status label
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get cus_settled;

  /// Debtor label
  ///
  /// In en, this message translates to:
  /// **'Debtor'**
  String get cus_debtor;

  /// Creditor label
  ///
  /// In en, this message translates to:
  /// **'Creditor'**
  String get cus_creditor;

  /// Search transactions placeholder
  ///
  /// In en, this message translates to:
  /// **'Search transactions...'**
  String get cus_searchTransactions;

  /// All filter option
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get cus_all;

  /// Sale label
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get cus_sale;

  /// Purchase label
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get cus_purchase;

  /// Receive label
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get cus_receive;

  /// Payment label
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get cus_payment;

  /// All currencies based on label
  ///
  /// In en, this message translates to:
  /// **'All currencies based on'**
  String get cus_allCurrenciesBasedOn;

  /// Total received label
  ///
  /// In en, this message translates to:
  /// **'Total received'**
  String get cus_totalReceived;

  /// Total paid label
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get cus_totalPaid;

  /// Debt label
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get cus_debt;

  /// Claim label
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get cus_claim;

  /// Sale remaining label
  ///
  /// In en, this message translates to:
  /// **'Sale remaining'**
  String get cus_saleRemaining;

  /// Cash received label
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get cus_cashReceived;

  /// Purchase remaining label
  ///
  /// In en, this message translates to:
  /// **'Purchase remaining'**
  String get cus_purchaseRemaining;

  /// Show each currency separately label
  ///
  /// In en, this message translates to:
  /// **'Each currency separately'**
  String get cus_eachCurrencySeparately;

  /// No transactions yet message
  ///
  /// In en, this message translates to:
  /// **'No transactions recorded yet'**
  String get cus_noTransactionsYet;

  /// No employees found
  ///
  /// In en, this message translates to:
  /// **'No employees found'**
  String get cus_noEmployeesFound;

  /// No customers found
  ///
  /// In en, this message translates to:
  /// **'No customers found'**
  String get cus_noCustomersFound;

  /// Select a type placeholder
  ///
  /// In en, this message translates to:
  /// **'Select a type'**
  String get cus_selectAType;

  /// Customer type validation message
  ///
  /// In en, this message translates to:
  /// **'Please select a customer type'**
  String get cus_pleaseSelectCustomerType;

  /// Invoice items label
  ///
  /// In en, this message translates to:
  /// **'Invoice items'**
  String get cus_invoiceItems;

  /// Unknown product label
  ///
  /// In en, this message translates to:
  /// **'Unknown product'**
  String get cus_unknownProduct;

  /// No invoices found
  ///
  /// In en, this message translates to:
  /// **'No invoices found'**
  String get cus_noInvoicesFound;

  /// No transactions in category
  ///
  /// In en, this message translates to:
  /// **'No transactions in this category'**
  String get cus_noTransactionsInCategory;

  /// Partial status label
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get cus_partial;

  /// Unpaid status label
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get cus_unpaid;

  /// Receivable label
  ///
  /// In en, this message translates to:
  /// **'Receivable'**
  String get cus_receivable;

  /// Payable label
  ///
  /// In en, this message translates to:
  /// **'Payable'**
  String get cus_payable;

  /// Due amount label
  ///
  /// In en, this message translates to:
  /// **'Due amount'**
  String get cus_dueAmount;

  /// Paid amount label
  ///
  /// In en, this message translates to:
  /// **'Paid amount'**
  String get cus_paidAmount;

  /// Total amount label
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get cus_totalAmount;

  /// Invoice number label
  ///
  /// In en, this message translates to:
  /// **'Invoice number'**
  String get cus_invoiceNumber;

  /// Transaction type label
  ///
  /// In en, this message translates to:
  /// **'Transaction type'**
  String get cus_transactionType;

  /// Transactions label
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get cus_transactions;

  /// Remaining label
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get cus_remaining;

  /// Empty search results message
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get cus_noResultsFound;

  /// No results for search query
  ///
  /// In en, this message translates to:
  /// **'No results for'**
  String get cus_noResultsFor;

  /// Generic error loading data
  ///
  /// In en, this message translates to:
  /// **'Error loading data'**
  String get cus_errorLoadingData;

  /// Customer label
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get cus_customer;

  /// Filter by customer label
  ///
  /// In en, this message translates to:
  /// **'Filter by Customer'**
  String get cus_filterByCustomer;

  /// No description provided for @homeJournalReceivedTotal.
  ///
  /// In en, this message translates to:
  /// **'Total received'**
  String get homeJournalReceivedTotal;

  /// No description provided for @homeJournalPaidTotal.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get homeJournalPaidTotal;

  /// No description provided for @homeJournalExpenseTotal.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get homeJournalExpenseTotal;

  /// No description provided for @homeJournalAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeJournalAll;

  /// No description provided for @homeJournalReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get homeJournalReceived;

  /// No description provided for @homeJournalPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get homeJournalPaid;

  /// No description provided for @homeJournalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get homeJournalExpenses;

  /// No description provided for @homeJournalSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get homeJournalSalary;

  /// No description provided for @homeJournalDamage.
  ///
  /// In en, this message translates to:
  /// **'Compensation'**
  String get homeJournalDamage;

  /// No description provided for @homeJournalFreight.
  ///
  /// In en, this message translates to:
  /// **'Freight received'**
  String get homeJournalFreight;

  /// No description provided for @homeJournalInternal.
  ///
  /// In en, this message translates to:
  /// **'Transfers and remittances'**
  String get homeJournalInternal;

  /// No description provided for @homeJournalOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get homeJournalOther;

  /// No description provided for @homeJournalToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeJournalToday;

  /// No description provided for @homeJournalYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get homeJournalYesterday;

  /// No description provided for @homeJournalAllDates.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get homeJournalAllDates;

  /// No description provided for @homeJournalAllBranches.
  ///
  /// In en, this message translates to:
  /// **'All branches'**
  String get homeJournalAllBranches;

  /// No description provided for @homeJournalFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get homeJournalFilters;

  /// Home navigation label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get dash_home;

  /// Products navigation label
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get dash_products;

  /// Invoices navigation label
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get dash_invoices;

  /// Accounting navigation label
  ///
  /// In en, this message translates to:
  /// **'Accounting'**
  String get dash_accounting;

  /// Settings navigation label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get dash_settings;

  /// Units navigation label
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get dash_units;

  /// Users navigation label
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get dash_users;

  /// Reports navigation label
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get dash_reports;

  /// Upgrade system navigation label
  ///
  /// In en, this message translates to:
  /// **'Upgrade System'**
  String get dash_upgradeSystem;

  /// Profile navigation label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get dash_profile;

  /// Journal navigation label
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get dash_journal;

  /// Subscription plans page title
  ///
  /// In en, this message translates to:
  /// **'Subscription Plans'**
  String get sub_subscriptionPlans;

  /// Subtitle for subscription plans page
  ///
  /// In en, this message translates to:
  /// **'Choose the right plan for your business'**
  String get sub_chooseRightPlan;

  /// Description about plan flexibility
  ///
  /// In en, this message translates to:
  /// **'Upgrade or downgrade anytime'**
  String get sub_upgradeDowngrade;

  /// Monthly billing cycle label
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get sub_monthly;

  /// Annual billing cycle label
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get sub_annual;

  /// Save badge for annual billing
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get sub_save;

  /// Popular plan badge
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get sub_popular;

  /// Current plan badge
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get sub_current;

  /// Select plan button
  ///
  /// In en, this message translates to:
  /// **'Select Plan'**
  String get sub_selectPlan;

  /// Current plan button label
  ///
  /// In en, this message translates to:
  /// **'Current Plan'**
  String get sub_currentPlan;

  /// Custom pricing label for enterprise
  ///
  /// In en, this message translates to:
  /// **'Custom pricing'**
  String get sub_customPricing;

  /// Recommended for section label
  ///
  /// In en, this message translates to:
  /// **'Recommended for:'**
  String get sub_recommendedFor;

  /// Feature comparison table title
  ///
  /// In en, this message translates to:
  /// **'Feature Comparison'**
  String get sub_featureComparison;

  /// Feature column header in comparison table
  ///
  /// In en, this message translates to:
  /// **'Feature'**
  String get sub_feature;

  /// Compare plans button label
  ///
  /// In en, this message translates to:
  /// **'Compare all plans'**
  String get sub_comparePlans;

  /// Hide comparison button label
  ///
  /// In en, this message translates to:
  /// **'Hide comparison'**
  String get sub_hideComparison;

  /// Plan label in payment dialog
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get sub_plan;

  /// Billing label in payment dialog
  ///
  /// In en, this message translates to:
  /// **'Billing'**
  String get sub_billing;

  /// Price label in payment dialog
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get sub_price;

  /// Payment URL message in dialog
  ///
  /// In en, this message translates to:
  /// **'Payment URL would be opened here in production.'**
  String get sub_paymentUrlMessage;

  /// Close button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get sub_close;

  /// Enterprise contact dialog message
  ///
  /// In en, this message translates to:
  /// **'For Enterprise plans, please contact our sales team for custom pricing and implementation.'**
  String get sub_enterpriseContact;

  /// Free plan name
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get sub_planFree;

  /// Basic plan name
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get sub_planBasic;

  /// Pro plan name
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get sub_planPro;

  /// Business plan name
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get sub_planBusiness;

  /// Enterprise plan name
  ///
  /// In en, this message translates to:
  /// **'Enterprise'**
  String get sub_planEnterprise;

  /// Message when user tries to buy their current active plan
  ///
  /// In en, this message translates to:
  /// **'You already have an active subscription for this plan'**
  String get sub_alreadyActivePlan;

  /// Success message when payment is initiated
  ///
  /// In en, this message translates to:
  /// **'Payment initiated successfully'**
  String get sub_paymentInitiated;

  /// Payment failed message
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get sub_paymentFailed;

  /// Payment cancelled message
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled or failed'**
  String get sub_paymentCancelled;

  /// Confirmation dialog title when selecting a plan
  ///
  /// In en, this message translates to:
  /// **'Confirm Your Plan'**
  String get sub_confirmPlanTitle;

  /// First part of confirmation message
  ///
  /// In en, this message translates to:
  /// **'You have selected the'**
  String get sub_confirmPlanMessagePart1;

  /// Second part of confirmation message
  ///
  /// In en, this message translates to:
  /// **'plan at'**
  String get sub_confirmPlanMessagePart2;

  /// Third part of confirmation message
  ///
  /// In en, this message translates to:
  /// **'Would you like to proceed with the payment?'**
  String get sub_confirmPlanMessagePart3;

  /// No description provided for @app_settings_title.
  ///
  /// In en, this message translates to:
  /// **'Display Settings'**
  String get app_settings_title;

  /// No description provided for @app_settings_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading settings…'**
  String get app_settings_loading;

  /// No description provided for @app_settings_reset.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get app_settings_reset;

  /// No description provided for @app_settings_reset_success.
  ///
  /// In en, this message translates to:
  /// **'Settings restored to defaults'**
  String get app_settings_reset_success;

  /// No description provided for @app_settings_reset_dialog_title.
  ///
  /// In en, this message translates to:
  /// **'Reset all settings?'**
  String get app_settings_reset_dialog_title;

  /// No description provided for @app_settings_reset_dialog_message.
  ///
  /// In en, this message translates to:
  /// **'All display settings will return to their default values. This cannot be undone.'**
  String get app_settings_reset_dialog_message;

  /// No description provided for @app_settings_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get app_settings_cancel;

  /// No description provided for @app_settings_price_section.
  ///
  /// In en, this message translates to:
  /// **'Price Display'**
  String get app_settings_price_section;

  /// No description provided for @app_settings_show_price.
  ///
  /// In en, this message translates to:
  /// **'Show Price'**
  String get app_settings_show_price;

  /// No description provided for @app_settings_show_price_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Display the product price on cards'**
  String get app_settings_show_price_subtitle;

  /// No description provided for @app_settings_show_stock_multiply.
  ///
  /// In en, this message translates to:
  /// **'Show Stock × Purchase Price'**
  String get app_settings_show_stock_multiply;

  /// No description provided for @app_settings_show_stock_multiply_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Display calculated stock multiplied by purchase price'**
  String get app_settings_show_stock_multiply_subtitle;

  /// No description provided for @app_settings_drawer_section.
  ///
  /// In en, this message translates to:
  /// **'Drawer Settings'**
  String get app_settings_drawer_section;

  /// No description provided for @app_settings_logout_position.
  ///
  /// In en, this message translates to:
  /// **'Show Logout Button'**
  String get app_settings_logout_position;

  /// No description provided for @app_settings_logout_position_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Display logout button in drawer'**
  String get app_settings_logout_position_subtitle;

  /// No description provided for @app_settings_tab_products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get app_settings_tab_products;

  /// No description provided for @app_settings_tab_drawer.
  ///
  /// In en, this message translates to:
  /// **'Drawer'**
  String get app_settings_tab_drawer;

  /// No description provided for @no_internet_connection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network and try again.'**
  String get no_internet_connection;

  /// Proceed to payment button in confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Proceed to Payment'**
  String get sub_proceed;

  /// Processing text shown during payment session creation
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get sub_processing;

  /// Discount percentage label
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String sub_discountPercentage(String percent);

  /// Annual savings message with amount placeholder
  ///
  /// In en, this message translates to:
  /// **'Save \$amount per year'**
  String sub_savePerYear(String amount);

  /// Per month price suffix
  ///
  /// In en, this message translates to:
  /// **'/month'**
  String get sub_perMonth;

  /// Per year price suffix
  ///
  /// In en, this message translates to:
  /// **'/year'**
  String get sub_perYear;

  /// Feature: Customer Management
  ///
  /// In en, this message translates to:
  /// **'Customer Management'**
  String get sub_featureCustomerManagement;

  /// Feature: Supplier Management
  ///
  /// In en, this message translates to:
  /// **'Supplier Management'**
  String get sub_featureSupplierManagement;

  /// Feature: Product Management
  ///
  /// In en, this message translates to:
  /// **'Product Management'**
  String get sub_featureProductManagement;

  /// Feature: Inventory
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get sub_featureInventory;

  /// Feature: Sales
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sub_featureSales;

  /// Feature: Purchases
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get sub_featurePurchases;

  /// Feature: Payments
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get sub_featurePayments;

  /// Feature: Receives
  ///
  /// In en, this message translates to:
  /// **'Receives'**
  String get sub_featureReceives;

  /// Feature: Expenses
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get sub_featureExpenses;

  /// Feature: Customer Ledger
  ///
  /// In en, this message translates to:
  /// **'Customer Ledger'**
  String get sub_featureCustomerLedger;

  /// Feature: Supplier Ledger
  ///
  /// In en, this message translates to:
  /// **'Supplier Ledger'**
  String get sub_featureSupplierLedger;

  /// Feature: Debtors
  ///
  /// In en, this message translates to:
  /// **'Debtors'**
  String get sub_featureDebtors;

  /// Feature: Creditors
  ///
  /// In en, this message translates to:
  /// **'Creditors'**
  String get sub_featureCreditors;

  /// Feature: Multi-Currency
  ///
  /// In en, this message translates to:
  /// **'Multi-Currency'**
  String get sub_featureMultiCurrency;

  /// Feature: Barcode
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get sub_featureBarcode;

  /// Feature: Advanced Reports
  ///
  /// In en, this message translates to:
  /// **'Advanced Reports'**
  String get sub_featureAdvancedReports;

  /// Feature: Mobile Application
  ///
  /// In en, this message translates to:
  /// **'Mobile Application'**
  String get sub_featureMobileApplication;

  /// Feature: Synchronization
  ///
  /// In en, this message translates to:
  /// **'Synchronization'**
  String get sub_featureSynchronization;

  /// Feature: Multiple Users
  ///
  /// In en, this message translates to:
  /// **'Multiple Users'**
  String get sub_featureMultipleUsers;

  /// Feature: Roles & Permissions
  ///
  /// In en, this message translates to:
  /// **'Roles & Permissions'**
  String get sub_featureRolesPermissions;

  /// Feature: Multiple Branches
  ///
  /// In en, this message translates to:
  /// **'Multiple Branches'**
  String get sub_featureMultipleBranches;

  /// Feature: Automated Backup
  ///
  /// In en, this message translates to:
  /// **'Automated Backup'**
  String get sub_featureAutomatedBackup;

  /// Feature: API Integration
  ///
  /// In en, this message translates to:
  /// **'API Integration'**
  String get sub_featureApiIntegration;

  /// Feature: Custom Development
  ///
  /// In en, this message translates to:
  /// **'Custom Development'**
  String get sub_featureCustomDevelopment;

  /// Feature: Priority Support
  ///
  /// In en, this message translates to:
  /// **'Priority Support'**
  String get sub_featurePrioritySupport;

  /// Feature: Dedicated Support
  ///
  /// In en, this message translates to:
  /// **'Dedicated Support'**
  String get sub_featureDedicatedSupport;

  /// Feature value: Basic
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get sub_valueBasic;

  /// Feature value: Advanced
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get sub_valueAdvanced;

  /// Feature value: Custom
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get sub_valueCustom;

  /// Feature value: Limited
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get sub_valueLimited;

  /// Debtors list navigation label
  ///
  /// In en, this message translates to:
  /// **'Debtors List'**
  String get dash_debtorsList;

  /// Creditors list navigation label
  ///
  /// In en, this message translates to:
  /// **'Creditors List'**
  String get dash_creditorsList;

  /// Employee navigation label
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get dash_employee;

  /// Point of sale navigation label
  ///
  /// In en, this message translates to:
  /// **'Point of Sale'**
  String get dash_pointOfSale;

  /// Logout navigation label
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get dash_logout;

  /// Message shown when basic plan users try to access premium features
  ///
  /// In en, this message translates to:
  /// **'You are on the Basic plan and cannot use Sale and Purchase features. Upgrade your plan to access these features.'**
  String get dash_planRestrictionMessage;

  /// Expense label
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get exp_expense;

  /// Expenses label
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get exp_expenses;

  /// New expense button
  ///
  /// In en, this message translates to:
  /// **'New Expense'**
  String get exp_newExpense;

  /// Edit expense button
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get exp_editExpense;

  /// Delete expense button
  ///
  /// In en, this message translates to:
  /// **'Delete Expense'**
  String get exp_deleteExpense;

  /// Expense category label
  ///
  /// In en, this message translates to:
  /// **'Expense Category'**
  String get exp_expenseCategory;

  /// Select category hint
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get exp_selectCategory;

  /// Employee label
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get exp_employee;

  /// Select employee hint
  ///
  /// In en, this message translates to:
  /// **'Select employee'**
  String get exp_selectEmployee;

  /// Expense type: Food
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get exp_type_food;

  /// Expense type: Rent
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get exp_type_rent;

  /// Expense type: Salary
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get exp_type_salary;

  /// Expense type: Electricity
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get exp_type_electricity;

  /// Expense type: Internet
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get exp_type_internet;

  /// Expense type: Water
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get exp_type_water;

  /// Expense type: Other
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get exp_type_other;

  /// Filter label
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get flt_filter;

  /// Sort label
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get flt_sort;

  /// Apply button
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get flt_apply;

  /// Clear button
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get flt_clear;

  /// Date range label
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get flt_dateRange;

  /// Clear all filters button
  ///
  /// In en, this message translates to:
  /// **'Clear All Filters'**
  String get flt_clearAll;

  /// No active filters message
  ///
  /// In en, this message translates to:
  /// **'No active filters'**
  String get flt_noActiveFilters;

  /// Active filters count
  ///
  /// In en, this message translates to:
  /// **'Active filters'**
  String get flt_activeFiltersCount;

  /// General report page title
  ///
  /// In en, this message translates to:
  /// **'General Report'**
  String get gen_generalReport;

  /// Filter report button
  ///
  /// In en, this message translates to:
  /// **'Filter Report'**
  String get gen_filterReport;

  /// Apply filter button
  ///
  /// In en, this message translates to:
  /// **'Apply Filter'**
  String get gen_applyFilter;

  /// Clear filters button
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get gen_clearFilters;

  /// Profit/loss label
  ///
  /// In en, this message translates to:
  /// **'Profit/Loss'**
  String get gen_profitLoss;

  /// Net profit label
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get gen_netProfit;

  /// Total sales label
  ///
  /// In en, this message translates to:
  /// **'Total Sales'**
  String get gen_totalSales;

  /// Total purchases label
  ///
  /// In en, this message translates to:
  /// **'Total Purchases'**
  String get gen_totalPurchases;

  /// Total expenses label
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get gen_totalExpenses;

  /// Cash flow label
  ///
  /// In en, this message translates to:
  /// **'Cash Flow'**
  String get gen_cashFlow;

  /// Net cash flow label
  ///
  /// In en, this message translates to:
  /// **'Net Cash Flow'**
  String get gen_netCashFlow;

  /// Sales net label
  ///
  /// In en, this message translates to:
  /// **'Sales Net'**
  String get gen_salesNet;

  /// Purchases net label
  ///
  /// In en, this message translates to:
  /// **'Purchases Net'**
  String get gen_purchasesNet;

  /// Today date preset
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get gen_today;

  /// Yesterday date preset
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get gen_yesterday;

  /// This week date preset
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get gen_thisWeek;

  /// This month date preset
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get gen_thisMonth;

  /// Last month date preset
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get gen_lastMonth;

  /// Last 3 months date preset
  ///
  /// In en, this message translates to:
  /// **'Last 3 Months'**
  String get gen_last3Months;

  /// Last 6 months date preset
  ///
  /// In en, this message translates to:
  /// **'Last 6 Months'**
  String get gen_last6Months;

  /// This year date preset
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get gen_thisYear;

  /// Custom date option
  ///
  /// In en, this message translates to:
  /// **'Custom Date'**
  String get gen_customDate;

  /// Gross amount label
  ///
  /// In en, this message translates to:
  /// **'Gross Amount'**
  String get gen_grossAmount;

  /// Net amount label
  ///
  /// In en, this message translates to:
  /// **'Net Amount'**
  String get gen_netAmount;

  /// Settled amount label
  ///
  /// In en, this message translates to:
  /// **'Settled Amount'**
  String get gen_settledAmount;

  /// Invoice count label
  ///
  /// In en, this message translates to:
  /// **'Invoice Count'**
  String get gen_invoiceCount;

  /// Journal label
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get jour_journal;

  /// No journal entries found
  ///
  /// In en, this message translates to:
  /// **'No journal entries found.'**
  String get jour_noEntries;

  /// English language name
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get lang_english;

  /// Dari language name
  ///
  /// In en, this message translates to:
  /// **'Dari'**
  String get lang_dari;

  /// Pashto language name
  ///
  /// In en, this message translates to:
  /// **'Pashto'**
  String get lang_pashto;

  /// Sale tab label
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get nav_bottomSale;

  /// Receive tab label
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get nav_bottomReceive;

  /// Purchase tab label
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get nav_bottomPurchase;

  /// Expense tab label
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get nav_bottomExpense;

  /// Point of sale tab label
  ///
  /// In en, this message translates to:
  /// **'Point of Sale'**
  String get nav_bottomPos;

  /// Page not found title
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get not_pageNotFound;

  /// Page not found description
  ///
  /// In en, this message translates to:
  /// **'The page you are looking for does not exist.'**
  String get not_pageNotFoundDescription;

  /// Go to home button
  ///
  /// In en, this message translates to:
  /// **'Go to home page'**
  String get not_goHome;

  /// Payments label
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get pay_payments;

  /// New payment button
  ///
  /// In en, this message translates to:
  /// **'New Payment'**
  String get pay_newPayment;

  /// Edit payment button
  ///
  /// In en, this message translates to:
  /// **'Edit Payment'**
  String get pay_editPayment;

  /// Delete payment button
  ///
  /// In en, this message translates to:
  /// **'Delete Payment'**
  String get pay_deletePayment;

  /// Payment type: Current
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get pay_type_current;

  /// Payment type: Previous
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get pay_type_previous;

  /// Products label
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get pro_products;

  /// Product label
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get pro_product;

  /// Product name label
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get pro_productName;

  /// Product slug label
  ///
  /// In en, this message translates to:
  /// **'Product slug'**
  String get pro_productSlug;

  /// Barcode label
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get pro_barcode;

  /// Product type label
  ///
  /// In en, this message translates to:
  /// **'Product type'**
  String get pro_productType;

  /// Product status label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get pro_productStatus;

  /// Price label
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get pro_price;

  /// Cost label
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get pro_cost;

  /// Opening stock label
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get pro_openingStock;

  /// Low stock alert label
  ///
  /// In en, this message translates to:
  /// **'Low stock alert'**
  String get pro_lowStockAlert;

  /// Country label
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get pro_country;

  /// Expire date label
  ///
  /// In en, this message translates to:
  /// **'Expire date'**
  String get pro_expireDate;

  /// Asset product type
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get pro_asset;

  /// Purchased items label
  ///
  /// In en, this message translates to:
  /// **'Purchased Items'**
  String get pro_purchasedItems;

  /// Sold items label
  ///
  /// In en, this message translates to:
  /// **'Sold Items'**
  String get pro_soldItems;

  /// Low stock label
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get pro_lowStock;

  /// Select product placeholder
  ///
  /// In en, this message translates to:
  /// **'Select product'**
  String get pro_selectProduct;

  /// Add item button
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get pro_addItem;

  /// Edit item button
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get pro_editItem;

  /// Remove item button
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get pro_removeItem;

  /// Unit label
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get pro_unit;

  /// Unit name label
  ///
  /// In en, this message translates to:
  /// **'Unit name'**
  String get pro_unitName;

  /// Unknown product label
  ///
  /// In en, this message translates to:
  /// **'Unknown product'**
  String get pro_unknown;

  /// Stock label
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get pro_stock;

  /// Expired label
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get pro_expired;

  /// Expiring soon label
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get pro_expiredSoon;

  /// Normal label
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get pro_normal;

  /// Out of stock label
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get pro_outOfStock;

  /// Alert threshold label
  ///
  /// In en, this message translates to:
  /// **'Alert threshold'**
  String get pro_threshold;

  /// Summary label
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get pro_summary;

  /// History label
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get pro_history;

  /// Total revenue label
  ///
  /// In en, this message translates to:
  /// **'Total Revenue'**
  String get pro_totalRevenue;

  /// Total profit label
  ///
  /// In en, this message translates to:
  /// **'Total Profit'**
  String get pro_totalProfit;

  /// Transaction count label
  ///
  /// In en, this message translates to:
  /// **'Transaction Count'**
  String get pro_transactionCount;

  /// Last sold label
  ///
  /// In en, this message translates to:
  /// **'Last Sold'**
  String get pro_lastSold;

  /// Profile label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get prof_profile;

  /// Company name field label
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get prof_companyName;

  /// Owner name field label
  ///
  /// In en, this message translates to:
  /// **'Owner Name'**
  String get prof_ownerName;

  /// Phone number field label
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get prof_phoneNumber;

  /// Address field label
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get prof_address;

  /// Language field label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get prof_language;

  /// Direction field label
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get prof_direction;

  /// Date type field label
  ///
  /// In en, this message translates to:
  /// **'Date Type'**
  String get prof_dateType;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get prof_save;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get prof_cancel;

  /// Profile updated message
  ///
  /// In en, this message translates to:
  /// **'Updated successfully'**
  String get prof_updatedSuccessfully;

  /// Invalid phone number message
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get prof_invalidPhone;

  /// Purchase label
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get pur_purchase;

  /// Purchases label
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get pur_purchases;

  /// Purchase invoices label
  ///
  /// In en, this message translates to:
  /// **'Purchase Invoices'**
  String get pur_purchaseInvoices;

  /// New purchase invoice button
  ///
  /// In en, this message translates to:
  /// **'New Purchase Invoice'**
  String get pur_newPurchaseInvoice;

  /// Edit purchase invoice button
  ///
  /// In en, this message translates to:
  /// **'Edit Purchase Invoice'**
  String get pur_editPurchaseInvoice;

  /// Delete purchase invoice button
  ///
  /// In en, this message translates to:
  /// **'Delete Purchase Invoice'**
  String get pur_deletePurchaseInvoice;

  /// Receive label
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get rec_receive;

  /// Received label
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get rec_received;

  /// New receive button
  ///
  /// In en, this message translates to:
  /// **'New Receive'**
  String get rec_newReceive;

  /// Edit receive button
  ///
  /// In en, this message translates to:
  /// **'Edit Receive'**
  String get rec_editReceive;

  /// Delete receive button
  ///
  /// In en, this message translates to:
  /// **'Delete Receive'**
  String get rec_deleteReceive;

  /// Received amount label
  ///
  /// In en, this message translates to:
  /// **'Received Amount'**
  String get rec_receivedAmount;

  /// Sale label
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get sale_sale;

  /// Sales label
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sale_sales;

  /// Sales invoices label
  ///
  /// In en, this message translates to:
  /// **'Sales invoices label'**
  String get sale_salesInvoices;

  /// New sale invoice button
  ///
  /// In en, this message translates to:
  /// **'New sale invoice button'**
  String get sale_newSaleInvoice;

  /// Edit sale invoice button
  ///
  /// In en, this message translates to:
  /// **'Edit sale invoice button'**
  String get sale_editSaleInvoice;

  /// Delete sale invoice button
  ///
  /// In en, this message translates to:
  /// **'Delete sale invoice button'**
  String get sale_deleteSaleInvoice;

  /// Unit label
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit_unit;

  /// Unit name label
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit_unitName;

  /// Units label
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get unit_units;

  /// User label
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user_user;

  /// Users label
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get user_users;

  /// Username label
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get user_userName;

  /// Name label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get user_name;

  /// Email label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get user_email;

  /// Password label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get user_password;

  /// Role label
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get user_role;

  /// Status label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get user_status;

  /// Admin role
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get user_admin;

  /// Manager role
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get user_manager;

  /// Cashier role
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get user_cashier;

  /// Accountant role
  ///
  /// In en, this message translates to:
  /// **'Accountant'**
  String get user_accountant;

  /// Active status
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get user_active;

  /// Inactive status
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get user_inactive;

  /// Suspended status
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get user_suspended;

  /// Edit user button
  ///
  /// In en, this message translates to:
  /// **'Edit User'**
  String get user_edit;

  /// Delete user button
  ///
  /// In en, this message translates to:
  /// **'Delete User'**
  String get user_delete;

  /// Add user button
  ///
  /// In en, this message translates to:
  /// **'Add User'**
  String get user_add;

  /// No users found
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get user_noUsers;

  /// Creation date label
  ///
  /// In en, this message translates to:
  /// **'Creation Date'**
  String get user_createdAt;

  /// Sync status label
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get user_syncStatus;

  /// Pending sync status
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get user_pending;

  /// Synced status
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get user_synced;

  /// Conflict status
  ///
  /// In en, this message translates to:
  /// **'Conflict'**
  String get user_conflict;

  /// User details label
  ///
  /// In en, this message translates to:
  /// **'User Details'**
  String get user_details;

  /// Required field validation message
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get val_required;

  /// Invalid email validation message
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get val_invalidEmail;

  /// Password too short validation message
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get val_passwordTooShort;

  /// Passwords do not match validation message
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get val_passwordsDoNotMatch;

  /// Invalid phone number validation message
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get val_invalidPhone;

  /// Must be a number validation message
  ///
  /// In en, this message translates to:
  /// **'This field must be a number.'**
  String get val_mustBeNumber;

  /// Minimum length validation message
  ///
  /// In en, this message translates to:
  /// **'Must be at least {min} characters.'**
  String val_minLength(int min);

  /// Maximum length validation message
  ///
  /// In en, this message translates to:
  /// **'Must be at most {max} characters.'**
  String val_maxLength(int max);

  /// Generic label for 'items' (plural) used in counts.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get common_items;

  /// Message shown when a list is empty.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get common_noItemsFound;

  /// Placeholder text in search fields.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone…'**
  String get common_searchHint;

  /// Indicates that data is being loaded.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get common_loading;

  /// Generic label for an invoice document.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get common_invoice;

  /// Header for total debt amount in balance reports.
  ///
  /// In en, this message translates to:
  /// **'Total Debt'**
  String get bal_totalDebt;

  /// Label for customer count metric.
  ///
  /// In en, this message translates to:
  /// **'Number of Customers'**
  String get bal_customerCount;

  /// Label for the highest individual debt amount.
  ///
  /// In en, this message translates to:
  /// **'Highest Debt'**
  String get bal_highestDebt;

  /// Heading for a breakdown of balances per currency.
  ///
  /// In en, this message translates to:
  /// **'Balance summary by currency'**
  String get bal_balanceSummaryByCurrency;

  /// Short label for the highest value in a summary.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get bal_highest;

  /// Heading for total amounts grouped by currency.
  ///
  /// In en, this message translates to:
  /// **'Total by currency'**
  String get bal_totalByCurrency;

  /// Empty state message for creditors list.
  ///
  /// In en, this message translates to:
  /// **'No creditors found'**
  String get common_noCreditorsFound;

  /// Subtitle explaining the creditors list.
  ///
  /// In en, this message translates to:
  /// **'Customers with outstanding payables are shown here.'**
  String get creditors_emptySub;

  /// Empty state message for debtors list.
  ///
  /// In en, this message translates to:
  /// **'No debtors found'**
  String get common_noDebtorsFound;

  /// Subtitle explaining the debtors list.
  ///
  /// In en, this message translates to:
  /// **'Customers who owe money are shown here.'**
  String get debtors_emptySub;

  /// Placeholder for invoice search field in customer detail sheet.
  ///
  /// In en, this message translates to:
  /// **'Search invoices…'**
  String get cus_searchInvoices;

  /// General message when form validation fails.
  ///
  /// In en, this message translates to:
  /// **'Please fill all required fields.'**
  String get common_fillRequiredFields;

  /// Validation error for date selection.
  ///
  /// In en, this message translates to:
  /// **'Please select a date.'**
  String get exp_dateRequired;

  /// Delete confirmation dialog with invoice number placeholder.
  ///
  /// In en, this message translates to:
  /// **'Delete expense #{invoice}?'**
  String exp_deleteConfirmation(int invoice);

  /// Dropdown hint for employee filter.
  ///
  /// In en, this message translates to:
  /// **'Filter by Employee'**
  String get exp_filterByEmployee;

  /// Dropdown hint for currency filter.
  ///
  /// In en, this message translates to:
  /// **'Filter by Currency'**
  String get exp_filterByCurrency;

  /// Label for currency dropdown in journal summary card.
  ///
  /// In en, this message translates to:
  /// **'Currency:'**
  String get jour_currencyLabel;

  /// Option to show all currencies.
  ///
  /// In en, this message translates to:
  /// **'All currencies'**
  String get jour_allCurrencies;

  /// Summary tile label for total invoices.
  ///
  /// In en, this message translates to:
  /// **'Total Invoices'**
  String get jour_totalInvoices;

  /// Summary tile for number of items.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get jour_count;

  /// Empty state title for receive tab.
  ///
  /// In en, this message translates to:
  /// **'No receive transactions'**
  String get jour_emptyReceive;

  /// Empty state subtitle for receive tab.
  ///
  /// In en, this message translates to:
  /// **'Receive transactions will appear here.'**
  String get jour_emptyReceiveSub;

  /// Empty state title for payment tab.
  ///
  /// In en, this message translates to:
  /// **'No payment transactions'**
  String get jour_emptyPayment;

  /// Empty state subtitle for payment tab.
  ///
  /// In en, this message translates to:
  /// **'Payment transactions will appear here.'**
  String get jour_emptyPaymentSub;

  /// Empty state title for sales tab.
  ///
  /// In en, this message translates to:
  /// **'No sales'**
  String get jour_emptySale;

  /// Empty state subtitle for sales tab.
  ///
  /// In en, this message translates to:
  /// **'Sale transactions will appear here.'**
  String get jour_emptySaleSub;

  /// Empty state title for purchase tab.
  ///
  /// In en, this message translates to:
  /// **'No purchases'**
  String get jour_emptyPurchase;

  /// Empty state subtitle for purchase tab.
  ///
  /// In en, this message translates to:
  /// **'Purchase transactions will appear here.'**
  String get jour_emptyPurchaseSub;

  /// Empty state title for expense tab.
  ///
  /// In en, this message translates to:
  /// **'No expenses'**
  String get jour_emptyExpense;

  /// Empty state subtitle for expense tab.
  ///
  /// In en, this message translates to:
  /// **'Expense transactions will appear here.'**
  String get jour_emptyExpenseSub;

  /// Default empty state title.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get jour_emptyDefault;

  /// Default empty state subtitle.
  ///
  /// In en, this message translates to:
  /// **'All activity will appear here.'**
  String get jour_emptyDefaultSub;

  /// Hint for currency filter dropdown.
  ///
  /// In en, this message translates to:
  /// **'Filter by Currency'**
  String get jour_filterByCurrency;

  /// Title for unit selection dialog
  ///
  /// In en, this message translates to:
  /// **'Select Unit'**
  String get unit_selectUnitTitle;

  /// Title for unit change confirmation
  ///
  /// In en, this message translates to:
  /// **'Change Product Unit'**
  String get unit_changeUnitTitle;

  /// Unit change confirmation text
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to change the product unit from'**
  String get unit_changeUnitConfirmation;

  /// Title for price change confirmation
  ///
  /// In en, this message translates to:
  /// **'Change Unit Price'**
  String get inv_changeUnitPriceTitle;

  /// Price change confirmation text
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to change the unit price?'**
  String get inv_changeUnitPriceConfirmation;

  /// Affirmative button
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get common_yes;

  /// Negative button
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get common_no;

  /// Option for no selection
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get common_none;

  /// Indicates optional field
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get common_optional;

  /// Delete dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Invoice'**
  String get jour_deleteInvoice;

  /// Delete confirmation message with invoice number placeholder
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete invoice #{invoice}? This action cannot be undone.'**
  String jour_deleteConfirmation(int invoice);

  /// Form title for editing
  ///
  /// In en, this message translates to:
  /// **'Edit Journal Entry'**
  String get jour_editJournalEntry;

  /// Form title for creating
  ///
  /// In en, this message translates to:
  /// **'New Journal Entry'**
  String get jour_newJournalEntry;

  /// Dropdown label
  ///
  /// In en, this message translates to:
  /// **'Invoice Type'**
  String get jour_invoiceType;

  /// Dropdown label
  ///
  /// In en, this message translates to:
  /// **'Transaction Type'**
  String get jour_transactionType;

  /// Dropdown label
  ///
  /// In en, this message translates to:
  /// **'Receiver Type'**
  String get jour_receiverType;

  /// Input field label
  ///
  /// In en, this message translates to:
  /// **'Previous Balance'**
  String get jour_previousBalance;

  /// Profit label
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get pro_profit;

  /// Cross-currency notice with placeholders
  ///
  /// In en, this message translates to:
  /// **'Product pricing: {productCurr} | Invoice: {invoiceCurr}'**
  String pro_currencyNotice(String productCurr, String invoiceCurr);

  /// Label showing invoice currency (non‑base)
  ///
  /// In en, this message translates to:
  /// **'Currency of this invoice: {currCode}'**
  String jour_currencyOfInvoice(String currCode);

  /// Label showing invoice currency when it's the base
  ///
  /// In en, this message translates to:
  /// **'Currency of this invoice: {currCode} (Base currency)'**
  String jour_currencyOfInvoiceBase(String currCode);

  /// Loading text for product list
  ///
  /// In en, this message translates to:
  /// **'Loading products...'**
  String get jour_loadingProducts;

  /// Heading for product list
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get jour_products;

  /// Empty state for product list
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get jour_noProductsFound;

  /// Section heading for action buttons
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get jour_quickActions;

  /// From date label
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get gen_from;

  /// To date label
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get gen_to;

  /// Title for period report section
  ///
  /// In en, this message translates to:
  /// **'Period Report'**
  String get gen_periodReport;

  /// Period label
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get gen_period;

  /// Subtitle indicating currency breakdown
  ///
  /// In en, this message translates to:
  /// **'Separate report for each currency'**
  String get gen_separateCurrencyReport;

  /// Label for net cash balance
  ///
  /// In en, this message translates to:
  /// **'Net Cash'**
  String get gen_netCash;

  /// Label for receivables
  ///
  /// In en, this message translates to:
  /// **'Receivables'**
  String get gen_receivables;

  /// Label for current inventory value
  ///
  /// In en, this message translates to:
  /// **'Current Inventory'**
  String get gen_currentInventory;

  /// Label for fixed assets
  ///
  /// In en, this message translates to:
  /// **'Fixed Assets'**
  String get gen_fixedAssets;

  /// Label for total assets
  ///
  /// In en, this message translates to:
  /// **'Total Assets'**
  String get gen_totalAssets;

  /// Label for claims from people
  ///
  /// In en, this message translates to:
  /// **'Claims from People'**
  String get gen_claimsFromPeople;

  /// Label for total liabilities
  ///
  /// In en, this message translates to:
  /// **'Total Liabilities'**
  String get gen_totalLiabilities;

  /// Label for remaining balance
  ///
  /// In en, this message translates to:
  /// **'Remaining after deducting liabilities'**
  String get gen_remainingAfterLiabilities;

  /// Filter section title for time period
  ///
  /// In en, this message translates to:
  /// **'Time Period'**
  String get gen_timePeriod;

  /// Label for custom date option
  ///
  /// In en, this message translates to:
  /// **'Or Custom Date'**
  String get gen_orCustomDate;

  /// Filter section title for currency type
  ///
  /// In en, this message translates to:
  /// **'Currency Type'**
  String get gen_currencyType;

  /// Label for net profit banner
  ///
  /// In en, this message translates to:
  /// **'Net Profit for Period'**
  String get gen_netProfitPeriod;

  /// Label for net loss banner
  ///
  /// In en, this message translates to:
  /// **'Net Loss for Period'**
  String get gen_netLossPeriod;

  /// KPI label for receivable balance
  ///
  /// In en, this message translates to:
  /// **'Receivable Balance'**
  String get gen_receivableBalance;

  /// KPI label for payable balance
  ///
  /// In en, this message translates to:
  /// **'Payable Balance'**
  String get gen_payableBalance;

  /// Empty state message when no data matches filters
  ///
  /// In en, this message translates to:
  /// **'No data found for the selected period and currency.'**
  String get gen_noDataForSelection;

  /// Hint for customer dropdown in payment form
  ///
  /// In en, this message translates to:
  /// **'Select Customer'**
  String get pay_selectCustomer;

  /// Label when customer is locked/selected in payment form
  ///
  /// In en, this message translates to:
  /// **'Customer (selected)'**
  String get pay_customerSelected;

  /// Delete confirmation message with invoice number placeholder
  ///
  /// In en, this message translates to:
  /// **'Delete payment #{invoice}?'**
  String pay_deleteConfirmation(int invoice);

  /// Hint for customer filter in payment list
  ///
  /// In en, this message translates to:
  /// **'Filter by Customer'**
  String get pay_filterByCustomer;

  /// Filter option label
  ///
  /// In en, this message translates to:
  /// **'All Products'**
  String get pro_allProducts;

  /// Expiry label for today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get pro_today;

  /// Days remaining with placeholder
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String pro_daysRemaining(int days);

  /// Results count
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String pro_itemsCount(int count);

  /// Empty state for all products
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get pro_noProductsFound;

  /// Empty state for expired
  ///
  /// In en, this message translates to:
  /// **'No expired products'**
  String get pro_noExpiredProducts;

  /// Empty state for expiring soon
  ///
  /// In en, this message translates to:
  /// **'No products expiring soon'**
  String get pro_noExpiringSoonProducts;

  /// Empty state for low stock
  ///
  /// In en, this message translates to:
  /// **'All stock levels are healthy'**
  String get pro_allStockHealthy;

  /// History sheet title
  ///
  /// In en, this message translates to:
  /// **'Stock Summary'**
  String get pro_stockSummary;

  /// Summary row label
  ///
  /// In en, this message translates to:
  /// **'Net Change'**
  String get pro_netChange;

  /// Stock label
  ///
  /// In en, this message translates to:
  /// **'Current Stock'**
  String get pro_currentStock;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get pro_productDetails;

  /// Fallback when no category
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get pro_noCategory;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Failed to load history'**
  String get pro_loadingHistoryFailed;

  /// Info note
  ///
  /// In en, this message translates to:
  /// **'Stock = Opening Stock + Purchases − Sales.'**
  String get pro_stockFormulaNote;

  /// Status label
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get pro_statusActive;

  /// Status label
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get pro_statusInactive;

  /// Status label
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get pro_statusExpired;

  /// Title for add form
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get pro_addProduct;

  /// Title for edit form
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get pro_editProduct;

  /// Section header
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get pro_basicInformation;

  /// Section header
  ///
  /// In en, this message translates to:
  /// **'Pricing & Stock'**
  String get pro_pricingStock;

  /// Section header
  ///
  /// In en, this message translates to:
  /// **'Additional Information'**
  String get pro_additionalInformation;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Product Slug'**
  String get pro_slug;

  /// Detail label
  ///
  /// In en, this message translates to:
  /// **'Sale Price'**
  String get pro_salePrice;

  /// Detail label
  ///
  /// In en, this message translates to:
  /// **'Purchase Price (Cost)'**
  String get pro_purchasePrice;

  /// Card label
  ///
  /// In en, this message translates to:
  /// **'Price:'**
  String get pro_priceLabel;

  /// Card label
  ///
  /// In en, this message translates to:
  /// **'Expiry:'**
  String get pro_expireDateLabel;

  /// Detail label
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get pro_createdAt;

  /// Detail label
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get pro_updatedAt;

  /// AppBar title
  ///
  /// In en, this message translates to:
  /// **'Purchased Items'**
  String get pur_purchasedItems;

  /// Tab label
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get pur_summaryTab;

  /// Tab label
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get pur_historyTab;

  /// Currency dropdown label
  ///
  /// In en, this message translates to:
  /// **'Currency:'**
  String get pur_currencyLabel;

  /// Search bar hint
  ///
  /// In en, this message translates to:
  /// **'Search product or invoice number…'**
  String get pur_searchHint;

  /// Hint when no currency selected
  ///
  /// In en, this message translates to:
  /// **'Select a currency to view totals'**
  String get pur_selectCurrencyHint;

  /// KPI label
  ///
  /// In en, this message translates to:
  /// **'Total Spend'**
  String get pur_totalSpend;

  /// KPI label
  ///
  /// In en, this message translates to:
  /// **'Inventory Value'**
  String get pur_inventoryValue;

  /// Short badge label
  ///
  /// In en, this message translates to:
  /// **'Spend'**
  String get pur_totalSpendShort;

  /// Short badge label
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get pur_inventoryValueShort;

  /// Sort label
  ///
  /// In en, this message translates to:
  /// **'Sort by:'**
  String get pur_sortBy;

  /// Sort field
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get pur_sortName;

  /// Sort field
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get pur_sortQty;

  /// Sort field
  ///
  /// In en, this message translates to:
  /// **'Spend'**
  String get pur_sortSpend;

  /// Tiny pill with placeholder
  ///
  /// In en, this message translates to:
  /// **'{count} purchases'**
  String pur_transactionCount(int count);

  /// Short stat label
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get pur_transactionsShort;

  /// Stat label
  ///
  /// In en, this message translates to:
  /// **'Total Purchased'**
  String get pur_totalPurchased;

  /// Empty state
  ///
  /// In en, this message translates to:
  /// **'No products have been purchased yet'**
  String get pur_noPurchasesYet;

  /// Empty state
  ///
  /// In en, this message translates to:
  /// **'No purchase history found'**
  String get pur_noPurchaseHistory;

  /// Empty state
  ///
  /// In en, this message translates to:
  /// **'No purchase history for this product'**
  String get pur_noHistoryForProduct;

  /// Invoice label with placeholder
  ///
  /// In en, this message translates to:
  /// **'Invoice {id}'**
  String pur_invoiceLabel(int id);

  /// Sheet header
  ///
  /// In en, this message translates to:
  /// **'Purchase History'**
  String get pur_purchaseHistory;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get pur_loadingFailed;

  /// AppBar title
  ///
  /// In en, this message translates to:
  /// **'Sold Items'**
  String get sale_soldItems;

  /// Tab label
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get sale_summaryTab;

  /// Tab label
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get sale_historyTab;

  /// Currency dropdown label
  ///
  /// In en, this message translates to:
  /// **'Currency:'**
  String get sale_currencyLabel;

  /// Search bar hint
  ///
  /// In en, this message translates to:
  /// **'Search product or invoice number…'**
  String get sale_searchHint;

  /// Hint when no currency selected
  ///
  /// In en, this message translates to:
  /// **'Select a currency to view totals'**
  String get sale_selectCurrencyHint;

  /// KPI label
  ///
  /// In en, this message translates to:
  /// **'Total Revenue'**
  String get sale_totalRevenue;

  /// KPI label
  ///
  /// In en, this message translates to:
  /// **'Total Profit'**
  String get sale_totalProfit;

  /// Short badge label
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get sale_revenueShort;

  /// Short badge label
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get sale_profitShort;

  /// Sort label
  ///
  /// In en, this message translates to:
  /// **'Sort by:'**
  String get sale_sortBy;

  /// Sort field
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sale_sortName;

  /// Sort field
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get sale_sortQty;

  /// Sort field
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get sale_sortRevenue;

  /// Sort field
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get sale_sortProfit;

  /// Tiny pill with placeholder
  ///
  /// In en, this message translates to:
  /// **'{count} sales'**
  String sale_transactionCount(int count);

  /// Short stat label
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get sale_transactionsShort;

  /// Stat label
  ///
  /// In en, this message translates to:
  /// **'Total Sold'**
  String get sale_totalSold;

  /// Empty state
  ///
  /// In en, this message translates to:
  /// **'No products have been sold yet'**
  String get sale_noSalesYet;

  /// Empty state
  ///
  /// In en, this message translates to:
  /// **'No sale history found'**
  String get sale_noSaleHistory;

  /// Empty state
  ///
  /// In en, this message translates to:
  /// **'No sale history for this product'**
  String get sale_noHistoryForProduct;

  /// Invoice label with placeholder
  ///
  /// In en, this message translates to:
  /// **'Invoice {id}'**
  String sale_invoiceLabel(int id);

  /// Sheet header
  ///
  /// In en, this message translates to:
  /// **'Sales History'**
  String get sale_salesHistory;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get sale_loadingFailed;

  /// Message shown when tenant data is missing
  ///
  /// In en, this message translates to:
  /// **'Tenant not found'**
  String get prof_tenantNotFound;

  /// Hint for customer dropdown
  ///
  /// In en, this message translates to:
  /// **'Select Customer'**
  String get pur_selectCustomer;

  /// Hint for currency dropdown
  ///
  /// In en, this message translates to:
  /// **'Select Currency'**
  String get pur_selectCurrency;

  /// Validation error for quantity
  ///
  /// In en, this message translates to:
  /// **'Item quantity must be greater than zero.'**
  String get pur_quantityRequired;

  /// Dialog title for deleting item
  ///
  /// In en, this message translates to:
  /// **'Delete Item?'**
  String get pur_deleteItemTitle;

  /// Dialog content with product name placeholder
  ///
  /// In en, this message translates to:
  /// **'\"{productName}\" will be removed from the invoice.'**
  String pur_deleteItemContent(String productName);

  /// Empty state message
  ///
  /// In en, this message translates to:
  /// **'No items added yet'**
  String get pur_noItemsAdded;

  /// Toast message for creation
  ///
  /// In en, this message translates to:
  /// **'Added successfully'**
  String get pur_addedSuccessfully;

  /// Toast message for update
  ///
  /// In en, this message translates to:
  /// **'Updated successfully'**
  String get pur_updatedSuccessfully;

  /// AppBar title for editing
  ///
  /// In en, this message translates to:
  /// **'Edit Purchase Item'**
  String get pur_editPurchaseItem;

  /// Snackbar message when product is not selected
  ///
  /// In en, this message translates to:
  /// **'Please select a product.'**
  String get pur_selectProductRequired;

  /// Validator message for product dropdown
  ///
  /// In en, this message translates to:
  /// **'Product selection is required'**
  String get pur_productRequired;

  /// Validator message for quantity
  ///
  /// In en, this message translates to:
  /// **'Invalid quantity'**
  String get pur_invalidQuantity;

  /// Placeholder label for cost field
  ///
  /// In en, this message translates to:
  /// **'Unit Cost'**
  String get pur_unitCost;

  /// Label for line total
  ///
  /// In en, this message translates to:
  /// **'Line Total'**
  String get pur_lineTotal;

  /// Button text for editing
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get pur_saveChanges;

  /// Delete confirmation dialog content
  ///
  /// In en, this message translates to:
  /// **'This item will be removed from the invoice. Are you sure?'**
  String get pur_deleteItemConfirmation;

  /// Hint for customer filter in bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Filter by Customer'**
  String get pur_filterByCustomer;

  /// Hint for customer dropdown in received form
  ///
  /// In en, this message translates to:
  /// **'Select Customer'**
  String get rec_selectCustomer;

  /// Label when customer is locked/selected
  ///
  /// In en, this message translates to:
  /// **'Customer (selected)'**
  String get rec_customerSelected;

  /// Validation error for amount
  ///
  /// In en, this message translates to:
  /// **'Amount must be greater than zero'**
  String get rec_amountRequired;

  /// Button text for creation
  ///
  /// In en, this message translates to:
  /// **'Save Received'**
  String get rec_saveReceived;

  /// Hint for customer filter in list
  ///
  /// In en, this message translates to:
  /// **'Filter by Customer'**
  String get rec_filterByCustomer;

  /// Hint for currency filter in list
  ///
  /// In en, this message translates to:
  /// **'Filter by Currency'**
  String get rec_filterByCurrency;

  /// Delete confirmation with invoice placeholder
  ///
  /// In en, this message translates to:
  /// **'Delete received #{invoice}?'**
  String rec_deleteConfirmation(int invoice);

  /// Display label for 'user' role
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user_role_user;

  /// Hint for password field when editing
  ///
  /// In en, this message translates to:
  /// **'New password (optional)'**
  String get user_newPasswordOptional;

  /// Error when creating a user without password
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get user_passwordRequired;

  /// Toast message for user operations
  ///
  /// In en, this message translates to:
  /// **'Operation successful'**
  String get user_operationSuccess;

  /// Toast message for unit operations
  ///
  /// In en, this message translates to:
  /// **'Operation successful'**
  String get unit_operationSuccess;

  /// Snackbar when no product chosen
  ///
  /// In en, this message translates to:
  /// **'Please select a product.'**
  String get inv_selectProductRequired;

  /// Snackbar for invalid quantity
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than zero.'**
  String get inv_quantityRequired;

  /// Delete dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Item?'**
  String get inv_deleteItemTitle;

  /// Delete dialog content
  ///
  /// In en, this message translates to:
  /// **'This item will be removed from the invoice. Are you sure?'**
  String get inv_deleteItemContent;

  /// AppBar title for editing
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get inv_editItem;

  /// Validator message
  ///
  /// In en, this message translates to:
  /// **'Product selection is required'**
  String get inv_productRequired;

  /// Validator message
  ///
  /// In en, this message translates to:
  /// **'Invalid quantity'**
  String get inv_invalidQuantity;

  /// Label for line total display
  ///
  /// In en, this message translates to:
  /// **'Line Total'**
  String get inv_lineTotalLabel;

  /// Button text for editing
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get inv_saveChanges;

  /// Price-change dialog title
  ///
  /// In en, this message translates to:
  /// **'Update Product Price?'**
  String get inv_updateProductPriceTitle;

  /// Price-change dialog notice
  ///
  /// In en, this message translates to:
  /// **'The unit price for this item has changed.'**
  String get inv_priceChangedNotice;

  /// Label for old price
  ///
  /// In en, this message translates to:
  /// **'Old'**
  String get inv_oldPriceLabel;

  /// Label for new price
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get inv_newPriceLabel;

  /// Question in dialog
  ///
  /// In en, this message translates to:
  /// **'Should the product\'s base price also be updated?'**
  String get inv_updateBasePriceQuestion;

  /// Affirmative button
  ///
  /// In en, this message translates to:
  /// **'Yes, update'**
  String get inv_yesUpdate;

  /// Toast message for creation
  ///
  /// In en, this message translates to:
  /// **'Added successfully'**
  String get sale_addedSuccessfully;

  /// Toast message for update
  ///
  /// In en, this message translates to:
  /// **'Updated successfully'**
  String get sale_updatedSuccessfully;

  /// Delete confirmation with product name placeholder
  ///
  /// In en, this message translates to:
  /// **'\"{productName}\" will be removed from the invoice.'**
  String sale_deleteItemContent(String productName);

  /// Label for employees list
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get common_employees;

  /// Label for customers list
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get common_customers;

  /// Navigation label for Customers section
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get dash_customers;

  /// Label for theme selection or theme setting
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get common_theme;

  /// Date picker placeholder
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get flt_selectDate;

  /// Dialog title when sync is in progress
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get sync_inProgress;

  /// Dialog title when sync succeeds
  ///
  /// In en, this message translates to:
  /// **'Sync Successful'**
  String get sync_success;

  /// Dialog title when sync fails
  ///
  /// In en, this message translates to:
  /// **'Sync Failed'**
  String get sync_failure;

  /// Dialog title for default state
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get sync_status;

  /// Button label to retry sync
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get sync_retry;

  /// Button label to close dialog
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get sync_close;

  /// Status message during sync
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get sync_inProgressMessage;

  /// Label for last sync time
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get sync_lastSync;

  /// Message shown on sync failure
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get sync_failureMessage;

  /// Relative time label
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get sync_justNow;

  /// Relative time with placeholder
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes ago'**
  String sync_minutesAgo(String minutes);

  /// Relative time with placeholder
  ///
  /// In en, this message translates to:
  /// **'{hours} hours ago'**
  String sync_hoursAgo(String hours);

  /// Relative time with placeholder
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String sync_daysAgo(String days);

  /// Label for pending items
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get sync_pending;

  /// Subtitle during sync
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get sync_pleaseWait;

  /// Status when ready
  ///
  /// In en, this message translates to:
  /// **'Ready to sync'**
  String get sync_ready;

  /// The 404 status code (HTTP error code)
  ///
  /// In en, this message translates to:
  /// **'404'**
  String get not_404;

  /// Main heading on the 404 page
  ///
  /// In en, this message translates to:
  /// **'The requested page was not found!'**
  String get not_pageNotFoundTitle;

  /// Extended description on the 404 page
  ///
  /// In en, this message translates to:
  /// **'Sorry, the page you are looking for does not exist.\nThe page may have been deleted or the address entered is incorrect.'**
  String get not_pageNotFoundExtended;

  /// Label for the customers category section or field
  ///
  /// In en, this message translates to:
  /// **'Customers Category'**
  String get cus_customersCategory;

  /// Label shown before the currency dropdown in the balance sheet dashboard
  ///
  /// In en, this message translates to:
  /// **'Display currency:'**
  String get bal_displayCurrency;

  /// Badge showing how many currencies are available, e.g. '3 currencies'
  ///
  /// In en, this message translates to:
  /// **'{count} currencies'**
  String bal_currencyCount(int count);

  /// Welcome greeting on the dashboard card
  ///
  /// In en, this message translates to:
  /// **'Welcome 👋'**
  String get welcome_welcome;

  /// Label before the plan badge
  ///
  /// In en, this message translates to:
  /// **'Plan type:'**
  String get welcome_planType;

  /// Shown when no plan is assigned
  ///
  /// In en, this message translates to:
  /// **'Free Plan'**
  String get welcome_freePlan;

  /// Label before the expiry date
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get welcome_expireDate;

  /// Default label for the start of the plan
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get welcome_start;

  /// Default label for the end of the plan
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get welcome_expiry;

  /// Shown when there is no expiry date set
  ///
  /// In en, this message translates to:
  /// **'No expiry date'**
  String get welcome_noExpiryDate;

  /// Shown when the plan has already expired
  ///
  /// In en, this message translates to:
  /// **'Plan expired'**
  String get welcome_planExpired;

  /// Shown when the plan expires today
  ///
  /// In en, this message translates to:
  /// **'Plan ends today'**
  String get welcome_endsToday;

  /// Days remaining for the plan
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String welcome_daysLeft(String days);

  /// No description provided for @common_type_deal.
  ///
  /// In en, this message translates to:
  /// **'Deal type'**
  String get common_type_deal;

  /// No description provided for @welcome_expiredDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription Expired'**
  String get welcome_expiredDialogTitle;

  /// No description provided for @welcome_expiredDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Your subscription has expired. You must quit the application.'**
  String get welcome_expiredDialogMessage;

  /// No description provided for @welcome_expiredDialogQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get welcome_expiredDialogQuit;

  /// No description provided for @welcome_expiringDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription Expiring Soon'**
  String get welcome_expiringDialogTitle;

  /// Warning message when the subscription is about to expire
  ///
  /// In en, this message translates to:
  /// **'Your subscription will expire in {daysLeft} days. Please renew to avoid interruption.'**
  String welcome_expiringDialogMessage(String daysLeft);

  /// No description provided for @welcome_expiringDialogDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get welcome_expiringDialogDismiss;

  /// No description provided for @signOut_title.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut_title;

  /// No description provided for @signOut_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Please choose how you\'d like to sign out.'**
  String get signOut_subtitle;

  /// No description provided for @signOut_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get signOut_cancel;

  /// No description provided for @signOut_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get signOut_retry;

  /// No description provided for @signOut_pendingWarning.
  ///
  /// In en, this message translates to:
  /// **'You have unsynced data. We recommend syncing before signing out.'**
  String get signOut_pendingWarning;

  /// No description provided for @signOut_option_syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync & Sign Out'**
  String get signOut_option_syncTitle;

  /// No description provided for @signOut_option_syncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sync your data to the server, back it up, then sign out. (recommended)'**
  String get signOut_option_syncSubtitle;

  /// No description provided for @signOut_option_skipTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Out Without Syncing'**
  String get signOut_option_skipTitle;

  /// No description provided for @signOut_option_skipSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your local data will be backed up but unsynced changes will be lost.'**
  String get signOut_option_skipSubtitle;

  /// No description provided for @signOut_syncingMessage.
  ///
  /// In en, this message translates to:
  /// **'Syncing your data…'**
  String get signOut_syncingMessage;

  /// No description provided for @signOut_syncingSubMessage.
  ///
  /// In en, this message translates to:
  /// **'This may take up to 30 seconds.'**
  String get signOut_syncingSubMessage;

  /// No description provided for @signOut_backingUpMessage.
  ///
  /// In en, this message translates to:
  /// **'Creating backup…'**
  String get signOut_backingUpMessage;

  /// No description provided for @signOut_backingUpSubMessage.
  ///
  /// In en, this message translates to:
  /// **'Saving your data before signing out.'**
  String get signOut_backingUpSubMessage;

  /// No description provided for @signOut_clearingMessage.
  ///
  /// In en, this message translates to:
  /// **'Clearing local data…'**
  String get signOut_clearingMessage;

  /// No description provided for @signOut_clearingSubMessage.
  ///
  /// In en, this message translates to:
  /// **'Almost done!'**
  String get signOut_clearingSubMessage;

  /// No description provided for @signOut_doneMessage.
  ///
  /// In en, this message translates to:
  /// **'Signed out successfully.'**
  String get signOut_doneMessage;

  /// No description provided for @signOut_noInternetTitle.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get signOut_noInternetTitle;

  /// No description provided for @signOut_noInternetMessage.
  ///
  /// In en, this message translates to:
  /// **'An internet connection is required to sign out. Please check your connection and try again.'**
  String get signOut_noInternetMessage;

  /// No description provided for @signOut_errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something Went Wrong'**
  String get signOut_errorTitle;

  /// Subtitle for the receivables metric row
  ///
  /// In en, this message translates to:
  /// **'Claims from customers'**
  String get bal_receivablesSubtitle;

  /// Subtitle for the payables metric row
  ///
  /// In en, this message translates to:
  /// **'Debts to suppliers'**
  String get bal_payablesSubtitle;

  /// Label for the cash inflow metric
  ///
  /// In en, this message translates to:
  /// **'Cash In'**
  String get bal_cashIn;

  /// Subtitle for the cash inflow metric row
  ///
  /// In en, this message translates to:
  /// **'Total cash receipts'**
  String get bal_cashInSubtitle;

  /// Label for the cash outflow metric
  ///
  /// In en, this message translates to:
  /// **'Cash Out'**
  String get bal_cashOut;

  /// Subtitle for the cash outflow metric row
  ///
  /// In en, this message translates to:
  /// **'Total cash payments'**
  String get bal_cashOutSubtitle;

  /// Label for the net cash balance (cash in - cash out)
  ///
  /// In en, this message translates to:
  /// **'Net Cash'**
  String get bal_netCash;

  /// Label for the net equity value
  ///
  /// In en, this message translates to:
  /// **'Net Equity'**
  String get bal_netEquity;

  /// Subtitle shown when no balance sheet data exists
  ///
  /// In en, this message translates to:
  /// **'After recording the first transaction, the balance sheet will be displayed here by currency.'**
  String get bal_noBalanceSheetDataDescription;

  /// No description provided for @sync_offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get sync_offline;

  /// No description provided for @sync_offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Changes will sync when you\'re back online.'**
  String get sync_offlineMessage;

  /// No description provided for @sync_tapToRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap to retry'**
  String get sync_tapToRetry;

  /// No description provided for @sync_progressMessage.
  ///
  /// In en, this message translates to:
  /// **'Syncing {current} of {total}'**
  String sync_progressMessage(int current, int total);

  /// No description provided for @sync_successWithFailures.
  ///
  /// In en, this message translates to:
  /// **'{count} items failed'**
  String sync_successWithFailures(int count);

  /// No description provided for @sync_itemsStillFailing.
  ///
  /// In en, this message translates to:
  /// **'{count} items still need attention'**
  String sync_itemsStillFailing(int count);

  /// No description provided for @sync_viewQueue.
  ///
  /// In en, this message translates to:
  /// **'View unsynced'**
  String get sync_viewQueue;

  /// No description provided for @sync_queueTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Queue'**
  String get sync_queueTitle;

  /// No description provided for @sync_queueEmpty.
  ///
  /// In en, this message translates to:
  /// **'Everything is synced'**
  String get sync_queueEmpty;

  /// No description provided for @sync_queueEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'No pending or failed items.'**
  String get sync_queueEmptySubtitle;

  /// Label for the creation date of the customer
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get cus_createdAt;

  /// Label for salary payment action in the FAB for employees
  ///
  /// In en, this message translates to:
  /// **'Salary Payment'**
  String get cus_salaryPayment;

  /// Warning shown when some exchange rates are not available
  ///
  /// In en, this message translates to:
  /// **'Some rates are missing'**
  String get cus_missingRatesWarning;

  /// Error message when no currencies exist in the system
  ///
  /// In en, this message translates to:
  /// **'No currency available to select'**
  String get cus_noCurrencyAvailable;

  /// Label for currency dropdown in the journal summary card
  ///
  /// In en, this message translates to:
  /// **'Currency:'**
  String get curr_currencyLabel;

  /// Error message shown when trying to delete a currency that is referenced in journal entries
  ///
  /// In en, this message translates to:
  /// **'This currency is used in existing journal entries and cannot be deleted.'**
  String get curr_currencyHasJournalEntries;

  /// No description provided for @sync_dashboard_title.
  ///
  /// In en, this message translates to:
  /// **'Sync Dashboard'**
  String get sync_dashboard_title;

  /// No description provided for @sync_overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get sync_overview;

  /// No description provided for @sync_queue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get sync_queue;

  /// No description provided for @sync_units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get sync_units;

  /// No description provided for @sync_currencies.
  ///
  /// In en, this message translates to:
  /// **'Currencies'**
  String get sync_currencies;

  /// No description provided for @sync_categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get sync_categories;

  /// No description provided for @sync_customerTypes.
  ///
  /// In en, this message translates to:
  /// **'Customer Types'**
  String get sync_customerTypes;

  /// No description provided for @sync_users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get sync_users;

  /// No description provided for @sync_customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get sync_customers;

  /// No description provided for @sync_products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get sync_products;

  /// No description provided for @sync_sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sync_sales;

  /// No description provided for @sync_purchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get sync_purchases;

  /// No description provided for @sync_receives.
  ///
  /// In en, this message translates to:
  /// **'Receives'**
  String get sync_receives;

  /// No description provided for @sync_payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get sync_payments;

  /// No description provided for @sync_expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get sync_expenses;

  /// No description provided for @sync_entity_breakdown.
  ///
  /// In en, this message translates to:
  /// **'Entity Breakdown'**
  String get sync_entity_breakdown;

  /// No description provided for @sync_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get sync_failed;

  /// No description provided for @sync_conflict.
  ///
  /// In en, this message translates to:
  /// **'Conflict'**
  String get sync_conflict;

  /// No description provided for @sync_synced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get sync_synced;

  /// No description provided for @sync_in_queue.
  ///
  /// In en, this message translates to:
  /// **'In Queue'**
  String get sync_in_queue;

  /// No description provided for @sync_retry_all.
  ///
  /// In en, this message translates to:
  /// **'Retry All'**
  String get sync_retry_all;

  /// No description provided for @sync_clear_failed.
  ///
  /// In en, this message translates to:
  /// **'Clear Failed'**
  String get sync_clear_failed;

  /// No description provided for @sync_export_json.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get sync_export_json;

  /// No description provided for @sync_queue_empty.
  ///
  /// In en, this message translates to:
  /// **'Queue is empty'**
  String get sync_queue_empty;

  /// No description provided for @sync_queue_filter_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get sync_queue_filter_all;

  /// No description provided for @sync_queue_filter_pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get sync_queue_filter_pending;

  /// No description provided for @sync_queue_filter_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get sync_queue_filter_failed;

  /// No description provided for @sync_retries.
  ///
  /// In en, this message translates to:
  /// **'retries'**
  String get sync_retries;

  /// No description provided for @sync_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get sync_remove;

  /// No description provided for @sync_info.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get sync_info;

  /// No description provided for @sync_payload.
  ///
  /// In en, this message translates to:
  /// **'Payload'**
  String get sync_payload;

  /// No description provided for @sync_actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get sync_actions;

  /// No description provided for @sync_copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get sync_copy;

  /// No description provided for @sync_force_mark_synced.
  ///
  /// In en, this message translates to:
  /// **'Force Mark Synced'**
  String get sync_force_mark_synced;

  /// No description provided for @sync_copy_uuid.
  ///
  /// In en, this message translates to:
  /// **'Copy UUID'**
  String get sync_copy_uuid;

  /// No description provided for @sync_remove_from_queue.
  ///
  /// In en, this message translates to:
  /// **'Remove from Queue'**
  String get sync_remove_from_queue;

  /// No description provided for @sync_reset_retry.
  ///
  /// In en, this message translates to:
  /// **'Reset & Retry'**
  String get sync_reset_retry;

  /// No description provided for @sync_idle.
  ///
  /// In en, this message translates to:
  /// **'Sync idle'**
  String get sync_idle;

  /// No description provided for @sync_syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get sync_syncing;

  /// No description provided for @sync_error.
  ///
  /// In en, this message translates to:
  /// **'Sync error'**
  String get sync_error;

  /// No description provided for @sync_last_sync.
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get sync_last_sync;

  /// No description provided for @sync_retry_all_failed.
  ///
  /// In en, this message translates to:
  /// **'Retrying {count} failed items…'**
  String sync_retry_all_failed(Object count);

  /// No description provided for @sync_clear_all_failed_confirm.
  ///
  /// In en, this message translates to:
  /// **'Clear all permanently failed items from the queue?'**
  String get sync_clear_all_failed_confirm;

  /// No description provided for @sync_cleared_failed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed items cleared.'**
  String sync_cleared_failed(Object count);

  /// No description provided for @sync_queue_json_copied.
  ///
  /// In en, this message translates to:
  /// **'Queue JSON copied to clipboard.'**
  String get sync_queue_json_copied;

  /// No description provided for @sync_sync_started.
  ///
  /// In en, this message translates to:
  /// **'Sync started…'**
  String get sync_sync_started;

  /// No description provided for @sync_no_items.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show'**
  String get sync_no_items;

  /// No description provided for @sync_error_loading.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get sync_error_loading;

  /// No description provided for @sync_refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get sync_refresh;

  /// No description provided for @sync_start_sync.
  ///
  /// In en, this message translates to:
  /// **'Start sync'**
  String get sync_start_sync;

  /// No description provided for @sync_confirm_title.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get sync_confirm_title;

  /// No description provided for @sync_confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get sync_confirm;

  /// No description provided for @sync_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get sync_cancel;

  /// No description provided for @sync_status_pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get sync_status_pending;

  /// No description provided for @sync_status_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get sync_status_failed;

  /// No description provided for @sync_status_conflict.
  ///
  /// In en, this message translates to:
  /// **'Conflict'**
  String get sync_status_conflict;

  /// No description provided for @sync_status_synced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get sync_status_synced;

  /// No description provided for @sync_status_deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get sync_status_deleted;

  /// No description provided for @sync_entity.
  ///
  /// In en, this message translates to:
  /// **'Entity'**
  String get sync_entity;

  /// No description provided for @sync_uuid.
  ///
  /// In en, this message translates to:
  /// **'UUID'**
  String get sync_uuid;

  /// No description provided for @sync_local_id.
  ///
  /// In en, this message translates to:
  /// **'Local ID'**
  String get sync_local_id;

  /// No description provided for @sync_server_id.
  ///
  /// In en, this message translates to:
  /// **'Server ID'**
  String get sync_server_id;

  /// No description provided for @sync_sync_action.
  ///
  /// In en, this message translates to:
  /// **'Sync Action'**
  String get sync_sync_action;

  /// No description provided for @sync_updated_at.
  ///
  /// In en, this message translates to:
  /// **'Updated At'**
  String get sync_updated_at;

  /// No description provided for @sync_deleted_at.
  ///
  /// In en, this message translates to:
  /// **'Deleted At'**
  String get sync_deleted_at;

  /// No description provided for @sync_queue_entry.
  ///
  /// In en, this message translates to:
  /// **'Queue Entry'**
  String get sync_queue_entry;

  /// No description provided for @sync_queue_id.
  ///
  /// In en, this message translates to:
  /// **'Queue ID'**
  String get sync_queue_id;

  /// No description provided for @sync_queue_status.
  ///
  /// In en, this message translates to:
  /// **'Queue Status'**
  String get sync_queue_status;

  /// No description provided for @sync_operation.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get sync_operation;

  /// No description provided for @sync_retry_count.
  ///
  /// In en, this message translates to:
  /// **'Retry Count'**
  String get sync_retry_count;

  /// No description provided for @sync_last_attempt.
  ///
  /// In en, this message translates to:
  /// **'Last Attempt'**
  String get sync_last_attempt;

  /// No description provided for @sync_created_at.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get sync_created_at;

  /// No description provided for @sync_error_message.
  ///
  /// In en, this message translates to:
  /// **'Error Message'**
  String get sync_error_message;

  /// No description provided for @sync_entity_type.
  ///
  /// In en, this message translates to:
  /// **'Entity Type'**
  String get sync_entity_type;

  /// No description provided for @sync_id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get sync_id;

  /// No description provided for @sync_payload_copied.
  ///
  /// In en, this message translates to:
  /// **'Payload copied'**
  String get sync_payload_copied;

  /// No description provided for @sync_json_copied.
  ///
  /// In en, this message translates to:
  /// **'Full item JSON copied'**
  String get sync_json_copied;

  /// No description provided for @sync_copy_json.
  ///
  /// In en, this message translates to:
  /// **'Copy JSON'**
  String get sync_copy_json;

  /// No description provided for @sync_uuid_copied.
  ///
  /// In en, this message translates to:
  /// **'UUID copied'**
  String get sync_uuid_copied;

  /// No description provided for @sync_soft_deleted.
  ///
  /// In en, this message translates to:
  /// **'Soft Deleted'**
  String get sync_soft_deleted;

  /// No description provided for @sync_activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get sync_activity;

  /// No description provided for @sync_diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get sync_diagnostics;

  /// No description provided for @sync_performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get sync_performance;

  /// No description provided for @sync_storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get sync_storage;

  /// No description provided for @sync_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get sync_settings;

  /// No description provided for @pro_pleaseSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Please select a category'**
  String get pro_pleaseSelectCategory;

  /// No description provided for @pro_pleaseSelectUnit.
  ///
  /// In en, this message translates to:
  /// **'Please select a unit'**
  String get pro_pleaseSelectUnit;

  /// No description provided for @pro_pleaseSelectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Please select a currency'**
  String get pro_pleaseSelectCurrency;

  /// Error when deleting a product referenced in sale invoices
  ///
  /// In en, this message translates to:
  /// **'Cannot delete product: \"{productName}\" is used in {count} active sale invoice(s).'**
  String val_cannotDeleteProductSale(String productName, int count);

  /// Error when deleting a product referenced in purchase invoices
  ///
  /// In en, this message translates to:
  /// **'Cannot delete product: \"{productName}\" is used in {count} active purchase invoice(s).'**
  String val_cannotDeleteProductPurchase(String productName, int count);

  /// Error when deleting a category that has products assigned
  ///
  /// In en, this message translates to:
  /// **'\"{categoryName}\" has {count} product(s) assigned. Remove or reassign them first.'**
  String val_cannotDeleteCategory(String categoryName, int count);

  /// Error when deleting a unit that is assigned to products
  ///
  /// In en, this message translates to:
  /// **'\"{unitName}\" is assigned to {count} product(s) and cannot be deleted.'**
  String val_cannotDeleteUnit(String unitName, int count);

  /// Error when deleting a currency used by products
  ///
  /// In en, this message translates to:
  /// **'\"{currencyCode}\" is used by {count} product(s). Change their currency first.'**
  String val_cannotDeleteCurrencyProduct(String currencyCode, int count);

  /// Error when deleting a currency used in journal entries
  ///
  /// In en, this message translates to:
  /// **'\"{currencyCode}\" is used in {count} invoice(s) and cannot be deleted.'**
  String val_cannotDeleteCurrencyJournal(String currencyCode, int count);

  /// Error when deleting a currency that has exchange rates
  ///
  /// In en, this message translates to:
  /// **'\"{currencyCode}\" is used in exchange rate records and cannot be deleted.'**
  String val_cannotDeleteCurrencyExchange(String currencyCode);

  /// Error when deleting a customer with invoices
  ///
  /// In en, this message translates to:
  /// **'\"{customerName}\" has {count} invoice(s) and cannot be deleted.'**
  String val_cannotDeleteCustomer(String customerName, int count);

  /// Error when deleting a sale invoice with synced items
  ///
  /// In en, this message translates to:
  /// **'Invoice \"{invoiceNumber}\" has {count} synced sale item(s). Contact admin to void this invoice.'**
  String val_cannotDeleteJournalSyncedSale(String invoiceNumber, int count);

  /// Error when deleting a purchase invoice with synced items
  ///
  /// In en, this message translates to:
  /// **'Invoice \"{invoiceNumber}\" has {count} synced purchase item(s). Contact admin to void this invoice.'**
  String val_cannotDeleteJournalSyncedPurchase(String invoiceNumber, int count);

  /// Error when deleting a user who has created invoices
  ///
  /// In en, this message translates to:
  /// **'\"{userName}\" has created {count} invoice(s) and cannot be deleted.'**
  String val_cannotDeleteUserInvoices(String userName, int count);

  /// Error when trying to delete the last active user
  ///
  /// In en, this message translates to:
  /// **'Cannot delete the only remaining user.'**
  String get val_cannotDeleteOnlyUser;

  /// Error when trying to delete an admin user
  ///
  /// In en, this message translates to:
  /// **'Admin users cannot be deleted.'**
  String get val_cannotDeleteAdminUser;

  /// Error when deleting a tenant with active data
  ///
  /// In en, this message translates to:
  /// **'\"{tenantName}\" has active data and cannot be deleted. Remove all records first.'**
  String val_cannotDeleteTenant(String tenantName);

  /// Label for the calculated inventory cost of a product based on the store's costing method (FIFO, Average, or Last Cost). Shown alongside the costing method name, e.g. 'Resolved Cost (FIFO)'.
  ///
  /// In en, this message translates to:
  /// **'Resolved Cost'**
  String get pro_resolvedCost;

  /// Error shown when the paid amount entered on an invoice (sale or purchase) exceeds the invoice's total amount
  ///
  /// In en, this message translates to:
  /// **'Paid amount cannot be greater than the total amount'**
  String get pur_paidAmountExceedsTotal;

  /// No description provided for @notif_title.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notif_title;

  /// No description provided for @notif_statusEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled — tap to disable'**
  String get notif_statusEnabled;

  /// No description provided for @notif_statusDenied.
  ///
  /// In en, this message translates to:
  /// **'Disabled — tap to enable'**
  String get notif_statusDenied;

  /// No description provided for @notif_statusBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked — tap to open Settings'**
  String get notif_statusBlocked;

  /// No description provided for @notif_dialogEnableTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get notif_dialogEnableTitle;

  /// No description provided for @notif_dialogEnableContent.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications to stay informed about your latest activity?'**
  String get notif_dialogEnableContent;

  /// No description provided for @notif_dialogDisableTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable Notifications'**
  String get notif_dialogDisableTitle;

  /// No description provided for @notif_dialogDisableContent.
  ///
  /// In en, this message translates to:
  /// **'To turn off notifications, open App Settings and disable them there.'**
  String get notif_dialogDisableContent;

  /// No description provided for @notif_dialogBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission Blocked'**
  String get notif_dialogBlockedTitle;

  /// No description provided for @notif_dialogBlockedContent.
  ///
  /// In en, this message translates to:
  /// **'Notifications are permanently blocked.\n\nOpen App Settings to allow them.'**
  String get notif_dialogBlockedContent;

  /// No description provided for @notif_snackEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled ✓'**
  String get notif_snackEnabled;

  /// No description provided for @notif_snackDisabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications remain disabled'**
  String get notif_snackDisabled;

  /// No description provided for @notif_btnEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get notif_btnEnable;

  /// No description provided for @notif_btnDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get notif_btnDisable;

  /// No description provided for @notif_btnCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get notif_btnCancel;

  /// No description provided for @notif_btnNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get notif_btnNotNow;

  /// No description provided for @notif_btnOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get notif_btnOpenSettings;

  /// No description provided for @notif_tooltipEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled — tap to disable'**
  String get notif_tooltipEnabled;

  /// No description provided for @notif_tooltipBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications blocked — tap to fix'**
  String get notif_tooltipBlocked;

  /// No description provided for @notif_tooltipDenied.
  ///
  /// In en, this message translates to:
  /// **'Tap to enable notifications'**
  String get notif_tooltipDenied;

  /// No description provided for @notif_tooltipDefault.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notif_tooltipDefault;

  /// No description provided for @upd_appBarTitle.
  ///
  /// In en, this message translates to:
  /// **'App Update'**
  String get upd_appBarTitle;

  /// No description provided for @upd_appBarTitleForced.
  ///
  /// In en, this message translates to:
  /// **'Mandatory Update'**
  String get upd_appBarTitleForced;

  /// No description provided for @upd_checking.
  ///
  /// In en, this message translates to:
  /// **'Checking for update…'**
  String get upd_checking;

  /// No description provided for @upd_checkFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Update check failed'**
  String get upd_checkFailedTitle;

  /// No description provided for @upd_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get upd_retry;

  /// No description provided for @upd_upToDate.
  ///
  /// In en, this message translates to:
  /// **'App is up to date'**
  String get upd_upToDate;

  /// No description provided for @upd_noApkForArch.
  ///
  /// In en, this message translates to:
  /// **'No APK file is available for your device architecture.'**
  String get upd_noApkForArch;

  /// No description provided for @upd_versionCurrent.
  ///
  /// In en, this message translates to:
  /// **'Version {code}'**
  String upd_versionCurrent(int code);

  /// No description provided for @upd_versionTarget.
  ///
  /// In en, this message translates to:
  /// **'Version {name} ({code})'**
  String upd_versionTarget(String name, int code);

  /// No description provided for @upd_badgeForced.
  ///
  /// In en, this message translates to:
  /// **'Mandatory'**
  String get upd_badgeForced;

  /// No description provided for @upd_badgeStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get upd_badgeStable;

  /// No description provided for @upd_badgeOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get upd_badgeOptional;

  /// No description provided for @upd_updateNowButton.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get upd_updateNowButton;

  /// No description provided for @upd_forceFooterNote.
  ///
  /// In en, this message translates to:
  /// **'You cannot use the app without updating.'**
  String get upd_forceFooterNote;

  /// No description provided for @upd_forceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is required to continue.'**
  String upd_forceSubtitle(String version);

  /// No description provided for @upd_moreChanges.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more changes'**
  String upd_moreChanges(int count);

  /// No description provided for @upd_optionalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available'**
  String upd_optionalSubtitle(String version);

  /// No description provided for @upd_labelCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get upd_labelCurrent;

  /// No description provided for @upd_labelNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get upd_labelNew;

  /// No description provided for @upd_whatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get upd_whatsNew;

  /// No description provided for @upd_viewAllChanges.
  ///
  /// In en, this message translates to:
  /// **'View all {count} changes →'**
  String upd_viewAllChanges(int count);

  /// No description provided for @upd_later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get upd_later;

  /// No description provided for @upd_updateButton.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get upd_updateButton;

  /// No description provided for @upd_catFix.
  ///
  /// In en, this message translates to:
  /// **'Bug fix'**
  String get upd_catFix;

  /// No description provided for @upd_catImprovement.
  ///
  /// In en, this message translates to:
  /// **'Improvement'**
  String get upd_catImprovement;

  /// No description provided for @upd_catSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get upd_catSecurity;

  /// No description provided for @upd_catBreaking.
  ///
  /// In en, this message translates to:
  /// **'Breaking change'**
  String get upd_catBreaking;

  /// No description provided for @upd_catFeature.
  ///
  /// In en, this message translates to:
  /// **'Feature'**
  String get upd_catFeature;

  /// No description provided for @upd_translating.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get upd_translating;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Daily Profit Report'**
  String get dailyProfitTitle;

  /// No description provided for @summaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryLabel;

  /// No description provided for @transactionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsLabel;

  /// No description provided for @profitLabel.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profitLabel;

  /// No description provided for @lossLabel.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get lossLabel;

  /// No description provided for @profitableLabel.
  ///
  /// In en, this message translates to:
  /// **'Profitable'**
  String get profitableLabel;

  /// No description provided for @netProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get netProfitLabel;

  /// No description provided for @saleProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Sale Profit'**
  String get saleProfitLabel;

  /// No description provided for @dailyExpenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Expense'**
  String get dailyExpenseLabel;

  /// No description provided for @fixedExpenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Fixed Expense'**
  String get fixedExpenseLabel;

  /// No description provided for @totalNetLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Net'**
  String get totalNetLabel;

  /// No description provided for @profitableDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Profitable Days'**
  String get profitableDaysLabel;

  /// No description provided for @lossDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Loss Days'**
  String get lossDaysLabel;

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysUnit;

  /// No description provided for @refreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshTooltip;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'An Error Occurred'**
  String get errorTitle;

  /// No description provided for @noDataMessage.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noDataMessage;

  /// Title shown on the scanner screen
  ///
  /// In en, this message translates to:
  /// **'Smart Scanner'**
  String get scannerTitle;

  /// Mode selector: barcode scanning
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get scannerBarcodeModeLabel;

  /// Mode selector: OCR / text recognition
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get scannerOcrModeLabel;

  /// Mode selector: auto-detect
  ///
  /// In en, this message translates to:
  /// **'Smart'**
  String get scannerSmartModeLabel;

  /// Tooltip for torch button (off state)
  ///
  /// In en, this message translates to:
  /// **'Turn torch on'**
  String get scannerTorchOnTooltip;

  /// Tooltip for torch button (on state)
  ///
  /// In en, this message translates to:
  /// **'Turn torch off'**
  String get scannerTorchOffTooltip;

  /// Tooltip for camera flip button
  ///
  /// In en, this message translates to:
  /// **'Flip camera'**
  String get scannerFlipCameraTooltip;

  /// Tooltip for history button
  ///
  /// In en, this message translates to:
  /// **'Scan history'**
  String get scannerHistoryTooltip;

  /// Tooltip for close button
  ///
  /// In en, this message translates to:
  /// **'Close scanner'**
  String get scannerCloseTooltip;

  /// Label for gallery button
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get scannerGalleryLabel;

  /// Label for OCR shutter button
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get scannerOcrCaptureLabel;

  /// Hint text shown below scan window in barcode mode
  ///
  /// In en, this message translates to:
  /// **'Point at any barcode or QR code'**
  String get scannerHintBarcode;

  /// Hint text shown below scan window in OCR mode
  ///
  /// In en, this message translates to:
  /// **'Tap the shutter to capture text'**
  String get scannerHintOcr;

  /// Hint text shown below scan window in smart mode
  ///
  /// In en, this message translates to:
  /// **'Auto-detects barcodes and text'**
  String get scannerHintSmart;

  /// Zoom slider accessibility label
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get scannerZoomLabel;

  /// Processing overlay text
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get scannerProcessingLabel;

  /// Title of the result bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Scan Result'**
  String get scannerResultTitle;

  /// Label for barcode type chip
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get scannerResultTypeLabel;

  /// Label above the scanned value
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get scannerResultValueLabel;

  /// Label above OCR text result
  ///
  /// In en, this message translates to:
  /// **'Recognized Text'**
  String get scannerResultOcrLabel;

  /// Copy to clipboard action
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get scannerCopyLabel;

  /// Share result action
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get scannerShareLabel;

  /// Open URL action
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get scannerOpenLabel;

  /// Snackbar shown after copying
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get scannerCopiedMessage;

  /// Title in product search card
  ///
  /// In en, this message translates to:
  /// **'Search Product'**
  String get scannerSearchProductTitle;

  /// Subtitle in product search card
  ///
  /// In en, this message translates to:
  /// **'Look up locally & online'**
  String get scannerSearchProductSubtitle;

  /// Search button label
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get scannerSearchLabel;

  /// Scan again button
  ///
  /// In en, this message translates to:
  /// **'Scan Again'**
  String get scannerScanAgainLabel;

  /// Title of the history bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Scan History'**
  String get scannerHistoryTitle;

  /// Filter chip: all items
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get scannerHistoryFilterAll;

  /// Filter chip: barcodes only
  ///
  /// In en, this message translates to:
  /// **'Barcodes'**
  String get scannerHistoryFilterBarcodes;

  /// Filter chip: OCR results only
  ///
  /// In en, this message translates to:
  /// **'Text (OCR)'**
  String get scannerHistoryFilterText;

  /// Filter chip: starred items
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get scannerHistoryFilterFavorites;

  /// Empty state title in history
  ///
  /// In en, this message translates to:
  /// **'No scans yet'**
  String get scannerHistoryEmptyTitle;

  /// Clear history icon button tooltip
  ///
  /// In en, this message translates to:
  /// **'Clear all history'**
  String get scannerHistoryClearTooltip;

  /// Confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Clear history?'**
  String get scannerHistoryClearDialogTitle;

  /// Confirmation dialog body
  ///
  /// In en, this message translates to:
  /// **'All scan records will be permanently deleted.'**
  String get scannerHistoryClearDialogBody;

  /// Confirm clear button
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get scannerHistoryClearConfirm;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get scannerHistoryCancelLabel;

  /// Relative time: just scanned
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get scannerHistoryJustNow;

  /// Relative time: minutes ago
  ///
  /// In en, this message translates to:
  /// **'{n}m ago'**
  String scannerHistoryMinutesAgo(int n);

  /// Relative time: hours ago
  ///
  /// In en, this message translates to:
  /// **'{n}h ago'**
  String scannerHistoryHoursAgo(int n);

  /// Gallery source label
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get scannerGalleryLabel2;

  /// Error shown when camera permission is denied
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required. Please grant access in settings.'**
  String get scannerPermissionDeniedMessage;

  /// Label for open settings action
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get scannerOpenSettingsLabel;

  /// Error when OCR finds nothing
  ///
  /// In en, this message translates to:
  /// **'No text was detected in the image.'**
  String get scannerNoTextFound;

  /// Error when barcode scan finds nothing
  ///
  /// In en, this message translates to:
  /// **'No barcode was detected in the image.'**
  String get scannerNoBarcodeFound;

  /// Generic detection failure message
  ///
  /// In en, this message translates to:
  /// **'Nothing was detected. Try a different image or mode.'**
  String get scannerNothingDetected;

  /// Retry action label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get scannerRetryLabel;

  /// Label for barcode format field
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get scannerFormatLabel;

  /// Label for scan date field
  ///
  /// In en, this message translates to:
  /// **'Scanned'**
  String get scannerDateLabel;

  /// No description provided for @invoice_fac_invoice_screen_title.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice_fac_invoice_screen_title;

  /// No description provided for @invoice_fac_preview_title.
  ///
  /// In en, this message translates to:
  /// **'Invoice Preview'**
  String get invoice_fac_preview_title;

  /// No description provided for @invoice_fac_settings_title.
  ///
  /// In en, this message translates to:
  /// **'Invoice Settings'**
  String get invoice_fac_settings_title;

  /// No description provided for @invoice_fac_debt_your_history.
  ///
  /// In en, this message translates to:
  /// **'Your Historical Debt'**
  String get invoice_fac_debt_your_history;

  /// No description provided for @invoice_fac_remaining_your_history.
  ///
  /// In en, this message translates to:
  /// **'Your Historical Remaining Balance'**
  String get invoice_fac_remaining_your_history;

  /// No description provided for @invoice_fac_current_debt.
  ///
  /// In en, this message translates to:
  /// **'Current Debt'**
  String get invoice_fac_current_debt;

  /// No description provided for @invoice_fac_current_remaining.
  ///
  /// In en, this message translates to:
  /// **'Current Remaining Balance'**
  String get invoice_fac_current_remaining;

  /// No description provided for @invoice_fac_tab_sections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get invoice_fac_tab_sections;

  /// No description provided for @invoice_fac_tab_paper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get invoice_fac_tab_paper;

  /// No description provided for @invoice_fac_tab_number.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get invoice_fac_tab_number;

  /// No description provided for @invoice_fac_drag_to_reorder_hint.
  ///
  /// In en, this message translates to:
  /// **'Hold and drag to reorder'**
  String get invoice_fac_drag_to_reorder_hint;

  /// No description provided for @invoice_fac_section_header.
  ///
  /// In en, this message translates to:
  /// **'Header'**
  String get invoice_fac_section_header;

  /// No description provided for @invoice_fac_section_meta.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get invoice_fac_section_meta;

  /// No description provided for @invoice_fac_section_items_table.
  ///
  /// In en, this message translates to:
  /// **'Items Table'**
  String get invoice_fac_section_items_table;

  /// No description provided for @invoice_fac_section_totals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get invoice_fac_section_totals;

  /// No description provided for @invoice_fac_section_footer.
  ///
  /// In en, this message translates to:
  /// **'Footer'**
  String get invoice_fac_section_footer;

  /// No description provided for @invoice_fac_visibility_shown.
  ///
  /// In en, this message translates to:
  /// **'Shown'**
  String get invoice_fac_visibility_shown;

  /// No description provided for @invoice_fac_visibility_hidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get invoice_fac_visibility_hidden;

  /// No description provided for @invoice_fac_paper_58mm_label.
  ///
  /// In en, this message translates to:
  /// **'58mm — Pocket / Mobile (2 inch)'**
  String get invoice_fac_paper_58mm_label;

  /// No description provided for @invoice_fac_paper_80mm_label.
  ///
  /// In en, this message translates to:
  /// **'80mm — Standard Retail (3 inch)'**
  String get invoice_fac_paper_80mm_label;

  /// No description provided for @invoice_fac_paper_custom_label.
  ///
  /// In en, this message translates to:
  /// **'Custom Width'**
  String get invoice_fac_paper_custom_label;

  /// No description provided for @invoice_fac_paper_preferred_label.
  ///
  /// In en, this message translates to:
  /// **'Preferred'**
  String get invoice_fac_paper_preferred_label;

  /// No description provided for @invoice_fac_paper_width_mm_label.
  ///
  /// In en, this message translates to:
  /// **'Width (mm)'**
  String get invoice_fac_paper_width_mm_label;

  /// No description provided for @invoice_fac_paper_selected_size_label.
  ///
  /// In en, this message translates to:
  /// **'Selected Size'**
  String get invoice_fac_paper_selected_size_label;

  /// No description provided for @invoice_fac_paper_display_width_label.
  ///
  /// In en, this message translates to:
  /// **'Display Width'**
  String get invoice_fac_paper_display_width_label;

  /// No description provided for @invoice_fac_paper_actual_width_label.
  ///
  /// In en, this message translates to:
  /// **'Actual Paper Width'**
  String get invoice_fac_paper_actual_width_label;

  /// No description provided for @invoice_fac_number_preview_title.
  ///
  /// In en, this message translates to:
  /// **'Invoice Number Preview'**
  String get invoice_fac_number_preview_title;

  /// No description provided for @invoice_fac_device_id_label.
  ///
  /// In en, this message translates to:
  /// **'Device ID:'**
  String get invoice_fac_device_id_label;

  /// No description provided for @invoice_fac_loading_device_id.
  ///
  /// In en, this message translates to:
  /// **'Loading device ID...'**
  String get invoice_fac_loading_device_id;

  /// No description provided for @invoice_fac_prefix_label.
  ///
  /// In en, this message translates to:
  /// **'Prefix'**
  String get invoice_fac_prefix_label;

  /// No description provided for @invoice_fac_separator_label.
  ///
  /// In en, this message translates to:
  /// **'Separator'**
  String get invoice_fac_separator_label;

  /// No description provided for @invoice_fac_pad_length_label.
  ///
  /// In en, this message translates to:
  /// **'Number Length (Zero Pad)'**
  String get invoice_fac_pad_length_label;

  /// No description provided for @invoice_fac_device_id_suffix_toggle.
  ///
  /// In en, this message translates to:
  /// **'Unique Device ID as Suffix'**
  String get invoice_fac_device_id_suffix_toggle;

  /// No description provided for @invoice_fac_receiving_device_id.
  ///
  /// In en, this message translates to:
  /// **'Receiving...'**
  String get invoice_fac_receiving_device_id;

  /// No description provided for @invoice_fac_custom_suffix_label.
  ///
  /// In en, this message translates to:
  /// **'Custom Suffix'**
  String get invoice_fac_custom_suffix_label;

  /// No description provided for @invoice_fac_sample_format_label.
  ///
  /// In en, this message translates to:
  /// **'Sample Format'**
  String get invoice_fac_sample_format_label;

  /// No description provided for @invoice_fac_suffix_label.
  ///
  /// In en, this message translates to:
  /// **'Suffix'**
  String get invoice_fac_suffix_label;

  /// No description provided for @invoice_fac_no_suffix.
  ///
  /// In en, this message translates to:
  /// **'(No suffix)'**
  String get invoice_fac_no_suffix;

  /// No description provided for @invoice_fac_tooltip_58mm.
  ///
  /// In en, this message translates to:
  /// **'58mm Pocket'**
  String get invoice_fac_tooltip_58mm;

  /// No description provided for @invoice_fac_tooltip_80mm.
  ///
  /// In en, this message translates to:
  /// **'80mm Standard'**
  String get invoice_fac_tooltip_80mm;

  /// No description provided for @invoice_fac_print.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get invoice_fac_print;

  /// No description provided for @invoice_fac_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get invoice_fac_settings;

  /// No description provided for @invoice_fac_customize_fab.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get invoice_fac_customize_fab;

  /// No description provided for @invoice_fac_print_preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing...'**
  String get invoice_fac_print_preparing;

  /// No description provided for @invoice_fac_print_success_template.
  ///
  /// In en, this message translates to:
  /// **'Invoice successfully sent to {printer} ✓'**
  String invoice_fac_print_success_template(Object printer);

  /// No description provided for @invoice_fac_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get invoice_fac_retry;

  /// No description provided for @invoice_fac_bill_number_label.
  ///
  /// In en, this message translates to:
  /// **'Bill :'**
  String get invoice_fac_bill_number_label;

  /// No description provided for @invoice_fac_operator_label.
  ///
  /// In en, this message translates to:
  /// **'Operator:'**
  String get invoice_fac_operator_label;

  /// No description provided for @invoice_fac_customer_label.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get invoice_fac_customer_label;

  /// No description provided for @invoice_fac_phone_label.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get invoice_fac_phone_label;

  /// No description provided for @invoice_fac_items_table_product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get invoice_fac_items_table_product;

  /// No description provided for @invoice_fac_items_table_quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get invoice_fac_items_table_quantity;

  /// No description provided for @invoice_fac_items_table_total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get invoice_fac_items_table_total;

  /// No description provided for @invoice_fac_subtotal_label.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get invoice_fac_subtotal_label;

  /// No description provided for @invoice_fac_received_label.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get invoice_fac_received_label;

  /// No description provided for @invoice_fac_previous_balance_label.
  ///
  /// In en, this message translates to:
  /// **'Previous Balance'**
  String get invoice_fac_previous_balance_label;

  /// No description provided for @invoice_fac_balance_label.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get invoice_fac_balance_label;

  /// No description provided for @nav_cargo.
  ///
  /// In en, this message translates to:
  /// **'Cargo management'**
  String get nav_cargo;

  /// No description provided for @nav_people_vehicles.
  ///
  /// In en, this message translates to:
  /// **'People and vehicles'**
  String get nav_people_vehicles;

  /// No description provided for @nav_documents_tracking.
  ///
  /// In en, this message translates to:
  /// **'Documents and tracking'**
  String get nav_documents_tracking;

  /// No description provided for @nav_finance.
  ///
  /// In en, this message translates to:
  /// **'Accounting and finance'**
  String get nav_finance;

  /// No description provided for @nav_people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get nav_people;

  /// No description provided for @nav_vehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get nav_vehicles;

  /// No description provided for @nav_drivers.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get nav_drivers;

  /// No description provided for @nav_assignments.
  ///
  /// In en, this message translates to:
  /// **'Vehicle assignments'**
  String get nav_assignments;

  /// No description provided for @nav_shipments.
  ///
  /// In en, this message translates to:
  /// **'Shipments'**
  String get nav_shipments;

  /// No description provided for @nav_cargo_items.
  ///
  /// In en, this message translates to:
  /// **'Cargo items'**
  String get nav_cargo_items;

  /// No description provided for @nav_trips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get nav_trips;

  /// No description provided for @nav_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get nav_loading;

  /// No description provided for @nav_workers.
  ///
  /// In en, this message translates to:
  /// **'Loading workers'**
  String get nav_workers;

  /// No description provided for @nav_documents.
  ///
  /// In en, this message translates to:
  /// **'Freight documents'**
  String get nav_documents;

  /// No description provided for @nav_statuses.
  ///
  /// In en, this message translates to:
  /// **'Shipment statuses'**
  String get nav_statuses;

  /// No description provided for @nav_history.
  ///
  /// In en, this message translates to:
  /// **'Status history'**
  String get nav_history;

  /// No description provided for @nav_accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get nav_accounts;

  /// No description provided for @nav_currencies.
  ///
  /// In en, this message translates to:
  /// **'Currencies'**
  String get nav_currencies;

  /// No description provided for @nav_exchange_rates.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates'**
  String get nav_exchange_rates;

  /// No description provided for @nav_payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get nav_payments;

  /// No description provided for @nav_receipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get nav_receipts;

  /// No description provided for @nav_expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get nav_expenses;

  /// No description provided for @profile_title.
  ///
  /// In en, this message translates to:
  /// **'Organization details'**
  String get profile_title;

  /// No description provided for @profile_open.
  ///
  /// In en, this message translates to:
  /// **'View and edit details'**
  String get profile_open;

  /// No description provided for @profile_identity.
  ///
  /// In en, this message translates to:
  /// **'Identity and contact'**
  String get profile_identity;

  /// No description provided for @profile_name.
  ///
  /// In en, this message translates to:
  /// **'Organization name'**
  String get profile_name;

  /// No description provided for @profile_owner.
  ///
  /// In en, this message translates to:
  /// **'Owner / contact person'**
  String get profile_owner;

  /// No description provided for @profile_phone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get profile_phone;

  /// No description provided for @profile_email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profile_email;

  /// No description provided for @profile_address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get profile_address;

  /// No description provided for @profile_settings.
  ///
  /// In en, this message translates to:
  /// **'Application settings'**
  String get profile_settings;

  /// No description provided for @profile_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profile_language;

  /// No description provided for @profile_dari.
  ///
  /// In en, this message translates to:
  /// **'Dari (Persian)'**
  String get profile_dari;

  /// No description provided for @profile_pashto.
  ///
  /// In en, this message translates to:
  /// **'Pashto'**
  String get profile_pashto;

  /// No description provided for @profile_english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profile_english;

  /// No description provided for @profile_calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get profile_calendar;

  /// No description provided for @profile_shamsi.
  ///
  /// In en, this message translates to:
  /// **'Solar Hijri'**
  String get profile_shamsi;

  /// No description provided for @profile_gregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get profile_gregorian;

  /// No description provided for @profile_lunar.
  ///
  /// In en, this message translates to:
  /// **'Lunar Hijri'**
  String get profile_lunar;

  /// No description provided for @profile_direction.
  ///
  /// In en, this message translates to:
  /// **'Display direction'**
  String get profile_direction;

  /// No description provided for @profile_direction_help.
  ///
  /// In en, this message translates to:
  /// **'Display direction is independent of the language.'**
  String get profile_direction_help;

  /// No description provided for @profile_rtl.
  ///
  /// In en, this message translates to:
  /// **'Right to left'**
  String get profile_rtl;

  /// No description provided for @profile_ltr.
  ///
  /// In en, this message translates to:
  /// **'Left to right'**
  String get profile_ltr;

  /// No description provided for @profile_save.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profile_save;

  /// No description provided for @profile_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profile_cancel;

  /// No description provided for @profile_required.
  ///
  /// In en, this message translates to:
  /// **'Enter the organization name.'**
  String get profile_required;

  /// No description provided for @profile_too_long.
  ///
  /// In en, this message translates to:
  /// **'This value is too long.'**
  String get profile_too_long;

  /// No description provided for @profile_invalid_phone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get profile_invalid_phone;

  /// No description provided for @profile_invalid_email.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get profile_invalid_email;

  /// No description provided for @profile_saved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved on this device; awaiting sync.'**
  String get profile_saved;

  /// No description provided for @profile_synced.
  ///
  /// In en, this message translates to:
  /// **'Synchronized'**
  String get profile_synced;

  /// No description provided for @profile_pending.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device; awaiting sync'**
  String get profile_pending;

  /// No description provided for @profile_sync_failed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed. Changes remain saved on this device.'**
  String get profile_sync_failed;

  /// No description provided for @profile_save_failed.
  ///
  /// In en, this message translates to:
  /// **'Changes could not be saved. Review the fields and try again.'**
  String get profile_save_failed;

  /// No description provided for @profile_network_error.
  ///
  /// In en, this message translates to:
  /// **'Connection unavailable. Your saved information is still available.'**
  String get profile_network_error;

  /// No description provided for @profile_server_error.
  ///
  /// In en, this message translates to:
  /// **'The server could not update the details. Your local changes are preserved.'**
  String get profile_server_error;

  /// No description provided for @profile_permission_error.
  ///
  /// In en, this message translates to:
  /// **'Your session does not allow this change. Sign in again.'**
  String get profile_permission_error;

  /// No description provided for @profile_unsaved_title.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get profile_unsaved_title;

  /// No description provided for @profile_unsaved_message.
  ///
  /// In en, this message translates to:
  /// **'Discard changes to the organization details?'**
  String get profile_unsaved_message;

  /// No description provided for @profile_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue editing'**
  String get profile_continue;

  /// No description provided for @profile_discard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get profile_discard;

  /// No description provided for @profile_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get profile_retry;

  /// No description provided for @profile_refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh details'**
  String get profile_refresh;

  /// No description provided for @drawer_close.
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get drawer_close;

  /// No description provided for @drawer_theme.
  ///
  /// In en, this message translates to:
  /// **'Switch appearance'**
  String get drawer_theme;

  /// No description provided for @logout_title.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout_title;

  /// No description provided for @logout_message.
  ///
  /// In en, this message translates to:
  /// **'Sign out on this device? Saved offline data will be kept.'**
  String get logout_message;

  /// No description provided for @logout_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out. Try again.'**
  String get logout_failed;

  /// No description provided for @vehicle_plate.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get vehicle_plate;

  /// No description provided for @vehicle_code.
  ///
  /// In en, this message translates to:
  /// **'Registration code'**
  String get vehicle_code;

  /// No description provided for @vehicle_owner.
  ///
  /// In en, this message translates to:
  /// **'Vehicle owner'**
  String get vehicle_owner;

  /// No description provided for @vehicle_type.
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get vehicle_type;

  /// No description provided for @vehicle_unknown.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle_unknown;

  /// No description provided for @vehicle_truck.
  ///
  /// In en, this message translates to:
  /// **'Cargo truck'**
  String get vehicle_truck;

  /// No description provided for @vehicle_trailer.
  ///
  /// In en, this message translates to:
  /// **'Trailer'**
  String get vehicle_trailer;

  /// No description provided for @vehicle_tanker.
  ///
  /// In en, this message translates to:
  /// **'Tanker'**
  String get vehicle_tanker;

  /// No description provided for @vehicle_van.
  ///
  /// In en, this message translates to:
  /// **'Cargo van'**
  String get vehicle_van;

  /// No description provided for @vehicle_pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get vehicle_pickup;

  /// No description provided for @vehicle_tractor.
  ///
  /// In en, this message translates to:
  /// **'Tractor head'**
  String get vehicle_tractor;

  /// No description provided for @vehicle_container.
  ///
  /// In en, this message translates to:
  /// **'Container truck'**
  String get vehicle_container;

  /// No description provided for @vehicle_flatbed.
  ///
  /// In en, this message translates to:
  /// **'Flatbed'**
  String get vehicle_flatbed;

  /// No description provided for @vehicle_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get vehicle_other;

  /// No description provided for @vehicle_search.
  ///
  /// In en, this message translates to:
  /// **'Search plate, registration code or vehicle type'**
  String get vehicle_search;

  /// No description provided for @vehicle_load_error.
  ///
  /// In en, this message translates to:
  /// **'Vehicles could not be loaded. Try again.'**
  String get vehicle_load_error;

  /// No description provided for @vehicle_missing.
  ///
  /// In en, this message translates to:
  /// **'Saved vehicle'**
  String get vehicle_missing;

  /// No description provided for @assignment_add_driver.
  ///
  /// In en, this message translates to:
  /// **'+ Add driver'**
  String get assignment_add_driver;

  /// No description provided for @inspector_title.
  ///
  /// In en, this message translates to:
  /// **'Synchronization status'**
  String get inspector_title;

  /// No description provided for @inspector_access_title.
  ///
  /// In en, this message translates to:
  /// **'Developer diagnostics'**
  String get inspector_access_title;

  /// No description provided for @inspector_access_message.
  ///
  /// In en, this message translates to:
  /// **'Enter the existing developer password to inspect synchronization details.'**
  String get inspector_access_message;

  /// No description provided for @inspector_password.
  ///
  /// In en, this message translates to:
  /// **'Developer password'**
  String get inspector_password;

  /// No description provided for @inspector_unlock.
  ///
  /// In en, this message translates to:
  /// **'Open inspector'**
  String get inspector_unlock;

  /// No description provided for @inspector_wrong_password.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get inspector_wrong_password;

  /// No description provided for @inspector_relationships.
  ///
  /// In en, this message translates to:
  /// **'Related records'**
  String get inspector_relationships;

  /// No description provided for @inspector_parent.
  ///
  /// In en, this message translates to:
  /// **'Parent record'**
  String get inspector_parent;

  /// No description provided for @inspector_children.
  ///
  /// In en, this message translates to:
  /// **'Child records'**
  String get inspector_children;

  /// No description provided for @inspector_ack.
  ///
  /// In en, this message translates to:
  /// **'Queue acknowledgment only; related records have their own sync status.'**
  String get inspector_ack;

  /// No description provided for @inspector_aggregate_ready.
  ///
  /// In en, this message translates to:
  /// **'All supported related records are synchronized.'**
  String get inspector_aggregate_ready;

  /// No description provided for @inspector_aggregate_pending.
  ///
  /// In en, this message translates to:
  /// **'Some related records still need synchronization or review.'**
  String get inspector_aggregate_pending;

  /// No description provided for @inspector_missing.
  ///
  /// In en, this message translates to:
  /// **'Related record is missing locally'**
  String get inspector_missing;

  /// No description provided for @inspector_search.
  ///
  /// In en, this message translates to:
  /// **'Search entity, name or identifier'**
  String get inspector_search;

  /// No description provided for @inspector_remove_confirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this failed queue operation? Its local record will be kept.'**
  String get inspector_remove_confirm;

  /// No description provided for @inspector_last_success.
  ///
  /// In en, this message translates to:
  /// **'Last successful run'**
  String get inspector_last_success;

  /// No description provided for @inspector_live_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Live server verification was not performed.'**
  String get inspector_live_unavailable;

  /// No description provided for @sessionDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices & Active Sessions'**
  String get sessionDevicesTitle;

  /// No description provided for @recoveryForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get recoveryForgotPassword;

  /// No description provided for @recoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Account recovery'**
  String get recoveryTitle;

  /// No description provided for @recoveryRequest.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get recoveryRequest;

  /// No description provided for @recoveryRequestHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email to request a reset link.'**
  String get recoveryRequestHint;

  /// No description provided for @recoveryEmail.
  ///
  /// In en, this message translates to:
  /// **'Account email'**
  String get recoveryEmail;

  /// No description provided for @recoveryInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get recoveryInvalidEmail;

  /// No description provided for @recoverySend.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get recoverySend;

  /// No description provided for @recoverySent.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get recoverySent;

  /// No description provided for @recoverySentHint.
  ///
  /// In en, this message translates to:
  /// **'If this email belongs to an eligible account, recovery instructions will arrive. Check your spam folder too.'**
  String get recoverySentHint;

  /// No description provided for @recoveryNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Create a new password'**
  String get recoveryNewPassword;

  /// No description provided for @recoveryPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a strong, unique password.'**
  String get recoveryPasswordHint;

  /// No description provided for @recoveryPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get recoveryPassword;

  /// No description provided for @recoveryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get recoveryConfirm;

  /// No description provided for @recoveryTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 12 characters.'**
  String get recoveryTooShort;

  /// No description provided for @recoveryMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords must match.'**
  String get recoveryMismatch;

  /// No description provided for @recoverySave.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get recoverySave;

  /// No description provided for @recoverySuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get recoverySuccess;

  /// No description provided for @recoverySuccessHint.
  ///
  /// In en, this message translates to:
  /// **'You can now sign in with your new password.'**
  String get recoverySuccessHint;

  /// No description provided for @recoveryExpired.
  ///
  /// In en, this message translates to:
  /// **'This link is invalid or expired'**
  String get recoveryExpired;

  /// No description provided for @recoveryExpiredHint.
  ///
  /// In en, this message translates to:
  /// **'Request a new link to continue.'**
  String get recoveryExpiredHint;

  /// No description provided for @recoveryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Email is temporarily unavailable. Try again later.'**
  String get recoveryUnavailable;

  /// No description provided for @recoveryLimit.
  ///
  /// In en, this message translates to:
  /// **'You can change your password only three times per day.'**
  String get recoveryLimit;

  /// No description provided for @recoveryFailed.
  ///
  /// In en, this message translates to:
  /// **'The request could not be completed. Try again.'**
  String get recoveryFailed;

  /// No description provided for @recoveryTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Request a new link'**
  String get recoveryTryAgain;

  /// No description provided for @recoveryBack.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get recoveryBack;

  /// No description provided for @sessionCurrentDevice.
  ///
  /// In en, this message translates to:
  /// **'Current device'**
  String get sessionCurrentDevice;

  /// No description provided for @sessionLastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active'**
  String get sessionLastActive;

  /// No description provided for @sessionSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get sessionSignedIn;

  /// No description provided for @sessionTerminate.
  ///
  /// In en, this message translates to:
  /// **'Terminate session'**
  String get sessionTerminate;

  /// No description provided for @sessionTerminateOthers.
  ///
  /// In en, this message translates to:
  /// **'Terminate other sessions'**
  String get sessionTerminateOthers;

  /// No description provided for @sessionTerminateUser.
  ///
  /// In en, this message translates to:
  /// **'Sign out this user everywhere'**
  String get sessionTerminateUser;

  /// No description provided for @sessionConfirmUser.
  ///
  /// In en, this message translates to:
  /// **'Sign out this user on all devices?'**
  String get sessionConfirmUser;

  /// No description provided for @sessionConfirmTerminate.
  ///
  /// In en, this message translates to:
  /// **'Sign out this device?'**
  String get sessionConfirmTerminate;

  /// No description provided for @sessionConfirmOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out all other devices?'**
  String get sessionConfirmOthers;

  /// No description provided for @sessionNoDevices.
  ///
  /// In en, this message translates to:
  /// **'No sessions found.'**
  String get sessionNoDevices;

  /// No description provided for @sessionLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load sessions.'**
  String get sessionLoadFailed;

  /// No description provided for @sessionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get sessionRetry;

  /// No description provided for @sessionUnknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get sessionUnknownDevice;

  /// No description provided for @sessionAndroidDevice.
  ///
  /// In en, this message translates to:
  /// **'Android device'**
  String get sessionAndroidDevice;

  /// No description provided for @sessionWindowsComputer.
  ///
  /// In en, this message translates to:
  /// **'Windows computer'**
  String get sessionWindowsComputer;

  /// No description provided for @sessionAppleDevice.
  ///
  /// In en, this message translates to:
  /// **'Apple device'**
  String get sessionAppleDevice;

  /// No description provided for @sessionWebBrowser.
  ///
  /// In en, this message translates to:
  /// **'Web browser'**
  String get sessionWebBrowser;

  /// No description provided for @sessionActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get sessionActive;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get sessionExpired;

  /// No description provided for @sessionRevoked.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get sessionRevoked;

  /// No description provided for @sessionTenantTitle.
  ///
  /// In en, this message translates to:
  /// **'Company devices'**
  String get sessionTenantTitle;

  /// No description provided for @sessionNoTenant.
  ///
  /// In en, this message translates to:
  /// **'No company sessions found.'**
  String get sessionNoTenant;

  /// No description provided for @sessionMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get sessionMore;

  /// No description provided for @sessionActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out this device. Try again.'**
  String get sessionActionFailed;

  /// No description provided for @sessionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get sessionCancel;

  /// No description provided for @sessionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get sessionConfirm;

  /// No description provided for @sessionTerminateCompany.
  ///
  /// In en, this message translates to:
  /// **'Sign out all company devices'**
  String get sessionTerminateCompany;

  /// No description provided for @sessionConfirmCompany.
  ///
  /// In en, this message translates to:
  /// **'Sign out everyone in this company?'**
  String get sessionConfirmCompany;

  /// No description provided for @sessionPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get sessionPassword;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'User invitations'**
  String get inviteTitle;

  /// No description provided for @inviteNew.
  ///
  /// In en, this message translates to:
  /// **'Invite a user'**
  String get inviteNew;

  /// No description provided for @inviteSend.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get inviteSend;

  /// No description provided for @inviteEmpty.
  ///
  /// In en, this message translates to:
  /// **'No invitations yet.'**
  String get inviteEmpty;

  /// No description provided for @inviteLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load invitations.'**
  String get inviteLoadFailed;

  /// No description provided for @inviteActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete this action. Try again.'**
  String get inviteActionFailed;

  /// No description provided for @invitePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get invitePending;

  /// No description provided for @inviteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get inviteAccepted;

  /// No description provided for @inviteDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get inviteDeclined;

  /// No description provided for @inviteExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get inviteExpired;

  /// No description provided for @inviteCanceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get inviteCanceled;

  /// No description provided for @inviteDate.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get inviteDate;

  /// No description provided for @inviteDeliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'Email delivery failed. You can resend the invitation.'**
  String get inviteDeliveryFailed;

  /// No description provided for @inviteResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get inviteResend;

  /// No description provided for @inviteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get inviteCancel;

  /// No description provided for @inviteConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation?'**
  String get inviteConfirmCancel;

  /// No description provided for @inviteConfirmCancelHint.
  ///
  /// In en, this message translates to:
  /// **'This link will stop working.'**
  String get inviteConfirmCancelHint;

  /// No description provided for @inviteNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get inviteNameRequired;

  /// No description provided for @inviteRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a role.'**
  String get inviteRoleRequired;

  /// No description provided for @inviteParty.
  ///
  /// In en, this message translates to:
  /// **'Linked party (optional)'**
  String get inviteParty;

  /// No description provided for @inviteNoParty.
  ///
  /// In en, this message translates to:
  /// **'No linked party'**
  String get inviteNoParty;

  /// No description provided for @passwordChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get passwordChangeTitle;

  /// No description provided for @passwordChangeHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm your current password, then enter the code sent to your email.'**
  String get passwordChangeHint;

  /// No description provided for @passwordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get passwordCurrent;

  /// No description provided for @passwordCurrentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get passwordCurrentRequired;

  /// No description provided for @passwordSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get passwordSendCode;

  /// No description provided for @passwordCodeSent.
  ///
  /// In en, this message translates to:
  /// **'A six-digit code was sent to your verified email.'**
  String get passwordCodeSent;

  /// No description provided for @passwordCode.
  ///
  /// In en, this message translates to:
  /// **'Email code'**
  String get passwordCode;

  /// No description provided for @passwordCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the six-digit code.'**
  String get passwordCodeRequired;

  /// No description provided for @passwordCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is invalid or expired.'**
  String get passwordCodeInvalid;

  /// No description provided for @passwordCurrentOrEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check your current password and email verification.'**
  String get passwordCurrentOrEmailInvalid;

  /// No description provided for @passwordWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait before trying again.'**
  String get passwordWait;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the six-digit code sent to your email to continue.'**
  String get verifyEmailHint;

  /// No description provided for @verifyEmailExpired.
  ///
  /// In en, this message translates to:
  /// **'This verification expired. Sign in again to get a new code.'**
  String get verifyEmailExpired;

  /// No description provided for @verifyEmailContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify and continue'**
  String get verifyEmailContinue;

  /// No description provided for @verifyEmailResend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get verifyEmailResend;

  /// No description provided for @authGoogleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get authGoogleSignIn;

  /// No description provided for @authGoogleAccount.
  ///
  /// In en, this message translates to:
  /// **'Google account'**
  String get authGoogleAccount;

  /// No description provided for @authGoogleLinked.
  ///
  /// In en, this message translates to:
  /// **'Your Google account is connected.'**
  String get authGoogleLinked;

  /// No description provided for @authGoogleUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Connect a Google account for faster sign-in.'**
  String get authGoogleUnlinked;

  /// No description provided for @authGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the Google connection. Try again.'**
  String get authGoogleFailed;

  /// No description provided for @authGooglePasswordInvalid.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect. Try again.'**
  String get authGooglePasswordInvalid;

  /// No description provided for @authGoogleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google connection is temporarily unavailable. Try again later.'**
  String get authGoogleUnavailable;

  /// No description provided for @authGoogleEmailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not send the security email. Try again later.'**
  String get authGoogleEmailUnavailable;

  /// No description provided for @authGoogleAccountDenied.
  ///
  /// In en, this message translates to:
  /// **'This Google account cannot be connected. Check that its email matches your verified account email.'**
  String get authGoogleAccountDenied;

  /// No description provided for @authGoogleAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'This Google account is already connected to another account.'**
  String get authGoogleAlreadyLinked;

  /// No description provided for @authGoogleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in did not finish. Try again.'**
  String get authGoogleSignInFailed;

  /// No description provided for @authGoogleNetworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the service. Check your connection and try again.'**
  String get authGoogleNetworkFailed;

  /// No description provided for @authGoogleConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect Google'**
  String get authGoogleConnect;

  /// No description provided for @authGoogleDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Google'**
  String get authGoogleDisconnect;

  /// No description provided for @designAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Design AI'**
  String get designAiTitle;

  /// No description provided for @designAiBrief.
  ///
  /// In en, this message translates to:
  /// **'Describe the design'**
  String get designAiBrief;

  /// No description provided for @designAiBriefHint.
  ///
  /// In en, this message translates to:
  /// **'For example, use subtle shadows and more space between cards.'**
  String get designAiBriefHint;

  /// No description provided for @designAiPrivate.
  ///
  /// In en, this message translates to:
  /// **'Use appearance details only. The description is sent to TypeSafe.'**
  String get designAiPrivate;

  /// No description provided for @designAiGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate design'**
  String get designAiGenerate;

  /// No description provided for @designAiApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved baseline'**
  String get designAiApproved;

  /// No description provided for @designAiCandidate.
  ///
  /// In en, this message translates to:
  /// **'Proposed design'**
  String get designAiCandidate;

  /// No description provided for @designAiPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview in app'**
  String get designAiPreview;

  /// No description provided for @designAiPreviewing.
  ///
  /// In en, this message translates to:
  /// **'Design preview'**
  String get designAiPreviewing;

  /// No description provided for @designAiStop.
  ///
  /// In en, this message translates to:
  /// **'End preview'**
  String get designAiStop;

  /// No description provided for @designAiApply.
  ///
  /// In en, this message translates to:
  /// **'Publish design'**
  String get designAiApply;

  /// No description provided for @designAiApplyMessage.
  ///
  /// In en, this message translates to:
  /// **'Everyone in this company will see the new design after refreshing.'**
  String get designAiApplyMessage;

  /// No description provided for @designAiRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore design'**
  String get designAiRestore;

  /// No description provided for @designAiRestoreMessage.
  ///
  /// In en, this message translates to:
  /// **'Restore this design for the whole company?'**
  String get designAiRestoreMessage;

  /// No description provided for @designAiVersions.
  ///
  /// In en, this message translates to:
  /// **'Saved versions'**
  String get designAiVersions;

  /// No description provided for @designAiCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current design'**
  String get designAiCurrent;

  /// No description provided for @designAiExport.
  ///
  /// In en, this message translates to:
  /// **'Copy configuration'**
  String get designAiExport;

  /// No description provided for @designAiCopied.
  ///
  /// In en, this message translates to:
  /// **'Design configuration copied'**
  String get designAiCopied;

  /// No description provided for @designAiDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard proposal'**
  String get designAiDiscard;

  /// No description provided for @designAiProtected.
  ///
  /// In en, this message translates to:
  /// **'Financial operation colors are protected.'**
  String get designAiProtected;

  /// No description provided for @designAiAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Some settings were adjusted to keep controls and cards readable.'**
  String get designAiAdjusted;

  /// No description provided for @designAiUncertain.
  ///
  /// In en, this message translates to:
  /// **'The approved settings were kept where Jev was uncertain.'**
  String get designAiUncertain;

  /// No description provided for @designAiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Design AI is unavailable. Refresh and try again.'**
  String get designAiUnavailable;

  /// No description provided for @designAiBriefError.
  ///
  /// In en, this message translates to:
  /// **'Enter a short description of the design.'**
  String get designAiBriefError;

  /// No description provided for @designAiPrivateError.
  ///
  /// In en, this message translates to:
  /// **'Remove contact details, identifiers or credentials from the description.'**
  String get designAiPrivateError;

  /// No description provided for @designAiUnclear.
  ///
  /// In en, this message translates to:
  /// **'Describe the colors, spacing or other visual details you want.'**
  String get designAiUnclear;

  /// No description provided for @designAiLimit.
  ///
  /// In en, this message translates to:
  /// **'Generation limit reached. Try again later.'**
  String get designAiLimit;

  /// No description provided for @designAiExpired.
  ///
  /// In en, this message translates to:
  /// **'This proposal is out of date. Refresh and generate a new design.'**
  String get designAiExpired;

  /// No description provided for @designAiDenied.
  ///
  /// In en, this message translates to:
  /// **'Only the company owner can publish designs.'**
  String get designAiDenied;

  /// No description provided for @designAiSampleForm.
  ///
  /// In en, this message translates to:
  /// **'Sample form'**
  String get designAiSampleForm;

  /// No description provided for @designAiSampleName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get designAiSampleName;

  /// No description provided for @designAiSamplePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get designAiSamplePhone;

  /// No description provided for @designAiSampleSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get designAiSampleSave;

  /// No description provided for @designAiSampleReceived.
  ///
  /// In en, this message translates to:
  /// **'Money received'**
  String get designAiSampleReceived;

  /// No description provided for @designAiSamplePaid.
  ///
  /// In en, this message translates to:
  /// **'Money paid'**
  String get designAiSamplePaid;

  /// No description provided for @designAiSampleExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get designAiSampleExpense;

  /// No description provided for @reportFamilyOperations.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get reportFamilyOperations;

  /// No description provided for @reportFamilyFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get reportFamilyFinance;

  /// No description provided for @reportFamilyManagement.
  ///
  /// In en, this message translates to:
  /// **'Management and analysis'**
  String get reportFamilyManagement;

  /// No description provided for @reportFamilyWorkforce.
  ///
  /// In en, this message translates to:
  /// **'Salaries and workers'**
  String get reportFamilyWorkforce;

  /// No description provided for @reportFamilySpecialist.
  ///
  /// In en, this message translates to:
  /// **'Specialist accounting'**
  String get reportFamilySpecialist;

  /// No description provided for @reportTitleCustody.
  ///
  /// In en, this message translates to:
  /// **'Cargo in company custody by owner'**
  String get reportTitleCustody;

  /// No description provided for @reportTitleShipment.
  ///
  /// In en, this message translates to:
  /// **'Shipment statement'**
  String get reportTitleShipment;

  /// No description provided for @reportTitleAgreements.
  ///
  /// In en, this message translates to:
  /// **'Freight and shipment agreements'**
  String get reportTitleAgreements;

  /// No description provided for @reportTitleCargoCosts.
  ///
  /// In en, this message translates to:
  /// **'Shipment costs'**
  String get reportTitleCargoCosts;

  /// No description provided for @reportTitleDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries, loss and damage'**
  String get reportTitleDeliveries;

  /// No description provided for @reportTitleTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip details'**
  String get reportTitleTrip;

  /// No description provided for @reportTitleTripMoney.
  ///
  /// In en, this message translates to:
  /// **'Trip income and expenses'**
  String get reportTitleTripMoney;

  /// No description provided for @reportTitleSharedCosts.
  ///
  /// In en, this message translates to:
  /// **'Shared trip and shipment costs'**
  String get reportTitleSharedCosts;

  /// No description provided for @reportTitleMonthCash.
  ///
  /// In en, this message translates to:
  /// **'This month’s cash and current balance'**
  String get reportTitleMonthCash;

  /// No description provided for @reportTitleTreasury.
  ///
  /// In en, this message translates to:
  /// **'Cashboxes and banks'**
  String get reportTitleTreasury;

  /// No description provided for @reportTitleIncome.
  ///
  /// In en, this message translates to:
  /// **'Company income and expenses'**
  String get reportTitleIncome;

  /// No description provided for @reportTitleCategories.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses by category'**
  String get reportTitleCategories;

  /// No description provided for @reportTitlePositions.
  ///
  /// In en, this message translates to:
  /// **'Receivables and debts'**
  String get reportTitlePositions;

  /// No description provided for @reportTitleExecutive.
  ///
  /// In en, this message translates to:
  /// **'Company overview'**
  String get reportTitleExecutive;

  /// No description provided for @reportTitleParties.
  ///
  /// In en, this message translates to:
  /// **'People and companies'**
  String get reportTitleParties;

  /// No description provided for @reportTitleFleet.
  ///
  /// In en, this message translates to:
  /// **'Drivers and vehicles'**
  String get reportTitleFleet;

  /// No description provided for @reportTitleRoutes.
  ///
  /// In en, this message translates to:
  /// **'Route analysis'**
  String get reportTitleRoutes;

  /// No description provided for @reportTitleExceptions.
  ///
  /// In en, this message translates to:
  /// **'Items to review'**
  String get reportTitleExceptions;

  /// No description provided for @reportTitleSalaries.
  ///
  /// In en, this message translates to:
  /// **'Salary report'**
  String get reportTitleSalaries;

  /// No description provided for @reportTitleWorkers.
  ///
  /// In en, this message translates to:
  /// **'Operational worker report'**
  String get reportTitleWorkers;

  /// No description provided for @reportTitleLedger.
  ///
  /// In en, this message translates to:
  /// **'Journal, general ledger and trial balance'**
  String get reportTitleLedger;

  /// No description provided for @jevPersonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Jev / TypeSafe AI token'**
  String get jevPersonalTitle;

  /// No description provided for @jevMode.
  ///
  /// In en, this message translates to:
  /// **'Generation mode'**
  String get jevMode;

  /// No description provided for @jevServerMode.
  ///
  /// In en, this message translates to:
  /// **'Company server'**
  String get jevServerMode;

  /// No description provided for @jevPersonalMode.
  ///
  /// In en, this message translates to:
  /// **'Personal token on this device'**
  String get jevPersonalMode;

  /// No description provided for @jevToken.
  ///
  /// In en, this message translates to:
  /// **'Personal token'**
  String get jevToken;

  /// No description provided for @jevReplacement.
  ///
  /// In en, this message translates to:
  /// **'Replacement token'**
  String get jevReplacement;

  /// No description provided for @jevShow.
  ///
  /// In en, this message translates to:
  /// **'Show entered token'**
  String get jevShow;

  /// No description provided for @jevHide.
  ///
  /// In en, this message translates to:
  /// **'Hide entered token'**
  String get jevHide;

  /// No description provided for @jevSave.
  ///
  /// In en, this message translates to:
  /// **'Save token'**
  String get jevSave;

  /// No description provided for @jevTest.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get jevTest;

  /// No description provided for @jevDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete token'**
  String get jevDelete;

  /// No description provided for @jevMissing.
  ///
  /// In en, this message translates to:
  /// **'Save a personal token to continue.'**
  String get jevMissing;

  /// No description provided for @jevSaved.
  ///
  /// In en, this message translates to:
  /// **'Token saved on this device'**
  String get jevSaved;

  /// No description provided for @jevConnected.
  ///
  /// In en, this message translates to:
  /// **'TypeSafe AI connection verified'**
  String get jevConnected;

  /// No description provided for @jevInvalidToken.
  ///
  /// In en, this message translates to:
  /// **'The token format is invalid.'**
  String get jevInvalidToken;

  /// No description provided for @jevAuthentication.
  ///
  /// In en, this message translates to:
  /// **'TypeSafe AI rejected the token. Replace it and try again.'**
  String get jevAuthentication;

  /// No description provided for @jevRateLimit.
  ///
  /// In en, this message translates to:
  /// **'TypeSafe AI reached its request limit. Try again later.'**
  String get jevRateLimit;

  /// No description provided for @jevNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach TypeSafe AI. Check your connection.'**
  String get jevNetwork;

  /// No description provided for @jevResponse.
  ///
  /// In en, this message translates to:
  /// **'TypeSafe AI returned an unsupported response.'**
  String get jevResponse;

  /// No description provided for @jevInvalidDesign.
  ///
  /// In en, this message translates to:
  /// **'The proposed design did not pass validation.'**
  String get jevInvalidDesign;

  /// No description provided for @jevStorage.
  ///
  /// In en, this message translates to:
  /// **'This device could not access secure storage.'**
  String get jevStorage;

  /// No description provided for @jevApply.
  ///
  /// In en, this message translates to:
  /// **'Apply on this device'**
  String get jevApply;

  /// No description provided for @jevApplyMessage.
  ///
  /// In en, this message translates to:
  /// **'Apply this design on your device only?'**
  String get jevApplyMessage;

  /// No description provided for @jevLocalActive.
  ///
  /// In en, this message translates to:
  /// **'A local design is active on this device.'**
  String get jevLocalActive;

  /// No description provided for @jevRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore previous device design'**
  String get jevRestore;

  /// No description provided for @jevReset.
  ///
  /// In en, this message translates to:
  /// **'Reset personal Jev settings'**
  String get jevReset;

  /// No description provided for @jevResetMessage.
  ///
  /// In en, this message translates to:
  /// **'Clear the personal token and saved device designs?'**
  String get jevResetMessage;

  /// No description provided for @fleetLiveLocations.
  ///
  /// In en, this message translates to:
  /// **'Live fleet locations'**
  String get fleetLiveLocations;

  /// No description provided for @fleetNoActiveTrips.
  ///
  /// In en, this message translates to:
  /// **'No active vehicles yet'**
  String get fleetNoActiveTrips;

  /// No description provided for @fleetLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh vehicle locations.'**
  String get fleetLoadFailed;

  /// No description provided for @fleetLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get fleetLastSeen;

  /// No description provided for @fleetStale.
  ///
  /// In en, this message translates to:
  /// **'Location is old'**
  String get fleetStale;

  /// No description provided for @fleetOpenTrip.
  ///
  /// In en, this message translates to:
  /// **'Open trip'**
  String get fleetOpenTrip;

  /// No description provided for @portalTripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip details'**
  String get portalTripDetails;

  /// No description provided for @portalStatusHistory.
  ///
  /// In en, this message translates to:
  /// **'Shipment progress'**
  String get portalStatusHistory;

  /// No description provided for @portalReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get portalReceipts;

  /// No description provided for @portalReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get portalReceipt;

  /// No description provided for @partyImportedHistorySeparate.
  ///
  /// In en, this message translates to:
  /// **'Show in a separate tab'**
  String get partyImportedHistorySeparate;

  /// No description provided for @partyShowDocumentCreator.
  ///
  /// In en, this message translates to:
  /// **'Show document creator'**
  String get partyShowDocumentCreator;

  /// No description provided for @partyImportedPreferenceSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save this preference. Try again.'**
  String get partyImportedPreferenceSaveFailed;

  /// No description provided for @partyShareBalance.
  ///
  /// In en, this message translates to:
  /// **'Share balance'**
  String get partyShareBalance;

  /// No description provided for @partyEditShareGreeting.
  ///
  /// In en, this message translates to:
  /// **'Edit share greeting'**
  String get partyEditShareGreeting;

  /// No description provided for @partyShareDetails.
  ///
  /// In en, this message translates to:
  /// **'Share details'**
  String get partyShareDetails;

  /// No description provided for @partyShareGreetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Share greeting'**
  String get partyShareGreetingTitle;

  /// No description provided for @partyShareGreetingLabel.
  ///
  /// In en, this message translates to:
  /// **'Greeting'**
  String get partyShareGreetingLabel;

  /// No description provided for @partyShareGreetingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the greeting.'**
  String get partyShareGreetingSaveFailed;

  /// No description provided for @partyImportedAccountHistory.
  ///
  /// In en, this message translates to:
  /// **'Imported account history'**
  String get partyImportedAccountHistory;

  /// No description provided for @partyBalanceTheyOwe.
  ///
  /// In en, this message translates to:
  /// **'Balance (they owe us)'**
  String get partyBalanceTheyOwe;

  /// No description provided for @partyBalanceWeOwe.
  ///
  /// In en, this message translates to:
  /// **'Balance (we owe them)'**
  String get partyBalanceWeOwe;

  /// No description provided for @partyTheyOweUs.
  ///
  /// In en, this message translates to:
  /// **'They owe us'**
  String get partyTheyOweUs;

  /// No description provided for @partyWeOweThem.
  ///
  /// In en, this message translates to:
  /// **'We owe them'**
  String get partyWeOweThem;

  /// No description provided for @partyShareDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get partyShareDetailsLabel;

  /// No description provided for @partyShareBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get partyShareBalanceLabel;

  /// No description provided for @partyShareDear.
  ///
  /// In en, this message translates to:
  /// **'Dear {name}'**
  String partyShareDear(String name);

  /// No description provided for @branchLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get branchLabel;

  /// No description provided for @branchMain.
  ///
  /// In en, this message translates to:
  /// **'Main branch'**
  String get branchMain;

  /// No description provided for @branchManagement.
  ///
  /// In en, this message translates to:
  /// **'Branch management'**
  String get branchManagement;

  /// No description provided for @branchCreate.
  ///
  /// In en, this message translates to:
  /// **'Create branch'**
  String get branchCreate;

  /// No description provided for @branchRename.
  ///
  /// In en, this message translates to:
  /// **'Rename branch'**
  String get branchRename;

  /// No description provided for @branchArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive branch'**
  String get branchArchive;

  /// No description provided for @branchArchiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive this branch?'**
  String get branchArchiveConfirm;

  /// No description provided for @branchInUse.
  ///
  /// In en, this message translates to:
  /// **'A branch with users, pending invitations or financial records cannot be archived.'**
  String get branchInUse;

  /// No description provided for @branchName.
  ///
  /// In en, this message translates to:
  /// **'Branch name'**
  String get branchName;

  /// No description provided for @branchSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch active branch'**
  String get branchSwitch;

  /// No description provided for @branchTransferUser.
  ///
  /// In en, this message translates to:
  /// **'Transfer to another branch'**
  String get branchTransferUser;

  /// No description provided for @branchTransferPrompt.
  ///
  /// In en, this message translates to:
  /// **'This user will sign in again to work in the new branch.'**
  String get branchTransferPrompt;

  /// No description provided for @branchCommandFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the request. Check your connection and try again.'**
  String get branchCommandFailed;

  /// No description provided for @branchRemittances.
  ///
  /// In en, this message translates to:
  /// **'Inter-branch remittances'**
  String get branchRemittances;

  /// No description provided for @branchSendRemittance.
  ///
  /// In en, this message translates to:
  /// **'Send remittance'**
  String get branchSendRemittance;

  /// No description provided for @branchReceiveRemittance.
  ///
  /// In en, this message translates to:
  /// **'Confirm receipt'**
  String get branchReceiveRemittance;

  /// No description provided for @branchReturnRemittance.
  ///
  /// In en, this message translates to:
  /// **'Confirm return of funds'**
  String get branchReturnRemittance;

  /// No description provided for @branchConfirmPhysicalReceipt.
  ///
  /// In en, this message translates to:
  /// **'Confirm that the money has arrived in the selected treasury.'**
  String get branchConfirmPhysicalReceipt;

  /// No description provided for @branchConfirmPhysicalReturn.
  ///
  /// In en, this message translates to:
  /// **'Confirm that the money has returned to this branch.'**
  String get branchConfirmPhysicalReturn;

  /// No description provided for @branchRemittancePending.
  ///
  /// In en, this message translates to:
  /// **'Pending receipt'**
  String get branchRemittancePending;

  /// No description provided for @branchRemittanceReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get branchRemittanceReceived;

  /// No description provided for @branchRemittanceReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get branchRemittanceReturned;

  /// No description provided for @branchRemittanceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No inter-branch remittances'**
  String get branchRemittanceEmpty;

  /// No description provided for @branchDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination branch'**
  String get branchDestination;

  /// No description provided for @treasuryCurrencyConversion.
  ///
  /// In en, this message translates to:
  /// **'Currency conversion'**
  String get treasuryCurrencyConversion;

  /// No description provided for @treasurySourceAmount.
  ///
  /// In en, this message translates to:
  /// **'Source amount'**
  String get treasurySourceAmount;

  /// No description provided for @treasuryReceivedAmount.
  ///
  /// In en, this message translates to:
  /// **'Received amount'**
  String get treasuryReceivedAmount;

  /// No description provided for @treasuryTransactionRate.
  ///
  /// In en, this message translates to:
  /// **'Conversion rate'**
  String get treasuryTransactionRate;

  /// No description provided for @branchCompanyReports.
  ///
  /// In en, this message translates to:
  /// **'Consolidated company reports'**
  String get branchCompanyReports;

  /// No description provided for @branchView.
  ///
  /// In en, this message translates to:
  /// **'View branches'**
  String get branchView;

  /// No description provided for @branchRemittanceView.
  ///
  /// In en, this message translates to:
  /// **'View inter-branch remittances'**
  String get branchRemittanceView;

  /// No description provided for @financeEditedLabel.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get financeEditedLabel;

  /// No description provided for @financeEditHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit history'**
  String get financeEditHistoryTitle;

  /// No description provided for @financeOriginalVersion.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get financeOriginalVersion;

  /// No description provided for @financeUpdatedVersion.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get financeUpdatedVersion;

  /// No description provided for @toastSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get toastSuccessTitle;

  /// No description provided for @toastErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get toastErrorTitle;

  /// No description provided for @toastInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get toastInfoTitle;

  /// No description provided for @toastWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get toastWarningTitle;

  /// No description provided for @toastLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Working on it…'**
  String get toastLoadingTitle;

  /// No description provided for @documentOpenFailedToast.
  ///
  /// In en, this message translates to:
  /// **'Could not open the document'**
  String get documentOpenFailedToast;

  /// No description provided for @documentSaveFailedToast.
  ///
  /// In en, this message translates to:
  /// **'Could not save the document'**
  String get documentSaveFailedToast;

  /// No description provided for @documentSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Document saved in the application files.'**
  String get documentSavedToast;

  /// No description provided for @financeFullRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get financeFullRefund;

  /// No description provided for @financeVoid.
  ///
  /// In en, this message translates to:
  /// **'Void document'**
  String get financeVoid;

  /// No description provided for @financeRefundTo.
  ///
  /// In en, this message translates to:
  /// **'Refund to {name}'**
  String financeRefundTo(String name);

  /// No description provided for @financeRefundFrom.
  ///
  /// In en, this message translates to:
  /// **'Refund from {name}'**
  String financeRefundFrom(String name);

  /// No description provided for @financeActionReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get financeActionReason;

  /// No description provided for @financeActionReview.
  ///
  /// In en, this message translates to:
  /// **'Review account changes'**
  String get financeActionReview;

  /// No description provided for @financeActionConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Type «تایید» to confirm'**
  String get financeActionConfirmation;

  /// No description provided for @financeRefundSaved.
  ///
  /// In en, this message translates to:
  /// **'Refund recorded'**
  String get financeRefundSaved;

  /// No description provided for @financeVoidSaved.
  ///
  /// In en, this message translates to:
  /// **'Document voided'**
  String get financeVoidSaved;

  /// No description provided for @financeVoidStatus.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get financeVoidStatus;

  /// No description provided for @financeActionTreasuryImpact.
  ///
  /// In en, this message translates to:
  /// **'Cash and bank balances'**
  String get financeActionTreasuryImpact;

  /// No description provided for @financeActionPartyImpact.
  ///
  /// In en, this message translates to:
  /// **'Party balance'**
  String get financeActionPartyImpact;

  /// No description provided for @financeActionNoBalanceChange.
  ///
  /// In en, this message translates to:
  /// **'No party or treasury balance changes'**
  String get financeActionNoBalanceChange;

  /// No description provided for @desktopTitleBarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Transit and accounting management'**
  String get desktopTitleBarSubtitle;

  /// No description provided for @desktopWindowMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get desktopWindowMinimize;

  /// No description provided for @desktopWindowMaximize.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get desktopWindowMaximize;

  /// No description provided for @desktopWindowRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get desktopWindowRestore;

  /// No description provided for @desktopWindowClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get desktopWindowClose;

  /// No description provided for @desktopShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get desktopShortcutsTitle;

  /// No description provided for @desktopShortcutsDescription.
  ///
  /// In en, this message translates to:
  /// **'These keys use their physical keyboard positions, so they also work with Dari and Pashto layouts.'**
  String get desktopShortcutsDescription;

  /// No description provided for @desktopShortcutNewParty.
  ///
  /// In en, this message translates to:
  /// **'Create a party'**
  String get desktopShortcutNewParty;

  /// No description provided for @desktopShortcutSearchParties.
  ///
  /// In en, this message translates to:
  /// **'Search parties'**
  String get desktopShortcutSearchParties;

  /// No description provided for @desktopShortcutLeftPanel.
  ///
  /// In en, this message translates to:
  /// **'Show or hide the left panel'**
  String get desktopShortcutLeftPanel;

  /// No description provided for @desktopShortcutRightPanel.
  ///
  /// In en, this message translates to:
  /// **'Show or hide the right panel'**
  String get desktopShortcutRightPanel;

  /// No description provided for @desktopShortcutBottomPanel.
  ///
  /// In en, this message translates to:
  /// **'Show or hide the bottom panel'**
  String get desktopShortcutBottomPanel;

  /// No description provided for @desktopShortcutZenMode.
  ///
  /// In en, this message translates to:
  /// **'Focus mode'**
  String get desktopShortcutZenMode;

  /// No description provided for @desktopShortcutResetLayout.
  ///
  /// In en, this message translates to:
  /// **'Reset workspace layout'**
  String get desktopShortcutResetLayout;

  /// No description provided for @desktopShortcutSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save shortcut settings. Try again.'**
  String get desktopShortcutSaveFailed;

  /// No description provided for @desktopPartyOpenFullDetails.
  ///
  /// In en, this message translates to:
  /// **'Open full details'**
  String get desktopPartyOpenFullDetails;

  /// No description provided for @accountsTreasuryBalance.
  ///
  /// In en, this message translates to:
  /// **'Cash and bank balance'**
  String get accountsTreasuryBalance;

  /// No description provided for @accountsBalanceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Balance unavailable'**
  String get accountsBalanceUnavailable;

  /// No description provided for @accountsOwesUs.
  ///
  /// In en, this message translates to:
  /// **'Owed to us'**
  String get accountsOwesUs;

  /// No description provided for @accountsWeOwe.
  ///
  /// In en, this message translates to:
  /// **'We owe'**
  String get accountsWeOwe;

  /// No description provided for @accountsShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get accountsShowAll;

  /// No description provided for @accountsTreasuries.
  ///
  /// In en, this message translates to:
  /// **'Cash and banks'**
  String get accountsTreasuries;

  /// No description provided for @accountsCashBox.
  ///
  /// In en, this message translates to:
  /// **'Cash box'**
  String get accountsCashBox;

  /// No description provided for @accountsTreasuryTotal.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get accountsTreasuryTotal;

  /// No description provided for @accountsCounterparties.
  ///
  /// In en, this message translates to:
  /// **'Counterparties'**
  String get accountsCounterparties;

  /// No description provided for @accountsLatestOperations.
  ///
  /// In en, this message translates to:
  /// **'Latest operations'**
  String get accountsLatestOperations;

  /// No description provided for @accountsActivityDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view recent operations.'**
  String get accountsActivityDenied;

  /// No description provided for @accountsActivityLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading operations…'**
  String get accountsActivityLoading;

  /// No description provided for @accountsMoneyReceived.
  ///
  /// In en, this message translates to:
  /// **'Money received'**
  String get accountsMoneyReceived;

  /// No description provided for @accountsMoneyPaid.
  ///
  /// In en, this message translates to:
  /// **'Money paid'**
  String get accountsMoneyPaid;

  /// No description provided for @accountsMoneySpent.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get accountsMoneySpent;

  /// No description provided for @accountsTransferTreasuries.
  ///
  /// In en, this message translates to:
  /// **'Transfer between treasuries'**
  String get accountsTransferTreasuries;

  /// No description provided for @accountsMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get accountsMoreActions;

  /// No description provided for @accountsOpenFullAccount.
  ///
  /// In en, this message translates to:
  /// **'Open full account'**
  String get accountsOpenFullAccount;

  /// No description provided for @accountsPartyRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get accountsPartyRole;

  /// No description provided for @accountsCounterpartyDetails.
  ///
  /// In en, this message translates to:
  /// **'Account summary'**
  String get accountsCounterpartyDetails;

  /// No description provided for @accountsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get accountsReset;

  /// No description provided for @accountsSearchCounterparties.
  ///
  /// In en, this message translates to:
  /// **'Search counterparties'**
  String get accountsSearchCounterparties;

  /// No description provided for @accountsNoOutstandingBalances.
  ///
  /// In en, this message translates to:
  /// **'No outstanding balances'**
  String get accountsNoOutstandingBalances;

  /// No description provided for @accountsColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get accountsColumns;

  /// No description provided for @accountsRows.
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get accountsRows;

  /// No description provided for @accountsOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get accountsOf;

  /// No description provided for @accountsSelected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get accountsSelected;

  /// No description provided for @accountsNothingToShow.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show'**
  String get accountsNothingToShow;

  /// No description provided for @accountsChangeFilters.
  ///
  /// In en, this message translates to:
  /// **'Change the search or filters.'**
  String get accountsChangeFilters;

  /// No description provided for @accountsCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load this view'**
  String get accountsCouldNotLoad;

  /// No description provided for @accountsPossiblyOutdated.
  ///
  /// In en, this message translates to:
  /// **'Local data may be outdated'**
  String get accountsPossiblyOutdated;

  /// No description provided for @accountsMetadataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Information unavailable'**
  String get accountsMetadataUnavailable;

  /// No description provided for @accountsRowActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get accountsRowActions;

  /// No description provided for @accountsOpenDocument.
  ///
  /// In en, this message translates to:
  /// **'Open document'**
  String get accountsOpenDocument;

  /// No description provided for @accountsOperationType.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get accountsOperationType;

  /// No description provided for @accountsSubject.
  ///
  /// In en, this message translates to:
  /// **'Party or subject'**
  String get accountsSubject;

  /// No description provided for @accountsDocumentAmount.
  ///
  /// In en, this message translates to:
  /// **'Document amount'**
  String get accountsDocumentAmount;

  /// No description provided for @accountsPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get accountsPosted;

  /// No description provided for @accountsSynchronization.
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get accountsSynchronization;

  /// No description provided for @accountsRecordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get accountsRecordedBy;

  /// No description provided for @accountsDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get accountsDescription;

  /// No description provided for @accountsDocumentDetails.
  ///
  /// In en, this message translates to:
  /// **'Document summary'**
  String get accountsDocumentDetails;

  /// No description provided for @accountsDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get accountsDateRange;

  /// No description provided for @accountsCashOnly.
  ///
  /// In en, this message translates to:
  /// **'With cash movement'**
  String get accountsCashOnly;

  /// No description provided for @accountsSearchOperations.
  ///
  /// In en, this message translates to:
  /// **'Search operations'**
  String get accountsSearchOperations;

  /// No description provided for @accountsMatchingDocuments.
  ///
  /// In en, this message translates to:
  /// **'Matching documents'**
  String get accountsMatchingDocuments;

  /// No description provided for @accountsCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get accountsCashReceived;

  /// No description provided for @accountsCashPaid.
  ///
  /// In en, this message translates to:
  /// **'Cash paid'**
  String get accountsCashPaid;

  /// No description provided for @accountsPostedExpenses.
  ///
  /// In en, this message translates to:
  /// **'Posted expenses'**
  String get accountsPostedExpenses;

  /// No description provided for @accountsSourceTreasury.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get accountsSourceTreasury;

  /// No description provided for @accountsDestinationTreasury.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get accountsDestinationTreasury;

  /// No description provided for @accountsNoCashMovement.
  ///
  /// In en, this message translates to:
  /// **'No cash movement'**
  String get accountsNoCashMovement;

  /// No description provided for @freightSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Freight settings'**
  String get freightSettingsTitle;

  /// No description provided for @freightSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Cargo units, rates and item fields'**
  String get freightSettingsDescription;

  /// No description provided for @freightDefaultMethod.
  ///
  /// In en, this message translates to:
  /// **'Default pricing method'**
  String get freightDefaultMethod;

  /// No description provided for @freightMethodFixed.
  ///
  /// In en, this message translates to:
  /// **'Agreed amount'**
  String get freightMethodFixed;

  /// No description provided for @freightMethodAuto.
  ///
  /// In en, this message translates to:
  /// **'By cargo unit'**
  String get freightMethodAuto;

  /// No description provided for @freightMethodTon.
  ///
  /// In en, this message translates to:
  /// **'Per metric ton'**
  String get freightMethodTon;

  /// No description provided for @freightMethodKg.
  ///
  /// In en, this message translates to:
  /// **'Per kilogram'**
  String get freightMethodKg;

  /// No description provided for @freightMethodItem.
  ///
  /// In en, this message translates to:
  /// **'Per item'**
  String get freightMethodItem;

  /// No description provided for @freightMethodVehicle.
  ///
  /// In en, this message translates to:
  /// **'Whole vehicle'**
  String get freightMethodVehicle;

  /// No description provided for @freightMethodUnit.
  ///
  /// In en, this message translates to:
  /// **'Per unit'**
  String get freightMethodUnit;

  /// No description provided for @freightSettingsUnits.
  ///
  /// In en, this message translates to:
  /// **'Custom units'**
  String get freightSettingsUnits;

  /// No description provided for @freightSettingsRules.
  ///
  /// In en, this message translates to:
  /// **'Unit pricing rules'**
  String get freightSettingsRules;

  /// No description provided for @freightSettingsFields.
  ///
  /// In en, this message translates to:
  /// **'Item fields'**
  String get freightSettingsFields;

  /// No description provided for @freightDefinitionName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get freightDefinitionName;

  /// No description provided for @freightDefinitionType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get freightDefinitionType;

  /// No description provided for @freightUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Cargo unit'**
  String get freightUnitLabel;

  /// No description provided for @freightUnitAliases.
  ///
  /// In en, this message translates to:
  /// **'Other names (one per line)'**
  String get freightUnitAliases;

  /// No description provided for @freightUnitLimit128.
  ///
  /// In en, this message translates to:
  /// **'You can save up to 128 company units.'**
  String get freightUnitLimit128;

  /// No description provided for @freightUnitConversionLocked.
  ///
  /// In en, this message translates to:
  /// **'An issued unit keeps its conversion. Add a new unit for a different weight.'**
  String get freightUnitConversionLocked;

  /// No description provided for @freightDefaultRate.
  ///
  /// In en, this message translates to:
  /// **'Default rate (optional)'**
  String get freightDefaultRate;

  /// No description provided for @freightTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get freightTypeText;

  /// No description provided for @freightTypeNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get freightTypeNumber;

  /// No description provided for @freightTypeDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get freightTypeDate;

  /// No description provided for @freightTypeChoice.
  ///
  /// In en, this message translates to:
  /// **'Choice'**
  String get freightTypeChoice;

  /// No description provided for @freightDimensionCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get freightDimensionCount;

  /// No description provided for @freightDimensionMass.
  ///
  /// In en, this message translates to:
  /// **'Mass'**
  String get freightDimensionMass;

  /// No description provided for @freightDimensionVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get freightDimensionVolume;

  /// No description provided for @freightDimensionLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get freightDimensionLength;

  /// No description provided for @freightDimensionPackaging.
  ///
  /// In en, this message translates to:
  /// **'Packaging'**
  String get freightDimensionPackaging;

  /// No description provided for @freightChoiceOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get freightChoiceOptions;

  /// No description provided for @freightDefinitionArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get freightDefinitionArchived;

  /// No description provided for @freightArchiveDefinition.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get freightArchiveDefinition;

  /// No description provided for @freightRestoreDefinition.
  ///
  /// In en, this message translates to:
  /// **'Enable again'**
  String get freightRestoreDefinition;

  /// No description provided for @freightConfigUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Saved settings are kept.'**
  String get freightConfigUnavailable;

  /// No description provided for @freightConfigConflict.
  ///
  /// In en, this message translates to:
  /// **'Settings changed on another device. Load the latest to edit again.'**
  String get freightConfigConflict;

  /// No description provided for @freightConfigInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the fields, units and rates.'**
  String get freightConfigInvalid;

  /// No description provided for @freightConfigDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to change these settings.'**
  String get freightConfigDenied;

  /// No description provided for @freightConfigLoadLatest.
  ///
  /// In en, this message translates to:
  /// **'Load latest'**
  String get freightConfigLoadLatest;

  /// No description provided for @freightFieldChassis.
  ///
  /// In en, this message translates to:
  /// **'Chassis number'**
  String get freightFieldChassis;

  /// No description provided for @freightFieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get freightFieldModel;

  /// No description provided for @freightFieldColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get freightFieldColor;

  /// No description provided for @freightFieldContainer.
  ///
  /// In en, this message translates to:
  /// **'Container number'**
  String get freightFieldContainer;

  /// No description provided for @freightFieldMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get freightFieldMoveUp;

  /// No description provided for @freightFieldMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get freightFieldMoveDown;

  /// No description provided for @upd_windowsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Open Transity from its installed shortcut to manage updates.'**
  String get upd_windowsUnavailable;

  /// No description provided for @upd_windowsDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update…'**
  String get upd_windowsDownloading;

  /// No description provided for @upd_windowsVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying update…'**
  String get upd_windowsVerifying;

  /// No description provided for @upd_windowsReady.
  ///
  /// In en, this message translates to:
  /// **'Update is ready.'**
  String get upd_windowsReady;

  /// No description provided for @upd_windowsDeferred.
  ///
  /// In en, this message translates to:
  /// **'Restart was deferred. Finish your work and try again.'**
  String get upd_windowsDeferred;

  /// No description provided for @upd_windowsRestarting.
  ///
  /// In en, this message translates to:
  /// **'Preparing to restart…'**
  String get upd_windowsRestarting;

  /// No description provided for @upd_windowsAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatically download updates'**
  String get upd_windowsAutomatic;

  /// No description provided for @upd_windowsCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get upd_windowsCheckNow;

  /// No description provided for @upd_windowsRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart to update'**
  String get upd_windowsRestart;

  /// No description provided for @upd_windowsRestartConfirm.
  ///
  /// In en, this message translates to:
  /// **'Transity will save a local recovery copy and restart when your work is finished.'**
  String get upd_windowsRestartConfirm;

  /// No description provided for @documentLayoutCanvasMode.
  ///
  /// In en, this message translates to:
  /// **'Canvas mode'**
  String get documentLayoutCanvasMode;

  /// No description provided for @documentLayoutMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get documentLayoutMove;

  /// No description provided for @documentLayoutResize.
  ///
  /// In en, this message translates to:
  /// **'Resize'**
  String get documentLayoutResize;

  /// No description provided for @documentLayoutPan.
  ///
  /// In en, this message translates to:
  /// **'Pan / zoom'**
  String get documentLayoutPan;

  /// No description provided for @documentLayoutUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get documentLayoutUndo;

  /// No description provided for @documentLayoutRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get documentLayoutRedo;

  /// No description provided for @documentLayoutSnap.
  ///
  /// In en, this message translates to:
  /// **'Snap to alignment'**
  String get documentLayoutSnap;

  /// No description provided for @documentLayoutZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get documentLayoutZoom;

  /// No description provided for @documentLayoutZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get documentLayoutZoomIn;

  /// No description provided for @documentLayoutZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get documentLayoutZoomOut;

  /// No description provided for @documentLayoutFitPage.
  ///
  /// In en, this message translates to:
  /// **'Fit page'**
  String get documentLayoutFitPage;

  /// No description provided for @documentLayoutLayers.
  ///
  /// In en, this message translates to:
  /// **'Layers'**
  String get documentLayoutLayers;

  /// No description provided for @documentLayoutLayerActions.
  ///
  /// In en, this message translates to:
  /// **'Layer actions'**
  String get documentLayoutLayerActions;

  /// No description provided for @documentLayoutLayerEarlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier / behind'**
  String get documentLayoutLayerEarlier;

  /// No description provided for @documentLayoutLayerLater.
  ///
  /// In en, this message translates to:
  /// **'Move later / forward'**
  String get documentLayoutLayerLater;

  /// No description provided for @documentLayoutDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get documentLayoutDuplicate;

  /// No description provided for @documentLayoutUngroup.
  ///
  /// In en, this message translates to:
  /// **'Ungroup'**
  String get documentLayoutUngroup;

  /// No description provided for @documentLayoutAutoFlow.
  ///
  /// In en, this message translates to:
  /// **'Return to automatic flow'**
  String get documentLayoutAutoFlow;

  /// No description provided for @documentLayoutMoveRegion.
  ///
  /// In en, this message translates to:
  /// **'Move to region'**
  String get documentLayoutMoveRegion;

  /// No description provided for @documentLayoutGroupWith.
  ///
  /// In en, this message translates to:
  /// **'Group with…'**
  String get documentLayoutGroupWith;

  /// No description provided for @documentLayoutCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy element'**
  String get documentLayoutCopy;

  /// No description provided for @documentLayoutPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste element'**
  String get documentLayoutPaste;

  /// No description provided for @documentLayoutTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get documentLayoutTemplates;

  /// No description provided for @documentLayoutSessionOnly.
  ///
  /// In en, this message translates to:
  /// **'Temporary · lost when the designer closes'**
  String get documentLayoutSessionOnly;

  /// No description provided for @documentLayoutTemplateLibrary.
  ///
  /// In en, this message translates to:
  /// **'My templates'**
  String get documentLayoutTemplateLibrary;

  /// No description provided for @documentLayoutImportLayout.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get documentLayoutImportLayout;

  /// No description provided for @documentLayoutExportAi.
  ///
  /// In en, this message translates to:
  /// **'Export / AI'**
  String get documentLayoutExportAi;

  /// No description provided for @documentLayoutWorkingDraft.
  ///
  /// In en, this message translates to:
  /// **'Current draft'**
  String get documentLayoutWorkingDraft;

  /// No description provided for @documentLayoutKeepTemplate.
  ///
  /// In en, this message translates to:
  /// **'Keep as template'**
  String get documentLayoutKeepTemplate;

  /// No description provided for @documentLayoutNoTemplates.
  ///
  /// In en, this message translates to:
  /// **'No temporary templates yet.'**
  String get documentLayoutNoTemplates;

  /// No description provided for @documentLayoutTemplateName.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get documentLayoutTemplateName;

  /// No description provided for @documentLayoutTemplateNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of 1–60 characters.'**
  String get documentLayoutTemplateNameError;

  /// No description provided for @documentLayoutTemplateDuplicateName.
  ///
  /// In en, this message translates to:
  /// **'A template already has this name.'**
  String get documentLayoutTemplateDuplicateName;

  /// No description provided for @documentLayoutTemplateLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to 12 temporary templates.'**
  String get documentLayoutTemplateLimit;

  /// No description provided for @documentLayoutTemplateAssetLimit.
  ///
  /// In en, this message translates to:
  /// **'Template images exceed the 10 MB session limit.'**
  String get documentLayoutTemplateAssetLimit;

  /// No description provided for @documentLayoutTemplateMissing.
  ///
  /// In en, this message translates to:
  /// **'This template is no longer available.'**
  String get documentLayoutTemplateMissing;

  /// No description provided for @documentLayoutTemplateActions.
  ///
  /// In en, this message translates to:
  /// **'Template actions'**
  String get documentLayoutTemplateActions;

  /// No description provided for @documentLayoutOpenTemplate.
  ///
  /// In en, this message translates to:
  /// **'Open template'**
  String get documentLayoutOpenTemplate;

  /// No description provided for @documentLayoutOpenDefault.
  ///
  /// In en, this message translates to:
  /// **'Open default'**
  String get documentLayoutOpenDefault;

  /// No description provided for @documentLayoutSessionDefault.
  ///
  /// In en, this message translates to:
  /// **'Session default'**
  String get documentLayoutSessionDefault;

  /// No description provided for @documentLayoutSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Set temporary default'**
  String get documentLayoutSetDefault;

  /// No description provided for @documentLayoutClearDefault.
  ///
  /// In en, this message translates to:
  /// **'Clear default'**
  String get documentLayoutClearDefault;

  /// No description provided for @documentLayoutRenameTemplate.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get documentLayoutRenameTemplate;

  /// No description provided for @documentLayoutReplaceTemplate.
  ///
  /// In en, this message translates to:
  /// **'Replace with current draft'**
  String get documentLayoutReplaceTemplate;

  /// No description provided for @documentLayoutReplaceTemplateNote.
  ///
  /// In en, this message translates to:
  /// **'The stored temporary snapshot will be replaced. This does not change the current draft.'**
  String get documentLayoutReplaceTemplateNote;

  /// No description provided for @documentLayoutRemoveTemplate.
  ///
  /// In en, this message translates to:
  /// **'Remove template'**
  String get documentLayoutRemoveTemplate;

  /// No description provided for @documentLayoutRemoveTemplateNote.
  ///
  /// In en, this message translates to:
  /// **'Only this temporary template is removed; the current draft stays unchanged.'**
  String get documentLayoutRemoveTemplateNote;

  /// No description provided for @documentLayoutReplaceWorkingNote.
  ///
  /// In en, this message translates to:
  /// **'This replaces the working draft. Use Undo to recover the previous draft if it remains in history.'**
  String get documentLayoutReplaceWorkingNote;

  /// No description provided for @documentLayoutCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get documentLayoutCancelAction;

  /// No description provided for @documentLayoutImportNote.
  ///
  /// In en, this message translates to:
  /// **'Paste one version 1, 2 or 3 JSON object or a single JSON code block. Check the preview before applying.'**
  String get documentLayoutImportNote;

  /// No description provided for @documentLayoutPortableImportNote.
  ///
  /// In en, this message translates to:
  /// **'Paste one version 4 layout JSON object or a single JSON code block. Check the preview before applying.'**
  String get documentLayoutPortableImportNote;

  /// No description provided for @documentLayoutImportRejected.
  ///
  /// In en, this message translates to:
  /// **'Layout not accepted'**
  String get documentLayoutImportRejected;

  /// No description provided for @documentLayoutImportElement.
  ///
  /// In en, this message translates to:
  /// **'Element'**
  String get documentLayoutImportElement;

  /// No description provided for @documentLayoutCopyRepairReport.
  ///
  /// In en, this message translates to:
  /// **'Copy AI repair report'**
  String get documentLayoutCopyRepairReport;

  /// No description provided for @documentLayoutImportTooLargeRetry.
  ///
  /// In en, this message translates to:
  /// **'Edit the text or paste a smaller response to check again.'**
  String get documentLayoutImportTooLargeRetry;

  /// No description provided for @documentLayoutImportPreviousSection.
  ///
  /// In en, this message translates to:
  /// **'Previous section'**
  String get documentLayoutImportPreviousSection;

  /// No description provided for @documentLayoutImportNextSection.
  ///
  /// In en, this message translates to:
  /// **'Next section'**
  String get documentLayoutImportNextSection;

  /// No description provided for @documentLayoutImportSampleMissing.
  ///
  /// In en, this message translates to:
  /// **'Sample value unavailable'**
  String get documentLayoutImportSampleMissing;

  /// No description provided for @documentLayoutImportSampleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Sample list is empty'**
  String get documentLayoutImportSampleEmpty;

  /// No description provided for @documentLayoutImportSampleTruncated.
  ///
  /// In en, this message translates to:
  /// **'Sample preview is limited'**
  String get documentLayoutImportSampleTruncated;

  /// No description provided for @documentLayoutImportRule.
  ///
  /// In en, this message translates to:
  /// **'Allowed rule'**
  String get documentLayoutImportRule;

  /// No description provided for @documentLayoutJsonInput.
  ///
  /// In en, this message translates to:
  /// **'Layout JSON'**
  String get documentLayoutJsonInput;

  /// No description provided for @documentLayoutPasteJson.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get documentLayoutPasteJson;

  /// No description provided for @documentLayoutCheckJson.
  ///
  /// In en, this message translates to:
  /// **'Check layout'**
  String get documentLayoutCheckJson;

  /// No description provided for @documentLayoutJsonMalformed.
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON. Paste exactly one complete object or one JSON code block without extra text.'**
  String get documentLayoutJsonMalformed;

  /// No description provided for @documentLayoutJsonTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Layout exceeds the size or element limit.'**
  String get documentLayoutJsonTooLarge;

  /// No description provided for @documentLayoutJsonVersion.
  ///
  /// In en, this message translates to:
  /// **'Only schema versions 1, 2 and 3 are supported.'**
  String get documentLayoutJsonVersion;

  /// No description provided for @documentLayoutPortableJsonVersion.
  ///
  /// In en, this message translates to:
  /// **'This workspace accepts only schema version 4.'**
  String get documentLayoutPortableJsonVersion;

  /// No description provided for @documentLayoutJsonUnknownField.
  ///
  /// In en, this message translates to:
  /// **'Layout contains an unsupported field.'**
  String get documentLayoutJsonUnknownField;

  /// No description provided for @documentLayoutJsonInvalid.
  ///
  /// In en, this message translates to:
  /// **'A layout value is invalid or outside its range.'**
  String get documentLayoutJsonInvalid;

  /// No description provided for @documentLayoutJsonStructure.
  ///
  /// In en, this message translates to:
  /// **'Check element IDs, groups and allowed regions.'**
  String get documentLayoutJsonStructure;

  /// No description provided for @documentLayoutJsonMissingAsset.
  ///
  /// In en, this message translates to:
  /// **'An image reference is unavailable in the current draft.'**
  String get documentLayoutJsonMissingAsset;

  /// No description provided for @documentLayoutJsonStale.
  ///
  /// In en, this message translates to:
  /// **'The draft or input changed. Check again.'**
  String get documentLayoutJsonStale;

  /// No description provided for @documentLayoutValidPreview.
  ///
  /// In en, this message translates to:
  /// **'Layout verified · preview'**
  String get documentLayoutValidPreview;

  /// No description provided for @documentLayoutPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Sample preview only; review sizes and clipping before applying.'**
  String get documentLayoutPreviewNote;

  /// No description provided for @documentLayoutApplyLayout.
  ///
  /// In en, this message translates to:
  /// **'Apply layout'**
  String get documentLayoutApplyLayout;

  /// No description provided for @documentLayoutCopiedText.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get documentLayoutCopiedText;

  /// No description provided for @documentLayoutClipboardError.
  ///
  /// In en, this message translates to:
  /// **'Clipboard unavailable. Try again.'**
  String get documentLayoutClipboardError;

  /// No description provided for @documentLayoutClipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty.'**
  String get documentLayoutClipboardEmpty;

  /// No description provided for @documentLayoutExportLayout.
  ///
  /// In en, this message translates to:
  /// **'Export current layout'**
  String get documentLayoutExportLayout;

  /// No description provided for @documentLayoutExportNote.
  ///
  /// In en, this message translates to:
  /// **'JSON contains layout and literal text, but no image bytes. Review private text before sharing. Image references need their original local assets.'**
  String get documentLayoutExportNote;

  /// No description provided for @documentLayoutCopyJson.
  ///
  /// In en, this message translates to:
  /// **'Copy JSON'**
  String get documentLayoutCopyJson;

  /// No description provided for @documentLayoutAiTemplate.
  ///
  /// In en, this message translates to:
  /// **'Design with AI'**
  String get documentLayoutAiTemplate;

  /// No description provided for @documentLayoutAiNote.
  ///
  /// In en, this message translates to:
  /// **'The safe prompt supports legacy and typed sample layouts. Your draft, company data and images are not included.'**
  String get documentLayoutAiNote;

  /// No description provided for @documentLayoutAiSteps.
  ///
  /// In en, this message translates to:
  /// **'Copy prompt → paste into your AI → copy its JSON → import and review here. No automatic connection.'**
  String get documentLayoutAiSteps;

  /// No description provided for @documentLayoutCopyAiPrompt.
  ///
  /// In en, this message translates to:
  /// **'Copy AI prompt'**
  String get documentLayoutCopyAiPrompt;

  /// No description provided for @documentLayoutBlankLayout.
  ///
  /// In en, this message translates to:
  /// **'New blank layout'**
  String get documentLayoutBlankLayout;

  /// No description provided for @documentLayoutGallery.
  ///
  /// In en, this message translates to:
  /// **'Sample templates'**
  String get documentLayoutGallery;

  /// No description provided for @documentLayoutClassicManifest.
  ///
  /// In en, this message translates to:
  /// **'Classic freight manifest'**
  String get documentLayoutClassicManifest;

  /// No description provided for @documentLayoutModernManifest.
  ///
  /// In en, this message translates to:
  /// **'Modern freight manifest'**
  String get documentLayoutModernManifest;

  /// No description provided for @documentLayoutTableReport.
  ///
  /// In en, this message translates to:
  /// **'Tabular report'**
  String get documentLayoutTableReport;

  /// No description provided for @documentLayoutFormalReport.
  ///
  /// In en, this message translates to:
  /// **'Formal report'**
  String get documentLayoutFormalReport;

  /// No description provided for @documentLayoutInventoryList.
  ///
  /// In en, this message translates to:
  /// **'Inventory list'**
  String get documentLayoutInventoryList;

  /// No description provided for @documentLayoutMinimalDocument.
  ///
  /// In en, this message translates to:
  /// **'Minimal document'**
  String get documentLayoutMinimalDocument;

  /// No description provided for @documentLayoutSampleCompany.
  ///
  /// In en, this message translates to:
  /// **'Sample company'**
  String get documentLayoutSampleCompany;

  /// No description provided for @documentLayoutSampleDriver.
  ///
  /// In en, this message translates to:
  /// **'Sample driver'**
  String get documentLayoutSampleDriver;

  /// No description provided for @documentLayoutSampleOrigin.
  ///
  /// In en, this message translates to:
  /// **'Sample origin'**
  String get documentLayoutSampleOrigin;

  /// No description provided for @documentLayoutSampleDestination.
  ///
  /// In en, this message translates to:
  /// **'Sample destination'**
  String get documentLayoutSampleDestination;

  /// No description provided for @documentLayoutSampleItemOne.
  ///
  /// In en, this message translates to:
  /// **'Cartons'**
  String get documentLayoutSampleItemOne;

  /// No description provided for @documentLayoutSampleItemTwo.
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get documentLayoutSampleItemTwo;

  /// No description provided for @documentLayoutSampleUnitOne.
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get documentLayoutSampleUnitOne;

  /// No description provided for @documentLayoutSampleUnitTwo.
  ///
  /// In en, this message translates to:
  /// **'box'**
  String get documentLayoutSampleUnitTwo;

  /// No description provided for @documentLayoutSampleDescription.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get documentLayoutSampleDescription;

  /// No description provided for @documentLayoutSampleSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject / reference'**
  String get documentLayoutSampleSubject;

  /// No description provided for @documentLayoutSampleNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes and remarks'**
  String get documentLayoutSampleNotes;

  /// No description provided for @documentLayoutAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get documentLayoutAdvanced;

  /// No description provided for @documentLayoutSpecimenPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview template'**
  String get documentLayoutSpecimenPreview;

  /// No description provided for @documentLayoutSpecimenNote.
  ///
  /// In en, this message translates to:
  /// **'A new editable draft with sample data only.'**
  String get documentLayoutSpecimenNote;

  /// No description provided for @documentLayoutHeightMode.
  ///
  /// In en, this message translates to:
  /// **'Height mode'**
  String get documentLayoutHeightMode;

  /// No description provided for @documentLayoutFixedHeight.
  ///
  /// In en, this message translates to:
  /// **'Fixed height'**
  String get documentLayoutFixedHeight;

  /// No description provided for @documentLayoutMinimumHeight.
  ///
  /// In en, this message translates to:
  /// **'Minimum height (mm)'**
  String get documentLayoutMinimumHeight;

  /// No description provided for @documentLayoutAutoHeight.
  ///
  /// In en, this message translates to:
  /// **'Fit content'**
  String get documentLayoutAutoHeight;

  /// No description provided for @documentLayoutGap.
  ///
  /// In en, this message translates to:
  /// **'Gap (mm)'**
  String get documentLayoutGap;

  /// No description provided for @documentLayoutCornerRadius.
  ///
  /// In en, this message translates to:
  /// **'Corner radius (mm)'**
  String get documentLayoutCornerRadius;

  /// No description provided for @documentLayoutCrossAlignment.
  ///
  /// In en, this message translates to:
  /// **'Vertical alignment'**
  String get documentLayoutCrossAlignment;

  /// No description provided for @documentLayoutMoveToGroup.
  ///
  /// In en, this message translates to:
  /// **'Move into group'**
  String get documentLayoutMoveToGroup;

  /// No description provided for @documentLayoutRootLayer.
  ///
  /// In en, this message translates to:
  /// **'Region root'**
  String get documentLayoutRootLayer;

  /// No description provided for @documentLayoutTypedAuthoringNote.
  ///
  /// In en, this message translates to:
  /// **'Typed sample layout. Full data and style editing is planned for the next editor stage.'**
  String get documentLayoutTypedAuthoringNote;

  /// No description provided for @documentLayoutRepeatedSample.
  ///
  /// In en, this message translates to:
  /// **'Repeated sample group'**
  String get documentLayoutRepeatedSample;

  /// No description provided for @documentLayoutDataWarning.
  ///
  /// In en, this message translates to:
  /// **'Sample data missing, incompatible or limited'**
  String get documentLayoutDataWarning;

  /// No description provided for @documentLayoutDataSource.
  ///
  /// In en, this message translates to:
  /// **'Sample source'**
  String get documentLayoutDataSource;

  /// No description provided for @documentLayoutSampleCargo.
  ///
  /// In en, this message translates to:
  /// **'Cargo items'**
  String get documentLayoutSampleCargo;

  /// No description provided for @documentLayoutSampleTransactions.
  ///
  /// In en, this message translates to:
  /// **'Sample transactions'**
  String get documentLayoutSampleTransactions;

  /// No description provided for @documentLayoutSampleSummaries.
  ///
  /// In en, this message translates to:
  /// **'Sample summaries'**
  String get documentLayoutSampleSummaries;

  /// No description provided for @documentLayoutNoData.
  ///
  /// In en, this message translates to:
  /// **'Original content'**
  String get documentLayoutNoData;

  /// No description provided for @documentLayoutScalarFields.
  ///
  /// In en, this message translates to:
  /// **'Document fields'**
  String get documentLayoutScalarFields;

  /// No description provided for @documentLayoutRowFields.
  ///
  /// In en, this message translates to:
  /// **'Fields in each row'**
  String get documentLayoutRowFields;

  /// No description provided for @documentLayoutAuthoringRejected.
  ///
  /// In en, this message translates to:
  /// **'This change is not valid for the current layout. Check the group or data settings.'**
  String get documentLayoutAuthoringRejected;

  /// No description provided for @documentLayoutAddColumn.
  ///
  /// In en, this message translates to:
  /// **'Add column'**
  String get documentLayoutAddColumn;

  /// No description provided for @documentLayoutFixedWidth.
  ///
  /// In en, this message translates to:
  /// **'Fixed width (mm)'**
  String get documentLayoutFixedWidth;

  /// No description provided for @documentLayoutColumnHeading.
  ///
  /// In en, this message translates to:
  /// **'Column title'**
  String get documentLayoutColumnHeading;

  /// No description provided for @documentLayoutHeaderStyle.
  ///
  /// In en, this message translates to:
  /// **'Header appearance'**
  String get documentLayoutHeaderStyle;

  /// No description provided for @documentLayoutBodyStyle.
  ///
  /// In en, this message translates to:
  /// **'Cell appearance'**
  String get documentLayoutBodyStyle;

  /// No description provided for @documentLayoutLineHeight.
  ///
  /// In en, this message translates to:
  /// **'Line spacing'**
  String get documentLayoutLineHeight;

  /// No description provided for @documentLayoutWrapText.
  ///
  /// In en, this message translates to:
  /// **'Wrap long text'**
  String get documentLayoutWrapText;

  /// No description provided for @documentLayoutMaxLines.
  ///
  /// In en, this message translates to:
  /// **'Maximum lines (0 = automatic)'**
  String get documentLayoutMaxLines;

  /// No description provided for @documentLayoutOverflowClip.
  ///
  /// In en, this message translates to:
  /// **'Clip extra text'**
  String get documentLayoutOverflowClip;

  /// No description provided for @documentLayoutOverflowEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Show ellipsis'**
  String get documentLayoutOverflowEllipsis;

  /// No description provided for @documentLayoutInheritStyle.
  ///
  /// In en, this message translates to:
  /// **'Reset to original style'**
  String get documentLayoutInheritStyle;

  /// No description provided for @documentLayoutPageFlow.
  ///
  /// In en, this message translates to:
  /// **'Page arrangement'**
  String get documentLayoutPageFlow;

  /// No description provided for @documentLayoutKeepTogether.
  ///
  /// In en, this message translates to:
  /// **'Keep together'**
  String get documentLayoutKeepTogether;

  /// No description provided for @documentLayoutBreakBefore.
  ///
  /// In en, this message translates to:
  /// **'New page before'**
  String get documentLayoutBreakBefore;

  /// No description provided for @documentLayoutBreakAfter.
  ///
  /// In en, this message translates to:
  /// **'New page after'**
  String get documentLayoutBreakAfter;

  /// No description provided for @documentLayoutChangeSource.
  ///
  /// In en, this message translates to:
  /// **'Replace sample source'**
  String get documentLayoutChangeSource;

  /// No description provided for @documentLayoutReplaceSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Changing this source replaces its column setup or conditions. Undo restores the previous setup.'**
  String get documentLayoutReplaceSourceNote;

  /// No description provided for @documentLayoutRepeatColumnNote.
  ///
  /// In en, this message translates to:
  /// **'Choose vertical arrangement before repeating this group.'**
  String get documentLayoutRepeatColumnNote;

  /// No description provided for @documentLayoutApplyChange.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get documentLayoutApplyChange;

  /// No description provided for @documentLayoutInvalidValue.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid value'**
  String get documentLayoutInvalidValue;

  /// No description provided for @documentLayoutValueFormat.
  ///
  /// In en, this message translates to:
  /// **'Value display'**
  String get documentLayoutValueFormat;

  /// No description provided for @documentLayoutStandardFormat.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get documentLayoutStandardFormat;

  /// No description provided for @documentLayoutSignedFormat.
  ///
  /// In en, this message translates to:
  /// **'With plus/minus'**
  String get documentLayoutSignedFormat;

  /// No description provided for @documentLayoutCodeFormat.
  ///
  /// In en, this message translates to:
  /// **'Status code'**
  String get documentLayoutCodeFormat;

  /// No description provided for @documentLayoutFontFamily.
  ///
  /// In en, this message translates to:
  /// **'Font: Vazir'**
  String get documentLayoutFontFamily;

  /// No description provided for @documentLayoutStyleRules.
  ///
  /// In en, this message translates to:
  /// **'Conditional appearance'**
  String get documentLayoutStyleRules;

  /// No description provided for @documentLayoutAddRule.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get documentLayoutAddRule;

  /// No description provided for @documentLayoutEditRule.
  ///
  /// In en, this message translates to:
  /// **'Edit rule'**
  String get documentLayoutEditRule;

  /// No description provided for @documentLayoutEqualTo.
  ///
  /// In en, this message translates to:
  /// **'Equals'**
  String get documentLayoutEqualTo;

  /// No description provided for @documentLayoutLessThan.
  ///
  /// In en, this message translates to:
  /// **'Less than'**
  String get documentLayoutLessThan;

  /// No description provided for @documentLayoutGreaterThan.
  ///
  /// In en, this message translates to:
  /// **'Greater than'**
  String get documentLayoutGreaterThan;

  /// No description provided for @documentLayoutCompareValue.
  ///
  /// In en, this message translates to:
  /// **'Compare with'**
  String get documentLayoutCompareValue;

  /// No description provided for @documentLayoutSampleMoneyValue.
  ///
  /// In en, this message translates to:
  /// **'Sample amount (e.g. 125.50)'**
  String get documentLayoutSampleMoneyValue;

  /// No description provided for @documentLayoutCurrencyCode.
  ///
  /// In en, this message translates to:
  /// **'Currency code (e.g. AFN)'**
  String get documentLayoutCurrencyCode;

  /// No description provided for @documentLayoutSampleDateValue.
  ///
  /// In en, this message translates to:
  /// **'Sample date (YYYY-MM-DD)'**
  String get documentLayoutSampleDateValue;

  /// No description provided for @documentLayoutRulePriority.
  ///
  /// In en, this message translates to:
  /// **'The first matching rule is used.'**
  String get documentLayoutRulePriority;

  /// No description provided for @documentLayoutLayoutWarnings.
  ///
  /// In en, this message translates to:
  /// **'Preview notices'**
  String get documentLayoutLayoutWarnings;

  /// No description provided for @documentLayoutIncompatibleSample.
  ///
  /// In en, this message translates to:
  /// **'Incompatible sample value'**
  String get documentLayoutIncompatibleSample;

  /// No description provided for @documentLayoutTableTooWide.
  ///
  /// In en, this message translates to:
  /// **'Columns do not fit'**
  String get documentLayoutTableTooWide;

  /// No description provided for @documentLayoutUnmeasuredContent.
  ///
  /// In en, this message translates to:
  /// **'Content could not be measured'**
  String get documentLayoutUnmeasuredContent;

  /// No description provided for @documentLayoutRebindFields.
  ///
  /// In en, this message translates to:
  /// **'Choose replacement fields'**
  String get documentLayoutRebindFields;

  /// No description provided for @documentLayoutRebindNote.
  ///
  /// In en, this message translates to:
  /// **'Choose a field for each affected item, or restore its original content. Compatible fields and conditions are kept. Apply changes together, or cancel.'**
  String get documentLayoutRebindNote;

  /// No description provided for @documentLayoutRebindClear.
  ///
  /// In en, this message translates to:
  /// **'Restore original content'**
  String get documentLayoutRebindClear;

  /// No description provided for @documentLayoutRowRebind.
  ///
  /// In en, this message translates to:
  /// **'Row field'**
  String get documentLayoutRowRebind;

  /// No description provided for @documentLayoutCurrentField.
  ///
  /// In en, this message translates to:
  /// **'Current field'**
  String get documentLayoutCurrentField;

  /// No description provided for @documentLayoutTableHeightNote.
  ///
  /// In en, this message translates to:
  /// **'Use fit content for rows that grow with long descriptions.'**
  String get documentLayoutTableHeightNote;

  /// No description provided for @documentLayoutGroupDrop.
  ///
  /// In en, this message translates to:
  /// **'Move inside this group'**
  String get documentLayoutGroupDrop;

  /// No description provided for @documentLayoutComplexStatement.
  ///
  /// In en, this message translates to:
  /// **'Complex sample statement'**
  String get documentLayoutComplexStatement;

  /// No description provided for @documentLayoutFlowPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview of explicit page breaks only. Long content is not automatically split; this is not print output.'**
  String get documentLayoutFlowPreviewNote;

  /// No description provided for @documentLayoutFlowSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get documentLayoutFlowSection;

  /// No description provided for @documentLayoutAiOrientation.
  ///
  /// In en, this message translates to:
  /// **'Paper orientation'**
  String get documentLayoutAiOrientation;

  /// No description provided for @documentLayoutAiLanguage.
  ///
  /// In en, this message translates to:
  /// **'Template language'**
  String get documentLayoutAiLanguage;

  /// No description provided for @documentLayoutAiBrief.
  ///
  /// In en, this message translates to:
  /// **'Design description (optional)'**
  String get documentLayoutAiBrief;

  /// No description provided for @documentLayoutAiBriefHint.
  ///
  /// In en, this message translates to:
  /// **'For example: a header, five-column table and two summary cards'**
  String get documentLayoutAiBriefHint;

  /// No description provided for @documentLayoutAiBriefInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use up to 1200 characters of plain design description.'**
  String get documentLayoutAiBriefInvalid;

  /// No description provided for @documentLayoutAiPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your description is copied verbatim. Do not enter names, account details or real records. Attach a redacted reference image in your AI separately if needed.'**
  String get documentLayoutAiPrivacy;

  /// No description provided for @documentLayoutAiTenantUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No active company. Open the designer again.'**
  String get documentLayoutAiTenantUnavailable;

  /// No description provided for @documentLayoutAiUnderstanding.
  ///
  /// In en, this message translates to:
  /// **'Checking your request…'**
  String get documentLayoutAiUnderstanding;

  /// No description provided for @documentLayoutAiBuilding.
  ///
  /// In en, this message translates to:
  /// **'Preparing the layout…'**
  String get documentLayoutAiBuilding;

  /// No description provided for @documentLayoutAiChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the layout…'**
  String get documentLayoutAiChecking;

  /// No description provided for @documentLayoutAiReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review the proposed design'**
  String get documentLayoutAiReviewTitle;

  /// No description provided for @documentLayoutAiLimited.
  ///
  /// In en, this message translates to:
  /// **'The design was checked, but further improvements stopped at the limit.'**
  String get documentLayoutAiLimited;

  /// No description provided for @documentLayoutAiQualityNote.
  ///
  /// In en, this message translates to:
  /// **'Check text size, contrast and spacing before applying.'**
  String get documentLayoutAiQualityNote;

  /// No description provided for @documentLayoutAiUnableTitle.
  ///
  /// In en, this message translates to:
  /// **'Design not applied'**
  String get documentLayoutAiUnableTitle;

  /// No description provided for @documentLayoutAiStale.
  ///
  /// In en, this message translates to:
  /// **'The document or company changed. Start again with the current document.'**
  String get documentLayoutAiStale;

  /// No description provided for @documentLayoutAiNoBudget.
  ///
  /// In en, this message translates to:
  /// **'No checked design was ready within the limit. Try a simpler request.'**
  String get documentLayoutAiNoBudget;

  /// No description provided for @documentLayoutAiNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'This request needs more detail or an AI connection. Try a clearer request or a default design.'**
  String get documentLayoutAiNeedsReview;

  /// No description provided for @documentLayoutAiFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not prepare a checked design. Your document is unchanged.'**
  String get documentLayoutAiFailed;

  /// No description provided for @documentLayoutAiNewDesign.
  ///
  /// In en, this message translates to:
  /// **'New design'**
  String get documentLayoutAiNewDesign;

  /// No description provided for @documentLayoutAiImproveDesign.
  ///
  /// In en, this message translates to:
  /// **'Improve current design'**
  String get documentLayoutAiImproveDesign;

  /// No description provided for @documentLayoutAiLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Leave the description empty for a simple design. Basic design works offline; advanced requests may need a connection.'**
  String get documentLayoutAiLocalNote;

  /// No description provided for @documentLayoutAiEditNote.
  ///
  /// In en, this message translates to:
  /// **'Describe a specific change. The current design stays unchanged until you apply the preview.'**
  String get documentLayoutAiEditNote;

  /// No description provided for @documentLayoutAiEditHint.
  ///
  /// In en, this message translates to:
  /// **'For example: make the paper A5 landscape, remove the logo'**
  String get documentLayoutAiEditHint;

  /// No description provided for @documentLayoutAiLocalHint.
  ///
  /// In en, this message translates to:
  /// **'For example: A5 landscape, simple design, no logo or table'**
  String get documentLayoutAiLocalHint;

  /// No description provided for @documentLayoutAiSettings.
  ///
  /// In en, this message translates to:
  /// **'Design settings'**
  String get documentLayoutAiSettings;

  /// No description provided for @documentLayoutAiDocumentType.
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get documentLayoutAiDocumentType;

  /// No description provided for @documentLayoutAiGeneric.
  ///
  /// In en, this message translates to:
  /// **'General document'**
  String get documentLayoutAiGeneric;

  /// No description provided for @documentLayoutAiInvoice.
  ///
  /// In en, this message translates to:
  /// **'Freight invoice'**
  String get documentLayoutAiInvoice;

  /// No description provided for @documentLayoutAiReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get documentLayoutAiReport;

  /// No description provided for @documentLayoutAiAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get documentLayoutAiAuto;

  /// No description provided for @documentLayoutAiGenerate.
  ///
  /// In en, this message translates to:
  /// **'Prepare design'**
  String get documentLayoutAiGenerate;

  /// No description provided for @documentLayoutAiRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get documentLayoutAiRetry;

  /// No description provided for @documentLayoutAiDefaultDesign.
  ///
  /// In en, this message translates to:
  /// **'Prepare simple default design'**
  String get documentLayoutAiDefaultDesign;

  /// No description provided for @documentLayoutUnifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Document preview'**
  String get documentLayoutUnifiedTitle;

  /// No description provided for @documentLayoutUnifiedSampleNote.
  ///
  /// In en, this message translates to:
  /// **'Sample only · not real company data. Preview 96 DPI; test PDF 300 DPI.'**
  String get documentLayoutUnifiedSampleNote;

  /// No description provided for @documentLayoutUnifiedClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get documentLayoutUnifiedClose;

  /// No description provided for @documentLayoutUnifiedError.
  ///
  /// In en, this message translates to:
  /// **'Preview could not open'**
  String get documentLayoutUnifiedError;

  /// No description provided for @documentLayoutUnifiedThumbnails.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get documentLayoutUnifiedThumbnails;

  /// No description provided for @documentLayoutUnifiedJump.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get documentLayoutUnifiedJump;

  /// No description provided for @documentLayoutUnifiedFitWidth.
  ///
  /// In en, this message translates to:
  /// **'Fit width'**
  String get documentLayoutUnifiedFitWidth;

  /// No description provided for @documentLayoutUnifiedInvalidPage.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid page number'**
  String get documentLayoutUnifiedInvalidPage;

  /// No description provided for @documentLayoutUnifiedPdfWorking.
  ///
  /// In en, this message translates to:
  /// **'Preparing sample PDF'**
  String get documentLayoutUnifiedPdfWorking;

  /// No description provided for @documentLayoutUnifiedPdfDone.
  ///
  /// In en, this message translates to:
  /// **'Sample PDF verified; temporary file removed. Nothing saved or shared.'**
  String get documentLayoutUnifiedPdfDone;

  /// No description provided for @documentLayoutUnifiedPdf.
  ///
  /// In en, this message translates to:
  /// **'Test PDF'**
  String get documentLayoutUnifiedPdf;

  /// No description provided for @documentLayoutUnifiedActions.
  ///
  /// In en, this message translates to:
  /// **'Output actions'**
  String get documentLayoutUnifiedActions;

  /// No description provided for @documentLayoutUnifiedSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get documentLayoutUnifiedSave;

  /// No description provided for @documentLayoutUnifiedShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get documentLayoutUnifiedShare;

  /// No description provided for @documentLayoutUnifiedPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get documentLayoutUnifiedPrint;

  /// No description provided for @documentLayoutUnifiedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get documentLayoutUnifiedUnavailable;

  /// No description provided for @documentLayoutUnifiedOpen.
  ///
  /// In en, this message translates to:
  /// **'View rendered pages'**
  String get documentLayoutUnifiedOpen;

  /// No description provided for @documentLayoutOutputCenter.
  ///
  /// In en, this message translates to:
  /// **'Print & documents'**
  String get documentLayoutOutputCenter;

  /// No description provided for @documentLayoutOutputTemplates.
  ///
  /// In en, this message translates to:
  /// **'Document templates'**
  String get documentLayoutOutputTemplates;

  /// No description provided for @documentLayoutOutputTemplateNote.
  ///
  /// In en, this message translates to:
  /// **'Open the existing company template workspace. Template storage is unchanged.'**
  String get documentLayoutOutputTemplateNote;

  /// No description provided for @documentLayoutOutputPdfSettings.
  ///
  /// In en, this message translates to:
  /// **'PDF settings'**
  String get documentLayoutOutputPdfSettings;

  /// No description provided for @documentLayoutOutputPrinterSettings.
  ///
  /// In en, this message translates to:
  /// **'Printer settings'**
  String get documentLayoutOutputPrinterSettings;

  /// No description provided for @documentLayoutOutputQualityNote.
  ///
  /// In en, this message translates to:
  /// **'Higher DPI improves raster detail and may increase file size and memory use. Paper size stays unchanged.'**
  String get documentLayoutOutputQualityNote;

  /// No description provided for @documentLayoutOutputGeneral.
  ///
  /// In en, this message translates to:
  /// **'General default'**
  String get documentLayoutOutputGeneral;

  /// No description provided for @documentLayoutOutputPdfQuality.
  ///
  /// In en, this message translates to:
  /// **'PDF quality'**
  String get documentLayoutOutputPdfQuality;

  /// No description provided for @documentLayoutOutputPreviewQuality.
  ///
  /// In en, this message translates to:
  /// **'Preview quality'**
  String get documentLayoutOutputPreviewQuality;

  /// No description provided for @documentLayoutOutputInherit.
  ///
  /// In en, this message translates to:
  /// **'Use inherited default'**
  String get documentLayoutOutputInherit;

  /// No description provided for @documentLayoutOutputEffective.
  ///
  /// In en, this message translates to:
  /// **'Effective quality'**
  String get documentLayoutOutputEffective;

  /// No description provided for @documentLayoutOutputReset.
  ///
  /// In en, this message translates to:
  /// **'Reset this selection'**
  String get documentLayoutOutputReset;

  /// No description provided for @documentLayoutOutputLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Settings could not be loaded or saved. Try again.'**
  String get documentLayoutOutputLoadFailed;

  /// No description provided for @documentLayoutOutputPrinterNote.
  ///
  /// In en, this message translates to:
  /// **'Printer selection is local to this device and account. Printing is not enabled here.'**
  String get documentLayoutOutputPrinterNote;

  /// No description provided for @documentLayoutOutputPrinterFailed.
  ///
  /// In en, this message translates to:
  /// **'Printer discovery failed.'**
  String get documentLayoutOutputPrinterFailed;

  /// No description provided for @documentLayoutOutputSystemPrinter.
  ///
  /// In en, this message translates to:
  /// **'This platform uses the system print dialog; direct selection is unavailable.'**
  String get documentLayoutOutputSystemPrinter;

  /// No description provided for @documentLayoutOutputNoPrinters.
  ///
  /// In en, this message translates to:
  /// **'No printers reported by the system.'**
  String get documentLayoutOutputNoPrinters;

  /// No description provided for @documentLayoutOutputSavedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The saved printer is not available. Select another or clear it.'**
  String get documentLayoutOutputSavedUnavailable;

  /// No description provided for @documentLayoutOutputSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get documentLayoutOutputSystemDefault;

  /// No description provided for @documentLayoutOutputClearPrinter.
  ///
  /// In en, this message translates to:
  /// **'Clear saved printer'**
  String get documentLayoutOutputClearPrinter;

  /// No description provided for @documentLayoutOutputRefreshPrinters.
  ///
  /// In en, this message translates to:
  /// **'Refresh printers'**
  String get documentLayoutOutputRefreshPrinters;

  /// No description provided for @documentLayoutOutputDriverNote.
  ///
  /// In en, this message translates to:
  /// **'Copies, thermal driver settings and hardware DPI are not exposed by the current API. PDF DPI is not printer hardware DPI.'**
  String get documentLayoutOutputDriverNote;

  /// No description provided for @documentLayoutOutputBusinessPrinting.
  ///
  /// In en, this message translates to:
  /// **'Existing logo and waybill settings'**
  String get documentLayoutOutputBusinessPrinting;

  /// No description provided for @documentLayoutOutputReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get documentLayoutOutputReceipt;

  /// No description provided for @documentLayoutOutputPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get documentLayoutOutputPayment;

  /// No description provided for @documentLayoutOutputExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get documentLayoutOutputExpense;

  /// No description provided for @documentLayoutOutputWaybill.
  ///
  /// In en, this message translates to:
  /// **'Waybill'**
  String get documentLayoutOutputWaybill;

  /// No description provided for @documentLayoutOutputInvoice.
  ///
  /// In en, this message translates to:
  /// **'Freight invoice'**
  String get documentLayoutOutputInvoice;

  /// No description provided for @documentLayoutOutputStatement.
  ///
  /// In en, this message translates to:
  /// **'Party statement'**
  String get documentLayoutOutputStatement;

  /// No description provided for @documentLayoutOutputReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get documentLayoutOutputReport;

  /// No description provided for @documentLayoutOutputTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get documentLayoutOutputTrip;

  /// No description provided for @documentLayoutOutputOther.
  ///
  /// In en, this message translates to:
  /// **'Other / generic'**
  String get documentLayoutOutputOther;

  /// No description provided for @documentLayoutOutputSampleOnly.
  ///
  /// In en, this message translates to:
  /// **'Sample only; not actual company data.'**
  String get documentLayoutOutputSampleOnly;

  /// No description provided for @wnHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Windows notification health'**
  String get wnHealthTitle;

  /// No description provided for @wnHealthIntro.
  ///
  /// In en, this message translates to:
  /// **'Read-only check. Windows controls delivery; nothing is changed automatically.'**
  String get wnHealthIntro;

  /// No description provided for @wnHealthApp.
  ///
  /// In en, this message translates to:
  /// **'Transity alerts'**
  String get wnHealthApp;

  /// No description provided for @wnHealthAudio.
  ///
  /// In en, this message translates to:
  /// **'Sound and volume'**
  String get wnHealthAudio;

  /// No description provided for @wnHealthFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus and interruptions'**
  String get wnHealthFocus;

  /// No description provided for @wnHealthNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notification permission'**
  String get wnHealthNotifications;

  /// No description provided for @wnHealthBanners.
  ///
  /// In en, this message translates to:
  /// **'Banner'**
  String get wnHealthBanners;

  /// No description provided for @wnHealthCenter.
  ///
  /// In en, this message translates to:
  /// **'Notification center'**
  String get wnHealthCenter;

  /// No description provided for @wnHealthSound.
  ///
  /// In en, this message translates to:
  /// **'Notification sound'**
  String get wnHealthSound;

  /// No description provided for @wnHealthPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get wnHealthPriority;

  /// No description provided for @wnHealthCount.
  ///
  /// In en, this message translates to:
  /// **'Visible notification count'**
  String get wnHealthCount;

  /// No description provided for @wnHealthFocusAssist.
  ///
  /// In en, this message translates to:
  /// **'Focus Assist'**
  String get wnHealthFocusAssist;

  /// No description provided for @wnHealthDnd.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb'**
  String get wnHealthDnd;

  /// No description provided for @wnHealthPriorityList.
  ///
  /// In en, this message translates to:
  /// **'Allowed apps during focus'**
  String get wnHealthPriorityList;

  /// No description provided for @wnHealthMute.
  ///
  /// In en, this message translates to:
  /// **'System mute'**
  String get wnHealthMute;

  /// No description provided for @wnHealthVolume.
  ///
  /// In en, this message translates to:
  /// **'System volume'**
  String get wnHealthVolume;

  /// No description provided for @wnHealthSystemSoundsMute.
  ///
  /// In en, this message translates to:
  /// **'System sounds muted'**
  String get wnHealthSystemSoundsMute;

  /// No description provided for @wnHealthSystemSoundsVolume.
  ///
  /// In en, this message translates to:
  /// **'System sounds volume'**
  String get wnHealthSystemSoundsVolume;

  /// No description provided for @wnHealthAppMute.
  ///
  /// In en, this message translates to:
  /// **'App mixer mute'**
  String get wnHealthAppMute;

  /// No description provided for @wnHealthAppVolume.
  ///
  /// In en, this message translates to:
  /// **'App mixer volume'**
  String get wnHealthAppVolume;

  /// No description provided for @wnHealthUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get wnHealthUnknown;

  /// No description provided for @wnHealthManual.
  ///
  /// In en, this message translates to:
  /// **'Check in Windows'**
  String get wnHealthManual;

  /// No description provided for @wnHealthUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get wnHealthUnsupported;

  /// No description provided for @wnHealthBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked by system policy'**
  String get wnHealthBlocked;

  /// No description provided for @wnHealthDenied.
  ///
  /// In en, this message translates to:
  /// **'Access denied'**
  String get wnHealthDenied;

  /// No description provided for @wnHealthError.
  ///
  /// In en, this message translates to:
  /// **'Check failed'**
  String get wnHealthError;

  /// No description provided for @wnHealthEnabled.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get wnHealthEnabled;

  /// No description provided for @wnHealthDisabled.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get wnHealthDisabled;

  /// No description provided for @wnHealthMuted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get wnHealthMuted;

  /// No description provided for @wnHealthUnmuted.
  ///
  /// In en, this message translates to:
  /// **'Not muted'**
  String get wnHealthUnmuted;

  /// No description provided for @wnHealthRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get wnHealthRefresh;

  /// No description provided for @wnHealthGuide.
  ///
  /// In en, this message translates to:
  /// **'Settings guide'**
  String get wnHealthGuide;

  /// No description provided for @wnHealthOpenNotifications.
  ///
  /// In en, this message translates to:
  /// **'Windows notifications'**
  String get wnHealthOpenNotifications;

  /// No description provided for @wnHealthOpenMixer.
  ///
  /// In en, this message translates to:
  /// **'Volume mixer'**
  String get wnHealthOpenMixer;

  /// No description provided for @wnHealthOpenFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus settings'**
  String get wnHealthOpenFocus;

  /// No description provided for @wnHealthTest.
  ///
  /// In en, this message translates to:
  /// **'Test notification'**
  String get wnHealthTest;

  /// No description provided for @wnHealthCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy diagnostics'**
  String get wnHealthCopy;

  /// No description provided for @wnHealthCopied.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics copied'**
  String get wnHealthCopied;

  /// No description provided for @wnHealthOpenQuestion.
  ///
  /// In en, this message translates to:
  /// **'Open Windows Settings?'**
  String get wnHealthOpenQuestion;

  /// No description provided for @wnHealthOpenMessage.
  ///
  /// In en, this message translates to:
  /// **'Only Settings will open. Change the options yourself if you wish; Transity will not write any settings.'**
  String get wnHealthOpenMessage;

  /// No description provided for @wnHealthOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get wnHealthOpen;

  /// No description provided for @wnHealthCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get wnHealthCancel;

  /// No description provided for @wnHealthClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get wnHealthClose;

  /// No description provided for @wnHealthTestSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to Windows. Check the banner, sound and notification center yourself.'**
  String get wnHealthTestSent;

  /// No description provided for @wnHealthTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Test notification could not be sent.'**
  String get wnHealthTestFailed;

  /// No description provided for @wnHealthLaunchFailed.
  ///
  /// In en, this message translates to:
  /// **'Settings could not be opened. Open Windows Settings manually.'**
  String get wnHealthLaunchFailed;

  /// No description provided for @wnHealthAudioNote.
  ///
  /// In en, this message translates to:
  /// **'Default audio device only. App mixer sound is not the same as toast sound.'**
  String get wnHealthAudioNote;

  /// No description provided for @wnHealthGuideApp.
  ///
  /// In en, this message translates to:
  /// **'In Windows Settings > System > Notifications, select Transity. Enable banners, notification center and sound if available. Review priority and count; choose High or 20 only if those options are offered.'**
  String get wnHealthGuideApp;

  /// No description provided for @wnHealthGuide10.
  ///
  /// In en, this message translates to:
  /// **'Windows 10: in Focus Assist, check Priority only and its priority list. Add Transity if offered and desired. Alarms only may still suppress it.'**
  String get wnHealthGuide10;

  /// No description provided for @wnHealthGuide11.
  ///
  /// In en, this message translates to:
  /// **'Windows 11: in Notifications, review Do Not Disturb and Set priority notifications. Add Transity if offered and desired. High app priority alone is not a DND exemption.'**
  String get wnHealthGuide11;

  /// No description provided for @wnHealthNoUndo.
  ///
  /// In en, this message translates to:
  /// **'No automatic change or undo is available. Changes made in Windows Settings must be undone there.'**
  String get wnHealthNoUndo;

  /// No description provided for @wnHealthChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking Windows…'**
  String get wnHealthChecking;

  /// No description provided for @wnHealthHigh.
  ///
  /// In en, this message translates to:
  /// **'High, if offered'**
  String get wnHealthHigh;

  /// No description provided for @wnHealthCount20.
  ///
  /// In en, this message translates to:
  /// **'20, if offered'**
  String get wnHealthCount20;

  /// No description provided for @wnHealthNoSession.
  ///
  /// In en, this message translates to:
  /// **'No matching audio session'**
  String get wnHealthNoSession;

  /// No description provided for @wnHealthNoDevice.
  ///
  /// In en, this message translates to:
  /// **'No default audio device'**
  String get wnHealthNoDevice;

  /// No description provided for @wnHealthUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled for Windows user'**
  String get wnHealthUserDisabled;

  /// No description provided for @wnHealthAppDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled for Transity'**
  String get wnHealthAppDisabled;

  /// No description provided for @wnHealthSenderNotReady.
  ///
  /// In en, this message translates to:
  /// **'Notification sender not ready'**
  String get wnHealthSenderNotReady;

  /// No description provided for @officialTemplateLibrarySyntheticPreview.
  ///
  /// In en, this message translates to:
  /// **'Synthetic preview'**
  String get officialTemplateLibrarySyntheticPreview;

  /// No description provided for @officialTemplateLibraryClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get officialTemplateLibraryClose;

  /// No description provided for @officialTemplateLibraryPartyStatement.
  ///
  /// In en, this message translates to:
  /// **'Party statement'**
  String get officialTemplateLibraryPartyStatement;

  /// No description provided for @officialTemplateLibraryWaybill.
  ///
  /// In en, this message translates to:
  /// **'Waybill'**
  String get officialTemplateLibraryWaybill;

  /// No description provided for @officialTemplateLibraryFreightInvoice.
  ///
  /// In en, this message translates to:
  /// **'Freight invoice'**
  String get officialTemplateLibraryFreightInvoice;

  /// No description provided for @officialTemplateLibraryReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get officialTemplateLibraryReceipt;

  /// No description provided for @officialTemplateLibraryPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get officialTemplateLibraryPayment;

  /// No description provided for @officialTemplateLibraryExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get officialTemplateLibraryExpense;

  /// No description provided for @officialTemplateLibraryCompanyReport.
  ///
  /// In en, this message translates to:
  /// **'Company report'**
  String get officialTemplateLibraryCompanyReport;

  /// No description provided for @officialTemplateLibraryLedgerReport.
  ///
  /// In en, this message translates to:
  /// **'Ledger report'**
  String get officialTemplateLibraryLedgerReport;

  /// No description provided for @officialTemplateLibraryOperationalReport.
  ///
  /// In en, this message translates to:
  /// **'Operational report'**
  String get officialTemplateLibraryOperationalReport;

  /// No description provided for @officialTemplateLibraryAnalysisReport.
  ///
  /// In en, this message translates to:
  /// **'Analysis report'**
  String get officialTemplateLibraryAnalysisReport;

  /// No description provided for @officialTemplateLibraryOverviewReport.
  ///
  /// In en, this message translates to:
  /// **'Overview report'**
  String get officialTemplateLibraryOverviewReport;

  /// No description provided for @officialTemplateLibraryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get officialTemplateLibraryUnavailable;

  /// No description provided for @officialTemplateLibraryTemplate.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get officialTemplateLibraryTemplate;

  /// No description provided for @officialTemplateLibraryPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get officialTemplateLibraryPublished;

  /// No description provided for @officialTemplateLibraryRetired.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get officialTemplateLibraryRetired;

  /// No description provided for @officialTemplateLibrarySafetyWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Safety withdrawn'**
  String get officialTemplateLibrarySafetyWithdrawn;

  /// No description provided for @officialTemplateLibraryBeta.
  ///
  /// In en, this message translates to:
  /// **'Beta'**
  String get officialTemplateLibraryBeta;

  /// No description provided for @officialTemplateLibraryStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get officialTemplateLibraryStable;

  /// No description provided for @officialTemplateLibraryNotAvailableForUse.
  ///
  /// In en, this message translates to:
  /// **'Not available for use'**
  String get officialTemplateLibraryNotAvailableForUse;

  /// No description provided for @officialTemplateLibraryPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get officialTemplateLibraryPreview;

  /// No description provided for @officialTemplateLibraryInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get officialTemplateLibraryInstalled;

  /// No description provided for @officialTemplateLibraryUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get officialTemplateLibraryUpdate;

  /// No description provided for @officialTemplateLibraryDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get officialTemplateLibraryDownload;

  /// No description provided for @officialTemplateLibraryTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get officialTemplateLibraryTemplates;

  /// No description provided for @officialTemplateLibraryRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get officialTemplateLibraryRefresh;

  /// No description provided for @officialTemplateLibraryOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get officialTemplateLibraryOfficial;

  /// No description provided for @officialTemplateLibraryInstalled2.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get officialTemplateLibraryInstalled2;

  /// No description provided for @officialTemplateLibrarySearchTemplates.
  ///
  /// In en, this message translates to:
  /// **'Search templates'**
  String get officialTemplateLibrarySearchTemplates;

  /// No description provided for @officialTemplateLibraryAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get officialTemplateLibraryAllCategories;

  /// No description provided for @officialTemplateLibraryAllChannels.
  ///
  /// In en, this message translates to:
  /// **'All channels'**
  String get officialTemplateLibraryAllChannels;

  /// No description provided for @officialTemplateLibraryOfflineLastObservedCatalog.
  ///
  /// In en, this message translates to:
  /// **'Offline: last observed catalog'**
  String get officialTemplateLibraryOfflineLastObservedCatalog;

  /// No description provided for @officialTemplateLibraryCouldNotCompleteTheRequest.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the request.'**
  String get officialTemplateLibraryCouldNotCompleteTheRequest;

  /// No description provided for @officialTemplateLibraryRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get officialTemplateLibraryRetry;

  /// No description provided for @officialTemplateLibraryDownloadingTemplate.
  ///
  /// In en, this message translates to:
  /// **'Downloading template'**
  String get officialTemplateLibraryDownloadingTemplate;

  /// No description provided for @officialTemplateLibraryCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get officialTemplateLibraryCancel;

  /// No description provided for @officialTemplateLibraryNoTemplates.
  ///
  /// In en, this message translates to:
  /// **'No templates'**
  String get officialTemplateLibraryNoTemplates;

  /// No description provided for @officialTemplateLibraryTryAnotherDocumentTypeOrRefresh.
  ///
  /// In en, this message translates to:
  /// **'Try another document type or refresh.'**
  String get officialTemplateLibraryTryAnotherDocumentTypeOrRefresh;

  /// No description provided for @officialTemplateLibraryMoreTemplates.
  ///
  /// In en, this message translates to:
  /// **'More templates'**
  String get officialTemplateLibraryMoreTemplates;

  /// No description provided for @officialTemplateLibraryInstallTheNewVersion.
  ///
  /// In en, this message translates to:
  /// **'Install the new version?'**
  String get officialTemplateLibraryInstallTheNewVersion;

  /// No description provided for @officialTemplateLibraryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get officialTemplateLibraryConfirm;

  /// No description provided for @officialTemplateLibraryLocalName.
  ///
  /// In en, this message translates to:
  /// **'Local name'**
  String get officialTemplateLibraryLocalName;

  /// No description provided for @officialTemplateLibraryName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get officialTemplateLibraryName;

  /// No description provided for @officialTemplateLibrarySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get officialTemplateLibrarySave;

  /// No description provided for @officialTemplateLibraryRestoreThePreviousVersion.
  ///
  /// In en, this message translates to:
  /// **'Restore the previous version?'**
  String get officialTemplateLibraryRestoreThePreviousVersion;

  /// No description provided for @officialTemplateLibraryRemoveThisTemplateFromThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove this template from this device?'**
  String get officialTemplateLibraryRemoveThisTemplateFromThisDevice;

  /// No description provided for @officialTemplateLibraryIncompatible.
  ///
  /// In en, this message translates to:
  /// **'Incompatible'**
  String get officialTemplateLibraryIncompatible;

  /// No description provided for @officialTemplateLibraryDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get officialTemplateLibraryDefault;

  /// No description provided for @officialTemplateLibraryUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get officialTemplateLibraryUpdateAvailable;

  /// No description provided for @officialTemplateLibraryCurrentSelection.
  ///
  /// In en, this message translates to:
  /// **'Current selection'**
  String get officialTemplateLibraryCurrentSelection;

  /// No description provided for @officialTemplateLibraryUseTemplate.
  ///
  /// In en, this message translates to:
  /// **'Use template'**
  String get officialTemplateLibraryUseTemplate;

  /// No description provided for @officialTemplateLibraryActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get officialTemplateLibraryActions;

  /// No description provided for @officialTemplateLibraryTemplateDetails.
  ///
  /// In en, this message translates to:
  /// **'Template details'**
  String get officialTemplateLibraryTemplateDetails;

  /// No description provided for @officialTemplateLibraryUseAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Use as default'**
  String get officialTemplateLibraryUseAsDefault;

  /// No description provided for @officialTemplateLibraryRenameLocally.
  ///
  /// In en, this message translates to:
  /// **'Rename locally'**
  String get officialTemplateLibraryRenameLocally;

  /// No description provided for @officialTemplateLibraryRestoreOriginalName.
  ///
  /// In en, this message translates to:
  /// **'Restore original name'**
  String get officialTemplateLibraryRestoreOriginalName;

  /// No description provided for @officialTemplateLibraryClearDefault.
  ///
  /// In en, this message translates to:
  /// **'Clear default'**
  String get officialTemplateLibraryClearDefault;

  /// No description provided for @officialTemplateLibraryRestorePreviousVersion.
  ///
  /// In en, this message translates to:
  /// **'Restore previous version'**
  String get officialTemplateLibraryRestorePreviousVersion;

  /// No description provided for @officialTemplateLibraryRemoveFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove from device'**
  String get officialTemplateLibraryRemoveFromDevice;

  /// No description provided for @officialTemplateLibraryDownloadSize.
  ///
  /// In en, this message translates to:
  /// **'Download size'**
  String get officialTemplateLibraryDownloadSize;

  /// No description provided for @officialTemplateLibraryPreviousVersion.
  ///
  /// In en, this message translates to:
  /// **'Previous version'**
  String get officialTemplateLibraryPreviousVersion;

  /// No description provided for @officialTemplateLibraryLatestAvailableVersion.
  ///
  /// In en, this message translates to:
  /// **'Latest available version'**
  String get officialTemplateLibraryLatestAvailableVersion;

  /// No description provided for @officialTemplateLibraryLatestVersionNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Latest version not checked'**
  String get officialTemplateLibraryLatestVersionNotChecked;

  /// No description provided for @officialTemplateLibraryNoNewerCompatibleVersionObserved.
  ///
  /// In en, this message translates to:
  /// **'No newer compatible version observed'**
  String get officialTemplateLibraryNoNewerCompatibleVersionObserved;

  /// No description provided for @officialTemplateLibraryThisTemplateIsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This template is not available.'**
  String get officialTemplateLibraryThisTemplateIsNotAvailable;

  /// No description provided for @officialTemplateLibraryBrowseTemplates.
  ///
  /// In en, this message translates to:
  /// **'Browse templates'**
  String get officialTemplateLibraryBrowseTemplates;

  /// No description provided for @officialTemplateLibraryDownloadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Download cancelled'**
  String get officialTemplateLibraryDownloadCancelled;

  /// No description provided for @officialTemplateLibraryBrowseOfficialTemplates.
  ///
  /// In en, this message translates to:
  /// **'Browse official templates'**
  String get officialTemplateLibraryBrowseOfficialTemplates;

  /// No description provided for @eduTitle.
  ///
  /// In en, this message translates to:
  /// **'Transity Learning Center'**
  String get eduTitle;

  /// No description provided for @eduComingSoon.
  ///
  /// In en, this message translates to:
  /// **'We are creating tutorials. They will be available soon.'**
  String get eduComingSoon;

  /// No description provided for @eduSearch.
  ///
  /// In en, this message translates to:
  /// **'Search tutorials'**
  String get eduSearch;

  /// No description provided for @eduAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get eduAll;

  /// No description provided for @eduNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching tutorials.'**
  String get eduNoResults;

  /// No description provided for @eduUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to view tutorials, or try again.'**
  String get eduUnavailable;

  /// No description provided for @eduRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get eduRetry;

  /// No description provided for @eduRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get eduRefresh;

  /// No description provided for @eduMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get eduMenu;

  /// No description provided for @eduPlaybackError.
  ///
  /// In en, this message translates to:
  /// **'The video could not play. Check your internet connection or video player and try again.'**
  String get eduPlaybackError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa', 'pa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
    case 'pa':
      return AppLocalizationsPa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
