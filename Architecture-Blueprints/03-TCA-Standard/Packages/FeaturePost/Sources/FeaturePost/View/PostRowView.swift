import SwiftUI

/// 投稿リストの各行を表示するコンポーネント。
public struct PostRowView: View {
    public let post: Post

    public init(post: Post) {
        self.post = post
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(post.title)
                .font(.headline)
                .lineLimit(2)

            Text(post.body)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview

#Preview {
    List(Post.sampleData) { post in
        PostRowView(post: post)
    }
    .listStyle(.plain)
}
