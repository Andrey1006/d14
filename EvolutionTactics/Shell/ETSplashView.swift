import SwiftUI

struct ETSplashView: View {
    @State private var etPulseScale: CGFloat = 0.3
    @State private var etPulseOpacity: Double = 0
    @State private var etRingScale: CGFloat = 0.1
    @State private var etRingOpacity: Double = 0
    @State private var etOuterRingScale: CGFloat = 0.05
    @State private var etOuterRingOpacity: Double = 0
    @State private var etFieldLineOffset: CGFloat = 300
    @State private var etFieldLineOpacity: Double = 0
    @State private var etDotAngles: [Double] = Array(repeating: 0, count: 11)
    @State private var etDotOpacities: [Double] = Array(repeating: 0, count: 11)
    @State private var etDotScales: [CGFloat] = Array(repeating: 0, count: 11)
    @State private var etGlowIntensity: Double = 0
    @State private var etFinalFlash: Double = 0

    private let etDotCount = 11
    private let etFormationRadius: CGFloat = 100

    var body: some View {
        ZStack {
            ETColor.etNightDeep
                .ignoresSafeArea()

            radialGradientBackground

            fieldLines

            Circle()
                .stroke(ETColor.etNeon.opacity(0.08), lineWidth: 1.5)
                .frame(width: 240, height: 240)
                .scaleEffect(etOuterRingScale)
                .opacity(etOuterRingOpacity)

            Circle()
                .stroke(ETColor.etNeon.opacity(0.15), lineWidth: 2)
                .frame(width: 160, height: 160)
                .scaleEffect(etRingScale)
                .opacity(etRingOpacity)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [ETColor.etNeon.opacity(0.4), ETColor.etNeon.opacity(0)],
                        center: .center,
                        startRadius: 0,
                        endRadius: 60
                    )
                )
                .frame(width: 120, height: 120)
                .scaleEffect(etPulseScale)
                .opacity(etPulseOpacity)

            formationDots

            Circle()
                .fill(ETColor.etBall)
                .frame(width: 14, height: 14)
                .shadow(color: ETColor.etNeon.opacity(etGlowIntensity), radius: 20)
                .shadow(color: ETColor.etNeon.opacity(etGlowIntensity * 0.5), radius: 40)
                .scaleEffect(etPulseScale)
                .opacity(etPulseOpacity)

            Color.white
                .ignoresSafeArea()
                .opacity(etFinalFlash)
        }
        .onAppear {
            animateEntrance()
        }
    }

    private var radialGradientBackground: some View {
        RadialGradient(
            colors: [
                ETColor.etGrass.opacity(0.5),
                ETColor.etNightDeep
            ],
            center: .center,
            startRadius: 0,
            endRadius: 400
        )
        .ignoresSafeArea()
        .opacity(etPulseOpacity)
    }

    private var fieldLines: some View {
        ZStack {
            Rectangle()
                .fill(ETColor.etChalkFaint)
                .frame(width: 1, height: 600)
                .opacity(etFieldLineOpacity)
                .offset(y: etFieldLineOffset * 0.3)

            Rectangle()
                .fill(ETColor.etChalkFaint)
                .frame(width: 600, height: 1)
                .opacity(etFieldLineOpacity)
                .offset(x: -etFieldLineOffset * 0.3)

            Circle()
                .stroke(ETColor.etChalkFaint, lineWidth: 1)
                .frame(width: 200, height: 200)
                .opacity(etFieldLineOpacity)
                .scaleEffect(etRingScale)
        }
    }

    private var formationDots: some View {
        ForEach(0..<etDotCount, id: \.self) { etIndex in
            let etPosition = formationPosition(etIndex: etIndex)
            Circle()
                .fill(ETColor.etNeon)
                .frame(width: 8, height: 8)
                .shadow(color: ETColor.etNeon.opacity(0.6), radius: 8)
                .scaleEffect(etDotScales[etIndex])
                .opacity(etDotOpacities[etIndex])
                .offset(
                    x: etPosition.x * cos(etDotAngles[etIndex] * .pi / 180)
                        - etPosition.y * sin(etDotAngles[etIndex] * .pi / 180),
                    y: etPosition.x * sin(etDotAngles[etIndex] * .pi / 180)
                        + etPosition.y * cos(etDotAngles[etIndex] * .pi / 180)
                )
        }
    }

    private func formationPosition(etIndex: Int) -> CGPoint {
        let etPositions: [CGPoint] = [
            CGPoint(x: 0, y: 110),
            CGPoint(x: -70, y: 60),
            CGPoint(x: -25, y: 60),
            CGPoint(x: 25, y: 60),
            CGPoint(x: 70, y: 60),
            CGPoint(x: -55, y: 0),
            CGPoint(x: 0, y: -10),
            CGPoint(x: 55, y: 0),
            CGPoint(x: -45, y: -60),
            CGPoint(x: 0, y: -80),
            CGPoint(x: 45, y: -60),
        ]
        return etPositions[etIndex]
    }

    private func animateEntrance() {
        withAnimation(.easeOut(duration: 0.8)) {
            etPulseScale = 1.0
            etPulseOpacity = 1.0
        }

        withAnimation(.easeOut(duration: 1.0).delay(0.2)) {
            etRingScale = 1.0
            etRingOpacity = 1.0
        }

        withAnimation(.easeOut(duration: 1.2).delay(0.3)) {
            etOuterRingScale = 1.0
            etOuterRingOpacity = 1.0
        }

        withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
            etFieldLineOffset = 0
            etFieldLineOpacity = 1.0
        }

        for etIndex in 0..<etDotCount {
            let etDelay = 0.5 + Double(etIndex) * 0.08
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(etDelay)) {
                etDotOpacities[etIndex] = 1.0
                etDotScales[etIndex] = 1.0
            }
            withAnimation(.easeOut(duration: 0.6).delay(etDelay)) {
                etDotAngles[etIndex] = 0
            }
        }

        withAnimation(.easeInOut(duration: 0.8).delay(1.5)) {
            etGlowIntensity = 1.0
        }

        withAnimation(.easeIn(duration: 0.3).delay(2.7)) {
            etFinalFlash = 0.9
        }

        withAnimation(.easeOut(duration: 0.3).delay(3.0)) {
            etFinalFlash = 0
        }
    }
}

#Preview {
    ETSplashView()
}
