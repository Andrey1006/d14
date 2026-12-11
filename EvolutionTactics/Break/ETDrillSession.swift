import SwiftUI
import Combine

struct ETDrillState {
static let etReady = 0
static let etBroken = 1
static let etMissed = 2
}

class ETDrillSession: ObservableObject {
static let etMissResetDelay = 1.1
static let etSqueezeShare: CGFloat = 0.55
static let etSqueezeCount = 2

@Published var etSchemeId: String?
@Published var etBreakerSpot = CGPoint(x: 50, y: 50)
@Published var etDefenders: [CGPoint] = []
@Published var etState = ETDrillState.etReady
@Published var etMisses = 0
@Published var etStartedAt = Date()
@Published var etFinishedSeconds = 0
@Published var etLastReading: ETBreakReading?

var etScheme: ETScheme? {
if let etId = etSchemeId {
return ETSchemeLibrary.etScheme(etId: etId)
}
return nil
}

func etLoad(etNewScheme: ETScheme, etStore: ETStore) {
etCloseUnfinished(etStore: etStore)
etSchemeId = etNewScheme.id
etBreakerSpot = etNewScheme.etRivalBreakerSpot
etDefenders = etNewScheme.etFrame(etIndex: ETFrame.etCrack)
etState = ETDrillState.etReady
etMisses = 0
etStartedAt = Date()
etFinishedSeconds = 0
etLastReading = ETPitchReading.etReadBreak(etScheme: etNewScheme, etSpot: etBreakerSpot)
}

func etCloseUnfinished(etStore: ETStore) {
if let etCurrent = etScheme {
if (etState != ETDrillState.etBroken && etMisses > 0) {
etStore.etRecordDrill(etSchemeId: etCurrent.id, etBroken: false, etSeconds: etElapsedSeconds(), etMisses: etMisses)
}
}
}

func etClear(etStore: ETStore) {
etCloseUnfinished(etStore: etStore)
etSchemeId = nil
etMisses = 0
etState = ETDrillState.etReady
}

func etForget() {
etSchemeId = nil
etMisses = 0
etState = ETDrillState.etReady
}

func etElapsedSeconds() -> Int {
return max(0, Int(Date().timeIntervalSince(etStartedAt)))
}

func etMove(etSpot: CGPoint) {
if (etState != ETDrillState.etReady) {
return
}
if let etCurrent = etScheme {
let etWasBroken = etLastReading?.etIsBroken ?? false
etBreakerSpot = etSpot
let etReading = ETPitchReading.etReadBreak(etScheme: etCurrent, etSpot: etSpot)
etLastReading = etReading
if (etReading.etIsBroken == true && etWasBroken == false) {
ETHaptics.etThreshold()
}
}
}

func etRelease(etStore: ETStore) {
if (etState != ETDrillState.etReady) {
return
}
if let etCurrent = etScheme {
let etReading = ETPitchReading.etReadBreak(etScheme: etCurrent, etSpot: etBreakerSpot)
etLastReading = etReading
if (etReading.etIsBroken == true) {
etFinishedSeconds = etElapsedSeconds()
withAnimation(ETMotion.etSlide) {
etState = ETDrillState.etBroken
}
ETHaptics.etSuccess()
etStore.etRecordDrill(etSchemeId: etCurrent.id, etBroken: true, etSeconds: etFinishedSeconds, etMisses: etMisses)
} else {
etMisses += 1
ETHaptics.etReject()
withAnimation(ETMotion.etSnap) {
etState = ETDrillState.etMissed
etDefenders = etSqueeze(etScheme: etCurrent, etSpot: etBreakerSpot)
}
DispatchQueue.main.asyncAfter(deadline: .now() + ETDrillSession.etMissResetDelay) {
self.etResetAfterMiss(etSchemeIdAtMiss: etCurrent.id)
}
}
}
}

func etResetAfterMiss(etSchemeIdAtMiss: String) {
if (etSchemeId != etSchemeIdAtMiss || etState != ETDrillState.etMissed) {
return
}
if let etCurrent = etScheme {
withAnimation(ETMotion.etSlide) {
etDefenders = etCurrent.etFrame(etIndex: ETFrame.etCrack)
etBreakerSpot = etCurrent.etRivalBreakerSpot
etState = ETDrillState.etReady
}
etLastReading = ETPitchReading.etReadBreak(etScheme: etCurrent, etSpot: etBreakerSpot)
}
}

func etRetry() {
if let etCurrent = etScheme {
etBreakerSpot = etCurrent.etRivalBreakerSpot
etDefenders = etCurrent.etFrame(etIndex: ETFrame.etCrack)
etState = ETDrillState.etReady
etMisses = 0
etStartedAt = Date()
etLastReading = ETPitchReading.etReadBreak(etScheme: etCurrent, etSpot: etBreakerSpot)
}
}

func etSqueeze(etScheme: ETScheme, etSpot: CGPoint) -> [CGPoint] {
let etStart = etScheme.etFrame(etIndex: ETFrame.etCrack)
let etOrdered = etStart.indices.sorted { etLeft, etRight in
ETPitchReading.etMeters(etFrom: etStart[etLeft], etTo: etSpot) < ETPitchReading.etMeters(etFrom: etStart[etRight], etTo: etSpot)
}
let etClosest = Set(etOrdered.prefix(ETDrillSession.etSqueezeCount))
return etStart.indices.map { etIndex in
if (etClosest.contains(etIndex)) {
return ETPitchReading.etBlendPoint(etFrom: etStart[etIndex], etTo: etSpot, etAmount: ETDrillSession.etSqueezeShare)
}
return etStart[etIndex]
}
}
}
