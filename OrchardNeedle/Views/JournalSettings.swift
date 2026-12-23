import SwiftUI
struct ProjectJournal:View {
    let id:UUID
    @EnvironmentObject private var studio:NeedleStudio
    @State private var editor:NoteSelection?
    @State private var deleting:UUID?
    var body:some View {
        Screen {
            EditorialHeading(eyebrow:"FIELD NOTES",title:"Journal",detail:"Record thread choices, reminders and discoveries.")
            TextileButton(title:"New note"){editor=NoteSelection(id:nil,text:"")}
            if let p=studio.project(id) {
                if p.notes.isEmpty { FabricPanel{Text("No notes yet").font(.headline);Text("Leave a note for the next time you pick up the hoop.").foregroundStyle(Cloth.muted)} }
                ForEach(p.notes.reversed()) { note in
                    FabricPanel {
                        Text(note.date.formatted(.dateTime.locale(Locale(identifier:"en_US")).month().day().year())).font(.caption.weight(.semibold)).foregroundStyle(Cloth.berry)
                        Text(note.text).font(.body).accessibilityIdentifier("note-\(note.text)")
                        HStack { Button("Edit note"){editor=NoteSelection(id:note.id,text:note.text)};Spacer();Button("Delete note",role:.destructive){deleting=note.id} }
                    }
                }
            }
        }.navigationTitle("").navigationBarTitleDisplayMode(.inline)
            .sheet(item:$editor){ selection in NoteEditor(projectID:id,noteID:selection.id,text:selection.text)}
            .confirmationDialog("Delete this note?",isPresented:Binding(get:{deleting != nil},set:{if !$0 {deleting=nil}}),titleVisibility:.visible) {
                Button("Delete note",role:.destructive){if let n=deleting{_ = studio.deleteNote(id,noteID:n)};deleting=nil}
                Button("Cancel",role:.cancel){deleting=nil}
            }
    }
}
struct NoteSelection:Identifiable { let id:UUID?;let text:String }
struct NoteEditor:View {
    let projectID:UUID;let noteID:UUID?
    @State var text:String
    @EnvironmentObject private var studio:NeedleStudio
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focus:Bool
    @State private var invalid=false
    @State private var discard=false
    @State private var original:String?
    var body:some View {
        NavigationStack {
            Screen {
                EditorialHeading(eyebrow:"A SMALL RECORD",title:"Note",detail:"Keep a memory of the making.")
                FabricPanel {
                    HStack { Text("Journal note").font(.headline); Spacer(); Button("Done typing"){focus=false}.disabled(!focus).frame(minHeight:44) }
                    TextEditor(text:$text).focused($focus).frame(minHeight:140).scrollContentBackground(.hidden).background(Cloth.paper).accessibilityIdentifier("noteText")
                    Text("\(text.count) / 2000").font(.caption).foregroundStyle(Cloth.muted)
                }
                TextileButton(title:"Save note"){save()}
            }.navigationTitle("").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement:.cancellationAction){Button("Cancel"){if text != original {discard=true}else{dismiss()}}}
                    ToolbarItem(placement:.confirmationAction){Button("Save"){save()}.accessibilityIdentifier("noteSave")}
                }
                .onAppear{if original==nil { original=text }}
                .interactiveDismissDisabled(text != original)
                .confirmationDialog("Discard changes?",isPresented:$discard,titleVisibility:.visible){ Button("Discard changes",role:.destructive){dismiss()};Button("Keep editing",role:.cancel){} }
                .alert("Enter a note",isPresented:$invalid){Button("OK",role:.cancel){}}message:{Text("Use 1–2000 characters, excluding surrounding spaces.")}
        }
    }
    func save(){ guard Validation.note(text) != nil else{invalid=true;return}; if studio.saveNote(projectID,noteID:noteID,text:text){dismiss()} }
}
struct AchievementsView:View {
    @EnvironmentObject private var studio:NeedleStudio
    var body: some View {
        Screen {
            EditorialHeading(eyebrow:"THE WALL OF HOOPS",title:"Achievements",detail:"Small milestones from real work. Earned badges stay with you.")
            ForEach(Badge.allCases){badge in
                let earned=studio.state.earned.contains(badge)
                FabricPanel {
                    HStack(spacing:12){
                        Image(systemName:earned ? "seal.fill" : "seal").font(.system(size:32)).foregroundStyle(earned ? Cloth.berry : Cloth.muted)
                        VStack(alignment:.leading,spacing:5){Text(badge.title).font(.headline);Text(badge.detail).font(.caption).foregroundStyle(Cloth.muted);ProgressView(value:Double(studio.state.progress(badge)),total:Double(badge.target)).tint(Cloth.berry)}
                        Text(earned ? "Earned" : "\(studio.state.progress(badge))/\(badge.target)").font(.caption.weight(.bold)).foregroundStyle(Cloth.berry)
                    }
                }.accessibilityElement(children:.combine).accessibilityIdentifier("badge-\(badge.rawValue)")
            }
        }.navigationTitle("").navigationBarTitleDisplayMode(.inline)
    }
}
struct SettingsView:View {
    @AppStorage("showSymbols") private var symbols=true
    @AppStorage("stitchHaptics") private var haptics=true
    var body:some View {
        Screen {
            EditorialHeading(eyebrow:"YOUR WORKBENCH",title:"Settings",detail:"Make the studio comfortable for you.")
            FabricPanel {
                Toggle("Thread symbols",isOn:$symbols).accessibilityIdentifier("symbolsToggle")
                Text("Show identifying marks on unstitched chart cells. Spoken labels always include the color.").font(.caption).foregroundStyle(Cloth.muted)
            }
            FabricPanel {
                Toggle("Stitch haptics",isOn:$haptics).accessibilityIdentifier("hapticsToggle")
                Text("Feel a light pulse when marking a stitch on supported devices.").font(.caption).foregroundStyle(Cloth.muted)
            }
            FabricPanel { Text("Local by design").font(.headline);Text("All charts and notes stay on this device. No account or internet connection is required.").foregroundStyle(Cloth.muted) }
            FabricPanel {
                NavigationLink { PrivacyPolicyView() } label: { Label("Privacy Policy", systemImage: "doc.text") }
                    .frame(minHeight: 44).accessibilityIdentifier("privacyPolicy")
                NavigationLink { PrivacyPolicyView(online: false) } label: { Text("Read policy offline").font(.caption) }
                    .frame(minHeight:44).accessibilityIdentifier("privacyPolicyOffline")
            }
            Text("Orchard Needle 1.0").font(.caption).foregroundStyle(Cloth.muted)
        }.navigationTitle("").navigationBarTitleDisplayMode(.inline)
    }
}
#Preview { SettingsView() }
#Preview { AchievementsView().environmentObject(NeedleStudio(storage:JSONLibrary(url:URL.temporaryDirectory.appending(path:"preview-awards.json")))) }

#if DEBUG
#Preview("Journal") { HoopPreview { ProjectJournal(id:$0) } }
#Preview("Note editor") { HoopPreview { NoteEditor(projectID:$0,noteID:nil,text:"Practice note") } }
#endif
