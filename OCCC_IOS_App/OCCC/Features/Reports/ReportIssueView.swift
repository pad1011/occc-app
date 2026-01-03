import PhotosUI
import SwiftUI

struct ReportIssueView: View {
    @EnvironmentObject var translationManager: TranslationManager
    @StateObject private var viewModel = ReportIssueViewModel()
    @State private var selectedItems: [PhotosPickerItem] = []

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(translationManager.t("Report an Issue"))
                        .font(.headline)
                    Text("Reports are queued and submitted when the network is available.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Section(translationManager.t("Category")) {
                Picker(translationManager.t("Category"), selection: $viewModel.selectedCategory) {
                    ForEach(viewModel.categories) { category in
                        Text(category.name).tag(Optional(category))
                    }
                }
                .pickerStyle(.menu)
            }

            Section("Title") {
                TextField("Title", text: $viewModel.title)
                    .textInputAutocapitalization(.sentences)
            }

            Section(translationManager.t("Description")) {
                TextEditor(text: $viewModel.description)
                    .frame(minHeight: 140)
            }

            Section("Photos") {
                PhotosPicker(
                    selection: $selectedItems,
                    maxSelectionCount: 3,
                    matching: .images,
                    photoLibrary: .shared()
                ) {
                    Label("Add Photos", systemImage: "photo.on.rectangle")
                }

                if !viewModel.photos.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(viewModel.photos) { photo in
                                ZStack(alignment: .topTrailing) {
                                    Image(uiImage: photo.image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 90, height: 90)
                                        .clipped()
                                        .cornerRadius(12)

                                    Button {
                                        viewModel.removePhoto(photo)
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.white)
                                            .background(Color.black.opacity(0.6))
                                            .clipShape(Circle())
                                    }
                                    .offset(x: 6, y: -6)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }

            Section {
                Button {
                    Task {
                        await viewModel.submitReport()
                    }
                } label: {
                    HStack {
                        Spacer()
                        if viewModel.isSubmitting {
                            ProgressView()
                        } else {
                            Text(translationManager.t("Submit"))
                                .fontWeight(.semibold)
                        }
                        Spacer()
                    }
                }
                .disabled(viewModel.isSubmitting)
            }
        }
        .navigationTitle(translationManager.t("Report an Issue"))
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadCategories()
        }
        .onChange(of: selectedItems) { newItems in
            guard !newItems.isEmpty else { return }
            Task {
                await viewModel.handleSelectedItems(newItems)
                selectedItems = []
            }
        }
        .alert("Notice", isPresented: Binding(get: {
            viewModel.errorMessage != nil || viewModel.successMessage != nil
        }, set: { _ in
            viewModel.errorMessage = nil
            viewModel.successMessage = nil
        })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? viewModel.successMessage ?? "")
        }
    }
}
