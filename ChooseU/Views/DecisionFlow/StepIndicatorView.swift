import SwiftUI

struct StepIndicatorView: View {
    let steps: [DecisionFlowViewModel.Step]
    let current: DecisionFlowViewModel.Step

    var body: some View {
        HStack(spacing: 0) {
            ForEach(steps, id: \.rawValue) { step in
                let isCompleted = step.rawValue < current.rawValue
                let isCurrent = step == current

                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(isCompleted ? Color.green : (isCurrent ? Color.accentColor : Color(.systemGray5)))
                            .frame(width: 28, height: 28)

                        if isCompleted {
                            Image(systemName: "checkmark")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                        } else {
                            Text("\(step.rawValue + 1)")
                                .font(.caption2.bold())
                                .foregroundColor(isCurrent ? .white : .secondary)
                        }
                    }

                    Text(step.title)
                        .font(.caption2)
                        .foregroundColor(isCurrent ? .primary : .secondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)

                if step.rawValue < steps.count - 1 {
                    Rectangle()
                        .fill(step.rawValue < current.rawValue ? Color.green : Color(.systemGray5))
                        .frame(height: 2)
                        .padding(.bottom, 18)
                }
            }
        }
        .padding(.vertical, 8)
    }
}
