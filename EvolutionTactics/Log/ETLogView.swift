import SwiftUI

struct ETLogView: View {
static let etRecentLimit = 8
static let etActivityBarHeight: CGFloat = 54

@EnvironmentObject var etStore: ETStore
@EnvironmentObject var etTouchline: ETTouchline

var body: some View {
NavigationStack(path: $etTouchline.etLogPath) {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: ETSpace.etLarge) {
etHeader()
if (etStore.etHasHistory == false) {
ETEmptyState(etArtName: "log_empty", etEmojiKey: "log.empty.emoji", etTitleKey: "log.empty.title", etBodyKey: "log.empty.body", etActionKey: "log.empty.action", etTint: etStore.etKitColor) {
if let etStart = etStore.etStartScheme {
etTouchline.etOpenScheme(etSchemeId: etStart.id)
}
}
} else {
etStats()
etActivity()
etMasteryMap()
etDrillList()
etClashList()
}
}
.padding(.horizontal, ETSpace.etEdge)
.padding(.top, ETSpace.etLarge)
.padding(.bottom, ETSpace.etContentBottom)
}
.background(ETColor.etNight.ignoresSafeArea())
.toolbar(.hidden, for: .tabBar)
.toolbar(.hidden, for: .navigationBar)
.navigationDestination(for: String.self) { etSchemeId in
ETSchemeView(etSchemeId: etSchemeId)
}
.navigationDestination(for: ETClashRecord.self) { etRecord in
ETClashReplayView(etRecord: etRecord)
}
}
}

func etHeader() -> some View {
VStack(alignment: .leading, spacing: 4) {
ETCapsTitle(etKey: "log.kicker", etTint: etStore.etKitColor)
Text("log.title")
.font(ETFont.etDisplay(etSize: 48))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etText)
Text(etStore.etSquadName)
.font(ETFont.etHeadline(etSize: 18))
.foregroundColor(etStore.etKitColor)
}
}

func etStats() -> some View {
let etTotal = ETSchemeLibrary.etAll.count
return HStack(spacing: ETSpace.etMedium) {
ETStatBlock(etValue: "\(etStore.etStudiedIds.count)/\(etTotal)", etLabelKey: "log.stat.studied", etTint: ETColor.etText)
ETStatBlock(etValue: "\(etStore.etMasteredIds.count)/\(etTotal)", etLabelKey: "log.stat.broken", etTint: etStore.etKitColor)
ETStatBlock(etValue: "\(etStore.etStreakDays())", etLabelKey: "log.stat.streak", etTint: ETColor.etEraInk(etEra: ETEra.etPioneers))
}
.padding(ETSpace.etMedium)
.etGlassPanel(etAccent: etStore.etKitColor)
}

func etActivity() -> some View {
let etDays = etStore.etActivityDays()
let etCounts = etDays.map { etDay in
etStore.etActivityCount(etDay: etDay)
}
let etMost = max(1, etCounts.max() ?? 1)
return VStack(alignment: .leading, spacing: ETSpace.etSmall) {
ETCapsTitle(etKey: "log.activity.title")
HStack(alignment: .bottom, spacing: 4) {
ForEach(etDays.indices, id: \.self) { etIndex in
VStack(spacing: 4) {
Rectangle()
.fill(etCounts[etIndex] > 0 ? etStore.etKitColor : ETColor.etGlassStroke)
.frame(height: max(3, ETLogView.etActivityBarHeight * CGFloat(etCounts[etIndex]) / CGFloat(etMost)))
Text(etDays[etIndex], format: .dateTime.day())
.font(ETFont.etNumber(etSize: 10))
.foregroundColor(etIndex == etDays.count - 1 ? ETColor.etText : ETColor.etTextFaint)
}
.frame(maxWidth: .infinity)
}
}
.frame(height: ETLogView.etActivityBarHeight + 18, alignment: .bottom)
}
}

