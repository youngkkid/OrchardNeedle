import SwiftUI
enum Cloth {
    static let background = Color(hex:0xFFF3CF)
    static let paper = Color(hex:0xFFFAE9)
    static let ink = Color(hex:0x40243D)
    static let berry = Color(hex:0xA72E58)
    static let muted = Color(hex:0x775D6D)
    static let line = Color(hex:0xDDCDA8)
}
extension Color {
    init(hex:UInt32) { self.init(red:Double((hex>>16)&255)/255,green:Double((hex>>8)&255)/255,blue:Double(hex&255)/255) }
}
struct OrchardMark: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius:20).fill(Cloth.berry)
            VStack(spacing:3) {
                Image(systemName:"leaf.fill").font(.system(size:20)).rotationEffect(.degrees(20)).foregroundStyle(Color(hex:0xF5D589))
                LazyVGrid(columns:Array(repeating:GridItem(.fixed(11),spacing:2), count:5),spacing:2) {
                    ForEach(0..<25) { i in
                        Text([0,4,20,24,21,23].contains(i) ? " " : "×")
                            .font(.system(size:13,weight:.heavy,design:.monospaced))
                            .foregroundStyle(Cloth.paper)
                            .frame(width:11,height:11)
                    }
                }
            }
        }.accessibilityHidden(true)
    }
}
struct TextileButton: View {
    let title: String; let action: () -> Void
    var body: some View {
        Button(action:action) {
            Text(title).font(.headline.weight(.semibold)).foregroundStyle(.white)
                .frame(maxWidth:.infinity,minHeight:48).padding(.horizontal,8)
                .background(Cloth.berry,in:RoundedRectangle(cornerRadius:11))
        }.buttonStyle(.plain)
    }
}
struct LabelTag: View {
    let text:String
    var body: some View { Text(text).font(.caption.weight(.heavy)).tracking(1).foregroundStyle(Cloth.berry) }
}
struct FabricPanel<Content:View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment:.leading,spacing:12) { content }
            .padding(16).frame(maxWidth:.infinity,alignment:.leading)
            .background(Cloth.paper,in:RoundedRectangle(cornerRadius:15))
            .overlay(RoundedRectangle(cornerRadius:15).strokeBorder(Cloth.line,style:StrokeStyle(lineWidth:1,dash:[4,3])))
    }
}
struct Screen<Content:View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView { VStack(alignment:.leading,spacing:18) { content }.frame(maxWidth:560,alignment:.leading).padding(20).frame(maxWidth:.infinity) }
            .scrollDismissesKeyboard(.interactively)
            .background(Cloth.background).foregroundStyle(Cloth.ink)
    }
}
struct EditorialHeading: View {
    let eyebrow:String; let title:String; let detail:String
    var body: some View {
        VStack(alignment:.leading,spacing:7) {
            LabelTag(text:eyebrow)
            Text(title).font(.system(.largeTitle,design:.serif).weight(.bold)).fixedSize(horizontal:false,vertical:true)
            Text(detail).font(.subheadline).foregroundStyle(Cloth.muted).fixedSize(horizontal:false,vertical:true)
        }
    }
}
struct Onboarding: View {
    @State private var page=0
    @Environment(\.accessibilityReduceMotion) private var reduced
    var enter:(Bool)->Void
    var body: some View {
        Screen {
            OrchardMark().frame(width:102,height:102).padding(.top,30)
            LabelTag(text:page == 0 ? "01 / SKETCH" : "02 / STITCH")
            Text(page == 0 ? "Every stitch starts with an idea." : "Finish at your own pace.").font(.system(.largeTitle,design:.serif).weight(.bold))
            Text(page == 0 ? "Make a chart on a cotton-like grid. Paint with thread colors and see your pattern take shape." : "Switch to Work mode to mark stitches, count each row, and keep notes for your next session. Everything stays on your device.").font(.body).foregroundStyle(Cloth.muted)
            if page == 0 {
                TextileButton(title:"Continue") { if reduced { page=1 } else { withAnimation(.easeInOut(duration:0.25)) { page=1 } } }
            } else {
                TextileButton(title:"Open my studio") { enter(false) }
                #if DEBUG
                Button("Explore sample project") { enter(true) }.font(.headline)
                #endif
                Button("Back") { page=0 }.font(.subheadline)
            }
        }
    }
}
#Preview { Onboarding { _ in } }
#Preview { FabricPanel { EditorialHeading(eyebrow:"A LITTLE ATELIER",title:"Studio",detail:"One row at a time.") } }

#if DEBUG
/// Isolated preview fixture; not included in Release, never touches the user's library.
struct HoopPreview<Content:View>:View {
    @StateObject private var studio:NeedleStudio
    private let id:UUID
    private let content:(UUID)->Content
    init(@ViewBuilder content:@escaping (UUID)->Content) {
        let local=NeedleStudio(storage:JSONLibrary(url:URL.temporaryDirectory.appending(path:"OrchardPreview-"+UUID().uuidString).appending(path:"library.json")))
        _ = local.loadSample()
        _studio=StateObject(wrappedValue:local)
        id=local.state.projects.first?.id ?? UUID()
        self.content=content
    }
    var body:some View {
        NavigationStack { content(id) }.environmentObject(studio).environment(\.locale,Locale(identifier:"en_US"))
    }
}
#endif
