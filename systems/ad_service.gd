class_name AdService
extends RefCounted

## Monetization readiness boundary for future Android AdMob integration.
## Currently completely inactive (no SDK, no ads, no fake buttons).
## Windows builds remain ad-free by design.
## Gameplay, progression, and rewards never depend on this class returning true.

const ADS_ENABLED := false

static func is_ads_supported() -> bool:
	return ADS_ENABLED and OS.has_feature("android")

static func is_rewarded_ready() -> bool:
	return false

static func show_rewarded_ad(_placement: String, on_complete: Callable = Callable()) -> bool:
	# Future integration point for Google AdMob rewarded ads (Android only).
	# Never block gameplay or grant fake rewards when ads are disabled.
	if on_complete.is_valid() and is_rewarded_ready():
		return true
	return false

static func maybe_show_interstitial(_placement: String) -> bool:
	# Future integration point for rate-limited interstitial ads between levels (Android only).
	return false
