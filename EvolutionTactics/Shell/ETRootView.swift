import SwiftUI

struct ETRootView: View {
@EnvironmentObject var etStore: ETStore

var body: some View {
ZStack {
if (etStore.etProfile == nil) {
ETOnboardingView()
.etReadableColumn()
.transition(.opacity)
} else {
ETShellView()
.transition(.opacity)
}
}
.background(ETColor.etNight.ignoresSafeArea())
.tint(etStore.etKitColor)
}
}
