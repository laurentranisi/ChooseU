import SwiftUI

struct DecisionFlowSheet: View {
    @StateObject private var vm = DecisionFlowViewModel()
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Step Indicator
                StepIndicatorView(
                    steps: DecisionFlowViewModel.Step.allCases,
                    current: vm.currentStep
                )
                .padding(.horizontal)
                .padding(.top, 8)

                // Step Content
                Group {
                    switch vm.currentStep {
                    case .options:
                        Step1_OptionsView(vm: vm)
                    case .criteria:
                        Step2_CriteriaView(vm: vm)
                    case .weights:
                        Step3_WeightsView(vm: vm)
                    case .scoring:
                        Step4_ScoringView(vm: vm)
                    case .results:
                        Step5_ResultsView(vm: vm)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(.easeInOut(duration: 0.3), value: vm.currentStep)

                // Navigation Buttons
                HStack(spacing: 16) {
                    if vm.currentStep != .options {
                        Button {
                            withAnimation { vm.goBack() }
                        } label: {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        }
                        .foregroundColor(.primary)
                    }

                    if vm.currentStep != .results {
                        Button {
                            withAnimation { vm.advance() }
                        } label: {
                            HStack {
                                Text("Next")
                                Image(systemName: "chevron.right")
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(vm.canAdvance ? Color.accentColor : Color.gray.opacity(0.3))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(!vm.canAdvance)
                    } else {
                        Button {
                            Task {
                                await vm.saveDecision()
                                dismiss()
                            }
                        } label: {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Save & Done")
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("New Decision")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .overlay {
                if vm.isLoading {
                    Color.black.opacity(0.2)
                        .ignoresSafeArea()
                    ProgressView()
                        .scaleEffect(1.5)
                }
            }
        }
    }
}
