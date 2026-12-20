# GoldenNugget-mobile → Samae Liquid Glass port

Nguồn: [GoldensHQ/GoldenNugget-mobile](https://github.com/GoldensHQ/GoldenNugget-mobile) @ `cbd3436`, giấy phép **AGPL-3.0**.

Các file nguồn: `Nugget/Core/TweakCatalog+Registry*.swift`, mục `section: .liquidGlass` (120 mục).

Được port bởi `port/port_glass.py` thành `Sources/Core/LiquidGlassGoldenNugget.swift` trong Samae.

## Đã port (111 mục)

| Key | Tiêu đề | Domain Samae | Kiểu | iOS | Nguồn GN id |
|---|---|---|---|---|---|
| `SBDisableIconOutline` | Hide Glass Icon Outlines | globalPreferences | toggle | 26.0+ | DisableIconGlassOutline |
| `SolariumEnableHomeScreenExteriorEffects` | Outer Home Screen Glass Effects | globalPreferences | toggle | 26.0+ | SolariumEnableHomeScreenExteriorEffects |
| `SolariumNoBlurReducedFrost` | Less-Frosted Glass Without Blur | globalPreferences | toggle | 26.0+ | SolariumNoBlurReducedFrost |
| `ReduceHighlightingEffectsEnabled` | Reduce Bright Highlights | accessibility | toggle | 27.0+ | ReduceHighlightingEffectsEnabled |
| `SolariumForceIntelligence` | Hidden Glass Option | globalPreferences | toggle | 27.0+ | ForceSolariumIntelligence |
| `SolariumForceEnhancedSpeculars` | Stronger Glass Reflections | globalPreferences | toggle | 27.0+ | ForceEnhancedSpeculars |
| `UISolariumForceFallback` | Alternate Glass Drawing Method | globalPreferences | toggle | 27.0+ | UISolariumFallback |
| `com.apple.SwiftUI.IgnoreSolariumHardwareCheck` | Glass Without Hardware Check | globalPreferences | toggle | 27.0+ | IgnoreSolariumHardwareCheck |
| `com.apple.SwiftUI.IgnoreSolariumOptOut` | Glass in Apps That Avoid It | globalPreferences | toggle | 27.0+ | IgnoreSolariumOptOut |
| `SBDisableSpecularEverywhere` | Remove Glass Highlights | globalPreferences | toggle | 27.0+ | DisableSpecularEverywhere |
| `SBDisableWidgetSpecular` | Remove Widget Shine | globalPreferences | toggle | 26.0+ | DisableWidgetSpecular |
| `SBDisableDockSpecular` | Remove Dock Shine | globalPreferences | toggle | 26.0+ | DisableDockSpecular |
| `SBDisableFolderSpecular` | Remove Folder Shine | globalPreferences | toggle | 26.0+ | DisableFolderSpecular |
| `SBExcludeAllClearGlassShadows` | Remove Clear Glass Shadows | globalPreferences | toggle | 26.0+ | ExcludeClearGlassShadows |
| `SBExcludeDockShadow` | Remove Dock Shadow | globalPreferences | toggle | 26.0+ | ExcludeDockShadow |
| `SBExcludeSearchShadow` | Remove Search Button Shadow | globalPreferences | toggle | 26.0+ | ExcludeSearchShadow |
| `SBUseFlatIconsEverywhere` | Use Flat App Icons | globalPreferences | toggle | 26.0+ | UseFlatIconsEverywhere |
| `com.apple.SwiftUI.FlexiGlassMacOS` | Mac-Style Glass | globalPreferences | toggle | 27.0+ | FlexiGlassMacOS |
| `com.apple.SwiftUI.FlexiGlassMacOSPointer` | Mac-Style Pointer Glass | globalPreferences | toggle | 27.0+ | FlexiGlassMacOSPointer |
| `com.apple.UIKit.InvisibilitySuppressesGlass` | Stop Glass in Hidden Views | globalPreferences | toggle | 27.0+ | InvisibilitySuppressesGlass |
| `EnableGlassEffectBridgeLayers` | Combined Glass Layers | globalPreferences | toggle | 27.0+ | EnableGlassEffectBridgeLayers |
| `EnableGaussianGlassEffectBridgeLayers` | Combined Glass Blur | globalPreferences | toggle | 27.0+ | EnableGaussianGlassEffectBridgeLayers |
| `UnifiedSystemBackgroundColorsEnabled` | Matching Background Colors | globalPreferences | toggle | 27.0+ | UnifiedSystemBackgroundColorsEnabled |
| `UnaryGlassContainerEnabled` | Single Glass Container | globalPreferences | toggle | 27.0+ | UnaryGlassContainerEnabled |
| `EnableSolariumCompactChrome` | Smaller Glass Controls | globalPreferences | toggle | 27.0+ | EnableSolariumCompactChrome |
| `DisableSolariumCompactChrome` | Standard-Size Glass Controls | globalPreferences | toggle | 27.0+ | DisableSolariumCompactChrome |
| `SolariumIncreasedDiffusion` | Softer Glass Backgrounds | globalPreferences | toggle | 27.0+ | SolariumIncreasedDiffusion |
| `SolariumUseDisplayAngle` | Tilt-Based Glass Lighting | globalPreferences | toggle | 27.0+ | SolariumUseDisplayAngle |
| `SolariumTintMask` | Glass Tint Layer | globalPreferences | toggle | 27.0+ | SolariumTintMask |
| `SolariumBackgroundFilter` | Glass Background Filter | globalPreferences | toggle | 27.0+ | SolariumBackgroundFilter |
| `SolariumHighlightWhite` | Glass Highlight Brightness | globalPreferences | number | 27.0+ | SolariumHighlightWhite |
| `SolariumHierarchicalStyle` | Glass Style Number | globalPreferences | number | 27.0+ | SolariumHierarchicalStyle |
| `GlassHierarchicalStyle` | Alternate Glass Style Number | globalPreferences | number | 27.0+ | GlassHierarchicalStyle |
| `GlassVisualDebug` | Show Glass Test Overlay | globalPreferences | toggle | 27.0+ | GlassVisualDebug |
| `GlassVisualWarnings` | Show Glass Drawing Warnings | globalPreferences | toggle | 27.0+ | GlassVisualWarnings |
| `blurFillExperiment` | Glass Blur Fill | globalPreferences | toggle | 27.0+ | BlurFillExperiment |
| `AdaptiveGlassHysteresisDarkRangeArray` | Dark Mode Glass Thresholds | globalPreferences | text | 27.0+ | AdaptiveGlassHysteresisDarkRange |
| `AdaptiveGlassHysteresisLightRangeArray` | Light Mode Glass Thresholds | globalPreferences | text | 27.0+ | AdaptiveGlassHysteresisLightRange |
| `CalistogaLargeRefraction` | Stronger Background Distortion | globalPreferences | toggle | 27.0+ | CalistogaLargeRefraction |
| `CalistogaRegularClearer` | Clearer Glass | globalPreferences | toggle | 27.0+ | CalistogaRegularClearer |
| `CalistogaBackdropMarginIncludesBlur` | Blur Around Glass Edges | globalPreferences | toggle | 27.0+ | CalistogaBackdropMarginIncludesBlur |
| `CalistogaAllowLumaTracking` | Glass That Adapts to Brightness | globalPreferences | toggle | 27.0+ | CalistogaAllowLumaTracking |
| `CalistogaSidebarAccentOpacity` | Sidebar Color Strength | globalPreferences | number | 27.0+ | CalistogaSidebarAccentOpacity |
| `CalistogaPerceptualBackdropScale` | Glass Background Scale | globalPreferences | number | 27.0+ | CalistogaPerceptualBackdropScale |
| `CalistogaKeyboardGlass` | Keyboard Glass Effects | globalPreferences | toggle | 27.0+ | CalistogaKeyboardGlass |
| `CalistogaCameraGlass` | Camera Control Glass Effects | globalPreferences | toggle | 27.0+ | CalistogaCameraGlass |
| `UISolariumFloatingContentViewSpecularHighlightOpacity` | Floating Panel Shine Strength | globalPreferences | number | 27.0+ | FloatingContentViewSpecularHighlightOpacity |
| `UISolariumFloatingContentViewUnfocusedBorderOpacity` | Inactive Panel Border Strength | globalPreferences | number | 27.0+ | FloatingContentViewUnfocusedBorderOpacity |
| `UISolariumFloatingContentViewUnfocusedBorderWidth` | Inactive Panel Border Width | globalPreferences | number | 27.0+ | FloatingContentViewUnfocusedBorderWidth |
| `UISolariumFloatingContentViewEnableBackgroundFills` | Floating Panel Backgrounds | globalPreferences | toggle | 27.0+ | FloatingContentViewEnableBackgroundFills |
| `UISolariumFloatingContentViewDebugBackgroundFills` | Floating Panel Test Backgrounds | globalPreferences | toggle | 27.0+ | FloatingContentViewDebugBackgroundFills |
| `UISolariumFloatingContentViewPunchoutShadow` | Floating Panel Cutout Shadow | globalPreferences | toggle | 27.0+ | FloatingContentViewPunchoutShadow |
| `UISolariumFloatingContentViewModifyTransformMode` | Floating Panel Movement Mode | globalPreferences | number | 27.0+ | FloatingContentViewModifyTransformMode |
| `UISolariumFloatingContentViewOverrideRotationX` | Floating Panel Forward/Back Tilt | globalPreferences | number | 27.0+ | FloatingContentViewOverrideRotationX |
| `UISolariumFloatingContentViewOverrideRotationY` | Floating Panel Side-to-Side Tilt | globalPreferences | number | 27.0+ | FloatingContentViewOverrideRotationY |
| `UISolariumFloatingContentViewOverrideTranslationX` | Floating Panel Left/Right Position | globalPreferences | number | 27.0+ | FloatingContentViewOverrideTranslationX |
| `UISolariumFloatingContentViewOverrideTranslationY` | Floating Panel Up/Down Position | globalPreferences | number | 27.0+ | FloatingContentViewOverrideTranslationY |
| `UISolariumFloatingContentViewModifyRotationStrength` | Floating Panel Tilt Strength | globalPreferences | number | 27.0+ | FloatingContentViewModifyRotationStrength |
| `UISolariumFloatingContentViewModifyTranslationStrength` | Floating Panel Movement Strength | globalPreferences | number | 27.0+ | FloatingContentViewModifyTranslationStrength |
| `UISolariumFocusSpecularHighlightMaxSize` | Selection Shine Maximum Size | globalPreferences | number | 27.0+ | FocusSpecularHighlightMaxSize |
| `UISolariumFocusSpecularHighlightScaleFactor` | Selection Shine Size | globalPreferences | number | 27.0+ | FocusSpecularHighlightScaleFactor |
| `UISolariumFocusSpecularHighlightSensitivity` | Selection Shine Response | globalPreferences | number | 27.0+ | FocusSpecularHighlightSensitivity |
| `UISolariumFocusSpecularHighlightNormalizedPositionX` | Selection Shine Left/Right Position | globalPreferences | number | 27.0+ | FocusSpecularHighlightNormalizedPositionX |
| `UISolariumFocusSpecularHighlightNormalizedPositionY` | Selection Shine Up/Down Position | globalPreferences | number | 27.0+ | FocusSpecularHighlightNormalizedPositionY |
| `UISolariumNewStackedImageRenderingEnabled` | Draw 3D Layered Images | globalPreferences | toggle | 27.0+ | NewStackedImageRenderingEnabled |
| `UISolariumNewStackedImageFiltersEnabled` | Layered Image Filters | globalPreferences | toggle | 27.0+ | NewStackedImageFiltersEnabled |
| `UISolariumNewStackedImage3DTransformsEnabled` | Layered Image 3D Movement | globalPreferences | toggle | 27.0+ | NewStackedImage3DTransformsEnabled |
| `UISolariumNewStackedImage3DTransformedGlassLayer` | Layered Image Moving Glass | globalPreferences | toggle | 27.0+ | NewStackedImage3DTransformedGlassLayer |
| `UISolariumNewStackedImageSpecularEnabled` | Layered Image Shine | globalPreferences | toggle | 27.0+ | NewStackedImageSpecularEnabled |
| `UISolariumNewStackedImageSpecularOpacity` | Layered Image Shine Strength | globalPreferences | number | 27.0+ | NewStackedImageSpecularOpacity |
| `UISolariumNewStackedImageRadiosityEnabled` | Layered Image Reflected Colors | globalPreferences | toggle | 27.0+ | NewStackedImageRadiosityEnabled |
| `UISolariumNewStackedImageForceAdjustMotionForSize` | Match Layered Image Movement to Size | globalPreferences | toggle | 27.0+ | NewStackedImageForceAdjustMotionForSize |
| `UISolariumNewStackedImageForceDefaultScaleSizeIncrease` | Enlarge Layered Images | globalPreferences | toggle | 27.0+ | NewStackedImageForceDefaultScaleSizeIncrease |
| `UISolariumNewStackedImageInnerParallaxScale` | Movement Between Image Layers | globalPreferences | number | 27.0+ | NewStackedImageInnerParallaxScale |
| `UISolariumNewStackedImageAsymmetricScale` | Uneven Layered Image Scaling | globalPreferences | number | 27.0+ | NewStackedImageAsymmetricScale |
| `UISolariumNewStackedImageProgressiveScale` | Scaling Across Image Layers | globalPreferences | number | 27.0+ | NewStackedImageProgressiveScale |
| `UISolariumNewStackedImageAdditionalTranslation` | Extra Layered Image Movement | globalPreferences | number | 27.0+ | NewStackedImageAdditionalTranslation |
| `UISolariumNewStackedImageFocusedAdditionalScaleAmount` | Enlarge Selected Layered Images | globalPreferences | number | 27.0+ | NewStackedImageFocusedAdditionalScaleAmount |
| `UISolariumStackedImageContainerDefaultMaxDepth` | Maximum Space Between Image Layers | globalPreferences | number | 27.0+ | StackedImageContainerDefaultMaxDepth |
| `UISolariumStackedImageContainerDefaultRotationX` | Layered Image Forward/Back Tilt | globalPreferences | number | 27.0+ | StackedImageContainerDefaultRotationX |
| `UISolariumStackedImageContainerDefaultRotationY` | Layered Image Side-to-Side Tilt | globalPreferences | number | 27.0+ | StackedImageContainerDefaultRotationY |
| `UISolariumStackedImageContainerDefaultTranslationX` | Layered Image Left/Right Position | globalPreferences | number | 27.0+ | StackedImageContainerDefaultTranslationX |
| `UISolariumStackedImageContainerDefaultTranslationY` | Layered Image Up/Down Position | globalPreferences | number | 27.0+ | StackedImageContainerDefaultTranslationY |
| `UISolariumStackedImageContainerModifyMaxDepthStrength` | Image Layer Depth Strength | globalPreferences | number | 27.0+ | StackedImageContainerModifyMaxDepthStrength |
| `UISolariumStackedImageContainerModifyRotationStrength` | Layered Image Tilt Strength | globalPreferences | number | 27.0+ | StackedImageContainerModifyRotationStrength |
| `UISolariumStackedImageContainerModifyTranslationStrength` | Layered Image Movement Strength | globalPreferences | number | 27.0+ | StackedImageContainerModifyTranslationStrength |
| `UISolariumStackedImageContainerModifyInnerParallaxScaleStrength` | Relative Image Layer Movement | globalPreferences | number | 27.0+ | StackedImageContainerModifyInnerParallaxScaleStrength |
| `UISolariumStackedImageContainerModifyTransformMinWidth` | Layered Image Movement Minimum Width | globalPreferences | number | 27.0+ | StackedImageContainerModifyTransformMinWidth |
| `UISolariumStackedImageContainerModifyTransformMaxWidth` | Layered Image Movement Maximum Width | globalPreferences | number | 27.0+ | StackedImageContainerModifyTransformMaxWidth |
| `UISolariumStackedImageContainerModifyTransformMinHeight` | Layered Image Movement Minimum Height | globalPreferences | number | 27.0+ | StackedImageContainerModifyTransformMinHeight |
| `UISolariumStackedImageContainerModifyTransformMaxHeight` | Layered Image Movement Maximum Height | globalPreferences | number | 27.0+ | StackedImageContainerModifyTransformMaxHeight |
| `UIViewGlassLegibilitySetting` | Glass Legibility Appearance | uiKit | number | 26.4+ → 26.99 | UIViewGlassLegibilitySetting |
| `SwiftUIGlassGroupEnabled` | SwiftUI Glass Groups | uiKit | toggle | 27.0+ | SwiftUIGlassGroupEnabled |
| `UseAlternateGlassColorMatrix` | Alternate Widget Glass Colors | chronod | toggle | 26.0+ | UseAlternateGlassColorMatrix |
| `EmulateFallbackTreatment` | Widget Fallback Appearance | chronod | toggle | 26.0+ | EmulateFallbackTreatment |
| `ForceCARendering` | Alternate Widget Rendering | chronod | toggle | 26.0+ | ForceCARendering |
| `SolariumUseHDRGainMultiply` | Glass HDR Gain Multiplication | swiftui | toggle | 26.0+ | SolariumUseHDRGainMultiply |
| `SolariumEnableKeyboardExteriorEffects` | Outer Keyboard Glass Effects | swiftui | toggle | 26.0+ | SolariumEnableKeyboardExteriorEffects |
| `SolariumEnableDockExteriorEffects` | Outer Dock Glass Effects | swiftui | toggle | 26.0+ | SolariumEnableDockExteriorEffects |
| `SolariumEnableReducedShadowVibrancy` | Reduced Glass Shadow Vibrancy | swiftui | toggle | 26.0+ | SolariumEnableReducedShadowVibrancy |
| `SolariumForceDarkShadow` | Dark Glass Shadows | swiftui | toggle | 26.0+ | SolariumForceDarkShadow |
| `SolariumDisableFocusForegroundEffects` | Suppress Foreground Focus Effects | swiftui | toggle | 26.0+ | SolariumDisableFocusForegroundEffects |
| `com.apple.SwiftUI.GlassAppearance.Enabled` | Custom Glass Appearance | swiftui | toggle | 26.0+ | SwiftUIGlassAppearanceAdjustments |
| `com.apple.SwiftUI.GlassTransition.Enabled` | Custom Glass Transitions | swiftui | toggle | 26.0+ | SwiftUIGlassTransitionAdjustments |
| `com.apple.SwiftUI.GlassAppearance.BlurRadius` | Glass Blur Radius | swiftui | number | 26.0+ | SwiftUIGlassBlurRadius |
| `com.apple.SwiftUI.GlassAppearance.Scale` | Glass Appearance Scale | swiftui | number | 26.0+ | SwiftUIGlassAppearanceScale |
| `com.apple.SwiftUI.GlassTransition.SpringDuration` | Glass Transition Spring Duration | swiftui | number | 26.0+ | SwiftUIGlassSpringDuration |
| `com.apple.SwiftUI.GlassTransition.SpringBounce` | Glass Transition Spring Bounce | swiftui | number | 26.0+ | SwiftUIGlassSpringBounce |
| `com.apple.SwiftUI.GlassTransition.DelayFactor` | Glass Transition Delay Factor | swiftui | number | 26.0+ | SwiftUIGlassDelayFactor |
| `com.apple.SwiftUI.GlassTransition.MinDelay` | Glass Transition Minimum Delay | swiftui | number | 26.0+ | SwiftUIGlassMinDelay |
| `com.apple.SwiftUI.GlassTransition.MaxDelay` | Glass Transition Maximum Delay | swiftui | number | 26.0+ | SwiftUIGlassMaxDelay |

## Đã có sẵn trong Samae, không port lại (9 mục trùng key)

| Key | Tiêu đề Samae |
|---|---|
| `SolariumForceFallback` | Enable Solarium Fallback |
| `com.apple.SwiftUI.IgnoreSolariumLinkedOnCheck` | Ignore Liquid Glass app build check |
| `SBDisallowGlassButtons` | Disallow glass buttons |
| `SBDisallowGlassLockScreen` | Disallow glass on the Lock Screen |
| `SBDisallowGlassTime` | Disallow glass Lock Screen clock |
| `SBDisableGlassDock` | Disable the glass dock |
| `SBDisableSpecularEverywhereUsingLSSAssertion` | Disable glass specular highlights |
| `SolariumDisableOuterRefraction` | Disable Outer Refraction |
| `SolariumAllowHDR` | Disable Solarium HDR |

## Ghi chú kỹ thuật

- GoldenNugget ghi các key này vào **Managed Preferences** (backup restore). Samae ghi file preference **user-domain** (`/private/var/mobile/Library/Preferences/`) qua hotd0g — không phải key nào cũng được đọc khi ghi trực tiếp.
- Đa số key chỉ có trên iOS 27+; một số là debug/experimental và có thể không có tác dụng.
- Tổng hợp license: Samae GPL-3.0 + dữ liệu AGPL-3.0 từ GoldenNugget ⇒ bản phân phối gộp phải tuân theo AGPL-3.0.
