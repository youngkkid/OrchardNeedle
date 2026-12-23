import SwiftUI
@main struct OrchardNeedleApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var studio = NeedleStudio()
    var body: some Scene {
        WindowGroup {
            LaunchGate().environmentObject(studio)
                .environment(\.locale,Locale(identifier:"en_US"))
                .preferredColorScheme(.light)
                .tint(Cloth.berry)
                .alert("Storage",isPresented:Binding(get:{ studio.error != nil },set:{ if !$0 { studio.error = nil } })) {
                    Button("OK",role:.cancel) { studio.error = nil }
                } message: { Text(studio.error ?? "") }
        }
    }
}
struct LaunchGate: View {
    @AppStorage("onboarded") private var onboarded = false
    @EnvironmentObject private var studio: NeedleStudio
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var splash = true
    @State private var needle = false
    var body: some View {
        Group {
            if splash {
                ZStack {
                    Cloth.background.ignoresSafeArea()
                    VStack(spacing:18) {
                        OrchardMark().frame(width:110,height:110).rotationEffect(.degrees(needle ? 0 : -14)).scaleEffect(needle ? 1 : 0.85)
                        Text("Orchard Needle").font(.system(.largeTitle,design:.serif).weight(.semibold))
                        Text("MAKE SOMETHING BY HAND").font(.caption2.weight(.heavy)).tracking(3)
                    }.foregroundStyle(Cloth.ink)
                }.task {
                    if !reduceMotion { withAnimation(.spring(duration:0.65)) { needle = true } }
                    else { needle = true }
                    try? await Task.sleep(for:.milliseconds(reduceMotion ? 100 : 650))
                    if reduceMotion { splash = false } else { withAnimation(.easeOut(duration:0.2)) { splash = false } }
                }
            } else if !onboarded {
                Onboarding { demo in
                    #if DEBUG
                    if demo && !studio.loadSample() { return }
                    #endif
                    onboarded = true
                }
            } else { StudioHome() }
        }
    }
}

