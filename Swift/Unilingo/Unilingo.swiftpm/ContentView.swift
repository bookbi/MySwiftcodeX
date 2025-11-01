import SwiftUI

// MARK: - Models (ตั้งชื่อขึ้นต้นด้วย UL ป้องกันชน)
struct ULVocab: Identifiable, Codable, Equatable {
    let id: UUID
    var term: String
    var meaning: String
    var deck: String
    init(id: UUID = UUID(), term: String, meaning: String, deck: String) {
        self.id = id; self.term = term; self.meaning = meaning; self.deck = deck
    }
}

struct ULQuestion: Identifiable, Equatable {
    let id = UUID()
    let prompt: String
    let choices: [String]
    let answer: String
}

// safe index
extension Collection {
    subscript(ul_safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

// MARK: - ViewModel
@MainActor
final class ULLessonViewModel: ObservableObject {
    // data
    @Published var vocabs: [ULVocab] = []
    // lesson state
    @Published var questions: [ULQuestion] = []
    @Published var index: Int = 0
    @Published var selected: String? = nil
    @Published var score: Int = 0
    @Published var finished: Bool = false

    // persistence (ง่ายๆ)
    @AppStorage("streak") var streak: Int = 0
    @AppStorage("lastScore") var lastScore: Int = 0

    init(sample: Bool = false) {
        loadSample()
        if sample { startLesson() }
    }

    func loadSample() {
        vocabs = [
            ULVocab(term: "algorithm", meaning: "ขั้นตอนวิธี", deck: "Core"),
            ULVocab(term: "variable", meaning: "ตัวแปร", deck: "Core"),
            ULVocab(term: "compile", meaning: "คอมไพล์", deck: "Core"),
            ULVocab(term: "array", meaning: "อาเรย์", deck: "Core"),
            ULVocab(term: "function", meaning: "ฟังก์ชัน", deck: "Core"),
            ULVocab(term: "class", meaning: "คลาส", deck: "OOP"),
            ULVocab(term: "object", meaning: "ออบเจ็กต์", deck: "OOP")
        ]
    }

    func startLesson(limit: Int = 5) {
        let pool = vocabs.shuffled()
        questions = Array(pool.prefix(limit)).map { v in
            let wrong = pool.filter { $0.meaning != v.meaning }.prefix(3).map { $0.meaning }
            let all = (wrong + [v.meaning]).shuffled()
            return ULQuestion(prompt: v.term, choices: all, answer: v.meaning)
        }
        index = 0
        selected = nil
        score = 0
        finished = false
    }

    func select(_ choice: String) {
        guard !finished else { return }
        selected = choice
        if choice == questions[index].answer { score += 1 }
    }

    func next() {
        guard index + 1 < questions.count else {
            finished = true
            lastScore = score
            if score >= Int(Double(questions.count) * 0.6) { streak += 1 } else { streak = 0 }
            return
        }
        index += 1
        selected = nil
    }

    func addVocab(term: String, meaning: String, deck: String) {
        vocabs.append(ULVocab(term: term, meaning: meaning, deck: deck))
    }
}

// MARK: - Root
struct ContentView: View {
    @StateObject private var vm = ULLessonViewModel()
    @AppStorage("accentName") private var accentName: String = "blue"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Header / Progress
                    VStack(spacing: 6) {
                        Text("UniLingo").font(.largeTitle).bold()
                        Text("Streak: \(vm.streak) 🔥").foregroundStyle(.secondary)
                        Text("คะแนนล่าสุด: \(vm.lastScore)/5").foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.thinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Start Lesson
                    NavigationLink {
                        ULLessonView(vm: vm).onAppear { vm.startLesson() }
                    } label: {
                        Text("Start 5-min Lesson")
                            .font(.title3).bold()
                            .frame(maxWidth: .infinity).padding()
                            .background(.tint).foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    // Add Word
                    NavigationLink {
                        ULAddVocabView(vm: vm)
                    } label: {
                        Label("Add Vocabulary", systemImage: "plus.circle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    // Theme picker ทั้งแอป
                    HStack {
                        Text("Theme")
                        Spacer()
                        Picker("", selection: $accentName) {
                            Text("Blue").tag("blue")
                            Text("Pink").tag("pink")
                            Text("Green").tag("green")
                            Text("Orange").tag("orange")
                        }
                        .pickerStyle(.segmented)
                        .frame(maxWidth: 260)
                    }

                    // List vocabs (ย่อ)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Words").font(.headline)
                        ForEach(vm.vocabs) { v in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(v.term).bold()
                                    Text(v.meaning).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(v.deck)
                                    .font(.caption)
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(Color(.secondarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .padding(10)
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(radius: 0.5, y: 0.5)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Home")
        }
    }
}

// MARK: - Lesson
struct ULLessonView: View {
    @ObservedObject var vm: ULLessonViewModel
    @State private var showResult = false

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Question \(vm.index + 1)/\(vm.questions.count)")
                Spacer()
                Text("Score \(vm.score)")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            if let q = vm.questions[ul_safe: vm.index] {
                VStack(spacing: 12) {
                    Text(q.prompt).font(.title2).bold()

                    ForEach(q.choices, id: \.self) { choice in
                        Button {
                            vm.select(choice)
                        } label: {
                            HStack { Text(choice); Spacer() }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(background(for: choice, q.answer))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(vm.selected != nil)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.thinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            Button(vm.index + 1 == vm.questions.count ? "Finish" : "Next") {
                vm.next()
                if vm.finished { showResult = true }
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
        .navigationTitle("Lesson")
        .sheet(isPresented: $showResult) {
            ULResultSheet(score: vm.score, total: vm.questions.count)
                .presentationDetents([.fraction(0.35), .medium])
        }
    }

    private func background(for choice: String, _ answer: String) -> Color {
        guard let selected = vm.selected else {
            return Color(.secondarySystemBackground)
        }
        if choice == selected {
            return choice == answer ? .green.opacity(0.25) : .red.opacity(0.25)
        } else if choice == answer && selected != nil {
            return .green.opacity(0.18)
        }
        return Color(.secondarySystemBackground)
    }
}

// MARK: - Add Word
struct ULAddVocabView: View {
    @ObservedObject var vm: ULLessonViewModel
    @State private var term = ""
    @State private var meaning = ""
    @State private var deck = "MyDeck"

    var body: some View {
        Form {
            Section("New Word") {
                TextField("คำศัพท์ (term)", text: $term)
                TextField("ความหมาย (meaning)", text: $meaning)
                TextField("หมวด/เด็ค", text: $deck)
            }
            Section {
                Button("Save") {
                    guard !term.isEmpty, !meaning.isEmpty else { return }
                    vm.addVocab(term: term, meaning: meaning, deck: deck)
                    term = ""; meaning = ""
                }
            }
        }
        .navigationTitle("Add Word")
    }
}

// MARK: - Result Sheet
struct ULResultSheet: View {
    let score: Int
    let total: Int
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(spacing: 14) {
            Text("Great job!").font(.title).bold()
            Text("คุณได้ \(score)/\(total)")
            Text(score == total ? "โห เก่งมาก! 🎉" : "พรุ่งนี้ลองอีกครั้งนะ 💪")
                .foregroundStyle(.secondary)
            Button("Close") { dismiss() }
                .buttonStyle(.bordered)
        }
        .padding()
    }
}

// MARK: - Previews
#Preview("Home") { ContentView() }

#Preview("Lesson") {
    NavigationStack { ULLessonView(vm: ULLessonViewModel(sample: true)) }
}

#Preview("Add Vocab") {
    NavigationStack { ULAddVocabView(vm: ULLessonViewModel()) }
}
