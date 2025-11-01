//
//  CounterView.swift
//  MemorizeDII
//
//  Created by Yanaphat Inkham on 1/10/25.
//
//

import SwiftUI
import Combine

let saveKey = "favoritePrimes"

class AppState: ObservableObject {
    @Published var count: Int
    @Published var isModalPresented: Bool
    @Published var favoritePrimes: [Int] {
        didSet {
            save()
        }
    }

    init(
        count: Int = 0,
        isModalPresented: Bool = false,
        favoritePrimes: [Int] = []
    ) {
        self.count = count
        self.isModalPresented = isModalPresented
        self.favoritePrimes = favoritePrimes
        load()
    }
}
    
private func save() {
    do {
        let data = try JSONEncoder().encode(favoritePrimes)
        UserDefaults.standard.set(data, forKey: saveKey)
    } catch {
        print("save error: \(error)")
    }
}

private func load() {
    guard let data = UserDefaults.standard.data(forKey: saveKey) else { return }
    do {
        favoritePrimes = try JSONDecoder().decode([Int].self, from: data)
    } catch {
        print("load error: \(error)")
    }
}


struct ContentView2: View {
    @ObservedObject var state: AppState

    var body: some View {
        NavigationView {
            List {
                NavigationLink(destination: CounterView(state: state)) {
                    Text("Prime Counter")
                }
                NavigationLink(destination: FavoritesPrimesView(state: state)) {
                    Text("My Favorites Prime")
                }
            }
            .navigationTitle("Counter Demo App")
        }
        .font(.largeTitle)
    }
}

struct CounterView: View {
    @ObservedObject var state: AppState


    var body: some View {
        VStack {
            HStack {
                Button("-") {
                    if state.count > 0 {
                        state.count -= 1
                    }
                }
                Text("\(state.count)")
                Button("+") {
                    state.count += 1
                }
            }
            Button("Is this prime?") {
                state.isModalPresented = true
            }
            Button("What is the \(ordinal(state.count)) prime?") {
                fetchNthPrime(state.count) { nthPrime in
                    guard let nthPrime else { return }
                    self.nthPrime = nthPrime(prime: nthPrime)
                }
            }

        }
        .padding()
        .font(.largeTitle)
        .sheet(isPresented: $state.isModalPresented) {
            IsPrimeModalView(state: state)
        }
        .navigationTitle("Prime Counter")
    }
}

struct IsPrimeModalView: View {

    @ObservedObject var state: AppState

    var body: some View {
        VStack {
            if isPrime(state.count) {
                Text("\(state.count) is prime 🎉")
                if isFavoritePrime(state.count) {
                    Button("Remove from favorites primes") {
                        state.favoritePrimes.removeAll(where: { $0 == state.count})
                    }
                } else {
                    Button("Save to favorites primes") {
                        state.favoritePrimes.append(state.count)
                    }
                }

            } else {
                Text("\(state.count) is not prime 😅")
            }

        }
        .font(.largeTitle)
    }

    private func isPrime(_ number: Int) -> Bool {
        guard number > 1 else { return false }
        for i in 2..<number {
            // or using modulo %
            if number.isMultiple(of: i) { return false }
        }
        return true
    }

    private func isFavoritePrime(_ number: Int) -> Bool {
        return state.favoritePrimes.contains(number)
    }
}

struct FavoritesPrimesView: View {
    @ObservedObject var state: AppState

    var body: some View {
        List {
            ForEach(state.favoritePrimes, id: \.self) { number in
                Text("\(number)")
            }
            .onDelete { indexSet in
                state.favoritePrimes.remove(atOffsets: indexSet)
            }
        }
        .font(.largeTitle)
        .navigationTitle("My Favorites Prime")
    }
}

private func ordinal(_ n: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .ordinal
        return formatter.string(for: n) ?? ""
    }


#Preview {
    ContentView2(
        state: AppState()
    )
}

//struct ContentView_Previews: PreviewProvider {
//    static var previews: some View {
//        ContentView()
//    }
//}
