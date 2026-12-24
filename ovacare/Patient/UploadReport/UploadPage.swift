import SwiftUI
import UniformTypeIdentifiers

struct UploadReportView: View {

    @Environment(\.dismiss) private var dismiss

    @StateObject private var viewModel = UploadReportViewModel()

    @State private var showFileImporter = false
    @State private var selectedFileName: String?
    @State private var selectedFileURL: URL?
    @State private var selectedFileDate: String = ""
    @State private var uploadProgress: Double = 0

    private var hasFile: Bool {
        selectedFileURL != nil
    }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.95, green: 0.92, blue: 1.0),
                    Color.white
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {

                Text("Upload Report")
                    .font(.system(size: 22, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        // Upload Card
                        Button {
                            showFileImporter = true
                        } label: {
                            VStack(spacing: 15) {
                                Circle()
                                    .fill(Color.purple.opacity(0.1))
                                    .frame(width: 70, height: 70)
                                    .overlay(
                                        Image(systemName: "arrow.up.doc.fill")
                                            .font(.system(size: 28, weight: .semibold))
                                            .foregroundColor(.purple)
                                    )

                                Text("Click to upload medical report")
                                    .font(.system(size: 18, weight: .medium))

                                Text("PDF, JPG, PNG")
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray)
                            }
                            .padding(.vertical, 40)
                            .frame(maxWidth: .infinity)
                            .background(RoundedRectangle(cornerRadius: 24).fill(.white))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [6]))
                                    .foregroundColor(.purple.opacity(0.2))
                            )
                            .padding(.horizontal, 20)
                        }
                        .buttonStyle(.plain)

                        if let name = selectedFileName {
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.purple.opacity(0.12))
                                    .frame(width: 40, height: 40)
                                    .overlay(Image(systemName: "doc.fill").foregroundColor(.purple))

                                VStack(alignment: .leading, spacing: 6) {
                                    Text(name).font(.system(size: 14, weight: .medium))
                                    Text(selectedFileDate).font(.system(size: 12)).foregroundColor(.gray)
                                    ProgressView(value: uploadProgress)
                                        .tint(.purple)
                                }
                                Spacer()
                            }
                            .padding()
                            .background(RoundedRectangle(cornerRadius: 18).fill(.white))
                            .padding(.horizontal, 20)
                        }
                    }
                }

                // Upload Button
                Button(action: {
                    if let fileURL = selectedFileURL {
                        viewModel.uploadReport(fileURL: fileURL)
                    }
                }) {
                    Text(viewModel.isUploading ? "Uploading..." : "Upload")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 18)
                            .fill(hasFile && !viewModel.isUploading ? .purple : .purple.opacity(0.4)))
                }
                .disabled(!hasFile || viewModel.isUploading)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .fileImporter(isPresented: $showFileImporter,
                      allowedContentTypes: [.pdf, .jpeg, .png]) { result in
            if case let .success(url) = result {
                selectedFileName = url.lastPathComponent
                selectedFileURL = url
                selectedFileDate = formattedToday()
                uploadProgress = 0
            }
        }
        .overlay(
            VStack {
                if let msg = viewModel.successMessage {
                    toastView(msg, .green)
                }
                if let err = viewModel.errorMessage {
                    toastView(err, .red)
                }
                Spacer()
            }
            .padding(.top, 50)
        )
    }

    private func toastView(_ text: String, _ color: Color) -> some View {
        Text(text)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(color)
            .foregroundColor(.white)
            .cornerRadius(20)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        viewModel.successMessage = nil
                        viewModel.errorMessage = nil
                    }
                }
            }
    }

    private func formattedToday() -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: Date())
    }
}
