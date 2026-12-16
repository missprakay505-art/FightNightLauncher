import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var selectedTab = "Game"
    @State private var selectedFileName: String = "None"
    @State private var selectedFileURL: URL?
    @State private var showFilePicker = false
    @State private var pickerMode: PickerMode = .iso
    @State private var showAlert = false
    @State private var alertMessage = ""

    let tabs = ["Game", "Extras", "Graphics", "Controls", "Audio", "Advanced"]

    enum PickerMode {
        case iso, folder
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(tabs, id: \.self) { tab in
                            Button(action: { selectedTab = tab }) {
                                Text(tab)
                                    .font(.subheadline.weight(.medium))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedTab == tab ? Color.gray.opacity(0.4) : Color.clear)
                                    .foregroundColor(.white)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                if selectedTab == "Game" {
                    List {
                        Section(header: Text("GAME SOURCE")) {
                            HStack(spacing: 14) {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(width: 54, height: 54)
                                    .overlay(Text("FNC").font(.caption.bold()))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Selected Game Disc / Folder")
                                        .font(.headline)
                                    Text("Selected: \(selectedFileName)")
                                        .font(.subheadline)
                                        .foregroundColor(selectedFileName == "None" ? .gray : .green)
                                }
                            }
                            .padding(.vertical, 4)

                            Button(action: {
                                pickerMode = .iso
                                showFilePicker = true
                            }) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Choose ISO Image...")
                                        .foregroundColor(.white)
                                    Text("Select a retail Fight Night Champion .iso file from Documents or external storage.")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }

                            Button(action: {
                                pickerMode = .folder
                                showFilePicker = true
                            }) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Choose Extracted Folder...")
                                        .foregroundColor(.white)
                                    Text("Select an extracted game directory containing default.xex and databigs/.")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                } else {
                    Spacer()
                    Text("\(selectedTab) Settings")
                        .foregroundColor(.gray)
                    Spacer()
                }
            }
            .navigationTitle("Fight Night Champion")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Reset") {
                        selectedFileName = "None"
                        selectedFileURL = nil
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Play") {
                        launchGame()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                }
            }
            .fileImporter(
                isPresented: $showFilePicker,
                allowedContentTypes: pickerMode == .iso ? [.data, .diskImage] : [.folder],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let url = urls.first {
                        _ = url.startAccessingSecurityScopedResource()
                        selectedFileURL = url
                        selectedFileName = url.lastPathComponent
                    }
                case .failure(let error):
                    alertMessage = error.localizedDescription
                    showAlert = true
                }
            }
            .alert("Status", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }

    func launchGame() {
        guard let url = selectedFileURL else {
            alertMessage = "กรุณาเลือกไฟล์ Fight Night Champion.iso หรือโฟลเดอร์เกมก่อนกด Play"
            showAlert = true
            return
        }
        alertMessage = "เลือกไฟล์: \(url.lastPathComponent)\n(หน้านี้เป็น UI Launcher ที่ยังไม่ผูก Core Emulator Xbox 360)"
        showAlert = true
    }
}