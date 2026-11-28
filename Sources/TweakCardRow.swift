import SwiftUI

struct TweakCardRow: View {
    @Binding var tweak: GestaltTweak
    var targetVersion: TargetIOSVersion = .v27
    @State private var isPressed = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 46, height: 46)
                    .overlay(Circle().stroke(Color.inkBlack, lineWidth: 3))
                Image(systemName: tweak.icon)
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(.inkBlack)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(tweak.title)
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundColor(.inkBlack)
                Text(tweak.subtitle)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(.inkBlack.opacity(0.65))
                Text(tweak.status(for: targetVersion).label)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(.inkBlack.opacity(0.8))
            }

            Spacer(minLength: 8)

            cartoonSwitch
        }
        .padding(14)
        .modifier(CartoonCardStyle(bgColor: tweak.isEnabled ? tweak.color : .white, isPressed: isPressed))
        .onTapGesture {
            toggle()
        }
    }

    private var cartoonSwitch: some View {
        ZStack(alignment: tweak.isEnabled ? .trailing : .leading) {
            Capsule()
                .fill(tweak.isEnabled ? Color.inkBlack : Color.inkBlack.opacity(0.15))
                .frame(width: 52, height: 30)
                .overlay(Capsule().stroke(Color.inkBlack, lineWidth: 2.5))

            Circle()
                .fill(Color.white)
                .frame(width: 22, height: 22)
                .overlay(Circle().stroke(Color.inkBlack, lineWidth: 2.5))
                .padding(3)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.65), value: tweak.isEnabled)
    }

    private func toggle() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        isPressed = true
        withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
            tweak.isEnabled.toggle()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            isPressed = false
        }
    }
}
