import SwiftUI

struct ContentView: View {
    @StateObject private var model = AppModel(seed: true)
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            GamesHomeView()
                .environmentObject(model)
                .tabItem {
                    Label("Games", systemImage: "house.fill")
                }
                .tag(0)

            HostGameView()
                .environmentObject(model)
                .tabItem {
                    Label("Host", systemImage: "plus.circle.fill")
                }
                .tag(1)

            ProfileView()
                .environmentObject(model)
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
                .tag(2)
        }
        .tint(.hookAccent)
    }
}

struct GamesHomeView: View {
    @EnvironmentObject var model: AppModel
    @State private var sportFilter: Sport? = nil
    @State private var skillFilter: SkillBand? = nil
    @State private var onCampusOnly = false
    @State private var timeFilter: TimeWindow = .today
    @State private var showFilters = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header with logo
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Games Near You")
                                .font(.montserratBold(size: 34))
                                .foregroundColor(.white)
                            
                            Text("Find your next pickup game")
                                .font(.montserrat(size: 15))
                                .foregroundColor(.white.opacity(0.8))
                        }
                        
                        Spacer()
                        
                        // Anchor logo aligned to the right
                        Image("1")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 50)
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                }
                .background(Color.hookPrimary)

                // Time Filter Pills
                TimeFilterPillsView(selectedTime: $timeFilter, onFiltersTap: {
                    showFilters = true
                })
                    .padding(.vertical, 12)
                    .background(Color.hookPrimary)

                // Game List
                if model.filteredGames(sport: sportFilter, skill: skillFilter, onCampusOnly: onCampusOnly, timeWindow: timeFilter).isEmpty {
                    EmptyStateView()
                        .padding(.top, 32)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(model.filteredGames(sport: sportFilter, skill: skillFilter, onCampusOnly: onCampusOnly, timeWindow: timeFilter)) { game in
                                NavigationLink {
                                    GameDetailView(game: game)
                                } label: {
                                    GameCard(game: game, currentUser: model.currentUser, joinAction: {
                                        model.join(gameID: game.id)
                                    }, leaveAction: {
                                        model.leave(gameID: game.id)
                                    })
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                    }
                }
            }
            .background(Color.hookPrimary)
            .navigationBarHidden(true)
            .sheet(isPresented: $showFilters) {
                FiltersSheetView(sport: $sportFilter, skill: $skillFilter, onCampusOnly: $onCampusOnly)
            }
        }
    }
}

struct TimeFilterPillsView: View {
    @Binding var selectedTime: TimeWindow
    var onFiltersTap: (() -> Void)?
    
    var body: some View {
        HStack(spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach([TimeWindow.today, .tomorrow, .week, .weekend]) { window in
                        Button {
                            selectedTime = window
                        } label: {
                            Text(window.label)
                                .font(.montserratMedium(size: 14))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(selectedTime == window ? Color.hookAccent : Color.white.opacity(0.2))
                                .foregroundColor(selectedTime == window ? .white : .white.opacity(0.8))
                                .cornerRadius(20)
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            if let onFiltersTap = onFiltersTap {
                Button {
                    onFiltersTap()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "line.3.horizontal.decrease")
                        Text("Filters")
                    }
                    .font(.montserratMedium(size: 14))
                    .foregroundColor(.white)
                }
                .padding(.trailing)
            }
        }
    }
}

