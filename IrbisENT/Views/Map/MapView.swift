// IrbisENT/Views/Map/MapView.swift

import SwiftUI

struct MapView: View {
    @EnvironmentObject var questions: QuestionsService
    @EnvironmentObject var sub: SubscriptionService
    @State private var selectedSubjectID: String?
    @State private var showPaywall = false
    @State private var paywallReason = ""

    var body: some View {
        NavigationStack {
            Group {
                if questions.isLoading {
                    LoadingView()
                } else {
                    content
                }
            }
            .navigationTitle("Предметы 🗺️")
            .background(Color.irbisBg.ignoresSafeArea())
        }
        .withAdBanner()
        .sheet(isPresented: $showPaywall) {
            PaywallView(reason: paywallReason)
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Subject pills
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(questions.subjects) { subject in
                            let locked = subject.isPremium && !sub.isPremium
                            let selected = selectedSubjectID == subject.id

                            Button {
                                if locked {
                                    paywallReason = "«\(subject.name)» — только Premium"
                                    showPaywall = true
                                } else {
                                    selectedSubjectID = subject.id
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Text(subjectEmoji(for: subject.id))
                                    Text(subject.name)
                                        .font(.caption.bold())
                                        .lineLimit(1)
                                    if locked {
                                        Image(systemName: "lock.fill")
                                            .font(.system(size: 9))
                                    }
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(selected
                                    ? subjectGradient(for: subject.id)
                                    : LinearGradient(colors: [Color.white], startPoint: .top, endPoint: .bottom))
                                .foregroundColor(selected ? .white : .primary)
                                .cornerRadius(20)
                                .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // Topic list
                if let subjectID = selectedSubjectID ?? questions.subjects.first?.id,
                   let subject = questions.subjects.first(where: { $0.id == subjectID }) {
                    TopicListContent(subject: subject)
                        .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .onAppear {
            if selectedSubjectID == nil {
                selectedSubjectID = questions.subjects.first?.id
            }
        }
    }
}

// ─── Topic list ────────────────────────────────────────────────────────────

struct TopicListView: View {
    let subject: SubjectItem

    var body: some View {
        ScrollView {
            TopicListContent(subject: subject)
                .padding()
        }
        .background(Color.irbisBg.ignoresSafeArea())
        .navigationTitle(subject.name)
    }
}

struct TopicListContent: View {
    let subject: SubjectItem
    @EnvironmentObject var store: GameStore

    var body: some View {
        VStack(spacing: 12) {
            // Subject header
            ZStack {
                subjectGradient(for: subject.id)
                    .cornerRadius(20)
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("ПРЕДМЕТ")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(.white.opacity(0.7))
                        Text(subject.name)
                            .font(.headline.bold())
                            .foregroundColor(.white)
                        HStack(spacing: 12) {
                            Label("\(store.completedTopics.filter { id in subject.topics.contains { $0.id == id }}.count)/\(subject.topics.count) тем",
                                  systemImage: "checkmark.circle")
                            Label("\(subject.totalXP) XP",
                                  systemImage: "bolt")
                        }
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                    }
                    Spacer()
                    Text(subjectEmoji(for: subject.id))
                        .font(.system(size: 44))
                        .opacity(0.6)
                }
                .padding(20)
            }
            .frame(height: 110)

            // Topics
            ForEach(Array(subject.topics.enumerated()), id: \.element.id) { idx, topic in
                let completed = store.completedTopics.contains(topic.id)
                let locked = idx > 0 && !store.completedTopics.contains(subject.topics[idx-1].id)

                if locked {
                    LockedTopicRow(topic: topic)
                } else {
                    NavigationLink(destination: QuizView(subject: subject, topic: topic)) {
                        TopicRow(topic: topic, completed: completed, subjectID: subject.id)
                    }
                }
            }
        }
    }
}

private struct TopicRow: View {
    let topic: TopicItem
    let completed: Bool
    let subjectID: String

    var body: some View {
        HStack(spacing: 14) {
            // Progress ring
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.15), lineWidth: 4)
                if completed {
                    Circle()
                        .fill(subjectGradient(for: subjectID))
                }
                Image(systemName: completed ? "star.fill" : "book.fill")
                    .font(.system(size: 14))
                    .foregroundColor(completed ? .white : .secondary)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text(topic.title)
                    .font(.subheadline.bold())
                    .foregroundColor(completed ? Color(red: 0.13, green: 0.55, blue: 0.31) : .primary)
                Text("\(topic.questions.count) вопросов")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            HStack(spacing: 4) {
                Image(systemName: "bolt.fill")
                    .font(.caption2)
                    .foregroundColor(.irbisIndigo)
                Text("+\(topic.xpReward)")
                    .font(.caption.bold())
                    .foregroundColor(.irbisIndigo)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.irbisIndigo.opacity(0.1))
            .cornerRadius(10)

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(14)
        .background(completed
            ? Color.green.opacity(0.06)
            : Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(completed ? Color.green.opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }
}

private struct LockedTopicRow: View {
    let topic: TopicItem

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(Color.gray.opacity(0.1))
                Image(systemName: "lock.fill")
                    .foregroundColor(.secondary)
                    .font(.system(size: 14))
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text(topic.title)
                    .font(.subheadline.bold())
                    .foregroundColor(.secondary)
                Text("Сначала пройди предыдущую тему")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(14)
        .background(Color.white.opacity(0.5))
        .cornerRadius(16)
        .opacity(0.6)
    }
}

struct LoadingView: View {
    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("Загружаем вопросы…")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
}
