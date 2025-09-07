//
//  ErrorView.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import SwiftUI

struct ErrorView: View {
    let message: String
    let retryAction: (() -> Void)?
    
    init(message: String, retryAction: (() -> Void)? = nil) {
        self.message = message
        self.retryAction = retryAction
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.red)
            
            Text("Something went wrong")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            if let retryAction = retryAction {
                Button("Try Again") {
                    retryAction()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
    }
}

struct ErrorAlert: ViewModifier {
    @Binding var errorMessage: String?
    let onDismiss: (() -> Void)?
    
    init(errorMessage: Binding<String?>, onDismiss: (() -> Void)? = nil) {
        self._errorMessage = errorMessage
        self.onDismiss = onDismiss
    }
    
    func body(content: Content) -> some View {
        content
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                    onDismiss?()
                }
            } message: {
                Text(errorMessage ?? "")
            }
    }
}

extension View {
    func errorAlert(errorMessage: Binding<String?>, onDismiss: (() -> Void)? = nil) -> some View {
        self.modifier(ErrorAlert(errorMessage: errorMessage, onDismiss: onDismiss))
    }
}

// MARK: - Preview
#Preview {
    ErrorView(
        message: "Failed to load users. Please check your internet connection and try again.",
        retryAction: {
            print("Retry tapped")
        }
    )
}
