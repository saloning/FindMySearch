import SwiftUI
import MapKit
import CoreLocation

struct SharedPerson: Identifiable {
    let id = UUID()
    let name: String
    let subtitle: String
    let coordinate: CLLocationCoordinate2D
}

struct ContentView: View {
    @State private var searchText = ""
    @FocusState private var searchFocused: Bool
    @State private var sheetHeight: CGFloat = 520

    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 32.8801, longitude: -117.2340),
            span: MKCoordinateSpan(latitudeDelta: 0.10, longitudeDelta: 0.10)
        )
    )

    let myLocation = CLLocation(latitude: 32.8801, longitude: -117.2340)

    let people: [SharedPerson] = [
        SharedPerson(name: "dado", subtitle: "Los Altos, CA • Now", coordinate: CLLocationCoordinate2D(latitude: 37.3852, longitude: -122.1141)),
        SharedPerson(name: "sohil 🕶️", subtitle: "Mountain View, CA • Now", coordinate: CLLocationCoordinate2D(latitude: 37.3861, longitude: -122.0839)),
        SharedPerson(name: "mama", subtitle: "Palo Alto, CA • 20 min. ago", coordinate: CLLocationCoordinate2D(latitude: 37.4419, longitude: -122.1430)),
        SharedPerson(name: "janki", subtitle: "San Diego, CA • 5 min. ago", coordinate: CLLocationCoordinate2D(latitude: 32.8801, longitude: -117.2340))
    ]

    var filteredPeople: [SharedPerson] {
        if searchText.isEmpty {
            return people
        } else {
            return people.filter {
                $0.name.lowercased().contains(searchText.lowercased())
            }
        }
    }

    var body: some View {
        ZStack {
            Map(position: $cameraPosition) {
                ForEach(people) { person in
                    Annotation(person.name, coordinate: person.coordinate) {
                        Circle()
                            .fill(Color.blue.opacity(0.85))
                            .frame(width: 52, height: 52)
                            .overlay(
                                Text(String(person.name.prefix(1)).uppercased())
                                    .foregroundColor(.white)
                                    .font(.system(size: 24, weight: .bold))
                            )
                            .shadow(radius: 4)
                    }
                }
            }
            .mapStyle(.imagery(elevation: .realistic))
            .ignoresSafeArea()

            VStack {
                Spacer()

                bottomSheet
                    .frame(height: sheetHeight)
                    .animation(.spring(response: 0.35, dampingFraction: 0.85), value: sheetHeight)
            }
        }
    }

    var bottomSheet: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.white.opacity(0.45))
                .frame(width: 90, height: 6)
                .padding(.top, 10)
                .padding(.bottom, sheetHeight < 250 ? 8 : 18)

            if sheetHeight > 250 {
                HStack {
                    Text("People")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(.white)

                    Spacer()

                    Image(systemName: "plus")
                        .font(.system(size: 34, weight: .light))
                        .foregroundColor(.white)
                        .frame(width: 62, height: 62)
                        .background(Color.black.opacity(0.35))
                        .clipShape(Circle())
                }
                .padding(.horizontal, 28)
            }

            searchBar
                .padding(.horizontal, sheetHeight < 250 ? 18 : 28)
                .padding(.top, sheetHeight < 250 ? 2 : 12)
                .padding(.bottom, sheetHeight < 250 ? 12 : 18)

            if sheetHeight < 250 && !searchText.isEmpty {
                VStack(spacing: 0) {
                    ForEach(filteredPeople.prefix(2)) { person in
                        Button {
                            selectPerson(person)
                        } label: {
                            personRow(person)
                        }

                        Divider()
                            .background(Color.white.opacity(0.18))
                            .padding(.leading, 102)
                            .padding(.trailing, 28)
                    }
                }
                .padding(.bottom, 12)
            }

            if sheetHeight > 250 {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(filteredPeople) { person in
                            Button {
                                selectPerson(person)
                            } label: {
                                personRow(person)
                            }

                            Divider()
                                .background(Color.white.opacity(0.18))
                                .padding(.leading, 102)
                                .padding(.trailing, 28)
                        }
                    }
                }

                Spacer()

                tabBar
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            }
        }
        .background(.ultraThinMaterial.opacity(0.85))
        .background(Color.black.opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 38, style: .continuous))
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }

    var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(.black.opacity(0.65))

            TextField("Search", text: $searchText)
                .font(.system(size: 22))
                .foregroundColor(.black)
                .tint(.black)
                .focused($searchFocused)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.black.opacity(0.45))
                        .font(.system(size: 20))
                }
            }
        }
        .padding(.horizontal, 18)
        .frame(height: 58)
        .background(Color.white.opacity(0.42))
        .clipShape(Capsule())
        .onTapGesture {
            expandForSearching()
        }
    }

    func personRow(_ person: SharedPerson) -> some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color.gray.opacity(0.85))
                .frame(width: 58, height: 58)
                .overlay(
                    Text(String(person.name.prefix(1)).uppercased())
                        .foregroundColor(.white)
                        .font(.system(size: 22, weight: .bold))
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(person.name)
                    .foregroundColor(.white)
                    .font(.system(size: 24, weight: .bold))

                Text(person.subtitle)
                    .foregroundColor(.white.opacity(0.65))
                    .font(.system(size: 19))
            }

            Spacer()

            Text(distanceFromMe(to: person))
                .foregroundColor(.white.opacity(0.75))
                .font(.system(size: 22))
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 8)
    }

    var tabBar: some View {
        HStack {
            tabItem(icon: "figure.2", title: "People", selected: true)
            tabItem(icon: "macbook.and.iphone", title: "Devices", selected: false)
            tabItem(icon: "circle.grid.2x2.fill", title: "Items", selected: false)
            tabItem(icon: "location.fill", title: "Me", selected: false)
        }
    }

    func tabItem(icon: String, title: String, selected: Bool) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 28))

            Text(title)
                .font(.system(size: 14, weight: .semibold))
        }
        .foregroundColor(selected ? .blue : .white)
        .frame(maxWidth: .infinity)
    }

    func expandForSearching() {
        withAnimation {
            sheetHeight = 240
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            searchFocused = true
        }
    }

    func minimizeSheet() {
        withAnimation {
            sheetHeight = 120
            searchFocused = false
        }
    }

    func selectPerson(_ person: SharedPerson) {
        hideKeyboard()
        goToPerson(person)
        minimizeSheet()
    }

    func goToPerson(_ person: SharedPerson) {
        withAnimation {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: person.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.035, longitudeDelta: 0.035)
                )
            )
        }
    }

    func distanceFromMe(to person: SharedPerson) -> String {
        let personLocation = CLLocation(
            latitude: person.coordinate.latitude,
            longitude: person.coordinate.longitude
        )

        let meters = myLocation.distance(from: personLocation)
        let miles = meters / 1609.34

        if miles < 1 {
            return "\(Int(meters)) m"
        } else {
            return "\(Int(miles)) mi"
        }
    }

    func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}
