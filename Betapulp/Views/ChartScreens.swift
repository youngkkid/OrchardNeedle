import SwiftUI
import UIKit
struct ChartEditor: View {
    let id:UUID
    @EnvironmentObject private var studio:NeedleStudio
    @AppStorage("showSymbols") private var symbols=true
    @AppStorage("stitchHaptics") private var haptics=true
    @Environment(\.accessibilityReduceMotion) private var reduced
    @State private var work=false
    @State private var paint:ThreadColor? = .berry
    @State private var row=1
    @State private var column=1
    @State private var palette=false
    var body:some View {
        Group {
            if let p=studio.project(id) {
                Screen {
                    EditorialHeading(eyebrow:"CHART / \(p.size) × \(p.size)",title:work ? "Stitch the chart" : "Design the chart",detail:work ? "Tap a painted cell to mark it done or undo." : "Pick a thread and tap a cell. Erase removes design and progress.")
                    Picker("Chart mode",selection:$work) { Text("Design").tag(false); Text("Work").tag(true) }.pickerStyle(.segmented).accessibilityIdentifier("chartMode")
                    if !work {
                        HStack {
                            Button { palette=true } label: {
                                Label(paint.map { "\($0.name) \($0.symbol)" } ?? "Eraser selected",systemImage:paint == nil ? "eraser" : "paintpalette.fill").font(.headline)
                            }.accessibilityIdentifier("paletteButton").buttonStyle(.bordered)
                            Spacer()
                            Button("Erase"){paint=nil}.buttonStyle(.bordered).accessibilityIdentifier("eraser")
                        }
                    }
                    HStack { Text("\(p.doneCount)/\(p.stitchCount) stitched").font(.headline).accessibilityIdentifier("chartProgress"); Spacer(); Text("\(p.remaining) left").font(.caption.weight(.semibold)) }
                    ScrollView(.horizontal) {
                        LazyVGrid(columns:Array(repeating:GridItem(.fixed(32),spacing:3),count:p.size),spacing:3) {
                            ForEach(p.cells.indices,id:\.self) { i in
                                Button { apply(i) } label: { StitchCell(stitch:p.cells[i],symbols:symbols) }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Row \(i/p.size+1), column \(i%p.size+1), \(cellDescription(p.cells[i]))")
                                    .accessibilityIdentifier("cell-\(i)").accessibilityAddTraits(p.cells[i]?.finished == true ? .isSelected : [])
                            }
                        }.padding(9).background(Cloth.paper,in:RoundedRectangle(cornerRadius:12))
                    }.defaultScrollAnchor(.leading)
                    FabricPanel {
                        LabelTag(text:"PRECISE CELL CONTROL")
                        Stepper("Row \(row)",value:$row,in:1...p.size)
                        Stepper("Column \(column)",value:$column,in:1...p.size)
                        Text(cellDescription(p.cells[(row-1)*p.size+column-1])).font(.subheadline)
                        TextileButton(title:work ? "Toggle selected stitch" : "Apply selected thread") { apply((row-1)*p.size+column-1) }
                    }
                    Text("Tip: changing a cell's color clears completion for that cell; choosing the same color leaves it unchanged.").font(.caption).foregroundStyle(Cloth.muted)
                }
            } else { Screen { Text("Chart unavailable.") } }
        }.navigationTitle("").navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented:$palette){ PaletteView(selection:$paint) }
    }
    func cellDescription(_ stitch:Stitch?) -> String {
        guard let stitch else { return "Blank" }
        return "\(stitch.color.name) \(stitch.finished ? "complete" : "unstitched")"
    }
    func apply(_ i:Int) {
        if work {
            guard studio.project(id)?.cells[i] != nil else { return }
            if reduced { _ = studio.toggle(id,index:i) }
            else { withAnimation(.easeInOut(duration:0.15)) { _ = studio.toggle(id,index:i) } }
            if haptics { UIImpactFeedbackGenerator(style:.soft).impactOccurred() }
        } else {
            if reduced { _ = studio.paint(id,index:i,color:paint) }
            else { withAnimation(.easeInOut(duration:0.15)) { _ = studio.paint(id,index:i,color:paint) } }
        }
    }
}
struct StitchCell: View {
    let stitch:Stitch?
    let symbols:Bool
    var body:some View {
        ZStack {
            RoundedRectangle(cornerRadius:3).fill(stitch.map { Color(hex:$0.color.hex) } ?? Cloth.paper)
            RoundedRectangle(cornerRadius:3).strokeBorder(stitch == nil ? Cloth.gridLine : Cloth.ink.opacity(0.35),lineWidth:1)
            if let stitch {
                if stitch.finished { Image(systemName:"checkmark").font(.system(size:16,weight:.heavy)).foregroundStyle(.white).shadow(color:.black.opacity(0.5),radius:1) }
                else if symbols { Text(stitch.color.symbol).font(.system(size:18,weight:.heavy,design:.monospaced)).foregroundStyle(stitch.color == .peach || stitch.color == .honey ? Cloth.ink : .white) }
            }
        }.frame(width:32,height:32)
    }
}
struct PaletteView: View {
    @Binding var selection:ThreadColor?
    @Environment(\.dismiss) private var dismiss
    var body:some View {
        NavigationStack {
            Screen {
                EditorialHeading(eyebrow:"THREAD BOOK",title:"Choose a thread",detail:"Each color has its own symbol for easy reading.")
                ForEach(ThreadColor.allCases) { color in
                    Button { selection=color;dismiss() } label: {
                        FabricPanel { HStack{ StitchCell(stitch:Stitch(color:color),symbols:true); Text(color.name).font(.headline).foregroundStyle(Cloth.ink); Spacer(); if selection==color { Image(systemName:"checkmark.circle.fill").foregroundStyle(Cloth.accent) } } }
                    }.buttonStyle(.plain).accessibilityIdentifier("thread-\(color.rawValue)")
                }
            }.navigationTitle("").navigationBarTitleDisplayMode(.inline).toolbar { ToolbarItem(placement:.cancellationAction){Button("Close"){dismiss()}} }
        }
    }
}
struct ThreadInventory:View {
    let id:UUID
    @EnvironmentObject var studio:NeedleStudio
    var body:some View {
        Screen {
            if let p=studio.project(id) {
                EditorialHeading(eyebrow:"COUNT THE COTTON",title:"Thread & rows",detail:"Counts come directly from your chart, never estimates of strand length.")
                FabricPanel {
                    Text("Thread tally").font(.title3.bold())
                    if p.threadCounts.isEmpty { Text("Paint your first stitch to see thread counts.").foregroundStyle(Cloth.muted) }
                    ForEach(p.threadCounts,id:\.0) { entry in
                        HStack{StitchCell(stitch:Stitch(color:entry.0),symbols:true);Text(entry.0.name);Spacer();Text("\(entry.2)/\(entry.1)").font(.headline)}
                    }
                }
                FabricPanel {
                    Text("Row progress").font(.title3.bold())
                    ForEach(0..<p.size,id:\.self){ row in
                        let counts=p.rowCounts(row)
                        HStack {
                            Text("Row \(row+1)").font(.subheadline); Spacer()
                            Text("\(counts.done)/\(counts.total)").monospacedDigit().foregroundStyle(Cloth.muted)
                            Image(systemName:counts.total > 0 && counts.done==counts.total ? "checkmark.circle.fill" : "circle").foregroundStyle(Cloth.accent)
                        }
                        .accessibilityElement(children:.combine)
                    }
                }
            }
        }.navigationTitle("").navigationBarTitleDisplayMode(.inline)
    }
}
#Preview { StitchCell(stitch:Stitch(color:.berry),symbols:true) }
#Preview { PaletteView(selection:.constant(.berry)) }

#if DEBUG
#Preview("Chart editor") { HoopPreview { ChartEditor(id:$0) } }
#Preview("Thread & rows") { HoopPreview { ThreadInventory(id:$0) } }
#endif
