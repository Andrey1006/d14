import SwiftUI

struct ETEvolutionTacticsApp: View {
@StateObject private var etStore = ETStore()
@StateObject private var etTouchline = ETTouchline()
@StateObject private var etDrill = ETDrillSession()

var body: some View {
ETRootView()
.environmentObject(etStore)
.environmentObject(etTouchline)
.environmentObject(etDrill)
.preferredColorScheme(.dark)
}
}
