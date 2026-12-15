#if canImport(ImagePlayground)
import ImagePlayground
#endif
import SwiftUI

/// Wraps Apple's system Image Playground sheet. It uses the on-device system
/// image model (Apple Intelligence); it does not download a third-party model.
struct AIPlaygroundSheetModifier: ViewModifier {
    @Binding var isPresented: Bool
    let prompt: String
    let onImage: (URL) -> Void

    func body(content: Content) -> some View {
#if canImport(ImagePlayground)
        if #available(iOS 18.2, *) {
            content.imagePlaygroundSheet(
                isPresented: $isPresented,
                concepts: prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? [] : [.text(prompt)],
                sourceImage: nil,
                onCompletion: { url in
                    isPresented = false
                    onImage(url)
                },
                onCancellation: {
                    isPresented = false
                }
            )
        } else {
            content
        }
#else
        content
#endif
    }
}
