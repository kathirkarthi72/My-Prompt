//
//  ContentView.swift
//  My Prompt App
//
//  Created by Kathiresan Murugan on 11/12/25.
//

import SwiftUI
import FoundationModels
import Combine

enum MyPromptState {
    case none
    case requesting
}

class SummaryViewModel: ObservableObject {
    @Published var promptText: String = ""
    @Published var result: String = "" //LanguageModelSession.Response<String>
    @Published var isLoading: MyPromptState = .none
    @Published var requested: String = ""
    @Published var isSheetPresent: Bool = false
    
    var isButtonEnabled: Bool {
        !promptText.isEmpty
    }
    
    private func summarize() async {
        guard !requested.isEmpty else { return }
        
        isLoading = .requesting
        defer { isLoading = .none }
        
        do {
            let session = LanguageModelSession()
            let response = try await session.respond(to: requested)
            result = response.content
        } catch {
            result = "Error: \(error.localizedDescription)"
        }
    }
    
    func sumbit() {
        requested = promptText
        promptText = ""
        Task {
            await summarize()
        }
    }
}

struct ContentView: View {
    @StateObject private var viewModel = SummaryViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 16) {
                    if !viewModel.requested.isEmpty {
                        HStack {
                            Spacer()
                            Text(viewModel.requested)
                                .font(.headline)
                                .bold()
                                .padding(8)
                                .background {
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(lineWidth: 1)
                                        .fill(Color.secondary)
                                }
                        }
                    }
                    
                    if viewModel.isLoading == .requesting {
                        Text("Loading...")
                            .font(.body)
                    } else {
                        if !viewModel.result.isEmpty {
                            Text(viewModel.result)
                                .font(.body)
                                .padding(8)
                                .background {
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(lineWidth: 1)
                                }
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            Button {
                withAnimation(.spring()) {
                    viewModel.isSheetPresent.toggle()
                }
            } label: {
                Text("Ask me anything!")
            }
            .buttonStyle(.plain)
            .padding()
            .contentShape(.containerRelative)
            .glassEffect(.regular, in: .containerRelative)

            .padding(.horizontal)
            .navigationBarTitleDisplayMode(.automatic)
            .navigationTitle("What is on your mind?")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $viewModel.isSheetPresent) {
                withAnimation {
                    SearchFieldView(viewModel: viewModel)
                        .presentationDragIndicator(.automatic)
                        .presentationDetents([.medium, .large])
                        .presentationContentInteraction(.resizes)
                }
            }
        }
    }
}

struct SearchFieldView: View {
    @ObservedObject var viewModel: SummaryViewModel
    @FocusState private var textFieldFocused: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            HStack(alignment: .bottom, spacing: 10) {
                TextField("Type your prompt here...", text: $viewModel.promptText, axis: .vertical)
                    .focused($textFieldFocused)
                    .font(.title2)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .onSubmit {
                        viewModel.sumbit()
                        dismiss()
                    }
                Button {
                    viewModel.sumbit()
                    dismiss()
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .resizable()
                        .frame(width: 40, height: 40)
                        .foregroundStyle(.black)
                        .frame(alignment: .bottomTrailing)
                }
                .disabled(!viewModel.isButtonEnabled)
            }
            .safeAreaPadding()
            .navigationTitle("Ask me anything!")
            .toolbarTitleDisplayMode(.inline)
        }
        .onAppear {
            textFieldFocused = true
        }
    }
}

#Preview {
    ContentView()
}