struct FiltersSheetView: View {
    @Binding var sport: Sport?
    @Binding var skill: SkillBand?
    @Binding var onCampusOnly: Bool
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Sport") {
                    Picker("Sport", selection: Binding(
                        get: { sport ?? .all },
                        set: { newValue in sport = newValue == .all ? nil : newValue }
                    )) {
                        ForEach(Sport.allCases, id: \.self) { option in
                            Text(option == .all ? "All" : option.rawValue.capitalized).tag(option)
                        }
                    }
                }
                
                Section("Skill Level") {
                    Picker("Skill", selection: Binding(
                        get: { skill ?? .all },
                        set: { newValue in skill = newValue == .all ? nil : newValue }
                    )) {
                        ForEach(SkillBand.allCases, id: \.self) { option in
                            Text(option == .all ? "All" : option.display).tag(option)
                        }
                    }
                }
                
                Section {
                    Toggle("On Campus Only", isOn: $onCampusOnly)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct GameCard: View {
    let game: Game
    let currentUser: User
    let joinAction: () -> Void
    let leaveAction: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Sport Icon
            ZStack {
                Circle()
                    .fill(sportColor.opacity(0.15))
                    .frame(width: 56, height: 56)
                Image(systemName: sportIcon)
                    .font(.title2)
                    .foregroundColor(sportColor)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                // Sport Name and Skill Badge
                HStack {
                    Text(game.sport.rawValue.capitalized)
                        .font(.montserratBold(size: 18))
                        .foregroundColor(.white)
                    Spacer()
                    Text(game.skillBand.display)
                        .font(.montserratSemiBold(size: 12))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.hookAccent.opacity(0.3))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                
                // Game Details
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        Text(formatDate(game.date))
                            .font(.montserrat(size: 14))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    
                    HStack(spacing: 6) {
                        Image(systemName: "mappin.circle")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        Text(game.location)
                            .font(.montserrat(size: 14))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    
                    HStack(spacing: 6) {
                        Image(systemName: "person.3")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        Text("\(game.roster.count)/\(game.playerCap) players")
                            .font(.montserrat(size: 14))
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
                
                // Action Row
                HStack {
                    Text("View details")
                        .font(.montserratMedium(size: 14))
                        .foregroundColor(.hookAccent)
                    
                    Spacer()
                    
                    if game.isUserJoined(currentUser) || game.isUserWaitlisted(currentUser) {
                        Button {
                            leaveAction()
                        } label: {
                            Text("Leave")
                                .font(.montserratSemiBold(size: 14))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 8)
                                .background(Color.gray)
                                .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                        .highPriorityGesture(TapGesture().onEnded {
                            leaveAction()
                        })
                    }
                }
                .padding(.top, 4)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.hookPrimary))
        .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 2)
    }
    
    private var sportColor: Color {
        switch game.sport {
        case .basketball: return .hookAccent
        case .soccer: return .hookAccent
        case .tennis: return .hookAccent
        case .pickleball: return .hookAccent
        case .volleyball: return .hookAccent
        default: return .hookAccent
        }
    }
    
    private var sportIcon: String {
        switch game.sport {
        case .basketball: return "basketball.fill"
        case .soccer: return "soccerball"
        case .tennis: return "figure.tennis"
        case .pickleball: return "figure.pickleball"
        case .volleyball: return "figure.volleyball"
        default: return "sportscourt"
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        if Calendar.current.isDateInToday(date) {
            formatter.dateStyle = .none
            formatter.timeStyle = .short
            return "Today at \(formatter.string(from: date))"
        } else if Calendar.current.isDateInTomorrow(date) {
            formatter.dateStyle = .none
            formatter.timeStyle = .short
            return "Tomorrow at \(formatter.string(from: date))"
        } else {
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            return formatter.string(from: date)
        }
    }
}

struct GameDetailView: View {
    @EnvironmentObject var model: AppModel
    let game: Game

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                GameCard(game: game, currentUser: model.currentUser, joinAction: {
                    model.join(gameID: game.id)
                }, leaveAction: {
                    model.leave(gameID: game.id)
                })
                .padding(.horizontal, -16)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Roster")
                        .font(.montserratBold(size: 18))
                        .foregroundColor(.white)
                    if game.roster.isEmpty {
                        Text("No one has joined yet.")
                            .font(.montserrat(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    } else {
                        ForEach(game.roster) { player in
                            HStack {
                                Circle().fill(Color.hookAccent.opacity(0.3)).frame(width: 36, height: 36)
                                    .overlay(Text(player.initials).font(.montserratBold(size: 12)).foregroundColor(.white))
                                VStack(alignment: .leading) {
                                    Text(player.displayName)
                                        .font(.montserratMedium(size: 15))
                                        .foregroundColor(.white)
                                    Text(player.skillBand.display)
                                        .font(.montserrat(size: 12))
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                Spacer()
                            }
                        }
                    }
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.hookAccent.opacity(0.2)))

                VStack(alignment: .leading, spacing: 8) {
                    Text("Waitlist")
                        .font(.montserratBold(size: 18))
                        .foregroundColor(.white)
                    if game.waitlist.isEmpty {
                        Text("No one is waiting.")
                            .font(.montserrat(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    } else {
                        ForEach(game.waitlist) { player in
                            Text(player.displayName)
                                .font(.montserrat(size: 15))
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.hookAccent.opacity(0.2)))

                VStack(alignment: .leading, spacing: 12) {
                    Text("Details")
                        .font(.montserratBold(size: 18))
                        .foregroundColor(.white)
                    Label {
                        Text("Hosted by \(game.host.displayName)")
                            .foregroundColor(.white)
                    } icon: {
                        Image(systemName: "person.crop.circle")
                            .foregroundColor(.hookAccent)
                    }
                    Label {
                        Text(game.skillBand.display + " level")
                            .foregroundColor(.white)
                    } icon: {
                        Image(systemName: "figure.run")
                            .foregroundColor(.hookAccent)
                    }
                    if game.onCampus {
                        Label {
                            Text("On campus")
                                .foregroundColor(.white)
                        } icon: {
                            Image(systemName: "building.2")
                                .foregroundColor(.hookAccent)
                        }
                    }
                    if !game.description.isEmpty {
                        Text(game.description)
                            .font(.montserrat(size: 14))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.hookAccent.opacity(0.2)))
            }
            .padding()
        }
        .background(Color.hookPrimary)
        .navigationTitle(game.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

struct HostGameView: View {
    @EnvironmentObject var model: AppModel
    @State private var title = ""
    @State private var sport: Sport = .basketball
    @State private var date = Date().addingTimeInterval(3600 * 4)
    @State private var location = "Gregory Gym"
    @State private var skillBand: SkillBand = .casual
    @State private var cap: Int = 10
    @State private var onCampus = true
    @State private var recurrenceWeeks = 0
    @State private var description = ""
    @State private var showConfirmation = false

    // Screen blue (matches Games Near You)
    private let hostBlue = Color(red: 23/255, green: 55/255, blue: 119/255)

    // Big bubbles
    private let sectionBG = Color(red: 225/255, green: 232/255, blue: 237/255) // #E1E8ED
    private let sectionText = Color(red: 6/255, green: 56/255, blue: 123/255)  // #06387B

    // Button darker gray
    private let hostGray = Color(red: 156/255, green: 163/255, blue: 175/255)

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                VStack(alignment: .leading) {
                    Text("Host a Game")
                        .font(.montserratBold(size: 34))
                        .foregroundColor(.white)
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(hostBlue)

                Form {
                    // MARK: Basics
                    Section("Basics") {
                        TextField("Title", text: $title)
                            .foregroundColor(sectionText)
                            .listRowBackground(sectionBG)

                        Picker("Sport", selection: $sport) {
                            ForEach(Sport.playable) { sport in
                                Text(sport.rawValue.capitalized).tag(sport)
                            }
                        }
                        .foregroundColor(sectionText)
                        .tint(sectionText)
                        .listRowBackground(sectionBG)

                        DatePicker(
                            "Date & Time",
                            selection: $date,
                            in: Date()...,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                        .foregroundColor(sectionText)
                        .tint(sectionText)
                        .listRowBackground(sectionBG)

                        TextField("Location/Venue", text: $location)
                            .foregroundColor(sectionText)
                            .listRowBackground(sectionBG)

                        Toggle("On Campus", isOn: $onCampus)
                            .foregroundColor(sectionText)
                            .tint(sectionText)
                            .listRowBackground(sectionBG)
                    }

                    // MARK: Details
                    Section("Details") {
                        Picker("Skill Band", selection: $skillBand) {
                            ForEach(SkillBand.allCases) { band in
                                Text(band.display).tag(band)
                            }
                        }
                        .foregroundColor(sectionText)
                        .tint(sectionText)
                        .listRowBackground(sectionBG)

                        Stepper("Player Cap: \(cap)", value: $cap, in: 4...40)
                            .foregroundColor(sectionText)
                            .tint(sectionText)
                            .listRowBackground(sectionBG)

                        Stepper("Repeat weekly (\(recurrenceWeeks)x)", value: $recurrenceWeeks, in: 0...3)
                            .foregroundColor(sectionText)
                            .tint(sectionText)
                            .listRowBackground(sectionBG)

                        TextField("Notes (court change, etc.)", text: $description, axis: .vertical)
                            .lineLimit(2...4)
                            .foregroundColor(sectionText)
                            .listRowBackground(sectionBG)
                    }

                    // MARK: Post Button (single capsule, no inner pill)
                    Section {
                        Button {
                            let created = model.createGame(
                                title: title.isEmpty ? "\(sport.rawValue.capitalized) pickup" : title,
                                sport: sport,
                                date: date,
                                location: location,
                                skillBand: skillBand,
                                cap: cap,
                                onCampus: onCampus,
                                recurrence: recurrenceWeeks,
                                description: description
                            )
                            showConfirmation = created
                            resetForm()
                        } label: {
                            Text("Post Game")
                                .font(.montserratMedium(size: 16))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(hostGray)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                        .listRowBackground(Color.clear) // removes the inner/outer grey layering
                    }
                }
                .scrollContentBackground(.hidden)
                .background(hostBlue)
            }
            .background(hostBlue)
            .navigationBarHidden(true)
            .preferredColorScheme(.dark)
            .alert("Game posted", isPresented: $showConfirmation) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your game is live and visible in the feed.")
            }
        }
    }

    private func resetForm() {
        title = ""
        date = Date().addingTimeInterval(3600 * 4)
        location = "Gregory Gym"
        cap = 10
        recurrenceWeeks = 0
        description = ""
    }
}

// MARK: - Bubble Helpers (for the grey “capsules”)

private struct BubblePill: View {
    let text: String
    let bg: Color
    let fg: Color

    var body: some View {
        Text(text)
            .font(.montserratMedium(size: 14))
            .foregroundColor(fg)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(bg)
            .clipShape(Capsule())
    }
}

private struct BubbleMenuLabel: View {
    let text: String
    let bg: Color
    let fg: Color

    var body: some View {
        HStack(spacing: 6) {
            Text(text)
                .font(.montserratMedium(size: 14))
                .foregroundColor(fg)
            Image(systemName: "chevron.up.chevron.down")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(fg)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(bg)
        .clipShape(Capsule())
    }
}


struct ProfileView: View {
    @EnvironmentObject var model: AppModel
    @State private var bioText: String = ""
    @State private var availability: Availability = .weeknights
    @State private var selectedSports: Set<Sport> = []
    @State private var skill: SkillBand = .casual
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Image("1")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 40)
                        Spacer()
                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape")
                                .font(.title3)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    // Profile Content
                    VStack(spacing: 24) {
                        // Avatar and Name
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.hookAccent.opacity(0.15))
                                    .frame(width: 100, height: 100)
                                Text(model.currentUser.initials)
                                    .font(.montserratBold(size: 36))
                                    .foregroundColor(.hookAccent)
                            }
                            
                            Text(model.currentUser.displayName)
                                .font(.montserratBold(size: 28))
                                .foregroundColor(.white)
                            
                            Text(model.currentUser.skillBand.display)
                                .font(.montserratMedium(size: 15))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 6)
                                .background(Color.hookAccent.opacity(0.3))
                                .foregroundColor(.white)
                                .cornerRadius(16)
                        }
                        .padding(.top, 20)
                        
                        // Stats Cards
                        HStack(spacing: 16) {
                            StatCard(
                                icon: "calendar",
                                value: "\(model.currentUser.gamesPlayed)",
                                label: "Games Played",
                                color: .hookAccent
                            )
                            
                            StatCard(
                                icon: "trophy.fill",
                                value: "\(model.currentUser.gamesHosted)",
                                label: "Games Hosted",
                                color: .orange
                            )
                        }
                        .padding(.horizontal)
                        
                        // Sports Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Sports")
                                .font(.montserratBold(size: 18))
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(model.currentUser.sports) { sport in
                                        SportTag(sport: sport)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        // Availability Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Availability")
                                .font(.montserratBold(size: 18))
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            HStack {
                            Text(model.currentUser.availability.label)
                                .font(.montserratMedium(size: 15))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.hookAccent.opacity(0.3))
                                .foregroundColor(.white)
                                .cornerRadius(16)
                                Spacer()
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.bottom, 32)
                }
            }
            .background(Color.hookPrimary)
            .navigationBarHidden(true)
            .sheet(isPresented: $showSettings) {
                ProfileSettingsView(
                    bioText: $bioText,
                    availability: $availability,
                    selectedSports: $selectedSports,
                    skill: $skill
                )
                .environmentObject(model)
            }
            .onAppear {
                bioText = model.currentUser.bio
                selectedSports = Set(model.currentUser.sports)
                availability = model.currentUser.availability
                skill = model.currentUser.skillBand
            }
        }
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.hookAccent)
            Text(value)
                .font(.montserratBold(size: 32))
                .foregroundColor(.white)
            Text(label)
                .font(.montserrat(size: 12))
                .foregroundColor(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.hookAccent.opacity(0.2)))
    }
}

