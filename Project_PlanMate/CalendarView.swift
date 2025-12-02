import SwiftUI

struct CalendarView: View {
    @Binding var selectedDate: Date
    @ObservedObject var viewModel: TodoViewModel
    
    // Helper to get days in current month
    private var daysInMonth: [Date] {
        let calendar = Calendar.current
        let range = calendar.range(of: .day, in: .month, for: selectedDate)!
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedDate))!
        
        return range.compactMap { day -> Date? in
            return calendar.date(byAdding: .day, value: day - 1, to: startOfMonth)
        }
    }
    
    // Helper to add padding for start of week
    private var paddingDays: Int {
        let calendar = Calendar.current
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedDate))!
        let weekday = calendar.component(.weekday, from: startOfMonth)
        return weekday - 1 // 1 is Sunday, so if it starts on Sunday (1), padding is 0
    }
    
    var body: some View {
        VStack {
            // Month Header
            HStack {
                Button(action: { changeMonth(by: -1) }) {
                    Image(systemName: "chevron.left")
                }
                Spacer()
                Text(monthYearString(from: selectedDate))
                    .font(.headline)
                Spacer()
                Button(action: { changeMonth(by: 1) }) {
                    Image(systemName: "chevron.right")
                }
            }
            .padding()
            
            // Days of Week Header
            HStack {
                ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                }
            }
            
            // Days Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
                // Padding for empty days at start of month
                ForEach(0..<paddingDays, id: \.self) { _ in
                    Text("")
                        .frame(maxWidth: .infinity)
                }
                
                ForEach(daysInMonth, id: \.self) { date in
                    DayCell(date: date, isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate), viewModel: viewModel)
                        .onTapGesture {
                            selectedDate = date
                        }
                }
            }
        }
        .padding()
    }
    
    private func changeMonth(by value: Int) {
        if let newDate = Calendar.current.date(byAdding: .month, value: value, to: selectedDate) {
            selectedDate = newDate
        }
    }
    
    private func monthYearString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
}

struct DayCell: View {
    let date: Date
    let isSelected: Bool
    @ObservedObject var viewModel: TodoViewModel
    
    var body: some View {
        VStack {
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.system(size: 14))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(8)
                .background(isSelected ? Color.blue : Color.clear)
                .clipShape(Circle())
            
            // Dot indicators for todos
            HStack(spacing: 2) {
                let todos = viewModel.todos(for: date)
                ForEach(todos.prefix(3)) { todo in
                    if let category = viewModel.categories.first(where: { $0.id == todo.categoryId }) {
                        Circle()
                            .fill(category.color)
                            .frame(width: 4, height: 4)
                    }
                }
            }
        }
        .frame(height: 40)
    }
}
