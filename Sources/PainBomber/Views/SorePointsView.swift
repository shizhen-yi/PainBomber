import SwiftUI

struct SorePointsView: View {
    @EnvironmentObject var storage: Storage
    @State private var input = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                List {
                    Section(header: Text("AI 会从这里挑话来戳你"), footer: Text("越具体越戳人。例：「同龄人都买房了」「就这执行力你拿什么财富自由」「答应我妈年底回去带的钱还差三万」")) {
                        ForEach(storage.sorePoints) { sp in
                            Text(sp.text)
                        }
                        .onDelete { idx in
                            for i in idx {
                                storage.deleteSorePoint(storage.sorePoints[i].id)
                            }
                        }
                    }

                    Section(header: Text("当前待办（轰炸时被点名）")) {
                        if storage.unfinishedTodos.isEmpty {
                            Text("没有未完成的待办").foregroundStyle(.secondary)
                        } else {
                            ForEach(storage.unfinishedTodos) { t in
                                HStack {
                                    Image(systemName: "circle")
                                    Text(t.text)
                                    Spacer()
                                    Button {
                                        storage.toggleTodo(t.id)
                                    } label: {
                                        Text("完成")
                                            .font(.caption)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.green.opacity(0.2), in: Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }

                HStack {
                    TextField("新增一条软肋…", text: $input)
                        .textFieldStyle(.roundedBorder)
                    Button("加入") {
                        storage.addSorePoint(input)
                        input = ""
                    }
                    .disabled(input.trimmingCharacters(in: .whitespaces).isEmpty)
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                }
                .padding()
                .background(Color(.systemGroupedBackground))
            }
            .navigationTitle("我的软肋")
        }
    }
}