struct SportTag: View {
    let sport: Sport
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: sportIcon)
                .font(.caption)
            Text(sport.rawValue.capitalized)
                .font(.montserratMedium(size: 14))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.systemGray5))
        .cornerRadius(16)
    }
    
    private var sportIcon: String {
        switch sport {
        case .basketball: return "basketball.fill"
        case .soccer: return "soccerball"
        case .tennis: return "figure.tennis"
        case .pickleball: return "figure.pickleball"
        case .volleyball: return "figure.volleyball"
        default: return "sportscourt"
        }
    }
}

struct ProfileSettingsView: View {
    @EnvironmentObject var model: AppModel
    @Binding var bioText: String
    @Binding var availability: Availability
    @Binding var selectedSports: Set<Sport>
    @Binding var skill: SkillBand
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("You") {
                    Text(model.currentUser.displayName)
                    Picker("Skill Band", selection: $skill) {
                        ForEach(SkillBand.allCases.filter { $0 != .all }) { band in
                            Text(band.display).tag(band)
                        }
                    }
                    TextField("Short bio", text: $bioText, axis: .vertical)
                        .lineLimit(2...4)
                }
                
                Section("Preferences") {
                    Picker("Availability", selection: $availability) {
                        ForEach(Availability.allCases) { option in
                            Text(option.label).tag(option)
                        }
                    }
                    ForEach(Sport.playable) { sport in
                        Toggle(sport.rawValue.capitalized, isOn: Binding(
                            get: { selectedSports.contains(sport) },
                            set: { isOn in
                                if isOn { selectedSports.insert(sport) } else { selectedSports.remove(sport) }
                            })
                        )
                    }
                }
                
                Section {
                    Button("Save Profile") {
                        model.updateProfile(skill: skill, bio: bioText, sports: selectedSports, availability: availability)
                        dismiss()
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "sportscourt.fill")
                .font(.system(size: 42))
                .foregroundColor(.white.opacity(0.6))
            Text("No games match those filters.")
                .font(.montserratBold(size: 18))
                .foregroundColor(.white)
            Text("Try expanding radius or clearing filters to see anchor games.")
                .font(.montserrat(size: 14))
                .multilineTextAlignment(.center)
                .foregroundColor(.white.opacity(0.8))
        }
        .padding()
    }
}

extension DateFormatter {
    static let shortDateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}

#Preview {
    ContentView()
}
