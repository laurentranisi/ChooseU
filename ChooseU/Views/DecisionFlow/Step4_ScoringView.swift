import SwiftUI

struct Step4_ScoringView: View {
    @ObservedObject var vm: DecisionFlowViewModel
    @State private var currentOptionIndex = 0

    var body: some View {
        VStack(spacing: 0) {
            // Option selector
            Picker("Option", selection: $currentOptionIndex) {
                ForEach(vm.options.indices, id: \.self) { i in
                    Text(vm.options[i].name).tag(i)
                }
            }
            .pickerStyle(.segmented)
            .padding()

            if currentOptionIndex < vm.options.count {
                let option = vm.options[currentOptionIndex]

                ScrollView {
                    VStack(spacing: 16) {
                        Text("Rate \"\(option.name)\"")
                            .font(.headline)

                        Text("Score each criterion from 1 (worst) to 10 (best)")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        ForEach(vm.criteria) { criterion in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(criterion.name)
                                        .font(.body)
                                    Spacer()
                                    ScoreDisplay(
                                        value: vm.getScore(optionId: option.id, criterionId: criterion.id)
                                    )
                                }

                                ScoreSlider(
                                    value: Binding(
                                        get: { vm.getScore(optionId: option.id, criterionId: criterion.id) },
                                        set: { vm.setScore(optionId: option.id, criterionId: criterion.id, value: $0) }
                                    )
                                )
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        }

                        // Progress indicator
                        HStack {
                            Text("Option \(currentOptionIndex + 1) of \(vm.options.count)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                            if currentOptionIndex < vm.options.count - 1 {
                                Button("Next Option") {
                                    withAnimation { currentOptionIndex += 1 }
                                }
                                .font(.caption)
                                .buttonStyle(.bordered)
                            }
                        }
                        .padding(.top, 8)
                    }
                    .padding()
                }
            }
        }
    }
}

struct ScoreDisplay: View {
    let value: Double

    var color: Color {
        switch value {
        case 1...3: return .red
        case 4...6: return .orange
        case 7...8: return .blue
        case 9...10: return .green
        default: return .secondary
        }
    }

    var body: some View {
        Text("\(Int(value))/10")
            .font(.headline)
            .foregroundColor(color)
            .frame(width: 50)
    }
}
