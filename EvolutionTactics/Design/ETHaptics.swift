import UIKit

struct ETHaptics {
static let etEnabledKey = "et.settings.haptics"

static func etIsOn() -> Bool {
if (UserDefaults.standard.object(forKey: etEnabledKey) == nil) {
return true
}
return UserDefaults.standard.bool(forKey: etEnabledKey)
}

static func etTick() {
if (etIsOn() == false) {
return
}
UISelectionFeedbackGenerator().selectionChanged()
}

static func etThreshold() {
if (etIsOn() == false) {
return
}
UIImpactFeedbackGenerator(style: .rigid).impactOccurred(intensity: 0.8)
}

static func etThump() {
if (etIsOn() == false) {
return
}
UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
}

static func etReject() {
if (etIsOn() == false) {
return
}
UINotificationFeedbackGenerator().notificationOccurred(.error)
}

static func etSuccess() {
if (etIsOn() == false) {
return
}
UINotificationFeedbackGenerator().notificationOccurred(.success)
}
}
