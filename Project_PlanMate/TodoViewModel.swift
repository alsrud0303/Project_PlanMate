import Foundation
import SwiftUI

class TodoViewModel: ObservableObject {
    @Published var todos: [Todo] = []
    @Published var categories: [Category] = []
    @Published var selectedDate: Date = Date()
    
    init() {
        // Dummy Data for testing
        let cat1 = Category(name: "Work", colorHex: "FF5733") // Red-ish
        let cat2 = Category(name: "Personal", colorHex: "33FF57") // Green-ish
        let cat3 = Category(name: "Study", colorHex: "3357FF") // Blue-ish
        
        categories = [cat1, cat2, cat3]
        
        todos = [
            Todo(title: "Finish Project Plan", date: Date(), categoryId: cat1.id),
            Todo(title: "Buy Groceries", date: Date(), categoryId: cat2.id),
            Todo(title: "Study Swift", date: Date().addingTimeInterval(86400), categoryId: cat3.id) // Tomorrow
        ]
    }
    
    func todos(for date: Date) -> [Todo] {
        let calendar = Calendar.current
        return todos.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    func addTodo(title: String, categoryId: UUID) {
        let newTodo = Todo(title: title, date: selectedDate, categoryId: categoryId)
        todos.append(newTodo)
    }
    
    func toggleTodo(_ todo: Todo) {
        if let index = todos.firstIndex(where: { $0.id == todo.id }) {
            todos[index].isCompleted.toggle()
        }
    }
    
    func deleteTodo(at offsets: IndexSet, for date: Date) {
        let dayTodos = todos(for: date)
        offsets.forEach { index in
            let todoToDelete = dayTodos[index]
            if let mainIndex = todos.firstIndex(where: { $0.id == todoToDelete.id }) {
                todos.remove(at: mainIndex)
            }
        }
    }
}
