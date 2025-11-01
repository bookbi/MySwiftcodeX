import SwiftUI

struct ContentView: View {
    
    var body: some View {
        //       SimpleNavStack()
        StackWithStructView()
    }
}

struct StackWithStructView: View{
    let users = [
        User(name: "Pongneng"),
        User(name: "Bookbig"),
        User(name: "BB")
    ]
    let projects = [
        Project(title: "TonMai"),
        Project(title: "PDF"),
        Project(title: "Isla")
    ]
    
    @State private var searchText = "BB"
    
    var body : some View {
        NavigationStack { //NavigationView
            
            List { NavigationLink("Open detail", value: "Details")
                Section("User"){
                    ForEach(users) { user in
                        NavigationLink(user.name, value: user)
                    }
                }
                Section("User"){
                    ForEach(projects) { project in
                        NavigationLink(project.title, value: project)
                    }
                    
                }
                
            }
            .navigationDestination(for: User.self) {
                value in
                Text("You're on: \(value.name)")
            }
            .navigationDestination(for: Project.self) {
                value in
                Text("You're on: \(value.title)")
            }
            .searchable(text: $searchText, placement: .navigationBarDrawer)
            .toolbar {
                ToolbarItemGroup(placement: .bottomBar) {
                    
                    Button {} label: {
                        Image(systemName: "plus")
                    }
                    Button {} label: {
                        Image(systemName: "minus")
                    }
                }
            }
        }
    }
    private var filteredUser: [User] {
        guard !searchText.isEmpty else { return users }
        return users.filter{
            $0.name
                .localizedCaseInsensitiveContains(searchText)
        }
    }
}




struct SimpleNavStack: View {
    var body : some View {
        NavigationStack { //NavigationView
            List { NavigationLink("Open detail", value: "Details")
            }
            .navigationDestination(for: String.self) {
                value in
                Text("You're on: \(value)")
            }
            .navigationTitle("Home")
            //            Text("Hello, world!")
            //               .navigationBarTitle("Hello")
        }
    }
}

struct User: Identifiable, Hashable {
    var id = UUID()
    let name: String
}

struct Project: Identifiable, Hashable {
    var id = UUID()
    let title: String
}


