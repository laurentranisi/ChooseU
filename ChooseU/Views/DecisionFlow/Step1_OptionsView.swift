import SwiftUI

struct Step1_OptionsView: View {
    @ObservedObject var vm: DecisionFlowViewModel
    @State private var newOptionName = ""
    @FocusState private var isInputFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Title
                VStack(alignment: .leading, spacing: 6) {
                    Text("What are you deciding?")
                        .font(.headline)

                    TextField("e.g., Where to eat tonight", text: $vm.title)
                        .textFieldStyle(.roundedBorder)
                        .font(.body)
                }

                // Category
                VStack(alignment: .leading, spacing: 6) {
                    Text("Category (optional)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    TextField("e.g., dining, travel, career", text: $vm.category)
                        .textFieldStyle(.roundedBorder)
                        .font(.body)
                }

                Divider()

                // Options
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Your Options")
                            .font(.headline)
                        Spacer()
                        Text("\(vm.options.count) added")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    ForEach(vm.options) { option in
                        HStack {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .foregroundColor(.accentColor)
                            Text(option.name)
                                .font(.body)
                            Spacer()
                            Button {
                                withAnimation { vm.removeOption(option.id) }
                            } label: {
                                Image(systemName: "trash")
                                    .font(.caption)
                                    .foregroundColor(.red)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                    }

                    // Add option
                    HStack(spacing: 8) {
                        TextField("Add an option...", text: $newOptionName)
                            .textFieldStyle(.roundedBorder)
                            .focused($isInputFocused)
                            .onSubmit {
                                addOption()
                            }

                        Button {
                            addOption()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.accentColor)
                        }
                        .disabled(newOptionName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }

                    if vm.options.count < 2 {
                        Label("Add at least 2 options to continue", systemImage: "info.circle")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            .padding()
        }
    }

    private func addOption() {
        let trimmed = newOptionName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        withAnimation {
            vm.addOption(name: trimmed)
        }
        newOptionName = ""
        isInputFocused = true
    }
}
