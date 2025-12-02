import SwiftUI

struct TodoListView: View {
    @ObservedObject var viewModel: TodoViewModel
    @State private var showingAddSheet = false
    @State private var newTodoTitle = ""
    @State private var selectedCategoryId: UUID?
    
    var body: some View {
        VStack {
            List {
                ForEach(viewModel.todos(for: viewModel.selectedDate)) { todo in
                    HStack {
                        Button(action: {
                            viewModel.toggleTodo(todo)
                        }) {
                            Image(systemName: todo.isCompleted ? "checkmark.square.fill" : "square")
                                .foregroundColor(getCategoryColor(for: todo))
                        }
                        
                        Text(todo.title)
                            .strikethrough(todo.isCompleted)
                            .foregroundColor(todo.isCompleted ? .gray : .primary)
                        
                        Spacer()
                    }
                }
                .onDelete { indexSet in
                    viewModel.deleteTodo(at: indexSet, for: viewModel.selectedDate)
                }
            }
            .listStyle(PlainListStyle())
            
            Button(action: {
                showingAddSheet = true
                selectedCategoryId = viewModel.categories.first?.id
            }) {
                Image(systemName: "plus.circle.fill")
                    .resizable()
                    .frame(width: 50, height: 50)
                    .foregroundColor(.blue)
                    .padding()
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            NavigationView {
                Form {
                    TextField("Todo Title", text: $newTodoTitle)
                    
                    Picker("Category", selection: $selectedCategoryId) {
                        ForEach(viewModel.categories) { category in
                            Text(category.name).tag(category.id as UUID?)
                        }
                    }
                }
                .navigationTitle("Add Todo")
                .navigationBarItems(
                    leading: Button("Cancel") { showingAddSheet = false },
                    trailing: Button("Save") {
                        if let catId = selectedCategoryId, !newTodoTitle.isEmpty {
                            viewModel.addTodo(title: newTodoTitle, categoryId: catId)
                            newTodoTitle = ""
                            showingAddSheet = false
                        }
                    }
                )
            }
        }
    }
    
    private func getCategoryColor(for todo: Todo) -> Color {
        if let category = viewModel.categories.first(where: { $0.id == todo.categoryId }) {
            return category.color
        }
        return .gray
    }
}
