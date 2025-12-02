//
//  ContentView.swift
//  Project_PlanMate
//
//  Created by 최민경 on 12/2/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = TodoViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                CalendarView(selectedDate: $viewModel.selectedDate, viewModel: viewModel)
                
                Divider()
                
                TodoListView(viewModel: viewModel)
            }
            .navigationTitle("PlanMate")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
