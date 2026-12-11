import SwiftUI
import UIKit

struct ETShellView: View {
@EnvironmentObject var etStore: ETStore
@EnvironmentObject var etTouchline: ETTouchline

var body: some View {
ZStack(alignment: .bottom) {
TabView(selection: $etTouchline.etSelectedTab) {
ETErasView()
.etReadableColumn()
.tag(ETTab.etEras)
ETClashView()
.etReadableColumn()
.tag(ETTab.etClash)
ETBreakView()
.etReadableColumn()
.tag(ETTab.etBreak)
ETLogView()
.etReadableColumn()
.tag(ETTab.etLog)
ETLockerView()
.etReadableColumn()
.tag(ETTab.etLocker)
}
if (etTouchline.etIsDeep() == false) {
ETTabBar()
.transition(.opacity.combined(with: .offset(y: 20)))
}
}
.animation(ETMotion.etFade, value: etTouchline.etIsDeep())
.ignoresSafeArea(.keyboard, edges: .bottom)
}
}

struct ETTabBar: View {
@EnvironmentObject var etStore: ETStore
@EnvironmentObject var etTouchline: ETTouchline

var body: some View {
HStack(spacing: 0) {
ForEach(ETTab.etAll, id: \.self) { etTab in
Button {
if (etTouchline.etSelectedTab != etTab) {
ETHaptics.etTick()
}
etTouchline.etSelectedTab = etTab
} label: {
etItem(etTab: etTab)
}
.buttonStyle(ETPressStyle())
}
}
.frame(height: ETSpace.etTabBarHeight)
.background(.ultraThinMaterial)
.background(ETColor.etNightDeep.opacity(0.7))
.overlay(alignment: .top) {
Rectangle()
.fill(ETColor.etGlassStroke)
.frame(height: 1)
}
.background(ETColor.etNightDeep.opacity(0.7).ignoresSafeArea(edges: .bottom))
}

func etItem(etTab: Int) -> some View {
let etSelected = etTouchline.etSelectedTab == etTab
return VStack(spacing: 4) {
Rectangle()
.fill(etSelected ? etStore.etKitColor : ETColor.etNightDeep.opacity(0))
.frame(width: 22, height: 2)
etIcon(etTab: etTab)
.foregroundColor(etSelected ? etStore.etKitColor : ETColor.etTextMuted)
.frame(width: 26, height: 26)
Text(LocalizedStringKey(ETTab.etTitleKey(etTab: etTab)))
.font(ETFont.etLabel(etSize: 11))
.tracking(0.8)
.textCase(.uppercase)
.foregroundColor(etSelected ? etStore.etKitColor : ETColor.etTextMuted)
}
.frame(maxWidth: .infinity)
.contentShape(Rectangle())
}

@ViewBuilder
func etIcon(etTab: Int) -> some View {
if let etImage = UIImage(named: ETTab.etArtName(etTab: etTab)) {
Image(uiImage: etImage.withRenderingMode(.alwaysTemplate))
.resizable()
.scaledToFit()
} else {
Image(systemName: ETTab.etFallbackSymbol(etTab: etTab))
.font(.system(size: 19, weight: .semibold))
}
}
}
