import SwiftUI
struct StudioHome: View {
    @EnvironmentObject private var studio:NeedleStudio
    @State private var editor=false
    var body:some View {
        NavigationStack {
            Screen {
                HStack(alignment:.center) {
                    EditorialHeading(eyebrow:"ORCHARD / NEEDLE",title:"Your studio",detail:"Sketch a chart, then stitch it.")
                    Spacer(minLength:12); OrchardMark().frame(width:70,height:70)
                }
                FabricPanel {
                    LabelTag(text:"WORK IN HAND")
                    HStack(alignment:.firstTextBaseline) {
                        Text("\(studio.state.projects.count)").font(.system(.largeTitle,design:.serif).weight(.bold))
                        Text("hoops").foregroundStyle(Cloth.muted)
                        Spacer()
                        Text("\(studio.state.projects.reduce(0){$0+$1.doneCount}) stitched").font(.subheadline)
                    }
                    TextileButton(title:"New project") { editor=true }.accessibilityIdentifier("newProject")
                }
                if studio.state.projects.isEmpty {
                    VStack(alignment:.leading,spacing:9) {
                        Image(systemName:"square.grid.3x3.topleft.filled").font(.largeTitle).foregroundStyle(Cloth.accent)
                        Text("An empty hoop awaits").font(.title2.weight(.semibold))
                        Text("Create a chart to design your first sampler.").foregroundStyle(Cloth.muted)
                    }.padding(.vertical,10)
                }
                ForEach(studio.state.projects.sorted{$0.updated > $1.updated}) { p in
                    NavigationLink { ProjectDetail(id:p.id) } label: {
                        FabricPanel {
                            HStack(alignment:.center,spacing:12) {
                                MiniChart(project:p).frame(width:60,height:60)
                                VStack(alignment:.leading,spacing:5) {
                                    Text(p.name).font(.headline).foregroundStyle(Cloth.ink)
                                    Text("\(p.size) × \(p.size) · \(p.doneCount)/\(p.stitchCount) stitches").font(.caption).foregroundStyle(Cloth.muted)
                                    ProgressView(value:Double(p.percent),total:100).tint(Cloth.accent)
                                }
                                Image(systemName:"chevron.right").foregroundStyle(Cloth.accent)
                            }
                        }
                    }.buttonStyle(.plain).accessibilityLabel("Project: \(p.name)").accessibilityIdentifier("project-\(p.name)")
                }
                HStack(alignment:.top,spacing:12) {
                    NavigationLink { AchievementsView() } label: { destinationTile("Achievements","seal.fill") }.buttonStyle(.plain)
                    NavigationLink { SettingsView() } label: { destinationTile("Settings","slider.horizontal.3") }.buttonStyle(.plain)
                }
            }
            .navigationTitle("").navigationBarTitleDisplayMode(.inline).toolbar(.hidden,for:.navigationBar)
            .sheet(isPresented:$editor) { ProjectEditor(id:nil) }
        }
    }
    func destinationTile(_ title:String,_ icon:String)->some View {
        VStack(alignment:.leading,spacing:8) { Image(systemName:icon).font(.title).foregroundStyle(Cloth.accent); Text(title).font(.headline).foregroundStyle(Cloth.ink) }
            .frame(maxWidth:.infinity,minHeight:90,alignment:.leading).padding(10).background(Cloth.paper,in:RoundedRectangle(cornerRadius:13))
    }
}
struct MiniChart: View {
    let project:NeedleProject
    var body:some View {
        Canvas { context,size in
            let step=min(size.width,size.height)/CGFloat(project.size)
            for i in project.cells.indices {
                let x=CGFloat(i%project.size)*step,y=CGFloat(i/project.size)*step
                if let cell=project.cells[i] {
                    context.fill(Path(CGRect(x:x+0.5,y:y+0.5,width:max(0,step-1),height:max(0,step-1))),with:.color(Color(hex:cell.color.hex)))
                } else {
                    context.stroke(Path(CGRect(x:x+0.5,y:y+0.5,width:max(0,step-1),height:max(0,step-1))),with:.color(Cloth.gridLine),lineWidth:0.5)
                }
            }
        }.accessibilityHidden(true)
    }
}
struct ProjectEditor: View {
    let id:UUID?
    @EnvironmentObject private var studio:NeedleStudio
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focused:Bool
    @State private var name=""
    @State private var size=8
    @State private var original=""
    @State private var invalid=false
    @State private var discard=false
    var body:some View {
        NavigationStack {
            Screen {
                EditorialHeading(eyebrow:"HOOP / 01",title:id == nil ? "Set the hoop" : "Rename project",detail:"Name the design. Chart dimensions are fixed once created.")
                FabricPanel {
                    Text("Project name").font(.headline)
                    TextField("e.g. Summer berries",text:$name).textFieldStyle(.roundedBorder).focused($focused)
                        .submitLabel(.done).onSubmit{focused=false}.accessibilityIdentifier("projectName")
                    if focused { Button("Done typing"){focused=false} }
                }
                if id == nil {
                    FabricPanel {
                        Stepper("Chart: \(size) × \(size)",value:$size,in:4...16).accessibilityIdentifier("chartSize")
                        Text("4–16 cells on each side. Start small, then work row by row.").font(.caption).foregroundStyle(Cloth.muted)
                    }
                }
                TextileButton(title:"Save project") { save() }.accessibilityIdentifier("projectSaveBottom")
            }
            .navigationTitle("").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement:.cancellationAction) { Button("Cancel"){ cancel() } }
                ToolbarItem(placement:.confirmationAction) { Button("Save"){save()}.fontWeight(.semibold).accessibilityIdentifier("projectSave") }
            }
            .interactiveDismissDisabled(name != original || (id == nil && size != 8))
            .confirmationDialog("Discard changes?",isPresented:$discard,titleVisibility:.visible) {
                Button("Discard changes",role:.destructive){dismiss()}; Button("Keep editing",role:.cancel){}
            }
            .alert("Enter a project name",isPresented:$invalid) { Button("OK",role:.cancel){} } message: { Text("Use 1–72 characters, excluding surrounding spaces.") }
            .onAppear { if let id,let p=studio.project(id) { name=p.name;size=p.size;original=p.name } }
        }
    }
    private func cancel() { if name != original || (id == nil && size != 8) { discard=true } else { dismiss() } }
    private func save() {
        guard Validation.name(name) != nil else { invalid=true; return }
        let ok=id.map{studio.rename($0,name:name)} ?? studio.create(name:name,size:size)
        if ok { dismiss() }
    }
}
struct ProjectDetail: View {
    let id:UUID
    @EnvironmentObject private var studio:NeedleStudio
    @Environment(\.dismiss) private var dismiss
    @State private var editor=false
    @State private var removing=false
    var body:some View {
        Group {
            if let p=studio.project(id) {
                Screen {
                    EditorialHeading(eyebrow:"PROJECT / \(p.size) × \(p.size)",title:p.name,detail:p.isFinished ? "Your chart is complete." : "\(p.remaining) stitches to go")
                    HStack(alignment:.center,spacing:16) {
                        MiniChart(project:p).frame(width:100,height:100).padding(9).background(Cloth.paper,in:RoundedRectangle(cornerRadius:15))
                        VStack(alignment:.leading,spacing:8) {
                            Text("\(p.percent)%").font(.system(.largeTitle,design:.serif).weight(.bold))
                            Text("\(p.doneCount) of \(p.stitchCount) stitches").font(.subheadline)
                            ProgressView(value:Double(p.percent),total:100).tint(Cloth.accent)
                        }
                    }
                    NavigationLink { ChartEditor(id:id) } label: { rowLink("Chart & stitch","square.grid.3x3.fill","Design or mark work done") }.buttonStyle(.plain)
                    NavigationLink { ThreadInventory(id:id) } label: { rowLink("Thread & rows","list.bullet.rectangle","Review colors and row counts") }.buttonStyle(.plain)
                    NavigationLink { ProjectJournal(id:id) } label: { rowLink("Journal","book.closed","\(p.notes.count) saved notes") }.buttonStyle(.plain)
                    Button("Rename project") { editor=true }.font(.headline)
                    Button("Delete project",role:.destructive){removing=true}
                }
            } else { Screen { Text("This project no longer exists.") } }
        }.navigationBarTitleDisplayMode(.inline).navigationTitle("")
            .sheet(isPresented:$editor){ProjectEditor(id:id)}
            .confirmationDialog("Delete this project and all its notes?",isPresented:$removing,titleVisibility:.visible) {
                Button("Delete project",role:.destructive) { if studio.delete(id){dismiss()} }; Button("Cancel",role:.cancel){}
            }
    }
    func rowLink(_ title:String,_ icon:String,_ sub:String)->some View {
        FabricPanel {
            HStack(spacing:15){
                Image(systemName:icon).font(.title2).foregroundStyle(Cloth.accent)
                VStack(alignment:.leading){Text(title).font(.headline).foregroundStyle(Cloth.ink);Text(sub).font(.caption).foregroundStyle(Cloth.muted)}
                Spacer();Image(systemName:"arrow.up.right").foregroundStyle(Cloth.accent)
            }
        }.accessibilityElement(children:.combine)
    }
}
#Preview { StudioHome().environmentObject(NeedleStudio(storage:JSONLibrary(url:URL.temporaryDirectory.appending(path:"preview-needle.json")))) }

#if DEBUG
#Preview("Project detail") { HoopPreview { ProjectDetail(id:$0) } }
#Preview("New project editor") { HoopPreview { _ in ProjectEditor(id:nil) } }
#endif
