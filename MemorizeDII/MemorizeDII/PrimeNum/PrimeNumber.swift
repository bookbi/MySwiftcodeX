//
//  PrimeNumber.swift
//  MemorizeDII
//
//  Created by Yanapat inkham on 11/10/2568 BE.
//


import SwiftUI

class FavoriteNumbers: ObservableObject {
    @Published var numbers: [Int] = []
}

struct PrimeNumber: View {
    @ObservedObject var favorites = FavoriteNumbers()
    
    var body: some View {
        NavigationView {
            List {
                NavigationLink(destination: Counter(favorites: favorites).navigationBarTitle("Counter demo")) {
                    Text("Counter demo")
                }
                NavigationLink(destination: Favorite(favorites: favorites).navigationBarTitle("Favorite pimes")) {
                    Text("Favorite pimes")
                }
            }
            .navigationBarTitle("State management")
        }
    }
}

struct Counter: View {
    
    @State var showAlert: Bool = false
    @State var numberPrime: Int = 0
    @State var isitPrime: IsitPrime? = nil
    @State var fetchedPrime: Int? = nil
    @ObservedObject var favorites: FavoriteNumbers
    
    struct IsitPrime: Identifiable {
        let id = UUID()
        var number:Int
    }
    
    var body: some View {
        VStack {
            HStack{
                Button("-") {
                    numberPrime = max(0, numberPrime - 1)
                }
                Text(" \(numberPrime) ")
                Button("+") {
                    numberPrime = max(0, numberPrime + 1)
                }
            }
            Button("Is this prime?"){
                isitPrime = .init(number: numberPrime)
            }
            .sheet(item: $isitPrime) { item in
                VStack {
                    if isPrime(item.number) {
                        Text("\(item.number) is prime 🎉")
                        
                        if favorites.numbers.contains(item.number) {
                            Button("Unsave from favorite primes") {
                                favorites.numbers.removeAll { $0 == item.number }
                            }
                        } else {
                            Button("Save to favorite primes") {
                                favorites.numbers.append(item.number)
                            }
                        }
                    } else {
                        Text("\(item.number) isn't prime")
                    }
                    
                }
                .font(.largeTitle)
            }
            Button("What is the \(ordinal(numberPrime)) prime?"){
                fetchNthPrime(numberPrime) { result in
                    DispatchQueue.main.async {
                        fetchedPrime = result
                        showAlert = true
                    }
                }
            }.alert(isPresented: $showAlert) {
                if let prime = fetchedPrime {
                    return Alert(title: Text("The \(ordinal(numberPrime)) prime is \(prime)"),dismissButton: .default(Text("OK")))
                } else {
                        return Alert(title: Text("Couldn't fetch the \(ordinal(numberPrime)) prime."),dismissButton: .default(Text("OK")))
                }
                
            }
        }
        .font(.largeTitle)
    }
    
    private func isPrime(_ n: Int) -> Bool {
        var prime = true
        if n == 1 || n == 0 {
            prime = false
        }
        var i = 2
        while i < n {
            if n % i == 0 {
                prime = false
            }
            i+=1
        }
        return prime
    }
    
    private func ordinal(_ n: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .ordinal
        return formatter.string(for: n) ?? ""
    }
    
    // https://api.wolframalpha.com/v2/query?input={nth}&format=plaintext&output=JSON&appid={wolframAlphaApiKey}
    
    struct WolframAlphaResult: Decodable {
        let queryresult: QueryResult
        
        struct QueryResult: Decodable {
            let pods: [Pod]
            
            struct Pod: Decodable {
                let primary: Bool?
                let subpods: [SubPod]
                
                struct SubPod: Decodable {
                    let plaintext: String
                }
            }
        }
    }
    
    let wolframAlphaApiKey = "P84EG7PGXW" // Register your own API key
    
    private func wolframAlpha(query: String, callback: @escaping (WolframAlphaResult?) -> Void) -> Void {
        var components = URLComponents(string: "https://api.wolframalpha.com/v2/query")!
        components.queryItems = [
            URLQueryItem(name: "input", value: query),
            URLQueryItem(name: "format", value: "plaintext"),
            URLQueryItem(name: "output", value: "JSON"),
            URLQueryItem(name: "appid", value: wolframAlphaApiKey),
        ]
        
        URLSession.shared.dataTask(with: components.url(relativeTo: nil)!) { data, response, error in
            callback(
                data
                    .flatMap { try? JSONDecoder().decode(WolframAlphaResult.self, from: $0) }
            )
        }
        .resume()
    }
    
    private func fetchNthPrime(_ n: Int, callback: @escaping (Int?) -> Void) -> Void {
        wolframAlpha(query: "prime \(n)") { result in
            callback(
                result
                    .flatMap {
                        $0.queryresult
                            .pods
                            .first(where: { $0.primary == .some(true) })?
                            .subpods
                            .first?
                            .plaintext
                    }
                    .flatMap(Int.init)
            )
        }
    }
}

struct Favorite: View {
    @ObservedObject var favorites: FavoriteNumbers
    
    var body: some View {
        NavigationView {
            List {
                ForEach(favorites.numbers, id: \.self) { number in
                    Text("\(number)")
                }
                .onDelete(perform: deleteItem)
            }
        }
    }
    
    func deleteItem(at offsets: IndexSet) {
        favorites.numbers.remove(atOffsets: offsets)
    }
}

struct PrimeNumber_Previews: PreviewProvider {
    static var previews: some View {
        PrimeNumber()
    }
}