func etMasteryMap() -> some View {
VStack(alignment: .leading, spacing: ETSpace.etSmall) {
ETCapsTitle(etKey: "log.map.title")
ForEach(ETEra.etAll, id: \.self) { etEra in
HStack(spacing: 6) {
Text(LocalizedStringKey(ETEra.etEmojiKey(etEra: etEra)))
.font(.system(size: 16))
.frame(width: 26)
ForEach(ETSchemeLibrary.etSchemes(etEra: etEra)) { etScheme in
NavigationLink(value: etScheme.id) {
etMapTile(etScheme: etScheme)
}
.buttonStyle(ETPressStyle())
}
}
}
HStack(spacing: ETSpace.etMedium) {
etMapLegend(etKey: "log.map.new", etFill: ETColor.etGlassFill, etStroke: ETColor.etGlassStroke)
etMapLegend(etKey: "log.map.studied", etFill: ETColor.etGlassFill, etStroke: ETColor.etText)
etMapLegend(etKey: "log.map.broken", etFill: etStore.etKitColor, etStroke: etStore.etKitColor)
}
.padding(.top, 4)
}
}

func etMapTile(etScheme: ETScheme) -> some View {
let etBroken = etStore.etMasteredIds.contains(etScheme.id)
let etStudied = etStore.etStudiedIds.contains(etScheme.id)
var etFill = ETColor.etGlassFill
var etStroke = ETColor.etGlassStroke
var etInk = ETColor.etTextMuted
if (etBroken == true) {
etFill = etStore.etKitColor
etStroke = etStore.etKitColor
etInk = ETColor.etInk
} else if (etStudied == true) {
etStroke = ETColor.etText
etInk = ETColor.etText
}
return Text(etScheme.etShape)
.font(ETFont.etHeadline(etSize: 16))
.foregroundColor(etInk)
.lineLimit(1)
.minimumScaleFactor(0.6)
.frame(maxWidth: .infinity)
.frame(height: 46)
.background(etFill)
.overlay(Rectangle().stroke(etStroke, lineWidth: 1))
}

func etMapLegend(etKey: String, etFill: Color, etStroke: Color) -> some View {
HStack(spacing: 4) {
Rectangle()
.fill(etFill)
.frame(width: 10, height: 10)
.overlay(Rectangle().stroke(etStroke, lineWidth: 1))
Text(LocalizedStringKey(etKey))
.font(ETFont.etLabel(etSize: 11))
.foregroundColor(ETColor.etTextMuted)
}
}

func etDrillList() -> some View {
let etSorted = etStore.etDrills.sorted { etLeft, etRight in
etLeft.etDate > etRight.etDate
}
let etRecent = Array(etSorted.prefix(ETLogView.etRecentLimit))
return VStack(alignment: .leading, spacing: ETSpace.etSmall) {
ETCapsTitle(etKey: "log.drills.title")
if (etRecent.isEmpty == true) {
Text("log.drills.empty")
.font(ETFont.etBody(etSize: 14))
.foregroundColor(ETColor.etTextMuted)
.padding(ETSpace.etMedium)
.frame(maxWidth: .infinity, alignment: .leading)
.etGlassPanel()
}
ForEach(etRecent) { etAttempt in
etDrillRow(etAttempt: etAttempt)
}
}
}

func etDrillRow(etAttempt: ETDrillAttempt) -> some View {
let etScheme = ETSchemeLibrary.etScheme(etId: etAttempt.etSchemeId)
var etTint = ETColor.etRival
var etMarkKey = "log.drill.miss"
if (etAttempt.etBroken == true) {
etTint = etStore.etKitColor
etMarkKey = "log.drill.broken"
}
return HStack(spacing: ETSpace.etMedium) {
Text(LocalizedStringKey(etMarkKey))
.font(.system(size: 18))
VStack(alignment: .leading, spacing: 2) {
Text(LocalizedStringKey(etScheme?.etNameKey ?? "scheme.missing"))
.font(ETFont.etHeadline(etSize: 16))
.foregroundColor(ETColor.etText)
Text(etAttempt.etDate, format: .dateTime.day().month(.abbreviated).hour().minute())
.font(ETFont.etNumber(etSize: 12))
.foregroundColor(ETColor.etTextMuted)
}
Spacer()
VStack(alignment: .trailing, spacing: 2) {
Text(String(format: NSLocalizedString("log.drill.seconds", comment: ""), etAttempt.etSeconds))
.font(ETFont.etNumber(etSize: 16))
.foregroundColor(etTint)
Text(String(format: NSLocalizedString("break.misses.format", comment: ""), etAttempt.etMisses))
.font(ETFont.etNumber(etSize: 11))
.foregroundColor(ETColor.etTextMuted)
}
}
.padding(ETSpace.etMedium)
.overlay(alignment: .leading) {
Rectangle()
.fill(etTint)
.frame(width: 3)
}
.background(ETColor.etGlassFill)
.overlay(Rectangle().stroke(ETColor.etGlassStroke, lineWidth: 1))
}

func etClashList() -> some View {
let etSorted = etStore.etClashes.sorted { etLeft, etRight in
etLeft.etDate > etRight.etDate
}
let etRecent = Array(etSorted.prefix(ETLogView.etRecentLimit))
return VStack(alignment: .leading, spacing: ETSpace.etSmall) {
ETCapsTitle(etKey: "log.clashes.title")
if (etRecent.isEmpty == true) {
Text("log.clashes.empty")
.font(ETFont.etBody(etSize: 14))
.foregroundColor(ETColor.etTextMuted)
.padding(ETSpace.etMedium)
.frame(maxWidth: .infinity, alignment: .leading)
.etGlassPanel()
}
ForEach(etRecent) { etRecord in
NavigationLink(value: etRecord) {
etClashRow(etRecord: etRecord)
}
.buttonStyle(ETPressStyle())
}
}
}

func etClashRow(etRecord: ETClashRecord) -> some View {
let etHome = ETSchemeLibrary.etScheme(etId: etRecord.etHomeId)
let etAway = ETSchemeLibrary.etScheme(etId: etRecord.etAwayId)
return HStack(spacing: ETSpace.etMedium) {
Text(etHome?.etShape ?? "")
.font(ETFont.etHeadline(etSize: 18))
.foregroundColor(etStore.etKitColor)
Text("\(etRecord.etHomeZones):\(etRecord.etAwayZones)")
.font(ETFont.etNumber(etSize: 18))
.foregroundColor(ETColor.etText)
Text(etAway?.etShape ?? "")
.font(ETFont.etHeadline(etSize: 18))
.foregroundColor(ETColor.etRival)
Spacer()
Text(etRecord.etDate, format: .dateTime.day().month(.abbreviated))
.font(ETFont.etNumber(etSize: 12))
.foregroundColor(ETColor.etTextMuted)
Image(systemName: "chevron.right")
.font(.system(size: 13, weight: .bold))
.foregroundColor(ETColor.etTextMuted)
}
.padding(ETSpace.etMedium)
.background(ETColor.etGlassFill)
.overlay(Rectangle().stroke(ETColor.etGlassStroke, lineWidth: 1))
}
}

struct ETClashReplayView: View {
let etRecord: ETClashRecord

@EnvironmentObject var etStore: ETStore

var body: some View {
ZStack {
ETColor.etNight
.ignoresSafeArea()
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
ETCapsTitle(etKey: "log.replay.kicker", etTint: ETColor.etRival)
Text(etRecord.etDate, format: .dateTime.weekday(.wide).day().month(.wide))
.font(ETFont.etDisplay(etSize: 32))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etText)
if let etHome = ETSchemeLibrary.etScheme(etId: etRecord.etHomeId), let etAway = ETSchemeLibrary.etScheme(etId: etRecord.etAwayId) {
ETClashBoard(etHome: etHome, etAway: etAway, etHomeName: etStore.etSquadName)
NavigationLink(value: etAway.id) {
Text("log.replay.study")
}
.buttonStyle(ETGhostButtonStyle(etTint: ETColor.etRival))
} else {
Text("scheme.missing")
.font(ETFont.etBody(etSize: 15))
.foregroundColor(ETColor.etTextMuted)
}
}
.padding(ETSpace.etEdge)
}
}
.navigationBarTitleDisplayMode(.inline)
.toolbar(.hidden, for: .tabBar)
.toolbarBackground(ETColor.etNight, for: .navigationBar)
.toolbarColorScheme(.dark, for: .navigationBar)
}
}
