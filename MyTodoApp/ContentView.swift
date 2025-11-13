import SwiftUI
import SnapTestSDK

// MARK: - Main ContentView
struct ContentView: View {
    @State private var isLoggedIn = false
    @State private var selectedTab = 0
    @State private var showLoginSheet = true

    var body: some View {
        ZStack {
            if isLoggedIn {
                MainTabView(selectedTab: $selectedTab)
            } else {
                OnboardingView(isLoggedIn: $isLoggedIn, showLoginSheet: $showLoginSheet)
            }
        }
        .onAppear {
            SnapTest.shared.startWithAutoDiscovery()
        }
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Onboarding View
struct OnboardingView: View {
    @Binding var isLoggedIn: Bool
    @Binding var showLoginSheet: Bool

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "#1A2B4A"), Color(hex: "#2D3E5F")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                HStack(spacing: 8) {
                    ForEach(0..<4) { index in
                        Capsule()
                            .fill(index == 3 ? Color.white : Color.white.opacity(0.3))
                            .frame(height: 4)
                    }
                }
                .padding(.horizontal, 48)
                .padding(.top, 60)

                Spacer()

                VStack(alignment: .leading, spacing: 12) {
                    Text("Track your transfers in")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.white.opacity(0.7))
                    Text("real time")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.white.opacity(0.7))

                    Text("Stay updated and enjoy complete peace of mind with every transfer")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.top, 8)
                }
                .padding(.horizontal, 32)
                .frame(maxWidth: .infinity, alignment: .leading)

                HStack {
                    Button(action: {}) {
                        Text("Explore")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#1A2B4A"))
                            .padding(.horizontal, 32)
                            .padding(.vertical, 14)
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(25)
                    }
                    .accessibilityIdentifier("onboardingExploreButton")

                    Spacer()
                }
                .padding(.horizontal, 32)
                .padding(.top, 32)

                Spacer()
            }
        }
        .sheet(isPresented: $showLoginSheet) {
            LoginSheetView(isLoggedIn: $isLoggedIn, showLoginSheet: $showLoginSheet)
        }
    }
}

// MARK: - Login Sheet View
struct LoginSheetView: View {
    @Binding var isLoggedIn: Bool
    @Binding var showLoginSheet: Bool
    @State private var password = ""
    @State private var showPassword = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.white
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    Spacer().frame(height: 20)

                    Circle()
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [Color(hex: "#3366CC"), Color(hex: "#5B86E5")]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Text("R")
                                .font(.system(size: 36, weight: .semibold))
                                .foregroundColor(.white)
                        )

                    VStack(spacing: 8) {
                        Text("Welcome back Rinas!")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        Text("Enter your password to continue")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#718096"))

                        HStack {
                            if showPassword {
                                TextField("", text: $password)
                                    .foregroundColor(Color(hex: "#2D3748"))
                            } else {
                                SecureField("", text: $password)
                                    .foregroundColor(Color(hex: "#2D3748"))
                            }

                            Button(action: { showPassword.toggle() }) {
                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            .accessibilityIdentifier("loginPasswordToggle")
                        }
                        .padding()
                        .background(Color(hex: "#F7FAFC"))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Color(hex: "#E2E8F0"), lineWidth: 1)
                        )
                        .accessibilityIdentifier("loginPasswordField")
                    }
                    .padding(.horizontal, 32)
                    .padding(.top, 16)

                    Button(action: {
                        isLoggedIn = true
                        showLoginSheet = false
                    }) {
                        HStack {
                            Image(systemName: "faceid")
                                .font(.system(size: 20))
                            Text("Login with Face ID")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                    }
                    .accessibilityIdentifier("loginFaceIdButton")
                    .padding(.horizontal, 32)
                    .padding(.top, 16)

                    Button(action: {}) {
                        Text("FORGOT CREDENTIALS?")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "#3366CC"))
                    }
                    .accessibilityIdentifier("loginForgotLink")
                    .padding(.top, 8)

                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showLoginSheet = false }) {
                        Image(systemName: "xmark")
                            .foregroundColor(Color(hex: "#2D3748"))
                    }
                    .accessibilityIdentifier("loginCloseButton")
                }
            }
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @Binding var selectedTab: Int

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch selectedTab {
                case 0: HomeView()
                case 1: WealthView()
                case 2: TransferPayView()
                case 3: ServicesView()
                case 4: ExploreView()
                default: HomeView()
                }
            }

            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Int

    var body: some View {
        HStack(spacing: 0) {
            TabBarButton(icon: "house.fill", label: "Home", index: 0, selectedTab: $selectedTab, identifier: "tabHome")
            TabBarButton(icon: "chart.bar.fill", label: "Wealth", index: 1, selectedTab: $selectedTab, identifier: "tabWealth")
            TabBarButton(icon: "arrow.left.arrow.right", label: "Transfer/Pay", index: 2, selectedTab: $selectedTab, identifier: "tabTransfer")
            TabBarButton(icon: "list.bullet.rectangle", label: "Services", index: 3, selectedTab: $selectedTab, identifier: "tabServices")
            TabBarButton(icon: "square.grid.2x2", label: "Explore", index: 4, selectedTab: $selectedTab, identifier: "tabExplore")
        }
        .frame(height: 80)
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: -2)
    }
}

struct TabBarButton: View {
    let icon: String
    let label: String
    let index: Int
    @Binding var selectedTab: Int
    let identifier: String

    var body: some View {
        Button(action: { selectedTab = index }) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(label)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundColor(selectedTab == index ? Color(hex: "#3366CC") : Color(hex: "#718096"))
            .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier(identifier)
    }
}

// MARK: - Home View
struct HomeView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    HStack {
                        Circle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 40, height: 40)
                            .overlay(Image(systemName: "person.fill").foregroundColor(.gray))
                            .accessibilityIdentifier("homeProfileButton")

                        Spacer()

                        Button(action: {}) {
                            Image(systemName: "eye.slash.fill")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .accessibilityIdentifier("homeEyeButton")

                        Button(action: {}) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .accessibilityIdentifier("homeSearchButton")
                    }
                    .padding()

                    // Accounts Card
                    NavigationLink(destination: AccountDetailsView()) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Accounts")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Text("6,662.60")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(Color(hex: "#2D3748"))
                            Text("AED")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    }
                    .accessibilityIdentifier("homeAccountsCard")
                    .padding(.horizontal)

                    // Cards Card
                    NavigationLink(destination: CardDetailsView()) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Cards")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Text("19,168.32")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(Color(hex: "#2D3748"))
                            Text("AED")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))

                            Rectangle()
                                .fill(Color(hex: "#3366CC"))
                                .frame(height: 4)
                                .cornerRadius(2)
                                .frame(width: 120)

                            Button(action: {}) {
                                Text("Convert to instalments")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color(hex: "#3366CC"))
                            }
                            .accessibilityIdentifier("homeConvertInstalments")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    }
                    .accessibilityIdentifier("homeCardsCard")
                    .padding(.horizontal)

                    // Wealth Portfolio
                    NavigationLink(destination: WealthOnboardingView()) {
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Wealth Portfolio")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text("Invest today to shape your financial future")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            Spacer()
                            Text("+ OPEN")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(Color(hex: "#3366CC"))
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    }
                    .accessibilityIdentifier("homeWealthCard")
                    .padding(.horizontal)

                    // Loan
                    NavigationLink(destination: LoanOnboardingView()) {
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Loan")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text("Quick access to funds when you need them")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            Spacer()
                            Text("+ APPLY")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(Color(hex: "#3366CC"))
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    }
                    .accessibilityIdentifier("homeLoanCard")
                    .padding(.horizontal)

                    // Premium Rewards
                    NavigationLink(destination: RewardsListView()) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Premium Rewards")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Spacer()
                                Button(action: {}) {
                                    Text("View all")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(Color(hex: "#3366CC"))
                                }
                                .accessibilityIdentifier("homeViewAllRewards")
                            }

                            Text("Welcome to Premium Rewards")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    }
                    .accessibilityIdentifier("homeRewardsCard")
                    .padding(.horizontal)

                    // Activity Indicator
                    Button(action: {}) {
                        HStack {
                            Circle()
                                .fill(Color(hex: "#3366CC"))
                                .frame(width: 8, height: 8)
                            Text("2 ACTIVITY FOR REVIEW")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding(16)
                        .background(Color(hex: "#E8F0F8"))
                        .cornerRadius(12)
                    }
                    .accessibilityIdentifier("homeActivityIndicator")
                    .padding(.horizontal)

                    Spacer().frame(height: 20)
                }
                .padding(.top)
            }
            .background(Color(hex: "#F7FAFC"))
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// MARK: - LEVEL 2: Account Details View
struct AccountDetailsView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Account Balance: 6,662.60 AED")
                    .font(.system(size: 24, weight: .bold))
                    .padding()

                ForEach(0..<10) { index in
                    NavigationLink(destination: TransactionDetailView(transactionId: "TXN\(index)")) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Transaction \(index + 1)")
                                    .font(.system(size: 16, weight: .medium))
                                Text("Date: 12 Nov 2025")
                                    .font(.system(size: 12))
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                            Text("-250 AED")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .accessibilityIdentifier("accountTransaction\(index)")
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Account Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - LEVEL 3: Transaction Detail View
struct TransactionDetailView: View {
    let transactionId: String

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Transaction Details")
                    .font(.system(size: 24, weight: .bold))

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Transaction ID:")
                        Spacer()
                        Text(transactionId)
                            .foregroundColor(.gray)
                    }
                    Divider()
                    HStack {
                        Text("Amount:")
                        Spacer()
                        Text("-250 AED")
                            .fontWeight(.semibold)
                    }
                    Divider()
                    HStack {
                        Text("Date:")
                        Spacer()
                        Text("12 Nov 2025")
                            .foregroundColor(.gray)
                    }
                    Divider()
                    HStack {
                        Text("Category:")
                        Spacer()
                        Text("Shopping")
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                NavigationLink(destination: TransactionReceiptView(transactionId: transactionId)) {
                    Text("View Receipt")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
                .accessibilityIdentifier("viewReceiptButton")
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Transaction")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - LEVEL 4: Transaction Receipt View
struct TransactionReceiptView: View {
    let transactionId: String

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Color(hex: "#48BB78"))

                Text("Payment Successful")
                    .font(.system(size: 24, weight: .bold))

                VStack(spacing: 12) {
                    ReceiptRow(label: "Transaction ID", value: transactionId)
                    ReceiptRow(label: "Amount", value: "250 AED")
                    ReceiptRow(label: "Date", value: "12 Nov 2025, 08:36 AM")
                    ReceiptRow(label: "Merchant", value: "Emirates Mall")
                    ReceiptRow(label: "Card", value: "**** 4222")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                NavigationLink(destination: ReceiptShareView()) {
                    Text("Share Receipt")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
                .accessibilityIdentifier("shareReceiptButton")
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Receipt")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ReceiptRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

// MARK: - LEVEL 5: Receipt Share View
struct ReceiptShareView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Share Options")
                .font(.system(size: 24, weight: .bold))

            Button(action: {}) {
                HStack {
                    Image(systemName: "envelope.fill")
                    Text("Email")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            .accessibilityIdentifier("shareEmailButton")

            Button(action: {}) {
                HStack {
                    Image(systemName: "message.fill")
                    Text("SMS")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            .accessibilityIdentifier("shareSMSButton")

            Button(action: {}) {
                HStack {
                    Image(systemName: "square.and.arrow.down.fill")
                    Text("Download PDF")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            .accessibilityIdentifier("shareDownloadButton")
        }
        .padding()
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Share Receipt")
    }
}

// MARK: - LEVEL 2: Card Details View (Enhanced)
struct CardDetailsView: View {
    @State private var selectedCardType = 0
    @State private var selectedTab = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Credit/Debit Toggle
                HStack(spacing: 0) {
                    Button(action: { selectedCardType = 0 }) {
                        Text("CREDIT")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(selectedCardType == 0 ? Color.white : Color(hex: "#718096"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(selectedCardType == 0 ? Color(hex: "#3366CC") : Color.white)
                    }
                    Button(action: { selectedCardType = 1 }) {
                        Text("DEBIT")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(selectedCardType == 1 ? Color.white : Color(hex: "#718096"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(selectedCardType == 1 ? Color(hex: "#3366CC") : Color.white)
                    }
                }
                .background(Color.white)
                .cornerRadius(25)
                .accessibilityIdentifier("cardTypeToggle")
                .padding(.horizontal)

                // Visa Card
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [Color(hex: "#1E5AA8"), Color(hex: "#0D3A75")]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .cornerRadius(16)

                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "building.columns.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.white)
                            Spacer()
                            Text("VISA")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                        }

                        Spacer()

                        Text("4188 87** **** 4222")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                            .tracking(2)

                        HStack {
                            VStack(alignment: .leading) {
                                Text("VALID THRU")
                                    .font(.system(size: 8))
                                    .foregroundColor(.white.opacity(0.7))
                                Text("07/28")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                            }
                            Spacer()
                            VStack(alignment: .leading) {
                                Text("CVV")
                                    .font(.system(size: 8))
                                    .foregroundColor(.white.opacity(0.7))
                                Text("***")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                            }
                        }

                        Text("RINAS ETTA PURATH")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .padding(20)
                }
                .frame(height: 200)
                .padding(.horizontal)

                // Points Link
                NavigationLink(destination: PointsView()) {
                    HStack {
                        Text("298 PLUS POINTS AVAILABLE")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#3366CC"))
                        Image(systemName: "chevron.right")
                            .foregroundColor(Color(hex: "#3366CC"))
                    }
                }
                .accessibilityIdentifier("cardPointsLink")

                // Action Buttons
                HStack(spacing: 12) {
                    ActionButton(icon: "creditcard", label: "Pay now", identifier: "cardPayNowButton")
                    ActionButton(icon: "gift", label: "Benefits", identifier: "cardBenefitsButton")
                    ActionButton(icon: "lock", label: "Lock", identifier: "cardLockButton")
                    ActionButton(icon: "gearshape", label: "Settings", identifier: "cardSettingsButton")
                }
                .padding(.horizontal)

                // Tab Selector
                HStack(spacing: 0) {
                    TabButton(title: "OVERVIEW", index: 0, selectedTab: $selectedTab, identifier: "cardOverviewTab")
                    TabButton(title: "SERVICES", index: 1, selectedTab: $selectedTab, identifier: "cardServicesTab")
                    TabButton(title: "DETAILS", index: 2, selectedTab: $selectedTab, identifier: "cardDetailsTab")
                }
                .padding(.horizontal)

                // Tab Content
                if selectedTab == 0 {
                    OverviewTabContent()
                } else if selectedTab == 1 {
                    ServicesTabContent()
                } else {
                    DetailsTabContent()
                }
            }
            .padding(.vertical)
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("VISA FLEXI")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ActionButton: View {
    let icon: String
    let label: String
    let identifier: String

    var body: some View {
        NavigationLink(destination: ActionDetailView(title: label)) {
            VStack(spacing: 8) {
                Circle()
                    .fill(Color(hex: "#E8F0F8"))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: icon)
                            .foregroundColor(Color(hex: "#3366CC"))
                    )
                Text(label)
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "#2D3748"))
            }
        }
        .accessibilityIdentifier(identifier)
    }
}

struct TabButton: View {
    let title: String
    let index: Int
    @Binding var selectedTab: Int
    let identifier: String

    var body: some View {
        Button(action: { selectedTab = index }) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(selectedTab == index ? Color(hex: "#3366CC") : Color(hex: "#718096"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(selectedTab == index ? Color(hex: "#E8F0F8") : Color.clear)
                .cornerRadius(8)
        }
        .accessibilityIdentifier(identifier)
    }
}

// MARK: - Overview Tab Content
struct OverviewTabContent: View {
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Available Balance")
                Spacer()
                Text("15,432.15 AED")
                    .fontWeight(.semibold)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)

            HStack {
                Text("Total Limit")
                Spacer()
                Text("20,000.00 AED")
                    .fontWeight(.semibold)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)

            NavigationLink(destination: BalanceConversionView()) {
                HStack {
                    Text("Balance Conversion")
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            .accessibilityIdentifier("cardBalanceConversion")

            NavigationLink(destination: StatementsView()) {
                HStack {
                    Text("View all Statements")
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            .accessibilityIdentifier("cardViewAllStatements")
        }
        .padding(.horizontal)
    }
}

// MARK: - LEVEL 3: Services Tab Content (11 Services)
struct ServicesTabContent: View {
    let services: [(String, String, AnyView)] = [
        ("Installment Plan", "cardServiceInstallment", AnyView(InstallmentFormView())),
        ("Cash Advance", "cardServiceCashAdvance", AnyView(CashAdvanceFormView())),
        ("Loan on Card", "cardServiceLoan", AnyView(LoanFormView())),
        ("Balance Conversion", "cardServiceBalance", AnyView(ConversionFormView())),
        ("Transaction Dispute", "cardServiceDispute", AnyView(DisputeFormView())),
        ("Credit Limit Increase", "cardServiceCreditLimit", AnyView(LimitIncreaseFormView())),
        ("Supplementary Card", "cardServiceSupplementary", AnyView(SupplementaryCardFormView())),
        ("Card Replacement", "cardServiceReplacement", AnyView(ReplacementFormView())),
        ("Card Insurance", "cardServiceInsurance", AnyView(InsuranceDetailsView())),
        ("E-Statement", "cardServiceEStatement", AnyView(EStatementFormView())),
        ("Salik Auto Top Up", "cardServiceSalik", AnyView(SalikSettingsView()))
    ]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(Array(services.enumerated()), id: \.offset) { index, service in
                NavigationLink(destination: service.2) {
                    HStack {
                        Text(service.0)
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: "#2D3748"))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(Color(hex: "#718096"))
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                }
                .accessibilityIdentifier(service.1)
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Details Tab Content
struct DetailsTabContent: View {
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Card Number")
                Spacer()
                Text("4188 87** **** 4222")
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)

            HStack {
                Text("Card Type")
                Spacer()
                Text("Visa Flexi")
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)

            HStack {
                Text("Valid Through")
                Spacer()
                Text("07/28")
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)

            NavigationLink(destination: CVVView()) {
                HStack {
                    Text("View CVV")
                    Spacer()
                    Image(systemName: "eye")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            .accessibilityIdentifier("cardViewCVV")
        }
        .padding(.horizontal)
    }
}

// MARK: - LEVEL 4: E-Statement Form View
struct EStatementFormView: View {
    @State private var selectedYear = "2025"
    @State private var selectedMonth = "November"

    let years = ["2025", "2024", "2023", "2022"]
    let months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("E-statement")
                    .font(.system(size: 28, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 12) {
                    Text("CARD")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)

                    HStack {
                        Image(systemName: "creditcard.fill")
                            .foregroundColor(Color(hex: "#3366CC"))
                        VStack(alignment: .leading) {
                            Text("Visa Flexi")
                                .font(.system(size: 14, weight: .medium))
                            Text("4188 87** **** 4222")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Year")
                        .font(.system(size: 14, weight: .medium))

                    Menu {
                        ForEach(years, id: \.self) { year in
                            Button(year) { selectedYear = year }
                        }
                    } label: {
                        HStack {
                            Text(selectedYear)
                            Spacer()
                            Image(systemName: "chevron.down")
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                    .accessibilityIdentifier("estatementYearDropdown")
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Month")
                        .font(.system(size: 14, weight: .medium))

                    Menu {
                        ForEach(months, id: \.self) { month in
                            Button(month) { selectedMonth = month }
                        }
                    } label: {
                        HStack {
                            Text(selectedMonth)
                            Spacer()
                            Image(systemName: "chevron.down")
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                    .accessibilityIdentifier("estatementMonthDropdown")
                }

                NavigationLink(destination: StatementPreviewView()) {
                    Text("DOWNLOAD E-STATEMENT")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
                .accessibilityIdentifier("downloadStatementButton")

                Spacer()
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("REQUEST DETAILS")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - LEVEL 5: Statement Preview View
struct StatementPreviewView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Color(hex: "#3366CC"))

                Text("Statement Downloaded")
                    .font(.system(size: 24, weight: .bold))

                Text("November 2025 Statement")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)

                VStack(spacing: 12) {
                    HStack {
                        Text("Period:")
                        Spacer()
                        Text("01 Nov - 30 Nov 2025")
                    }
                    Divider()
                    HStack {
                        Text("Transactions:")
                        Spacer()
                        Text("24")
                    }
                    Divider()
                    HStack {
                        Text("Total Spent:")
                        Spacer()
                        Text("5,832.45 AED")
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                Button(action: {}) {
                    Text("Open PDF")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
                .accessibilityIdentifier("openPDFButton")

                Button(action: {}) {
                    Text("Share Statement")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#3366CC"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(25)
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                        )
                }
                .accessibilityIdentifier("shareStatementButton")
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Statement")
    }
}

// MARK: - LEVEL 4: Other Service Forms (Installment, Cash Advance, etc.)
struct InstallmentFormView: View {
    var body: some View {
        ServiceFormView(
            title: "Installment Plan",
            description: "Convert your purchases into easy monthly installments",
            destination: InstallmentConfirmationView()
        )
    }
}

struct CashAdvanceFormView: View {
    var body: some View {
        ServiceFormView(
            title: "Cash Advance",
            description: "Get instant cash from your credit card",
            destination: CashAdvanceConfirmationView()
        )
    }
}

struct LoanFormView: View {
    var body: some View {
        ServiceFormView(
            title: "Loan on Card",
            description: "Convert your credit limit into a loan",
            destination: LoanStatusView()
        )
    }
}

struct ConversionFormView: View {
    var body: some View {
        ServiceFormView(
            title: "Balance Conversion",
            description: "Convert your outstanding balance to installments",
            destination: ConversionConfirmationView()
        )
    }
}

struct DisputeFormView: View {
    var body: some View {
        ServiceFormView(
            title: "Transaction Dispute",
            description: "Report an unauthorized or incorrect transaction",
            destination: DisputeStatusView()
        )
    }
}

struct LimitIncreaseFormView: View {
    var body: some View {
        ServiceFormView(
            title: "Credit Limit Increase",
            description: "Request to increase your credit limit",
            destination: LimitStatusView()
        )
    }
}

struct SupplementaryCardFormView: View {
    var body: some View {
        ServiceFormView(
            title: "Supplementary Card",
            description: "Apply for an additional card for your family member",
            destination: SupplementaryCardSelectionView()
        )
    }
}

struct ReplacementFormView: View {
    var body: some View {
        ServiceFormView(
            title: "Card Replacement",
            description: "Replace your lost, stolen or damaged card",
            destination: DeliveryOptionsView()
        )
    }
}

struct InsuranceDetailsView: View {
    var body: some View {
        ServiceFormView(
            title: "Card Insurance",
            description: "Protect your card against fraud and theft",
            destination: InsurancePurchaseView()
        )
    }
}

struct SalikSettingsView: View {
    var body: some View {
        ServiceFormView(
            title: "Salik Auto Top Up",
            description: "Automatically top up your Salik account",
            destination: SalikAutopayView()
        )
    }
}

// Generic Service Form View
struct ServiceFormView<Destination: View>: View {
    let title: String
    let description: String
    let destination: Destination
    @State private var amount = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text(title)
                    .font(.system(size: 24, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Amount (AED)")
                        .font(.system(size: 14, weight: .medium))

                    TextField("Enter amount", text: $amount)
                        .keyboardType(.decimalPad)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .accessibilityIdentifier("serviceAmountField")
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Account")
                        .font(.system(size: 14, weight: .medium))

                    HStack {
                        Text("Visa Flexi - **** 4222")
                        Spacer()
                        Image(systemName: "chevron.down")
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                }

                NavigationLink(destination: destination) {
                    Text("Submit Request")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
                .accessibilityIdentifier("submitServiceButton")

                Spacer()
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - LEVEL 5: Service Confirmation Views
struct InstallmentConfirmationView: View {
    var body: some View {
        ConfirmationView(title: "Installment Plan Confirmed", message: "Your purchase has been converted to installments")
    }
}

struct CashAdvanceConfirmationView: View {
    var body: some View {
        ConfirmationView(title: "Cash Advance Approved", message: "Funds will be credited within 24 hours")
    }
}

struct LoanStatusView: View {
    var body: some View {
        ConfirmationView(title: "Loan Application Submitted", message: "We'll review your application within 2 business days")
    }
}

struct ConversionConfirmationView: View {
    var body: some View {
        ConfirmationView(title: "Balance Converted", message: "Your balance has been converted to monthly installments")
    }
}

struct DisputeStatusView: View {
    var body: some View {
        ConfirmationView(title: "Dispute Submitted", message: "We'll investigate and respond within 10 business days")
    }
}

struct LimitStatusView: View {
    var body: some View {
        ConfirmationView(title: "Limit Increase Request Submitted", message: "You'll receive a response within 3 business days")
    }
}

struct SupplementaryCardSelectionView: View {
    var body: some View {
        ConfirmationView(title: "Supplementary Card Application", message: "Select card design and beneficiary details")
    }
}

struct DeliveryOptionsView: View {
    var body: some View {
        ConfirmationView(title: "Card Replacement Ordered", message: "Your new card will arrive in 5-7 business days")
    }
}

struct InsurancePurchaseView: View {
    var body: some View {
        ConfirmationView(title: "Insurance Activated", message: "Your card is now protected against unauthorized use")
    }
}

struct SalikAutopayView: View {
    var body: some View {
        ConfirmationView(title: "Auto Top-Up Enabled", message: "Your Salik account will auto-top up when balance is low")
    }
}

// Generic Confirmation View
struct ConfirmationView: View {
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(Color(hex: "#48BB78"))

            Text(title)
                .font(.system(size: 24, weight: .bold))
                .multilineTextAlignment(.center)

            Text(message)
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button(action: {}) {
                Text("View Details")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "#3366CC"))
                    .cornerRadius(25)
            }
            .padding(.horizontal)
            .accessibilityIdentifier("viewDetailsButton")

            Spacer()
        }
        .padding()
        .background(Color(hex: "#F7FAFC"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Additional Level 3/4 Views for Home Tab
struct PointsView: View {
    var body: some View {
        Text("Points & Rewards")
            .font(.system(size: 24, weight: .bold))
            .navigationTitle("Points")
    }
}

struct ActionDetailView: View {
    let title: String

    var body: some View {
        Text("\(title) Details")
            .font(.system(size: 24, weight: .bold))
            .navigationTitle(title)
    }
}

struct BalanceConversionView: View {
    var body: some View {
        Text("Balance Conversion Options")
            .font(.system(size: 24, weight: .bold))
            .navigationTitle("Balance Conversion")
    }
}

struct StatementsView: View {
    var body: some View {
        Text("All Statements")
            .font(.system(size: 24, weight: .bold))
            .navigationTitle("Statements")
    }
}

struct CVVView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("CVV: 123")
                .font(.system(size: 32, weight: .bold))
        }
        .navigationTitle("Card CVV")
    }
}

struct WealthOnboardingView: View {
    var body: some View {
        Text("Start Your Wealth Journey")
            .font(.system(size: 24, weight: .bold))
            .navigationTitle("Wealth Portfolio")
    }
}

struct LoanOnboardingView: View {
    var body: some View {
        Text("Apply for a Loan")
            .font(.system(size: 24, weight: .bold))
            .navigationTitle("Loan")
    }
}

struct RewardsListView: View {
    var body: some View {
        Text("Premium Rewards")
            .font(.system(size: 24, weight: .bold))
            .navigationTitle("Rewards")
    }
}

// MARK: - WEALTH TAB (Complete Implementation)
struct WealthView: View {
    @State private var selectedTab = 0
    @State private var searchText = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        Button(action: {}) {
                            Circle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 40, height: 40)
                                .overlay(Image(systemName: "person.fill").foregroundColor(.gray))
                        }
                        .accessibilityIdentifier("wealthProfileButton")

                        Spacer()

                        Button(action: {}) {
                            Image(systemName: "bell")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .accessibilityIdentifier("wealthNotificationButton")
                    }
                    .padding()

                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Search for equities, bonds, mutual funds", text: $searchText)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(25)
                    .padding(.horizontal)
                    .accessibilityIdentifier("wealthSearchField")

                    // Tabs
                    HStack(spacing: 0) {
                        WealthTabButton(title: "OVERVIEW", index: 0, selectedTab: $selectedTab, identifier: "wealthOverviewTab")
                        WealthTabButton(title: "WATCHLIST", index: 1, selectedTab: $selectedTab, identifier: "wealthWatchlistTab")
                        WealthTabButton(title: "MARKETS", index: 2, selectedTab: $selectedTab, identifier: "wealthMarketsTab")
                    }
                    .padding(.horizontal)

                    if selectedTab == 0 {
                        WealthOverviewTab()
                    } else if selectedTab == 1 {
                        WealthWatchlistTab()
                    } else {
                        WealthMarketsTab()
                    }
                }
            }
            .background(Color(hex: "#F7FAFC"))
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct WealthTabButton: View {
    let title: String
    let index: Int
    @Binding var selectedTab: Int
    let identifier: String

    var body: some View {
        Button(action: { selectedTab = index }) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(selectedTab == index ? Color(hex: "#2D3748") : Color(hex: "#718096"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(selectedTab == index ? Color.white : Color.clear)
                .cornerRadius(20)
        }
        .accessibilityIdentifier(identifier)
    }
}

// MARK: - Wealth Overview Tab
struct WealthOverviewTab: View {
    var body: some View {
        VStack(spacing: 16) {
            // Investing Made Easy Card
            NavigationLink(destination: VideoPlayerView()) {
                ZStack(alignment: .trailing) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Investing Made Easy")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))
                        Text("Discover the essentials of investing with quick, easy-to-watch videos")
                            .font(.system(size: 13))
                            .foregroundColor(Color(hex: "#718096"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Circle()
                        .fill(Color(hex: "#3366CC"))
                        .frame(width: 50, height: 50)
                        .overlay(
                            Image(systemName: "play.fill")
                                .foregroundColor(.white)
                        )
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            .accessibilityIdentifier("wealthVideoCard")
            .padding(.horizontal)

            // WEALTH Digital Bank X Section
            NavigationLink(destination: MarketOverviewView()) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("WEALTH Digital Bank X")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(hex: "#718096"))

                    Text("Invest today to shape your financial future")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#2D3748"))

                    HStack(spacing: 20) {
                        VStack(alignment: .leading) {
                            Text("MARKETS")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(Color(hex: "#718096"))
                            Text("A comprehensive selection of stocks, ETFs and Mutual Funds in the UAE and Global markets")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }

                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 40))
                            .foregroundColor(Color(hex: "#3366CC"))
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            .accessibilityIdentifier("wealthDigitalBankCard")
            .padding(.horizontal)

            // Real-time Cash Management
            NavigationLink(destination: CashManagementView()) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("REAL TIME TRANSFERS")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(Color(hex: "#718096"))

                    Text("Real-time cash management with instant transfers from and to your investment accounts")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "#2D3748"))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            .accessibilityIdentifier("wealthCashCard")
            .padding(.horizontal)

            // GET STARTED Button
            NavigationLink(destination: WealthAccountOpeningView()) {
                Text("GET STARTED")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "#3366CC"))
                    .cornerRadius(25)
            }
            .accessibilityIdentifier("wealthGetStartedButton")
            .padding(.horizontal)

            Spacer()
        }
        .padding(.top)
    }
}

// MARK: - Wealth Watchlist Tab
struct WealthWatchlistTab: View {
    @State private var searchText = ""

    let watchlistStocks = [
        ("AAPL", "Apple Inc.", "185.42", "+2.3%", true),
        ("GOOGL", "Alphabet Inc.", "142.67", "+1.8%", true),
        ("EMAAR", "Emaar Properties", "6.85 AED", "-0.5%", false),
        ("ADNOC", "ADNOC Distribution", "3.52 AED", "+3.2%", true),
        ("TSLA", "Tesla Inc.", "242.15", "+5.1%", true)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color(hex: "#718096"))
                    TextField("Search stocks...", text: $searchText)
                        .font(.system(size: 16))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Watchlist Header
                HStack {
                    Text("MY WATCHLIST")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(hex: "#718096"))
                    Spacer()
                    Button(action: {}) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus.circle.fill")
                            Text("Add")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#3366CC"))
                    }
                }

                // Watchlist Stocks
                ForEach(Array(watchlistStocks.enumerated()), id: \.offset) { index, stock in
                    NavigationLink(destination: StockDetailView(symbol: stock.0)) {
                        HStack(spacing: 12) {
                            // Stock Icon
                            Circle()
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [Color(hex: "#3366CC"), Color(hex: "#5A8FCC")]),
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Text(String(stock.0.prefix(2)))
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.white)
                                )

                            // Stock Info
                            VStack(alignment: .leading, spacing: 4) {
                                Text(stock.0)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text(stock.1)
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            // Price Info
                            VStack(alignment: .trailing, spacing: 4) {
                                Text(stock.2)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                HStack(spacing: 4) {
                                    Image(systemName: stock.4 ? "arrow.up" : "arrow.down")
                                        .font(.system(size: 12))
                                    Text(stock.3)
                                        .font(.system(size: 14, weight: .semibold))
                                }
                                .foregroundColor(stock.4 ? Color(hex: "#48BB78") : Color(hex: "#F56565"))
                            }

                            // Remove Button
                            Button(action: {}) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(Color(hex: "#F6AD55"))
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                    .accessibilityIdentifier("watchlistStock\(index)")
                }

                // Add More Button
                Button(action: {}) {
                    HStack {
                        Image(systemName: "plus.circle")
                        Text("Add More Stocks")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#3366CC"))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                    )
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
    }
}

// MARK: - Wealth Markets Tab
struct WealthMarketsTab: View {
    let topGainers = [
        ("NVIDIA", "NVDA", "+8.5%", "485.42"),
        ("AMD", "AMD", "+6.2%", "142.67"),
        ("META", "META", "+5.8%", "478.15")
    ]

    let topLosers = [
        ("Intel Corp", "INTC", "-4.3%", "42.15"),
        ("PayPal", "PYPL", "-3.1%", "62.89")
    ]

    let marketCategories = [
        ("Stocks", "chart.line.uptrend.xyaxis", Color(hex: "#3366CC")),
        ("ETFs", "building.columns", Color(hex: "#48BB78")),
        ("Mutual Funds", "briefcase.fill", Color(hex: "#F6AD55")),
        ("Bonds", "doc.text.fill", Color(hex: "#9F7AEA"))
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Market Categories Grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(Array(marketCategories.enumerated()), id: \.offset) { index, category in
                        NavigationLink(destination: MarketsGridView()) {
                            VStack(spacing: 12) {
                                Circle()
                                    .fill(category.2.opacity(0.1))
                                    .frame(width: 60, height: 60)
                                    .overlay(
                                        Image(systemName: category.1)
                                            .font(.system(size: 24))
                                            .foregroundColor(category.2)
                                    )
                                Text(category.0)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        .accessibilityIdentifier("marketCategory\(index)")
                    }
                }

                // Top Gainers Section
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "arrow.up.circle.fill")
                            .foregroundColor(Color(hex: "#48BB78"))
                        Text("Top Gainers")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))
                        Spacer()
                        NavigationLink(destination: MarketsGridView()) {
                            Text("See All")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#3366CC"))
                        }
                    }

                    ForEach(Array(topGainers.enumerated()), id: \.offset) { index, stock in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(stock.0)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text(stock.1)
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("$\(stock.3)")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                HStack(spacing: 4) {
                                    Image(systemName: "arrow.up")
                                        .font(.system(size: 12))
                                    Text(stock.2)
                                        .font(.system(size: 14, weight: .semibold))
                                }
                                .foregroundColor(Color(hex: "#48BB78"))
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }

                // Top Losers Section
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "arrow.down.circle.fill")
                            .foregroundColor(Color(hex: "#F56565"))
                        Text("Top Losers")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))
                        Spacer()
                        NavigationLink(destination: MarketsGridView()) {
                            Text("See All")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#3366CC"))
                        }
                    }

                    ForEach(Array(topLosers.enumerated()), id: \.offset) { index, stock in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(stock.0)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text(stock.1)
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("$\(stock.3)")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                HStack(spacing: 4) {
                                    Image(systemName: "arrow.down")
                                        .font(.system(size: 12))
                                    Text(stock.2)
                                        .font(.system(size: 14, weight: .semibold))
                                }
                                .foregroundColor(Color(hex: "#F56565"))
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
    }
}

// MARK: - Wealth Level 2-5 Views
struct VideoPlayerView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Video Thumbnail
                ZStack {
                    Rectangle()
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [Color(hex: "#1E5AA8"), Color(hex: "#0D3A75")]),
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .frame(height: 200)
                        .cornerRadius(12)

                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 70, height: 70)
                        .overlay(
                            Image(systemName: "play.fill")
                                .font(.system(size: 30))
                                .foregroundColor(Color(hex: "#3366CC"))
                        )
                }

                // Video Info
                VStack(alignment: .leading, spacing: 12) {
                    Text("Investment Basics for Beginners")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    HStack {
                        Image(systemName: "clock")
                            .foregroundColor(Color(hex: "#718096"))
                        Text("12:35")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))

                        Spacer()

                        Image(systemName: "eye")
                            .foregroundColor(Color(hex: "#718096"))
                        Text("1.2K views")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                    }

                    Text("Learn the fundamentals of investing, understand risk and return, and discover how to build a diversified portfolio for long-term wealth creation.")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))
                        .lineSpacing(4)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Action Buttons
                HStack(spacing: 12) {
                    NavigationLink(destination: VideoLibraryView()) {
                        HStack {
                            Image(systemName: "square.grid.2x2")
                            Text("More Videos")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                    }

                    Button(action: {}) {
                        Image(systemName: "bookmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#3366CC"))
                            .frame(width: 50, height: 50)
                            .background(Color.white)
                            .cornerRadius(25)
                            .overlay(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                            )
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Video")
    }
}

struct VideoLibraryView: View {
    let videos = [
        ("Building Your Portfolio", "8:45", "Stocks & Bonds"),
        ("Understanding ETFs", "10:20", "Investment Products"),
        ("Risk Management", "15:30", "Advanced Topics"),
        ("Market Analysis", "12:15", "Trading Skills"),
        ("Tax Planning", "9:50", "Financial Planning"),
        ("Retirement Savings", "11:40", "Long-term Goals")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(Array(videos.enumerated()), id: \.offset) { index, video in
                    NavigationLink(destination: CourseView()) {
                        HStack(spacing: 12) {
                            // Video Thumbnail
                            ZStack {
                                Rectangle()
                                    .fill(LinearGradient(
                                        gradient: Gradient(colors: [Color(hex: "#3366CC"), Color(hex: "#5A8FCC")]),
                                        startPoint: .topLeading, endPoint: .bottomTrailing
                                    ))
                                    .frame(width: 120, height: 80)
                                    .cornerRadius(8)

                                Circle()
                                    .fill(Color.white.opacity(0.9))
                                    .frame(width: 30, height: 30)
                                    .overlay(
                                        Image(systemName: "play.fill")
                                            .font(.system(size: 12))
                                            .foregroundColor(Color(hex: "#3366CC"))
                                    )
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                Text(video.0)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text(video.2)
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))

                                HStack {
                                    Image(systemName: "clock")
                                        .font(.system(size: 11))
                                    Text(video.1)
                                        .font(.system(size: 12))
                                }
                                .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Video Library")
    }
}

struct CourseView: View {
    let chapters = [
        ("Introduction to Investing", "Completed", true),
        ("Asset Classes", "In Progress", false),
        ("Portfolio Construction", "Locked", false),
        ("Risk Management", "Locked", false),
        ("Tax Strategies", "Locked", false)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Course Header
                VStack(alignment: .leading, spacing: 12) {
                    Text("Investment Masterclass")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    HStack {
                        Text("45% Complete")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))

                        Spacer()

                        Text("5 of 12 lessons")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                    }

                    // Progress Bar
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color(hex: "#E2E8F0"))
                                .frame(height: 8)
                                .cornerRadius(4)

                            Rectangle()
                                .fill(Color(hex: "#48BB78"))
                                .frame(width: geometry.size.width * 0.45, height: 8)
                                .cornerRadius(4)
                        }
                    }
                    .frame(height: 8)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Chapters List
                VStack(spacing: 12) {
                    ForEach(Array(chapters.enumerated()), id: \.offset) { index, chapter in
                        HStack(spacing: 12) {
                            // Chapter Number
                            ZStack {
                                Circle()
                                    .fill(chapter.2 ? Color(hex: "#48BB78") : Color(hex: "#E2E8F0"))
                                    .frame(width: 40, height: 40)

                                if chapter.2 {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.white)
                                } else {
                                    Text("\(index + 1)")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(Color(hex: "#718096"))
                                }
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(chapter.0)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text(chapter.1)
                                    .font(.system(size: 13))
                                    .foregroundColor(chapter.1 == "Completed" ? Color(hex: "#48BB78") : chapter.1 == "In Progress" ? Color(hex: "#F6AD55") : Color(hex: "#718096"))
                            }

                            Spacer()

                            if chapter.1 != "Locked" {
                                NavigationLink(destination: QuizView()) {
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Color(hex: "#3366CC"))
                                }
                            } else {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Course")
    }
}

struct QuizView: View {
    @State private var selectedAnswer = 0
    @State private var showResult = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Quiz Progress
                VStack(alignment: .leading, spacing: 12) {
                    Text("Question 3 of 10")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color(hex: "#E2E8F0"))
                                .frame(height: 6)
                                .cornerRadius(3)

                            Rectangle()
                                .fill(Color(hex: "#3366CC"))
                                .frame(width: geometry.size.width * 0.3, height: 6)
                                .cornerRadius(3)
                        }
                    }
                    .frame(height: 6)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Question Card
                VStack(alignment: .leading, spacing: 16) {
                    Text("What is diversification in investment?")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    VStack(spacing: 12) {
                        QuizOption(text: "Investing all money in one stock", index: 0, selectedIndex: $selectedAnswer)
                        QuizOption(text: "Spreading investments across different assets", index: 1, selectedIndex: $selectedAnswer)
                        QuizOption(text: "Only investing in bonds", index: 2, selectedIndex: $selectedAnswer)
                        QuizOption(text: "Keeping all money in savings account", index: 3, selectedIndex: $selectedAnswer)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Submit Button
                Button(action: { showResult = true }) {
                    Text("Submit Answer")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedAnswer > 0 ? Color(hex: "#3366CC") : Color(hex: "#718096"))
                        .cornerRadius(25)
                }
                .disabled(selectedAnswer == 0)

                if showResult {
                    // Result Card
                    VStack(spacing: 12) {
                        Image(systemName: selectedAnswer == 1 ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(selectedAnswer == 1 ? Color(hex: "#48BB78") : Color(hex: "#F56565"))

                        Text(selectedAnswer == 1 ? "Correct!" : "Incorrect")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        Text(selectedAnswer == 1 ? "Diversification helps reduce risk by spreading investments." : "The correct answer is: Spreading investments across different assets.")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Quiz")
    }
}

struct QuizOption: View {
    let text: String
    let index: Int
    @Binding var selectedIndex: Int

    var body: some View {
        Button(action: { selectedIndex = index }) {
            HStack {
                Text(text)
                    .font(.system(size: 15))
                    .foregroundColor(Color(hex: "#2D3748"))
                    .multilineTextAlignment(.leading)

                Spacer()

                ZStack {
                    Circle()
                        .fill(selectedIndex == index ? Color(hex: "#3366CC") : Color.white)
                        .frame(width: 24, height: 24)

                    Circle()
                        .strokeBorder(selectedIndex == index ? Color(hex: "#3366CC") : Color(hex: "#E2E8F0"), lineWidth: 2)
                        .frame(width: 24, height: 24)

                    if selectedIndex == index {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 12, height: 12)
                    }
                }
            }
            .padding()
            .background(Color(hex: "#F7FAFC"))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(selectedIndex == index ? Color(hex: "#3366CC") : Color.clear, lineWidth: 2)
            )
        }
    }
}

struct MarketOverviewView: View {
    let indices = [
        ("DFM General Index", "3,127.45", "+2.3%", true),
        ("ADSM", "9,845.12", "-0.8%", false),
        ("NASDAQ", "15,234.67", "+1.2%", true),
        ("S&P 500", "4,567.89", "+0.5%", true)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Market Indices
                VStack(spacing: 12) {
                    ForEach(Array(indices.enumerated()), id: \.offset) { index, item in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.0)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text("Index")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            VStack(alignment: .trailing, spacing: 4) {
                                Text(item.1)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text(item.2)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(item.3 ? Color(hex: "#48BB78") : Color(hex: "#F56565"))
                            }

                            Image(systemName: item.3 ? "arrow.up.right" : "arrow.down.right")
                                .font(.system(size: 12))
                                .foregroundColor(item.3 ? Color(hex: "#48BB78") : Color(hex: "#F56565"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }

                // Market Categories
                VStack(alignment: .leading, spacing: 12) {
                    Text("EXPLORE MARKETS")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(hex: "#718096"))

                    NavigationLink(destination: MarketDetailView()) {
                        HStack {
                            Image(systemName: "chart.bar.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color(hex: "#3366CC"))
                                .frame(width: 50, height: 50)
                                .background(Color(hex: "#E8F0F8"))
                                .cornerRadius(10)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Stocks")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text("Browse 500+ local & global stocks")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }

                    NavigationLink(destination: MarketDetailView()) {
                        HStack {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.system(size: 24))
                                .foregroundColor(Color(hex: "#3366CC"))
                                .frame(width: 50, height: 50)
                                .background(Color(hex: "#E8F0F8"))
                                .cornerRadius(10)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("ETFs")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text("Diversify with exchange-traded funds")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }

                    NavigationLink(destination: MarketDetailView()) {
                        HStack {
                            Image(systemName: "building.columns.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color(hex: "#3366CC"))
                                .frame(width: 50, height: 50)
                                .background(Color(hex: "#E8F0F8"))
                                .cornerRadius(10)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Mutual Funds")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text("Professionally managed portfolios")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Markets")
    }
}

struct MarketDetailView: View {
    let stocks = [
        ("AAPL", "Apple Inc.", "182.45", "+2.1%", true),
        ("GOOGL", "Alphabet Inc.", "142.67", "+1.5%", true),
        ("EMAAR", "Emaar Properties", "5.89", "-0.3%", false),
        ("ADNOC", "ADNOC Distribution", "3.12", "+0.8%", true),
        ("FAB", "First Abu Dhabi Bank", "24.50", "+1.2%", true)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Search & Filter Bar
                HStack(spacing: 12) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(Color(hex: "#718096"))
                        Text("Search stocks...")
                            .font(.system(size: 15))
                            .foregroundColor(Color(hex: "#718096"))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white)
                    .cornerRadius(12)

                    Button(action: {}) {
                        Image(systemName: "line.3.horizontal.decrease")
                            .foregroundColor(Color(hex: "#3366CC"))
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                    }
                }

                // Stocks List
                VStack(spacing: 12) {
                    ForEach(Array(stocks.enumerated()), id: \.offset) { index, stock in
                        NavigationLink(destination: AssetDetailView()) {
                            HStack(spacing: 12) {
                                // Stock Icon
                                Circle()
                                    .fill(Color(hex: "#E8F0F8"))
                                    .frame(width: 50, height: 50)
                                    .overlay(
                                        Text(String(stock.0.prefix(2)))
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(Color(hex: "#3366CC"))
                                    )

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(stock.0)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(Color(hex: "#2D3748"))

                                    Text(stock.1)
                                        .font(.system(size: 13))
                                        .foregroundColor(Color(hex: "#718096"))
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("\(stock.2) AED")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(Color(hex: "#2D3748"))

                                    HStack(spacing: 4) {
                                        Image(systemName: stock.4 ? "arrow.up" : "arrow.down")
                                            .font(.system(size: 10))
                                        Text(stock.3)
                                            .font(.system(size: 13, weight: .medium))
                                    }
                                    .foregroundColor(stock.4 ? Color(hex: "#48BB78") : Color(hex: "#F56565"))
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Stocks")
    }
}

struct AssetDetailView: View {
    @State private var selectedPeriod = "1D"
    let periods = ["1D", "1W", "1M", "3M", "1Y", "ALL"]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Price Card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("AAPL")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        Spacer()

                        Button(action: {}) {
                            Image(systemName: "star")
                                .foregroundColor(Color(hex: "#F6AD55"))
                        }
                    }

                    Text("Apple Inc.")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))

                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("182.45")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        Text("AED")
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: "#718096"))

                        Spacer()

                        VStack(alignment: .trailing) {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.up")
                                Text("+3.85")
                            }
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#48BB78"))

                            Text("+2.15%")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#48BB78"))
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Chart Placeholder
                VStack(spacing: 12) {
                    // Period Selector
                    HStack(spacing: 8) {
                        ForEach(periods, id: \.self) { period in
                            Button(action: { selectedPeriod = period }) {
                                Text(period)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(selectedPeriod == period ? Color.white : Color(hex: "#718096"))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedPeriod == period ? Color(hex: "#3366CC") : Color(hex: "#F7FAFC"))
                                    .cornerRadius(20)
                            }
                        }
                    }

                    // Chart Area
                    ZStack {
                        Rectangle()
                            .fill(Color(hex: "#F7FAFC"))
                            .frame(height: 200)
                            .cornerRadius(12)

                        VStack {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.system(size: 50))
                                .foregroundColor(Color(hex: "#3366CC").opacity(0.3))

                            Text("Chart View")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Stats Grid
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        StatCard(title: "High", value: "184.20")
                        StatCard(title: "Low", value: "179.85")
                    }

                    HStack(spacing: 12) {
                        StatCard(title: "Volume", value: "45.2M")
                        StatCard(title: "Avg Vol", value: "52.8M")
                    }

                    HStack(spacing: 12) {
                        StatCard(title: "P/E Ratio", value: "28.5")
                        StatCard(title: "Mkt Cap", value: "2.8T")
                    }
                }

                // Action Buttons
                HStack(spacing: 12) {
                    NavigationLink(destination: OrderFormView()) {
                        Text("BUY")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(hex: "#48BB78"))
                            .cornerRadius(25)
                    }

                    NavigationLink(destination: OrderFormView()) {
                        Text("SELL")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(hex: "#F56565"))
                            .cornerRadius(25)
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("AAPL")
    }
}

struct StatCard: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "#718096"))

            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "#2D3748"))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

struct OrderFormView: View {
    @State private var orderType = "Market"
    @State private var quantity = ""
    @State private var limitPrice = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Stock Info
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("AAPL")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        Text("Apple Inc.")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("182.45 AED")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        Text("+2.15%")
                            .font(.system(size: 13))
                            .foregroundColor(Color(hex: "#48BB78"))
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Order Type
                VStack(alignment: .leading, spacing: 12) {
                    Text("Order Type")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    HStack(spacing: 12) {
                        Button(action: { orderType = "Market" }) {
                            Text("Market")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(orderType == "Market" ? Color.white : Color(hex: "#718096"))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(orderType == "Market" ? Color(hex: "#3366CC") : Color(hex: "#F7FAFC"))
                                .cornerRadius(12)
                        }

                        Button(action: { orderType = "Limit" }) {
                            Text("Limit")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(orderType == "Limit" ? Color.white : Color(hex: "#718096"))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(orderType == "Limit" ? Color(hex: "#3366CC") : Color(hex: "#F7FAFC"))
                                .cornerRadius(12)
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Quantity
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quantity")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    TextField("Enter quantity", text: $quantity)
                        .keyboardType(.numberPad)
                        .padding()
                        .background(Color(hex: "#F7FAFC"))
                        .cornerRadius(12)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Limit Price (if limit order)
                if orderType == "Limit" {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Limit Price (AED)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        TextField("Enter price", text: $limitPrice)
                            .keyboardType(.decimalPad)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                }

                // Total Estimate
                VStack(alignment: .leading, spacing: 12) {
                    Text("Estimated Total")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    HStack {
                        Text("Total")
                        Spacer()
                        Text("0.00 AED")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))
                    }

                    Divider()

                    HStack {
                        Text("Commission")
                        Spacer()
                        Text("0.25%")
                            .foregroundColor(Color(hex: "#718096"))
                    }
                    .font(.system(size: 13))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Place Order Button
                Button(action: {}) {
                    Text("PLACE ORDER")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#48BB78"))
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Buy Order")
    }
}

struct CashManagementView: View {
    let accounts = [
        ("Savings Account", "25,450.00 AED", "+2.5%"),
        ("Current Account", "12,890.50 AED", "+0.8%"),
        ("Investment Account", "48,230.75 AED", "+5.2%")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Total Balance Card
                VStack(alignment: .leading, spacing: 12) {
                    Text("TOTAL CASH BALANCE")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "#718096"))

                    Text("86,571.25 AED")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    HStack {
                        Image(systemName: "arrow.up")
                        Text("+2.8% this month")
                            .font(.system(size: 14))
                    }
                    .foregroundColor(Color(hex: "#48BB78"))
                }
                .padding()
                .background(LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "#3366CC"), Color(hex: "#5A8FCC")]),
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .foregroundColor(.white)
                .cornerRadius(16)

                // Accounts List
                VStack(spacing: 12) {
                    ForEach(Array(accounts.enumerated()), id: \.offset) { index, account in
                        NavigationLink(destination: InvestmentAccountsView()) {
                            HStack {
                                Circle()
                                    .fill(Color(hex: "#E8F0F8"))
                                    .frame(width: 50, height: 50)
                                    .overlay(
                                        Image(systemName: "banknote.fill")
                                            .foregroundColor(Color(hex: "#3366CC"))
                                    )

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(account.0)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(Color(hex: "#2D3748"))

                                    Text(account.1)
                                        .font(.system(size: 14))
                                        .foregroundColor(Color(hex: "#718096"))
                                }

                                Spacer()

                                VStack(alignment: .trailing) {
                                    Text(account.2)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(Color(hex: "#48BB78"))

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Color(hex: "#718096"))
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                    }
                }

                // Quick Actions
                VStack(alignment: .leading, spacing: 12) {
                    Text("QUICK ACTIONS")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(hex: "#718096"))

                    HStack(spacing: 12) {
                        Button(action: {}) {
                            VStack {
                                Image(systemName: "arrow.up.arrow.down")
                                    .font(.system(size: 24))
                                Text("Transfer")
                                    .font(.system(size: 12))
                            }
                            .foregroundColor(Color(hex: "#3366CC"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }

                        Button(action: {}) {
                            VStack {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.system(size: 24))
                                Text("Invest")
                                    .font(.system(size: 12))
                            }
                            .foregroundColor(Color(hex: "#3366CC"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }

                        Button(action: {}) {
                            VStack {
                                Image(systemName: "doc.text")
                                    .font(.system(size: 24))
                                Text("Statement")
                                    .font(.system(size: 12))
                            }
                            .foregroundColor(Color(hex: "#3366CC"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Cash Management")
    }
}

struct InvestmentAccountsView: View {
    let transactions = [
        ("Dividend Payment", "+125.50 AED", "2 days ago", true),
        ("Stock Purchase", "-2,450.00 AED", "5 days ago", false),
        ("Interest Credit", "+89.30 AED", "1 week ago", true),
        ("ETF Purchase", "-1,200.00 AED", "2 weeks ago", false)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Account Summary
                VStack(alignment: .leading, spacing: 12) {
                    Text("Investment Account")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Available Balance")
                                .font(.system(size: 13))
                                .foregroundColor(Color(hex: "#718096"))

                            Text("48,230.75 AED")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text("This Month")
                                .font(.system(size: 13))
                                .foregroundColor(Color(hex: "#718096"))

                            HStack {
                                Image(systemName: "arrow.up")
                                Text("+5.2%")
                            }
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#48BB78"))
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Transfer Button
                NavigationLink(destination: InvestmentTransferView()) {
                    Text("Transfer Funds")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }

                // Recent Transactions
                VStack(alignment: .leading, spacing: 12) {
                    Text("RECENT TRANSACTIONS")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(hex: "#718096"))

                    ForEach(Array(transactions.enumerated()), id: \.offset) { index, transaction in
                        HStack {
                            Circle()
                                .fill(transaction.3 ? Color(hex: "#48BB78").opacity(0.2) : Color(hex: "#F56565").opacity(0.2))
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Image(systemName: transaction.3 ? "arrow.down.left" : "arrow.up.right")
                                        .foregroundColor(transaction.3 ? Color(hex: "#48BB78") : Color(hex: "#F56565"))
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text(transaction.0)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text(transaction.2)
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Text(transaction.1)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(transaction.3 ? Color(hex: "#48BB78") : Color(hex: "#F56565"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Account Details")
    }
}

struct InvestmentTransferView: View {
    @State private var fromAccount = "Investment Account"
    @State private var toAccount = "Savings Account"
    @State private var amount = ""

    let accounts = ["Investment Account", "Savings Account", "Current Account"]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // From Account
                VStack(alignment: .leading, spacing: 12) {
                    Text("From Account")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Menu {
                        ForEach(accounts, id: \.self) { account in
                            Button(account) { fromAccount = account }
                        }
                    } label: {
                        HStack {
                            Text(fromAccount)
                                .foregroundColor(Color(hex: "#2D3748"))
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }

                    HStack {
                        Text("Available")
                        Spacer()
                        Text("48,230.75 AED")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "#718096"))
                }

                Image(systemName: "arrow.down")
                    .font(.system(size: 24))
                    .foregroundColor(Color(hex: "#3366CC"))

                // To Account
                VStack(alignment: .leading, spacing: 12) {
                    Text("To Account")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Menu {
                        ForEach(accounts, id: \.self) { account in
                            Button(account) { toAccount = account }
                        }
                    } label: {
                        HStack {
                            Text(toAccount)
                                .foregroundColor(Color(hex: "#2D3748"))
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }

                // Amount
                VStack(alignment: .leading, spacing: 12) {
                    Text("Amount (AED)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    TextField("0.00", text: $amount)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 24, weight: .bold))
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                }

                Spacer()

                NavigationLink(destination: TransferConfirmationView()) {
                    Text("Continue")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Transfer Funds")
    }
}

struct TransferConfirmationView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                Spacer()

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Color(hex: "#48BB78"))

                VStack(spacing: 8) {
                    Text("Transfer Successful")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Text("Your funds have been transferred")
                        .font(.system(size: 15))
                        .foregroundColor(Color(hex: "#718096"))
                }

                // Transfer Details
                VStack(spacing: 16) {
                    DetailRow(label: "From", value: "Investment Account")
                    Divider()
                    DetailRow(label: "To", value: "Savings Account")
                    Divider()
                    DetailRow(label: "Amount", value: "5,000.00 AED")
                    Divider()
                    DetailRow(label: "Date", value: "Today, 3:45 PM")
                    Divider()
                    DetailRow(label: "Reference", value: "TXN20250112001")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                Button(action: {}) {
                    Text("Download Receipt")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#3366CC"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(25)
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                        )
                }

                Spacer()
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Confirmation")
    }
}

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "#718096"))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#2D3748"))
        }
    }
}

struct WealthAccountOpeningView: View {
    let benefits = [
        ("Low Fees", "Competitive rates from 0.25%", "dollarsign.circle.fill"),
        ("Expert Advice", "Professional wealth management", "person.3.fill"),
        ("Global Markets", "Access 500+ international stocks", "globe"),
        ("Secure", "Bank-grade security & insurance", "lock.shield.fill")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                // Hero Section
                VStack(spacing: 16) {
                    Image(systemName: "chart.line.uptrend.xyaxis.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(Color(hex: "#3366CC"))

                    Text("Start Your Wealth Journey")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))
                        .multilineTextAlignment(.center)

                    Text("Open an investment account in minutes and access global markets")
                        .font(.system(size: 15))
                        .foregroundColor(Color(hex: "#718096"))
                        .multilineTextAlignment(.center)
                }

                // Benefits
                VStack(spacing: 16) {
                    ForEach(Array(benefits.enumerated()), id: \.offset) { index, benefit in
                        HStack(spacing: 16) {
                            Image(systemName: benefit.2)
                                .font(.system(size: 28))
                                .foregroundColor(Color(hex: "#3366CC"))
                                .frame(width: 50, height: 50)
                                .background(Color(hex: "#E8F0F8"))
                                .cornerRadius(25)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(benefit.0)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text(benefit.1)
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }

                NavigationLink(destination: AccountTypeSelectionView()) {
                    Text("GET STARTED")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Open Account")
    }
}

struct AccountTypeSelectionView: View {
    let accountTypes = [
        ("Individual Account", "Perfect for personal investing", "person.fill", "No minimum balance required"),
        ("Joint Account", "Invest together with a partner", "person.2.fill", "Shared access and management"),
        ("Corporate Account", "For business investments", "building.2.fill", "Advanced trading features")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Choose your account type")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(hex: "#2D3748"))

                ForEach(Array(accountTypes.enumerated()), id: \.offset) { index, type in
                    NavigationLink(destination: KYCFormView()) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: type.2)
                                    .font(.system(size: 28))
                                    .foregroundColor(Color(hex: "#3366CC"))

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Text(type.0)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))

                            Text(type.1)
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))

                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Color(hex: "#48BB78"))
                                Text(type.3)
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(hex: "#E2E8F0"), lineWidth: 2)
                        )
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Account Type")
    }
}

struct KYCFormView: View {
    @State private var fullName = ""
    @State private var emiratesID = ""
    @State private var mobile = ""
    @State private var email = ""
    @State private var nationality = "United Arab Emirates"

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Complete your profile")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(hex: "#2D3748"))

                VStack(alignment: .leading, spacing: 8) {
                    Text("Full Name")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    TextField("Enter your full name", text: $fullName)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Emirates ID")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    TextField("784-XXXX-XXXXXXX-X", text: $emiratesID)
                        .keyboardType(.numberPad)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Mobile Number")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    TextField("+971 XX XXX XXXX", text: $mobile)
                        .keyboardType(.phonePad)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Email Address")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    TextField("your.email@example.com", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Nationality")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Menu {
                        Button("United Arab Emirates") { nationality = "United Arab Emirates" }
                        Button("Saudi Arabia") { nationality = "Saudi Arabia" }
                        Button("Other") { nationality = "Other" }
                    } label: {
                        HStack {
                            Text(nationality)
                                .foregroundColor(Color(hex: "#2D3748"))
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }

                NavigationLink(destination: DocumentUploadView()) {
                    Text("Continue")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Your Details")
    }
}

struct DocumentUploadView: View {
    let documents = [
        ("Emirates ID Front", "Required", false),
        ("Emirates ID Back", "Required", false),
        ("Proof of Address", "Optional", false),
        ("Salary Certificate", "Optional", false)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Upload documents")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(hex: "#2D3748"))

                Text("Please upload clear photos of your documents")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#718096"))
                    .multilineTextAlignment(.center)

                VStack(spacing: 12) {
                    ForEach(Array(documents.enumerated()), id: \.offset) { index, doc in
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(doc.0)
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(Color(hex: "#2D3748"))

                                    Text(doc.1)
                                        .font(.system(size: 13))
                                        .foregroundColor(doc.1 == "Required" ? Color(hex: "#F56565") : Color(hex: "#718096"))
                                }

                                Spacer()

                                if doc.2 {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(Color(hex: "#48BB78"))
                                } else {
                                    Button(action: {}) {
                                        Text("Upload")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(Color(hex: "#3366CC"))
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(Color(hex: "#E8F0F8"))
                                            .cornerRadius(20)
                                    }
                                }
                            }

                            if !doc.2 {
                                HStack(spacing: 8) {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 14))
                                    Text("Take a photo or select from library")
                                        .font(.system(size: 13))
                                }
                                .foregroundColor(Color(hex: "#718096"))
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }

                Button(action: {}) {
                    Text("SUBMIT APPLICATION")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Documents")
    }
}

struct StockDetailView: View {
    let symbol: String
    @State private var selectedPeriod = "1D"

    let periods = ["1D", "1W", "1M", "3M", "1Y", "ALL"]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Stock Header Card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(symbol)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(Color(hex: "#2D3748"))
                            Text("NASDAQ")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        Spacer()
                        Button(action: {}) {
                            Image(systemName: "star.fill")
                                .foregroundColor(Color(hex: "#F6AD55"))
                                .font(.system(size: 24))
                        }
                    }

                    // Price Info
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("$185.42")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up")
                            Text("+2.3%")
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color(hex: "#48BB78"))
                    }

                    Text("Today +$4.18")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#48BB78"))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Chart Placeholder
                VStack(spacing: 12) {
                    // Period Selector
                    HStack(spacing: 8) {
                        ForEach(periods, id: \.self) { period in
                            Button(action: { selectedPeriod = period }) {
                                Text(period)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(selectedPeriod == period ? .white : Color(hex: "#3366CC"))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedPeriod == period ? Color(hex: "#3366CC") : Color.white)
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color(hex: "#3366CC"), lineWidth: selectedPeriod == period ? 0 : 1)
                                    )
                            }
                        }
                    }

                    // Chart Visual
                    ZStack {
                        Rectangle()
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [Color(hex: "#3366CC").opacity(0.2), Color(hex: "#3366CC").opacity(0.05)]),
                                startPoint: .top, endPoint: .bottom
                            ))
                            .frame(height: 200)
                            .cornerRadius(12)

                        VStack {
                            Spacer()
                            HStack(spacing: 4) {
                                ForEach(0..<30) { index in
                                    Rectangle()
                                        .fill(Color(hex: "#3366CC"))
                                        .frame(width: 3, height: CGFloat.random(in: 40...180))
                                }
                            }
                        }
                        .frame(height: 200)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Stats Grid
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        StatCard(title: "Market Cap", value: "$2.89T")
                        StatCard(title: "Volume", value: "52.4M")
                    }
                    HStack(spacing: 12) {
                        StatCard(title: "P/E Ratio", value: "28.5")
                        StatCard(title: "Dividend", value: "0.58%")
                    }
                    HStack(spacing: 12) {
                        StatCard(title: "52W High", value: "$198.23")
                        StatCard(title: "52W Low", value: "$124.17")
                    }
                }

                // Action Buttons
                HStack(spacing: 12) {
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "cart.fill")
                            Text("Buy")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#48BB78"))
                        .cornerRadius(25)
                    }

                    Button(action: {}) {
                        HStack {
                            Image(systemName: "minus.circle.fill")
                            Text("Sell")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#F56565"))
                        .cornerRadius(25)
                    }
                }

                // Alert Button
                NavigationLink(destination: AlertsSetupView()) {
                    HStack {
                        Image(systemName: "bell.fill")
                        Text("Set Price Alert")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#3366CC"))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(25)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                    )
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle(symbol)
    }
}

struct AlertsSetupView: View {
    @State private var alertType = "Above"
    @State private var targetPrice = "190.00"
    @State private var notifyVia = "Push Notification"

    let activeAlerts = [
        ("AAPL", "Above $190", true),
        ("GOOGL", "Below $140", false),
        ("TSLA", "Above $250", true)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Alert Setup Card
                VStack(alignment: .leading, spacing: 16) {
                    Text("Create Price Alert")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    // Alert Type
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Alert When Price Is")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        HStack(spacing: 12) {
                            ForEach(["Above", "Below"], id: \.self) { type in
                                Button(action: { alertType = type }) {
                                    Text(type)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(alertType == type ? .white : Color(hex: "#3366CC"))
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(alertType == type ? Color(hex: "#3366CC") : Color.white)
                                        .cornerRadius(12)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color(hex: "#3366CC"), lineWidth: alertType == type ? 0 : 2)
                                        )
                                }
                            }
                        }
                    }

                    // Target Price
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Target Price")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        HStack {
                            Text("$")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color(hex: "#2D3748"))
                            TextField("190.00", text: $targetPrice)
                                .font(.system(size: 20, weight: .semibold))
                                .keyboardType(.decimalPad)
                        }
                        .padding()
                        .background(Color(hex: "#F7FAFC"))
                        .cornerRadius(12)
                    }

                    // Notification Method
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notify Me Via")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        Menu {
                            Button("Push Notification") { notifyVia = "Push Notification" }
                            Button("Email") { notifyVia = "Email" }
                            Button("SMS") { notifyVia = "SMS" }
                            Button("All Methods") { notifyVia = "All Methods" }
                        } label: {
                            HStack {
                                Text(notifyVia)
                                    .font(.system(size: 16))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                        }
                    }

                    // Create Button
                    NavigationLink(destination: AlertConfirmationView()) {
                        Text("Create Alert")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(hex: "#3366CC"))
                            .cornerRadius(25)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Active Alerts Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Active Alerts")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    ForEach(Array(activeAlerts.enumerated()), id: \.offset) { index, alert in
                        HStack(spacing: 12) {
                            Circle()
                                .fill(alert.2 ? Color(hex: "#48BB78") : Color(hex: "#718096"))
                                .frame(width: 12, height: 12)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(alert.0)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text(alert.1)
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Toggle("", isOn: .constant(alert.2))
                                .labelsHidden()
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Price Alerts")
    }
}

struct AlertConfirmationView: View {
    var body: some View {
        Text("Alert Created Successfully")
            .navigationTitle("Confirmation")
    }
}

struct MarketsGridView: View {
    var body: some View {
        NavigationLink(destination: CategoryStocksView()) {
            Text("Browse All Markets")
        }
        .navigationTitle("Markets")
    }
}

struct CategoryStocksView: View {
    var body: some View {
        NavigationLink(destination: StockAnalysisView()) {
            Text("Stocks in Category")
        }
        .navigationTitle("Category")
    }
}

struct StockAnalysisView: View {
    var body: some View {
        NavigationLink(destination: ResearchReportsView()) {
            Text("Stock Analysis & Charts")
        }
        .navigationTitle("Analysis")
    }
}

struct ResearchReportsView: View {
    var body: some View {
        Text("Analyst Research Reports")
            .navigationTitle("Research")
    }
}

// MARK: - TRANSFER/PAY TAB (Complete Implementation)
struct TransferPayView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header with cityscape background
                    ZStack(alignment: .topLeading) {
                        Color(hex: "#E8F0F8")
                            .frame(height: 200)

                        VStack(alignment: .leading) {
                            HStack {
                                Button(action: {}) {
                                    Circle()
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(width: 40, height: 40)
                                        .overlay(Image(systemName: "person.fill").foregroundColor(.gray))
                                }
                                .accessibilityIdentifier("transferProfileButton")

                                Spacer()

                                Button(action: {}) {
                                    Image(systemName: "magnifyingglass")
                                        .foregroundColor(Color(hex: "#718096"))
                                }
                                .accessibilityIdentifier("transferSearchButton")
                            }
                            .padding()
                        }
                    }

                    // Recent Beneficiaries
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Recent beneficiaries")
                                .font(.system(size: 16, weight: .semibold))
                            Spacer()
                            Button(action: {}) {
                                Text("VIEW ALL")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(hex: "#3366CC"))
                            }
                            .accessibilityIdentifier("viewAllBeneficiariesButton")
                        }
                        .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                BeneficiaryAvatar(initials: "AN", name: "Alhindz New", identifier: "transferBeneficiaryAN")
                                BeneficiaryAvatar(initials: "MM", name: "Muhammed\nMusaibhh", identifier: "transferBeneficiaryMM")
                                BeneficiaryAvatar(initials: "RE", name: "Rinas E P", identifier: "transferBeneficiaryRE")
                                BeneficiaryAvatar(initials: "ID", name: "Innovation\nDirect Em", identifier: "transferBeneficiaryID")
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Aani Card
                    NavigationLink(destination: AaniLearnMoreView()) {
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Stay tuned for Aani")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text("Quick and easy money transfer using your mobile number")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            Spacer()
                            Image(systemName: "app.badge.fill")
                                .font(.system(size: 40))
                                .foregroundColor(Color(hex: "#F6AD55"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 4)
                    }
                    .accessibilityIdentifier("transferAaniCard")
                    .padding(.horizontal)

                    // TRANSFERS Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("TRANSFERS")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))
                            .padding(.horizontal)

                        NavigationLink(destination: UAEBanksListView()) {
                            TransferOption(
                                icon: "building.columns",
                                title: "Local Transfer",
                                subtitle: "Send money to local UAE bank accounts including Digital Bank and Emirates Islamic",
                                identifier: "transferLocalButton"
                            )
                        }

                        NavigationLink(destination: CountrySelectionView()) {
                            TransferOption(
                                icon: "globe",
                                title: "International Transfer",
                                subtitle: "Send money internationally to bank accounts including DirectRemit and Western Union",
                                identifier: "transferInternationalButton"
                            )
                        }

                        NavigationLink(destination: MobileTransferView()) {
                            TransferOption(
                                icon: "iphone",
                                title: "Mobile Number",
                                subtitle: "Send money using mobile number",
                                identifier: "transferMobileButton"
                            )
                        }
                    }

                    // PAYMENTS Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("PAYMENTS")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))
                            .padding(.horizontal)

                        NavigationLink(destination: BillerCategoriesView()) {
                            TransferOption(
                                icon: "doc.text",
                                title: "Pay bills",
                                subtitle: "",
                                identifier: "payBillsButton"
                            )
                        }
                    }

                    Spacer().frame(height: 20)
                }
            }
            .background(Color(hex: "#F7FAFC"))
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct BeneficiaryAvatar: View {
    let initials: String
    let name: String
    let identifier: String

    var body: some View {
        NavigationLink(destination: BeneficiaryDetailView(name: name)) {
            VStack(spacing: 8) {
                Circle()
                    .fill(Color(hex: "#E8F0F8"))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Text(initials)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#3366CC"))
                    )
                Text(name)
                    .font(.system(size: 11))
                    .foregroundColor(Color(hex: "#2D3748"))
                    .multilineTextAlignment(.center)
                    .frame(width: 80)
            }
        }
        .accessibilityIdentifier(identifier)
    }
}

struct TransferOption: View {
    let icon: String
    let title: String
    let subtitle: String
    let identifier: String

    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color(hex: "#E8F0F8"))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: icon)
                        .foregroundColor(Color(hex: "#3366CC"))
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#2D3748"))
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "#718096"))
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(Color(hex: "#718096"))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .padding(.horizontal)
        .accessibilityIdentifier(identifier)
    }
}

// MARK: - Transfer/Pay Level 2-5 Views
struct BeneficiaryDetailView: View {
    let name: String

    let recentTransactions = [
        ("15 Oct 2024", "AED 1,200"),
        ("08 Oct 2024", "AED 850"),
        ("02 Oct 2024", "AED 2,500")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Beneficiary Card
                VStack(spacing: 16) {
                    // Avatar
                    Circle()
                        .fill(Color(hex: "#3366CC"))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Text(name.prefix(1))
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.white)
                        )

                    VStack(spacing: 4) {
                        Text(name)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        Text("Saved Beneficiary")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                    }

                    // Account Details
                    VStack(spacing: 12) {
                        HStack {
                            Text("Bank")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))
                            Spacer()
                            Text("Digital Bank")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }

                        Divider()

                        HStack {
                            Text("Account Number")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))
                            Spacer()
                            Text("1234567890")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }

                        Divider()

                        HStack {
                            Text("IBAN")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))
                            Spacer()
                            Text("AE070331234567890123456")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }
                    }
                    .padding()
                    .background(Color(hex: "#F7FAFC"))
                    .cornerRadius(12)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                .padding(.horizontal)
                .padding(.top, 20)

                // Recent Transactions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Transactions")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))
                        .padding(.horizontal)

                    VStack(spacing: 0) {
                        ForEach(Array(recentTransactions.enumerated()), id: \.offset) { index, transaction in
                            HStack {
                                Image(systemName: "arrow.up.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(Color(hex: "#3366CC"))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Transfer to \(name)")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(Color(hex: "#2D3748"))
                                    Text(transaction.0)
                                        .font(.system(size: 13))
                                        .foregroundColor(Color(hex: "#718096"))
                                }

                                Spacer()

                                Text(transaction.1)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                            }
                            .padding()
                            .background(Color.white)

                            if index < recentTransactions.count - 1 {
                                Divider().padding(.leading, 56)
                            }
                        }
                    }
                    .background(Color.white)
                    .cornerRadius(12)
                    .padding(.horizontal)
                }

                // Send Money Button
                NavigationLink(destination: LocalTransferAmountView(beneficiaryName: name, accountNumber: "1234567890")) {
                    Text("Send Money")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
                .padding(.horizontal)
                .padding(.top, 8)

                Spacer()
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Beneficiary")
    }
}

struct TransferAmountView: View {
    let name: String
    @State private var amount = ""

    var body: some View {
        VStack(spacing: 20) {
            TextField("Enter amount", text: $amount)
                .keyboardType(.decimalPad)
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .accessibilityIdentifier("transferAmountField")

            NavigationLink(destination: TransferReviewView(name: name, amount: amount)) {
                Text("Continue")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "#3366CC"))
                    .cornerRadius(25)
            }
            .accessibilityIdentifier("continueTransferButton")
        }
        .padding()
        .navigationTitle("Enter Amount")
    }
}

struct TransferReviewView: View {
    let name: String
    let amount: String

    var body: some View {
        VStack(spacing: 20) {
            Text("Review Transfer")
                .font(.system(size: 24, weight: .bold))

            VStack(spacing: 12) {
                HStack {
                    Text("To:")
                    Spacer()
                    Text(name)
                }
                Divider()
                HStack {
                    Text("Amount:")
                    Spacer()
                    Text("\(amount) AED")
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)

            NavigationLink(destination: TransferReceiptView(name: name, amount: amount)) {
                Text("Confirm Transfer")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "#3366CC"))
                    .cornerRadius(25)
            }
            .accessibilityIdentifier("confirmTransferButton")
        }
        .padding()
        .navigationTitle("Review")
    }
}

struct TransferReceiptView: View {
    let name: String
    let amount: String

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(Color(hex: "#48BB78"))

            Text("Transfer Successful")
                .font(.system(size: 24, weight: .bold))

            Text("Transferred \(amount) AED to \(name)")
                .foregroundColor(.gray)

            Button(action: {}) {
                Text("Download Receipt")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "#3366CC"))
                    .cornerRadius(25)
            }
            .accessibilityIdentifier("downloadReceiptButton")
        }
        .padding()
        .navigationTitle("Receipt")
    }
}

struct UAEBanksListView: View {
    @State private var searchText = ""

    let uaeBanks = [
        ("Digital Bank", "EBILAEAD", "digital-bank"),
        ("Emirates Islamic", "MEBLAEAD", "emirates-islamic"),
        ("Abu Dhabi Commercial Bank", "ADCBAEAD", "adcb"),
        ("First Abu Dhabi Bank", "NBADAEAD", "fab"),
        ("Dubai Islamic Bank", "DUIBAEAD", "dib"),
        ("Mashreq Bank", "BOMLAEAD", "mashreq"),
        ("Commercial Bank of Dubai", "CBDUAEAD", "cbd"),
        ("Sharjah Islamic Bank", "SIBOAEAD", "sib")
    ]

    var filteredBanks: [(String, String, String)] {
        if searchText.isEmpty {
            return uaeBanks
        }
        return uaeBanks.filter { $0.0.lowercased().contains(searchText.lowercased()) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color(hex: "#718096"))
                    TextField("Search banks...", text: $searchText)
                        .font(.system(size: 16))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // UAE Banks List
                ForEach(Array(filteredBanks.enumerated()), id: \.offset) { index, bank in
                    NavigationLink(destination: BeneficiaryManagementView(bankName: bank.0)) {
                        HStack(spacing: 16) {
                            // Bank Icon
                            Circle()
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [Color(hex: "#3366CC"), Color(hex: "#5A8FCC")]),
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Text(String(bank.0.prefix(2)))
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.white)
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text(bank.0)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text("SWIFT: \(bank.1)")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Select Bank")
    }
}

struct BeneficiaryManagementView: View {
    let bankName: String
    @State private var searchText = ""

    let savedBeneficiaries = [
        ("Ahmad Ali", "AE07 0331 2345 6789 0123 456"),
        ("Sara Mohammed", "AE97 0331 9876 5432 1098 765"),
        ("Khalid Hassan", "AE47 0331 1111 2222 3333 444")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color(hex: "#718096"))
                    TextField("Search beneficiaries...", text: $searchText)
                        .font(.system(size: 16))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Add New Beneficiary Button
                NavigationLink(destination: AddBeneficiaryView(bankName: bankName)) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                        Text("Add New Beneficiary")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(Color(hex: "#3366CC"))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                    )
                }

                // Saved Beneficiaries Section
                if !savedBeneficiaries.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("SAVED BENEFICIARIES")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(hex: "#718096"))

                        ForEach(Array(savedBeneficiaries.enumerated()), id: \.offset) { index, beneficiary in
                            NavigationLink(destination: LocalTransferAmountView(beneficiaryName: beneficiary.0, accountNumber: beneficiary.1)) {
                                HStack(spacing: 16) {
                                    // Avatar
                                    Circle()
                                        .fill(Color(hex: "#E8F0F8"))
                                        .frame(width: 50, height: 50)
                                        .overlay(
                                            Text(String(beneficiary.0.prefix(1)))
                                                .font(.system(size: 20, weight: .bold))
                                                .foregroundColor(Color(hex: "#3366CC"))
                                        )

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(beneficiary.0)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(Color(hex: "#2D3748"))
                                        Text(beneficiary.1)
                                            .font(.system(size: 12))
                                            .foregroundColor(Color(hex: "#718096"))
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Color(hex: "#718096"))
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle(bankName)
    }
}

struct AddBeneficiaryView: View {
    let bankName: String
    @State private var fullName = ""
    @State private var accountNumber = ""
    @State private var iban = ""
    @State private var nickname = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Form Card
                VStack(alignment: .leading, spacing: 16) {
                    Text("Beneficiary Details")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    // Full Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Full Name")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))
                        TextField("Enter full name", text: $fullName)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                    }

                    // Account Number
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Account Number")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))
                        TextField("Enter account number", text: $accountNumber)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                    }

                    // IBAN
                    VStack(alignment: .leading, spacing: 8) {
                        Text("IBAN (Optional)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))
                        TextField("AE07 0331 2345 6789 0123 456", text: $iban)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                    }

                    // Nickname
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nickname (Optional)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))
                        TextField("e.g., Mom, Friend", text: $nickname)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Save Button
                Button(action: {}) {
                    Text("Save Beneficiary")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Add Beneficiary")
    }
}

struct LocalTransferAmountView: View {
    let beneficiaryName: String
    let accountNumber: String
    @State private var amount = ""
    @State private var selectedAccount = "Savings Account"
    @State private var remarks = ""

    let myAccounts = ["Savings Account - 25,450.00 AED", "Current Account - 12,890.50 AED"]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Beneficiary Info Card
                VStack(alignment: .leading, spacing: 12) {
                    Text("Transfer To")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#718096"))

                    HStack(spacing: 12) {
                        Circle()
                            .fill(Color(hex: "#E8F0F8"))
                            .frame(width: 50, height: 50)
                            .overlay(
                                Text(String(beneficiaryName.prefix(1)))
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(Color(hex: "#3366CC"))
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            Text(beneficiaryName)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))
                            Text(accountNumber)
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#718096"))
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Transfer Form
                VStack(alignment: .leading, spacing: 16) {
                    // From Account
                    VStack(alignment: .leading, spacing: 8) {
                        Text("From Account")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        Menu {
                            ForEach(myAccounts, id: \.self) { account in
                                Button(account) { selectedAccount = account }
                            }
                        } label: {
                            HStack {
                                Text(selectedAccount)
                                    .font(.system(size: 16))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                        }
                    }

                    // Amount
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Amount")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        HStack {
                            TextField("0.00", text: $amount)
                                .font(.system(size: 32, weight: .bold))
                                .keyboardType(.decimalPad)
                                .foregroundColor(Color(hex: "#2D3748"))
                            Text("AED")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color(hex: "#F7FAFC"))
                        .cornerRadius(12)
                    }

                    // Quick Amount Buttons
                    HStack(spacing: 12) {
                        ForEach(["100", "500", "1000", "5000"], id: \.self) { quickAmount in
                            Button(action: { amount = quickAmount }) {
                                Text(quickAmount)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(hex: "#3366CC"))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color(hex: "#3366CC"), lineWidth: 1)
                                    )
                            }
                        }
                    }

                    // Remarks
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Remarks (Optional)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        TextField("Add a note", text: $remarks)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Continue Button
                NavigationLink(destination: LocalTransferConfirmationView(beneficiaryName: beneficiaryName, accountNumber: accountNumber, amount: amount)) {
                    Text("Continue")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Transfer Amount")
    }
}

struct LocalTransferConfirmationView: View {
    let beneficiaryName: String
    let accountNumber: String
    let amount: String

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Success Icon
                Circle()
                    .fill(Color(hex: "#48BB78").opacity(0.1))
                    .frame(width: 100, height: 100)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 50, weight: .bold))
                            .foregroundColor(Color(hex: "#48BB78"))
                    )

                // Success Message
                VStack(spacing: 8) {
                    Text("Transfer Successful!")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Text("Your transfer has been completed")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))
                }

                // Transfer Details Card
                VStack(alignment: .leading, spacing: 16) {
                    Text("Transfer Details")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Divider()

                    DetailRow(label: "Amount Transferred", value: "\(amount) AED")
                    DetailRow(label: "To", value: beneficiaryName)
                    DetailRow(label: "Account Number", value: accountNumber)
                    DetailRow(label: "Transfer Fee", value: "0.00 AED")
                    DetailRow(label: "Date", value: "Nov 12, 2025")
                    DetailRow(label: "Time", value: "2:35 PM")
                    DetailRow(label: "Reference Number", value: "TXN20251112093524")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Action Buttons
                VStack(spacing: 12) {
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "square.and.arrow.down")
                            Text("Download Receipt")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                    }

                    Button(action: {}) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Make Another Transfer")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#3366CC"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(25)
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                        )
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Transfer Complete")
        .navigationBarBackButtonHidden(true)
    }
}

struct CountrySelectionView: View {
    @State private var searchText = ""

    let popularCountries = [
        ("India", "IN", "🇮🇳"),
        ("Pakistan", "PK", "🇵🇰"),
        ("Philippines", "PH", "🇵🇭"),
        ("United Kingdom", "GB", "🇬🇧"),
        ("United States", "US", "🇺🇸"),
        ("Egypt", "EG", "🇪🇬"),
        ("Jordan", "JO", "🇯🇴"),
        ("Saudi Arabia", "SA", "🇸🇦")
    ]

    var filteredCountries: [(String, String, String)] {
        if searchText.isEmpty {
            return popularCountries
        }
        return popularCountries.filter { $0.0.lowercased().contains(searchText.lowercased()) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color(hex: "#718096"))
                    TextField("Search countries...", text: $searchText)
                        .font(.system(size: 16))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Popular Countries Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("POPULAR DESTINATIONS")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(hex: "#718096"))

                    ForEach(Array(filteredCountries.enumerated()), id: \.offset) { index, country in
                        NavigationLink(destination: InternationalBankView(countryName: country.0)) {
                            HStack(spacing: 16) {
                                // Country Flag
                                Text(country.2)
                                    .font(.system(size: 40))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(country.0)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(Color(hex: "#2D3748"))
                                    Text("Code: \(country.1)")
                                        .font(.system(size: 12))
                                        .foregroundColor(Color(hex: "#718096"))
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Select Country")
    }
}

struct InternationalBankView: View {
    let countryName: String
    @State private var searchText = ""

    let internationalBanks = [
        ("HDFC Bank", "HDFCINBB", "India"),
        ("ICICI Bank", "ICICIN BB", "India"),
        ("State Bank of India", "SBININBB", "India"),
        ("Bank of Baroda", "BARBINBB", "India")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color(hex: "#718096"))
                    TextField("Search banks...", text: $searchText)
                        .font(.system(size: 16))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Banks List
                ForEach(Array(internationalBanks.enumerated()), id: \.offset) { index, bank in
                    NavigationLink(destination: SwiftDetailsView(bankName: bank.0, swiftCode: bank.1)) {
                        HStack(spacing: 16) {
                            // Bank Icon
                            Circle()
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [Color(hex: "#3366CC"), Color(hex: "#5A8FCC")]),
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Text(String(bank.0.prefix(2)))
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.white)
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text(bank.0)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text("SWIFT: \(bank.1)")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }

                // Manual Entry Option
                NavigationLink(destination: SwiftDetailsView(bankName: "Other Bank", swiftCode: "")) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                        Text("Enter Bank Details Manually")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(Color(hex: "#3366CC"))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                    )
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle(countryName)
    }
}

struct SwiftDetailsView: View {
    let bankName: String
    let swiftCode: String
    @State private var accountNumber = ""
    @State private var iban = ""
    @State private var beneficiaryName = ""
    @State private var amount = ""
    @State private var purpose = "Family Support"

    let transferPurposes = ["Family Support", "Salary Transfer", "Education", "Investment", "Gift", "Other"]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Bank Info Card
                if !swiftCode.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Bank Information")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        DetailRow(label: "Bank Name", value: bankName)
                        DetailRow(label: "SWIFT Code", value: swiftCode)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                }

                // Transfer Form
                VStack(alignment: .leading, spacing: 16) {
                    Text("Beneficiary Details")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    // Beneficiary Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Full Name")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))
                        TextField("Enter beneficiary name", text: $beneficiaryName)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                    }

                    // Account Number
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Account Number")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))
                        TextField("Enter account number", text: $accountNumber)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                    }

                    // IBAN
                    VStack(alignment: .leading, spacing: 8) {
                        Text("IBAN (If applicable)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))
                        TextField("Enter IBAN", text: $iban)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                    }

                    // Amount
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Amount")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        HStack {
                            TextField("0.00", text: $amount)
                                .font(.system(size: 28, weight: .bold))
                                .keyboardType(.decimalPad)
                                .foregroundColor(Color(hex: "#2D3748"))
                            Text("AED")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color(hex: "#F7FAFC"))
                        .cornerRadius(12)
                    }

                    // Purpose of Transfer
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Purpose of Transfer")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        Menu {
                            ForEach(transferPurposes, id: \.self) { purposeOption in
                                Button(purposeOption) { purpose = purposeOption }
                            }
                        } label: {
                            HStack {
                                Text(purpose)
                                    .font(.system(size: 16))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                        }
                    }

                    // Transfer Fee Info
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(Color(hex: "#3366CC"))
                        Text("Transfer fee: 25 AED + 1.5% currency conversion")
                            .font(.system(size: 12))
                            .foregroundColor(Color(hex: "#718096"))
                    }
                    .padding()
                    .background(Color(hex: "#E8F0F8"))
                    .cornerRadius(8)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Continue Button
                NavigationLink(destination: IntlTransferReviewView(beneficiaryName: beneficiaryName, amount: amount, bankName: bankName)) {
                    Text("Continue")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Transfer Details")
    }
}

struct IntlTransferReviewView: View {
    let beneficiaryName: String
    let amount: String
    let bankName: String

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Success Icon
                Circle()
                    .fill(Color(hex: "#48BB78").opacity(0.1))
                    .frame(width: 100, height: 100)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 50, weight: .bold))
                            .foregroundColor(Color(hex: "#48BB78"))
                    )

                // Success Message
                VStack(spacing: 8) {
                    Text("Transfer Initiated!")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Text("Your international transfer is being processed")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))
                        .multilineTextAlignment(.center)
                }

                // Transfer Details Card
                VStack(alignment: .leading, spacing: 16) {
                    Text("Transfer Details")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Divider()

                    DetailRow(label: "Beneficiary", value: beneficiaryName)
                    DetailRow(label: "Bank", value: bankName)
                    DetailRow(label: "Amount", value: "\(amount) AED")
                    DetailRow(label: "Transfer Fee", value: "25.00 AED")
                    DetailRow(label: "Estimated Arrival", value: "2-3 Business Days")
                    DetailRow(label: "Reference Number", value: "INTL20251112093524")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Processing Info
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(Color(hex: "#F6AD55"))
                        Text("Processing")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))
                        Spacer()
                    }
                    Text("International transfers typically take 2-3 business days. You'll receive an email once the transfer is complete.")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "#718096"))
                }
                .padding()
                .background(Color(hex: "#FFF5E6"))
                .cornerRadius(12)

                // Action Buttons
                VStack(spacing: 12) {
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "square.and.arrow.down")
                            Text("Download Confirmation")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                    }

                    Button(action: {}) {
                        Text("Back to Home")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#3366CC"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(25)
                            .overlay(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                            )
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Transfer Confirmation")
        .navigationBarBackButtonHidden(true)
    }
}

struct MobileTransferView: View {
    @State private var mobileNumber = ""
    @State private var countryCode = "+971"
    @State private var selectedContact: String?

    let savedContacts = [
        ("Ahmad Ali", "+971501234567"),
        ("Sara Mohammed", "+971509876543"),
        ("Khalid Hassan", "+971505551234")
    ]

    let countryCodes = ["+971", "+91", "+92", "+63", "+44", "+1"]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Mobile Number Input Card
                VStack(alignment: .leading, spacing: 16) {
                    Text("Enter Mobile Number")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    // Country Code + Mobile Number
                    HStack(spacing: 12) {
                        // Country Code Dropdown
                        Menu {
                            ForEach(countryCodes, id: \.self) { code in
                                Button(code) { countryCode = code }
                            }
                        } label: {
                            HStack {
                                Text(countryCode)
                                    .font(.system(size: 16, weight: .semibold))
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 12))
                            }
                            .foregroundColor(Color(hex: "#2D3748"))
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                        }

                        // Mobile Number TextField
                        TextField("50 123 4567", text: $mobileNumber)
                            .font(.system(size: 16))
                            .keyboardType(.phonePad)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                    }

                    // Info Text
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(Color(hex: "#3366CC"))
                        Text("Instant transfer to any mobile number registered with Aani")
                            .font(.system(size: 12))
                            .foregroundColor(Color(hex: "#718096"))
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Saved Contacts Section
                if !savedContacts.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("RECENT CONTACTS")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(hex: "#718096"))

                        ForEach(Array(savedContacts.enumerated()), id: \.offset) { index, contact in
                            Button(action: {
                                selectedContact = contact.0
                                mobileNumber = String(contact.1.dropFirst(4))
                            }) {
                                HStack(spacing: 16) {
                                    Circle()
                                        .fill(Color(hex: "#E8F0F8"))
                                        .frame(width: 50, height: 50)
                                        .overlay(
                                            Text(String(contact.0.prefix(1)))
                                                .font(.system(size: 20, weight: .bold))
                                                .foregroundColor(Color(hex: "#3366CC"))
                                        )

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(contact.0)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(Color(hex: "#2D3748"))
                                        Text(contact.1)
                                            .font(.system(size: 12))
                                            .foregroundColor(Color(hex: "#718096"))
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Color(hex: "#718096"))
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                            }
                        }
                    }
                }

                // Continue Button
                NavigationLink(destination: MobileAmountView(mobileNumber: "\(countryCode) \(mobileNumber)")) {
                    Text("Continue")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Mobile Transfer")
    }
}

struct MobileAmountView: View {
    let mobileNumber: String
    @State private var amount = ""
    @State private var selectedAccount = "Savings Account"

    let myAccounts = ["Savings Account - 25,450.00 AED", "Current Account - 12,890.50 AED"]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Recipient Info
                VStack(spacing: 12) {
                    Circle()
                        .fill(Color(hex: "#E8F0F8"))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: "phone.fill")
                                .font(.system(size: 32))
                                .foregroundColor(Color(hex: "#3366CC"))
                        )

                    Text(mobileNumber)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Transfer Form
                VStack(alignment: .leading, spacing: 16) {
                    // From Account
                    VStack(alignment: .leading, spacing: 8) {
                        Text("From Account")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        Menu {
                            ForEach(myAccounts, id: \.self) { account in
                                Button(account) { selectedAccount = account }
                            }
                        } label: {
                            HStack {
                                Text(selectedAccount)
                                    .font(.system(size: 16))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                        }
                    }

                    // Amount
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Amount")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        HStack {
                            TextField("0.00", text: $amount)
                                .font(.system(size: 32, weight: .bold))
                                .keyboardType(.decimalPad)
                                .foregroundColor(Color(hex: "#2D3748"))
                            Text("AED")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color(hex: "#F7FAFC"))
                        .cornerRadius(12)
                    }

                    // Quick Amount Buttons
                    HStack(spacing: 12) {
                        ForEach(["50", "100", "500", "1000"], id: \.self) { quickAmount in
                            Button(action: { amount = quickAmount }) {
                                Text(quickAmount)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(hex: "#3366CC"))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color(hex: "#3366CC"), lineWidth: 1)
                                    )
                            }
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Continue Button
                NavigationLink(destination: MobileConfirmationView(mobileNumber: mobileNumber, amount: amount)) {
                    Text("Continue")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Enter Amount")
    }
}

struct MobileConfirmationView: View {
    let mobileNumber: String
    let amount: String

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Success Icon
                Circle()
                    .fill(Color(hex: "#48BB78").opacity(0.1))
                    .frame(width: 100, height: 100)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 50, weight: .bold))
                            .foregroundColor(Color(hex: "#48BB78"))
                    )

                // Success Message
                VStack(spacing: 8) {
                    Text("Transfer Successful!")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Text("Money sent instantly")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))
                }

                // Transfer Details Card
                VStack(alignment: .leading, spacing: 16) {
                    Text("Transfer Details")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Divider()

                    DetailRow(label: "Mobile Number", value: mobileNumber)
                    DetailRow(label: "Amount", value: "\(amount) AED")
                    DetailRow(label: "Transfer Fee", value: "Free")
                    DetailRow(label: "Date", value: "Nov 12, 2025")
                    DetailRow(label: "Time", value: "2:35 PM")
                    DetailRow(label: "Reference", value: "MOB20251112093524")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Action Buttons
                VStack(spacing: 12) {
                    NavigationLink(destination: MobileReceiptView(mobileNumber: mobileNumber, amount: amount)) {
                        HStack {
                            Image(systemName: "doc.text")
                            Text("View Receipt")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                    }

                    Button(action: {}) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Send Again")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#3366CC"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(25)
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                        )
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Transfer Complete")
        .navigationBarBackButtonHidden(true)
    }
}

struct MobileReceiptView: View {
    let mobileNumber: String
    let amount: String

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Receipt Header
                VStack(spacing: 12) {
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Color(hex: "#3366CC"))

                    Text("Transaction Receipt")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))
                }

                // Receipt Details Card
                VStack(alignment: .leading, spacing: 16) {
                    DetailRow(label: "Transaction Type", value: "Mobile Transfer")
                    Divider()
                    DetailRow(label: "To Mobile", value: mobileNumber)
                    DetailRow(label: "Amount", value: "\(amount) AED")
                    DetailRow(label: "Fee", value: "0.00 AED")
                    Divider()
                    DetailRow(label: "Total", value: "\(amount) AED")
                    Divider()
                    DetailRow(label: "Date & Time", value: "Nov 12, 2025, 2:35 PM")
                    DetailRow(label: "Reference Number", value: "MOB20251112093524")
                    DetailRow(label: "Status", value: "Completed")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Action Buttons
                VStack(spacing: 12) {
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share Receipt")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                    }

                    Button(action: {}) {
                        HStack {
                            Image(systemName: "square.and.arrow.down")
                            Text("Download PDF")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#3366CC"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(25)
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                        )
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Receipt")
    }
}

struct BillerCategoriesView: View {
    let billerCategories = [
        ("Utilities", "bolt.fill", Color(hex: "#F6AD55"), ["DEWA", "SEWA", "FEWA"]),
        ("Telecom", "antenna.radiowaves.left.and.right", Color(hex: "#48BB78"), ["Etisalat", "du"]),
        ("Internet & TV", "wifi", Color(hex: "#9F7AEA"), ["du Internet", "Etisalat eLife"]),
        ("Government", "building.columns.fill", Color(hex: "#3366CC"), ["RTA Salik", "Dubai Police"])
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Categories Grid
                ForEach(Array(billerCategories.enumerated()), id: \.offset) { index, category in
                    NavigationLink(destination: BillerListView(categoryName: category.0, billers: category.3)) {
                        HStack(spacing: 16) {
                            // Category Icon
                            Circle()
                                .fill(category.2.opacity(0.1))
                                .frame(width: 60, height: 60)
                                .overlay(
                                    Image(systemName: category.1)
                                        .font(.system(size: 24))
                                        .foregroundColor(category.2)
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text(category.0)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text("\(category.3.count) billers")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Bill Categories")
    }
}

struct BillerListView: View {
    let categoryName: String
    let billers: [String]
    @State private var searchText = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color(hex: "#718096"))
                    TextField("Search billers...", text: $searchText)
                        .font(.system(size: 16))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Billers List
                ForEach(Array(billers.enumerated()), id: \.offset) { index, biller in
                    NavigationLink(destination: BillDetailsView(billerName: biller)) {
                        HStack(spacing: 16) {
                            Circle()
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [Color(hex: "#3366CC"), Color(hex: "#5A8FCC")]),
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Text(String(biller.prefix(2)))
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.white)
                                )

                            Text(biller)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle(categoryName)
    }
}

struct BillDetailsView: View {
    let billerName: String
    @State private var accountNumber = ""
    @State private var amount = ""
    @State private var selectedAccount = "Savings Account"

    let myAccounts = ["Savings Account - 25,450.00 AED", "Current Account - 12,890.50 AED"]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Biller Info Card
                VStack(spacing: 12) {
                    Circle()
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [Color(hex: "#3366CC"), Color(hex: "#5A8FCC")]),
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Text(String(billerName.prefix(2)))
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                        )

                    Text(billerName)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Bill Payment Form
                VStack(alignment: .leading, spacing: 16) {
                    Text("Bill Details")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    // Account/Contract Number
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Account/Contract Number")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))
                        TextField("Enter account number", text: $accountNumber)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                    }

                    // Amount
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Amount")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        HStack {
                            TextField("0.00", text: $amount)
                                .font(.system(size: 28, weight: .bold))
                                .keyboardType(.decimalPad)
                                .foregroundColor(Color(hex: "#2D3748"))
                            Text("AED")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .padding()
                        .background(Color(hex: "#F7FAFC"))
                        .cornerRadius(12)
                    }

                    // Pay From Account
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Pay From")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        Menu {
                            ForEach(myAccounts, id: \.self) { account in
                                Button(account) { selectedAccount = account }
                            }
                        } label: {
                            HStack {
                                Text(selectedAccount)
                                    .font(.system(size: 16))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)

                // Pay Button
                NavigationLink(destination: PaymentReceiptView(billerName: billerName, amount: amount)) {
                    Text("Pay Bill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#48BB78"))
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Pay Bill")
    }
}

struct PaymentReceiptView: View {
    let billerName: String
    let amount: String

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Success Checkmark
                ZStack {
                    Circle()
                        .fill(Color(hex: "#48BB78").opacity(0.1))
                        .frame(width: 80, height: 80)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(Color(hex: "#48BB78"))
                }
                .padding(.top, 40)

                Text("Payment Successful")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color(hex: "#2D3748"))

                Text("Your bill payment has been processed successfully")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#718096"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)

                // Receipt Details Card
                VStack(spacing: 16) {
                    HStack {
                        Text("Biller")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                        Spacer()
                        Text(billerName)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))
                    }

                    Divider()

                    HStack {
                        Text("Amount Paid")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                        Spacer()
                        Text("AED \(amount)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))
                    }

                    Divider()

                    HStack {
                        Text("Transaction ID")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                        Spacer()
                        Text("TXN\(Int.random(in: 10000...99999))")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))
                    }

                    Divider()

                    HStack {
                        Text("Date")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                        Spacer()
                        Text(Date().formatted(date: .abbreviated, time: .shortened))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .padding(.horizontal)

                Spacer()
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Receipt")
    }
}

struct AaniLearnMoreView: View {
    var body: some View {
        NavigationLink(destination: AaniFeaturesView()) {
            Text("Learn About Aani")
        }
        .navigationTitle("Aani")
    }
}

struct AaniFeaturesView: View {
    var body: some View {
        NavigationLink(destination: AaniRegistrationView()) {
            Text("Aani Features")
        }
        .navigationTitle("Features")
    }
}

struct AaniRegistrationView: View {
    var body: some View {
        NavigationLink(destination: AaniSuccessView()) {
            Text("Register for Aani")
        }
        .navigationTitle("Registration")
    }
}

struct AaniSuccessView: View {
    var body: some View {
        Text("Aani Registration Successful")
            .navigationTitle("Success")
    }
}

// MARK: - SERVICES TAB (Enhanced)
struct ServicesView: View {
    @State private var searchText = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        Button(action: {}) {
                            Circle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 40, height: 40)
                                .overlay(Image(systemName: "person.fill").foregroundColor(.gray))
                        }
                        .accessibilityIdentifier("servicesProfileButton")

                        Spacer()

                        Button(action: {}) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .accessibilityIdentifier("servicesSearchButton")
                    }
                    .padding()

                    // Greeting
                    Text("Hi, how can we assist you?")
                        .font(.system(size: 24, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Search for services, FAQs...", text: $searchText)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(25)
                    .padding(.horizontal)
                    .accessibilityIdentifier("servicesSearchField")

                    // YOUR REQUESTS
                    VStack(alignment: .leading, spacing: 12) {
                        Text("YOUR REQUESTS")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        NavigationLink(destination: RequestsListView()) {
                            HStack {
                                Image(systemName: "doc.text")
                                    .foregroundColor(Color(hex: "#3366CC"))
                                Text("Track all on-going completed service requests initiated by you")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        .accessibilityIdentifier("servicesRequestsButton")
                    }
                    .padding(.horizontal)

                    // MOST USED SERVICES
                    VStack(alignment: .leading, spacing: 12) {
                        Text("MOST USED SERVICES")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "#718096"))

                        NavigationLink(destination: ServiceDetailView(title: "No-liability letter")) {
                            ServiceCard(
                                icon: "doc.text",
                                title: "No-liability letter",
                                subtitle: "Letters and certificates",
                                identifier: "servicesNoLiabilityCard"
                            )
                        }

                        NavigationLink(destination: ServiceDetailView(title: "Authenticated Statement")) {
                            ServiceCard(
                                icon: "checkmark.seal",
                                title: "Authenticated Statement",
                                subtitle: "Letters and certificates",
                                identifier: "servicesAuthStatementCard"
                            )
                        }

                        NavigationLink(destination: ServiceDetailView(title: "Account Reference Letter")) {
                            ServiceCard(
                                icon: "envelope",
                                title: "Account Reference Letter/IBAN Letter",
                                subtitle: "Letters and certificates",
                                identifier: "servicesAccountRefCard"
                            )
                        }
                    }
                    .padding(.horizontal)

                    // APPLY FOR NEW SERVICE
                    NavigationLink(destination: ServiceCatalogView()) {
                        Text("APPLY FOR NEW SERVICE")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(hex: "#3366CC"))
                            .cornerRadius(25)
                    }
                    .accessibilityIdentifier("servicesApplyButton")
                    .padding(.horizontal)

                    Spacer().frame(height: 20)
                }
                .padding(.top)
            }
            .background(Color(hex: "#F7FAFC"))
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct ServiceCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let identifier: String

    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color(hex: "#E8F0F8"))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: icon)
                        .foregroundColor(Color(hex: "#3366CC"))
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#2D3748"))
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "#718096"))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(Color(hex: "#718096"))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .accessibilityIdentifier(identifier)
    }
}

// MARK: - Services Level 2-5 Views
struct ServiceDetailView: View {
    let title: String

    var body: some View {
        NavigationLink(destination: ServiceRequestFormView(title: title)) {
            Text("\(title) Details")
        }
        .navigationTitle(title)
    }
}

struct ServiceRequestFormView: View {
    let title: String

    var body: some View {
        NavigationLink(destination: RequestStatusView()) {
            Text("Fill \(title) Request Form")
        }
        .navigationTitle("Request Form")
    }
}

struct RequestStatusView: View {
    var body: some View {
        NavigationLink(destination: CertificateDownloadView()) {
            Text("Request Submitted Successfully")
        }
        .navigationTitle("Status")
    }
}

struct CertificateDownloadView: View {
    var body: some View {
        Text("Download Certificate")
            .navigationTitle("Certificate")
    }
}

struct ServiceCatalogView: View {
    let services = [
        ("Account Opening", "building.columns.fill", Color(hex: "#3366CC"), "Open a new account"),
        ("Credit Card", "creditcard.fill", Color(hex: "#F6AD55"), "Apply for a credit card"),
        ("Personal Loan", "dollarsign.circle.fill", Color(hex: "#48BB78"), "Get a personal loan"),
        ("Home Loan", "house.fill", Color(hex: "#9F7AEA"), "Finance your home"),
        ("Auto Loan", "car.fill", Color(hex: "#ED8936"), "Finance your vehicle"),
        ("Insurance", "shield.fill", Color(hex: "#4299E1"), "Protect what matters"),
        ("Investment Advisory", "chart.line.uptrend.xyaxis", Color(hex: "#38B2AC"), "Grow your wealth"),
        ("Debit Card", "rectangle.portrait.and.arrow.right", Color(hex: "#EC4899"), "Request a debit card")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Apply for New Services")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))
                    Text("Choose from our range of banking services")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.top, 20)

                // Service Grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(Array(services.enumerated()), id: \.offset) { index, service in
                        NavigationLink(destination: NewServiceDetailView(serviceName: service.0, serviceDescription: service.3)) {
                            VStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(service.2.opacity(0.1))
                                        .frame(width: 60, height: 60)
                                    Image(systemName: service.1)
                                        .font(.system(size: 28))
                                        .foregroundColor(service.2)
                                }

                                Text(service.0)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                            }
                            .frame(height: 140)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(16)
                            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("New Services")
    }
}

struct NewServiceDetailView: View {
    let serviceName: String
    let serviceDescription: String

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Hero Section
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Color(hex: "#48BB78"))

                    Text(serviceName)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Text(serviceDescription)
                        .font(.system(size: 15))
                        .foregroundColor(Color(hex: "#718096"))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 40)

                // Features
                VStack(alignment: .leading, spacing: 16) {
                    Text("Key Features")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    VStack(spacing: 12) {
                        ServiceFeatureRow(icon: "clock.fill", text: "Quick approval process")
                        ServiceFeatureRow(icon: "doc.text.fill", text: "Minimal documentation")
                        ServiceFeatureRow(icon: "percent", text: "Competitive rates")
                        ServiceFeatureRow(icon: "checkmark.shield.fill", text: "Secure and reliable")
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .padding(.horizontal)

                // Requirements
                VStack(alignment: .leading, spacing: 16) {
                    Text("Requirements")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    VStack(alignment: .leading, spacing: 8) {
                        ServiceRequirementRow(text: "Valid Emirates ID")
                        ServiceRequirementRow(text: "Salary certificate")
                        ServiceRequirementRow(text: "Bank statements (last 3 months)")
                        ServiceRequirementRow(text: "Proof of address")
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .padding(.horizontal)

                // Apply Button
                NavigationLink(destination: ServiceApplicationView(serviceName: serviceName)) {
                    Text("Apply Now")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
                .padding(.horizontal)
                .padding(.top, 8)

                Spacer()
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle(serviceName)
    }
}

struct ServiceFeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color(hex: "#3366CC"))
                .frame(width: 32)

            Text(text)
                .font(.system(size: 15))
                .foregroundColor(Color(hex: "#2D3748"))

            Spacer()
        }
    }
}

struct ServiceRequirementRow: View {
    let text: String

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color(hex: "#3366CC"))
                .frame(width: 6, height: 6)

            Text(text)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "#2D3748"))

            Spacer()
        }
    }
}

struct ServiceApplicationView: View {
    let serviceName: String
    @State private var fullName = ""
    @State private var email = ""
    @State private var phoneNumber = ""
    @State private var monthlyIncome = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                Text("Complete your application for \(serviceName)")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(hex: "#2D3748"))
                    .multilineTextAlignment(.center)
                    .padding(.top, 20)

                // Form
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Full Name")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        TextField("Enter your full name", text: $fullName)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(Color(hex: "#E2E8F0"), lineWidth: 1)
                            )
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email Address")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        TextField("your.email@example.com", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(Color(hex: "#E2E8F0"), lineWidth: 1)
                            )
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Phone Number")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        TextField("+971 50 123 4567", text: $phoneNumber)
                            .keyboardType(.phonePad)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(Color(hex: "#E2E8F0"), lineWidth: 1)
                            )
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Monthly Income")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        TextField("AED 0", text: $monthlyIncome)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(Color(hex: "#E2E8F0"), lineWidth: 1)
                            )
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .padding(.horizontal)

                // Submit Button
                NavigationLink(destination: ApplicationStatusView(serviceName: serviceName)) {
                    Text("Submit Application")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(25)
                }
                .padding(.horizontal)
                .padding(.top, 8)

                Spacer()
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Application Form")
    }
}

struct ApplicationStatusView: View {
    let serviceName: String

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer().frame(height: 60)

                // Success Icon
                ZStack {
                    Circle()
                        .fill(Color(hex: "#48BB78").opacity(0.1))
                        .frame(width: 100, height: 100)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(Color(hex: "#48BB78"))
                }

                VStack(spacing: 8) {
                    Text("Application Submitted!")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Text("Your \(serviceName) application has been received")
                        .font(.system(size: 15))
                        .foregroundColor(Color(hex: "#718096"))
                        .multilineTextAlignment(.center)
                }

                // Application Details
                VStack(spacing: 16) {
                    HStack {
                        Text("Reference Number")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                        Spacer()
                        Text("APP\(Int.random(in: 100000...999999))")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))
                    }

                    Divider()

                    HStack {
                        Text("Status")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                        Spacer()
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color(hex: "#F6AD55"))
                                .frame(width: 8, height: 8)
                            Text("Under Review")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#F6AD55"))
                        }
                    }

                    Divider()

                    HStack {
                        Text("Expected Response")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#718096"))
                        Spacer()
                        Text("3-5 Business Days")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .padding(.horizontal)
                .padding(.top, 20)

                Spacer()
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Application Status")
    }
}

struct RequestsListView: View {
    var body: some View {
        NavigationLink(destination: RequestDetailView()) {
            Text("Your Service Requests")
        }
        .navigationTitle("Requests")
    }
}

struct RequestDetailView: View {
    var body: some View {
        NavigationLink(destination: TrackingView()) {
            Text("Request Details")
        }
        .navigationTitle("Request")
    }
}

struct TrackingView: View {
    var body: some View {
        NavigationLink(destination: CertificateDownloadView()) {
            Text("Track Request Status")
        }
        .navigationTitle("Tracking")
    }
}

// MARK: - EXPLORE TAB (Complete Implementation)
struct ExploreView: View {
    @State private var selectedTab = 0

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        Button(action: {}) {
                            Circle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 40, height: 40)
                                .overlay(Image(systemName: "person.fill").foregroundColor(.gray))
                        }
                        .accessibilityIdentifier("exploreProfileButton")

                        Spacer()

                        Button(action: {}) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(Color(hex: "#718096"))
                        }
                        .accessibilityIdentifier("exploreSearchButton")
                    }
                    .padding()

                    // Best suited for you
                    Text("Best suited for you")
                        .font(.system(size: 24, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                    // Credit Card Offer
                    NavigationLink(destination: CreditCardApplicationView()) {
                        ZStack(alignment: .bottomTrailing) {
                            LinearGradient(
                                gradient: Gradient(colors: [Color(hex: "#1E5AA8"), Color(hex: "#0D3A75")]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            .cornerRadius(16)

                            VStack(alignment: .leading, spacing: 12) {
                                Text("Big dreams, small payments!")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                Text("Get up to AED 24765 from your Credit Card as instant cash at 0% markup. *T&C Apply")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.9))

                                Button(action: {}) {
                                    Text("APPLY NOW")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Color(hex: "#1E5AA8"))
                                        .padding(.horizontal, 24)
                                        .padding(.vertical, 10)
                                        .background(Color.white)
                                        .cornerRadius(20)
                                }
                                .accessibilityIdentifier("exploreApplyNowButton")
                            }
                            .padding(20)
                        }
                        .frame(height: 180)
                    }
                    .accessibilityIdentifier("exploreCreditCardOffer")
                    .padding(.horizontal)

                    // Tabs
                    HStack(spacing: 0) {
                        ExploreTabButton(title: "PRODUCTS & DEALS", index: 0, selectedTab: $selectedTab, identifier: "exploreProductsTab")
                        ExploreTabButton(title: "FINANCIAL TOOLS", index: 1, selectedTab: $selectedTab, identifier: "exploreToolsTab")
                    }
                    .padding(.horizontal)

                    if selectedTab == 0 {
                        ProductsDealsTab()
                    } else {
                        FinancialToolsTab()
                    }
                }
                .padding(.top)
            }
            .background(Color(hex: "#F7FAFC"))
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct ExploreTabButton: View {
    let title: String
    let index: Int
    @Binding var selectedTab: Int
    let identifier: String

    var body: some View {
        Button(action: { selectedTab = index }) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(selectedTab == index ? Color(hex: "#2D3748") : Color(hex: "#718096"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(selectedTab == index ? Color.white : Color.clear)
                .cornerRadius(20)
        }
        .accessibilityIdentifier(identifier)
    }
}

// MARK: - Products & Deals Tab
struct ProductsDealsTab: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("DEALS")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color(hex: "#718096"))
                .padding(.horizontal)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                DealCard(title: "Travel", imageName: "airplane", identifier: "exploreTravelDeal")
                DealCard(title: "0% Installment Plan", imageName: "creditcard", identifier: "exploreInstallmentDeal")
                DealCard(title: "Good Times", imageName: "star.fill", identifier: "exploreGoodTimesDeal")
                DealCard(title: "LivWell", imageName: "heart.fill", identifier: "exploreLivWellDeal")
                DealCard(title: "Bon Appetit", imageName: "fork.knife", identifier: "exploreBonAppetitDeal")
                DealCard(title: "Shopping", imageName: "bag.fill", identifier: "exploreShoppingDeal")
            }
            .padding(.horizontal)
        }
    }
}

struct DealCard: View {
    let title: String
    let imageName: String
    let identifier: String

    var body: some View {
        NavigationLink(destination: DealCategoryView(title: title)) {
            ZStack(alignment: .bottomLeading) {
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "#3366CC"), Color(hex: "#1E5AA8")]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .cornerRadius(16)
                .frame(height: 140)

                Image(systemName: imageName)
                    .font(.system(size: 40))
                    .foregroundColor(.white.opacity(0.3))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding()

                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding()
            }
        }
        .accessibilityIdentifier(identifier)
    }
}

// MARK: - Financial Tools Tab
struct FinancialToolsTab: View {
    let tools = [
        "Mortgage Calculator",
        "Loan Calculator",
        "Investment Calculator",
        "Retirement Planner",
        "Budget Planner",
        "Currency Converter"
    ]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(tools, id: \.self) { tool in
                NavigationLink(destination: ToolView(title: tool)) {
                    HStack {
                        Image(systemName: "chart.bar.fill")
                            .foregroundColor(Color(hex: "#3366CC"))
                        Text(tool)
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: "#2D3748"))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(Color(hex: "#718096"))
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                }
                .accessibilityIdentifier("tool\(tool.replacingOccurrences(of: " ", with: ""))")
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Explore Level 2-5 Views
struct CreditCardApplicationView: View {
    let cardTypes = [
        ("Platinum Card", "Best for frequent travelers", Color(hex: "#718096")),
        ("Gold Card", "Premium rewards & benefits", Color(hex: "#F6AD55")),
        ("Classic Card", "Everyday purchases", Color(hex: "#3366CC"))
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Choose Your Credit Card")
                    .font(.system(size: 22, weight: .bold))
                    .padding(.top, 20)

                ForEach(Array(cardTypes.enumerated()), id: \.offset) { index, card in
                    NavigationLink(destination: CardDetailsInfoView(cardName: card.0)) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(card.0)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "creditcard.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.white.opacity(0.7))
                            }
                            Text(card.1)
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(height: 120)
                        .background(LinearGradient(
                            gradient: Gradient(colors: [card.2, card.2.opacity(0.8)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .cornerRadius(16)
                    }
                }
                .padding(.horizontal)
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Credit Cards")
    }
}

struct CardDetailsInfoView: View {
    let cardName: String

    let features = [
        ("gift.fill", "Reward Points", "Earn 2 points per AED spent"),
        ("airplane", "Travel Benefits", "Free airport lounge access"),
        ("shield.fill", "Purchase Protection", "Up to AED 10,000 coverage"),
        ("percent", "Cashback", "5% on dining & entertainment"),
        ("phone.fill", "Digital Wallet", "Apple Pay & Samsung Pay"),
        ("lock.shield.fill", "Fraud Protection", "Zero liability protection")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Card Preview
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(cardName)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        Image(systemName: "creditcard.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Spacer()

                    Text("**** **** **** ****")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .tracking(2)
                }
                .padding(24)
                .frame(height: 200)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#3366CC"),
                            Color(hex: "#5B86E5")
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
                .padding(.horizontal)

                // Features Grid
                VStack(alignment: .leading, spacing: 16) {
                    Text("Key Features")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))
                        .padding(.horizontal)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(features.indices, id: \.self) { index in
                            let feature = features[index]
                            VStack(spacing: 12) {
                                Circle()
                                    .fill(Color(hex: "#3366CC").opacity(0.1))
                                    .frame(width: 50, height: 50)
                                    .overlay(
                                        Image(systemName: feature.0)
                                            .font(.system(size: 22))
                                            .foregroundColor(Color(hex: "#3366CC"))
                                    )

                                Text(feature.1)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                    .multilineTextAlignment(.center)

                                Text(feature.2)
                                    .font(.system(size: 11))
                                    .foregroundColor(Color(hex: "#718096"))
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, minHeight: 140)
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                        }
                    }
                    .padding(.horizontal)
                }

                // Annual Fees
                VStack(spacing: 12) {
                    HStack {
                        Text("Annual Fee")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        Spacer()
                        Text("AED 499")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: "#3366CC"))
                    }

                    HStack {
                        Text("Interest Rate")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        Spacer()
                        Text("2.99% p.a.")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: "#3366CC"))
                    }

                    HStack {
                        Text("Credit Limit")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        Spacer()
                        Text("Up to AED 100,000")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: "#3366CC"))
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                .padding(.horizontal)

                // Apply Button
                NavigationLink(destination: CreditCardFormView(cardName: cardName)) {
                    Text("Apply Now")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(12)
                        .shadow(color: Color(hex: "#3366CC").opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .padding(.vertical)
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Card Details")
    }
}

struct CreditCardFormView: View {
    let cardName: String

    @State private var fullName = ""
    @State private var email = ""
    @State private var phoneNumber = ""
    @State private var dateOfBirth = ""
    @State private var emiratesId = ""
    @State private var monthlyIncome = ""
    @State private var employmentStatus = "Employed"
    @State private var companyName = ""
    @State private var currentAddress = ""

    let employmentOptions = ["Employed", "Self-Employed", "Business Owner", "Retired"]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("Apply for \(cardName)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))
                        .multilineTextAlignment(.center)

                    Text("Please fill in your details to complete the application")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal)
                .padding(.top, 8)

                // Personal Information Section
                VStack(alignment: .leading, spacing: 16) {
                    Text("Personal Information")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Full Name")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        TextField("Enter your full name", text: $fullName)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                            )
                            .accessibilityIdentifier("cardFormNameField")
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email Address")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        TextField("your.email@example.com", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                            )
                            .accessibilityIdentifier("cardFormEmailField")
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Phone Number")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        TextField("+971 XX XXX XXXX", text: $phoneNumber)
                            .keyboardType(.phonePad)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                            )
                            .accessibilityIdentifier("cardFormPhoneField")
                    }

                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Date of Birth")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "#2D3748"))
                            TextField("DD/MM/YYYY", text: $dateOfBirth)
                                .padding()
                                .background(Color(hex: "#F7FAFC"))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                                )
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Emirates ID")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "#2D3748"))
                            TextField("784-XXXX-XXXXXXX-X", text: $emiratesId)
                                .padding()
                                .background(Color(hex: "#F7FAFC"))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                                )
                        }
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                .padding(.horizontal)

                // Employment Information Section
                VStack(alignment: .leading, spacing: 16) {
                    Text("Employment Information")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Employment Status")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(employmentOptions, id: \.self) { option in
                                    Button(action: {
                                        employmentStatus = option
                                    }) {
                                        Text(option)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(employmentStatus == option ? .white : Color(hex: "#2D3748"))
                                            .padding(.horizontal, 20)
                                            .padding(.vertical, 12)
                                            .background(employmentStatus == option ? Color(hex: "#3366CC") : Color(hex: "#F7FAFC"))
                                            .cornerRadius(10)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(employmentStatus == option ? Color(hex: "#3366CC") : Color(hex: "#E2E8F0"), lineWidth: 1)
                                            )
                                    }
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Company Name")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        TextField("Enter company name", text: $companyName)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                            )
                            .accessibilityIdentifier("cardFormCompanyField")
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Monthly Income (AED)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        TextField("Enter monthly income", text: $monthlyIncome)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                            )
                            .accessibilityIdentifier("cardFormIncomeField")
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                .padding(.horizontal)

                // Address Section
                VStack(alignment: .leading, spacing: 16) {
                    Text("Address Information")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Current Address")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#2D3748"))
                        TextField("Enter your full address", text: $currentAddress)
                            .padding()
                            .background(Color(hex: "#F7FAFC"))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                            )
                            .accessibilityIdentifier("cardFormAddressField")
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                .padding(.horizontal)

                // Submit Button
                NavigationLink(destination: CreditCardStatusView(cardName: cardName)) {
                    Text("Submit Application")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(12)
                        .shadow(color: Color(hex: "#3366CC").opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
                .accessibilityIdentifier("cardFormSubmitButton")
            }
            .padding(.vertical)
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Application Form")
    }
}

struct CreditCardStatusView: View {
    let cardName: String

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Spacer()
                    .frame(height: 40)

                // Success Icon
                Circle()
                    .fill(Color(hex: "#48BB78").opacity(0.1))
                    .frame(width: 100, height: 100)
                    .overlay(
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(Color(hex: "#48BB78"))
                    )

                VStack(spacing: 12) {
                    Text("Application Submitted!")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Text("Your \(cardName) application has been received and is under review")
                        .font(.system(size: 15))
                        .foregroundColor(Color(hex: "#718096"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                // Application Details Card
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Reference Number")
                                .font(.system(size: 13))
                                .foregroundColor(Color(hex: "#718096"))
                            Text("CC\(Int.random(in: 100000...999999))")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }
                        Spacer()
                        Button(action: {}) {
                            Image(systemName: "doc.on.doc")
                                .font(.system(size: 18))
                                .foregroundColor(Color(hex: "#3366CC"))
                        }
                    }

                    Divider()

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Status")
                                .font(.system(size: 13))
                                .foregroundColor(Color(hex: "#718096"))
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(Color(hex: "#F6AD55"))
                                    .frame(width: 8, height: 8)
                                Text("Under Review")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#F6AD55"))
                            }
                        }
                        Spacer()
                    }

                    Divider()

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Expected Response")
                                .font(.system(size: 13))
                                .foregroundColor(Color(hex: "#718096"))
                            Text("3-5 Business Days")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }
                        Spacer()
                    }

                    Divider()

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Submitted Date")
                                .font(.system(size: 13))
                                .foregroundColor(Color(hex: "#718096"))
                            Text(Date(), style: .date)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }
                        Spacer()
                    }
                }
                .padding(24)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                .padding(.horizontal)

                // Next Steps
                VStack(alignment: .leading, spacing: 16) {
                    Text("What Happens Next?")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    VStack(spacing: 12) {
                        HStack(alignment: .top, spacing: 16) {
                            Circle()
                                .fill(Color(hex: "#3366CC").opacity(0.1))
                                .frame(width: 32, height: 32)
                                .overlay(
                                    Text("1")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(Color(hex: "#3366CC"))
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Document Verification")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text("We'll verify your Emirates ID and income documents")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                        }

                        HStack(alignment: .top, spacing: 16) {
                            Circle()
                                .fill(Color(hex: "#3366CC").opacity(0.1))
                                .frame(width: 32, height: 32)
                                .overlay(
                                    Text("2")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(Color(hex: "#3366CC"))
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Credit Assessment")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text("Your credit score and history will be evaluated")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                        }

                        HStack(alignment: .top, spacing: 16) {
                            Circle()
                                .fill(Color(hex: "#3366CC").opacity(0.1))
                                .frame(width: 32, height: 32)
                                .overlay(
                                    Text("3")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(Color(hex: "#3366CC"))
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Final Decision")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                Text("You'll receive a notification with the decision")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                        }
                    }
                }
                .padding(24)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                .padding(.horizontal)

                // Action Buttons
                VStack(spacing: 12) {
                    Button(action: {}) {
                        Text("Track Application Status")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color(hex: "#3366CC"))
                            .cornerRadius(12)
                    }

                    Button(action: {}) {
                        Text("Back to Home")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#3366CC"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                            )
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 32)

                Spacer()
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Application Status")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DealCategoryView: View {
    let title: String

    let sampleDeals = [
        ("50% OFF at Top Restaurants", "Valid until Dec 31, 2024", "restaurant.fill", Color(hex: "#F6AD55")),
        ("2 for 1 Movie Tickets", "Valid on weekends", "film.fill", Color(hex: "#9F7AEA")),
        ("30% OFF Spa Services", "Exclusive for card holders", "sparkles", Color(hex: "#48BB78")),
        ("Free Coffee with Breakfast", "At selected cafes", "cup.and.saucer.fill", Color(hex: "#ED8936")),
        ("20% OFF Fashion Brands", "Online and in-store", "bag.fill", Color(hex: "#E53E3E")),
        ("Buy 1 Get 1 Free Desserts", "Valid daily 2-5 PM", "birthday.cake.fill", Color(hex: "#D53F8C"))
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("\(title) Deals")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Text("Exclusive offers for Digital Bank customers")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))
                }
                .padding(.top, 8)

                // Deals List
                ForEach(sampleDeals.indices, id: \.self) { index in
                    let deal = sampleDeals[index]
                    NavigationLink(destination: DealDetailView(
                        title: deal.0,
                        description: deal.1,
                        category: title
                    )) {
                        HStack(spacing: 16) {
                            // Icon
                            Circle()
                                .fill(deal.3.opacity(0.15))
                                .frame(width: 60, height: 60)
                                .overlay(
                                    Image(systemName: deal.2)
                                        .font(.system(size: 26))
                                        .foregroundColor(deal.3)
                                )

                            // Deal Info
                            VStack(alignment: .leading, spacing: 6) {
                                Text(deal.0)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))
                                    .lineLimit(2)

                                Text(deal.1)
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))

                                HStack(spacing: 4) {
                                    Image(systemName: "clock.fill")
                                        .font(.system(size: 10))
                                        .foregroundColor(Color(hex: "#F6AD55"))
                                    Text("Limited time")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundColor(Color(hex: "#F6AD55"))
                                }
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#CBD5E0"))
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle(title)
    }
}

struct DealDetailView: View {
    let title: String
    let description: String
    let category: String

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Deal Image Placeholder
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#3366CC"),
                            Color(hex: "#5B86E5")
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    VStack(spacing: 12) {
                        Image(systemName: "tag.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white.opacity(0.9))

                        Text("50% OFF")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .frame(height: 200)
                .cornerRadius(0)

                VStack(spacing: 20) {
                    // Deal Title
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(category)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color(hex: "#3366CC"))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(hex: "#3366CC").opacity(0.1))
                                .cornerRadius(6)

                            Spacer()

                            HStack(spacing: 4) {
                                Image(systemName: "clock.fill")
                                    .font(.system(size: 11))
                                Text("Valid until Dec 31, 2024")
                                    .font(.system(size: 12))
                            }
                            .foregroundColor(Color(hex: "#718096"))
                        }

                        Text(title)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))
                            .padding(.top, 4)

                        Text(description)
                            .font(.system(size: 15))
                            .foregroundColor(Color(hex: "#718096"))
                    }
                    .padding(.horizontal)

                    // Deal Details Card
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Deal Details")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        VStack(alignment: .leading, spacing: 12) {
                            DealDetailRow(icon: "percent", title: "Discount", value: "50% OFF")
                            DealDetailRow(icon: "calendar", title: "Valid Until", value: "Dec 31, 2024")
                            DealDetailRow(icon: "clock", title: "Time", value: "All Day")
                            DealDetailRow(icon: "creditcard.fill", title: "Payment", value: "Digital Bank Card")
                            DealDetailRow(icon: "mappin.circle.fill", title: "Locations", value: "All Participating Outlets")
                        }
                    }
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                    .padding(.horizontal)

                    // Terms & Conditions
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Terms & Conditions")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        VStack(alignment: .leading, spacing: 8) {
                            TermRow(text: "Valid for Digital Bank cardholders only")
                            TermRow(text: "Cannot be combined with other offers")
                            TermRow(text: "Subject to availability")
                            TermRow(text: "Offer valid at participating locations")
                            TermRow(text: "Management reserves the right to change terms")
                        }
                    }
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                    .padding(.horizontal)

                    // Redeem Button
                    NavigationLink(destination: RedemptionInstructionsView(dealTitle: title)) {
                        Text("Redeem This Offer")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color(hex: "#3366CC"))
                            .cornerRadius(12)
                            .shadow(color: Color(hex: "#3366CC").opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Deal Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DealDetailRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "#3366CC"))
                .frame(width: 24)

            Text(title)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "#718096"))

            Spacer()

            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#2D3748"))
        }
    }
}

struct TermRow: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(Color(hex: "#3366CC"))
                .frame(width: 4, height: 4)
                .padding(.top, 6)

            Text(text)
                .font(.system(size: 13))
                .foregroundColor(Color(hex: "#718096"))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct RedemptionInstructionsView: View {
    let dealTitle: String

    let steps = [
        ("Show Your Card", "Present your Digital Bank card at the participating outlet", "creditcard.fill"),
        ("Inform the Staff", "Let them know you're redeeming the Digital Bank offer", "person.2.fill"),
        ("Make Your Purchase", "Complete your transaction as usual", "cart.fill"),
        ("Enjoy Your Discount", "The discount will be applied automatically", "checkmark.circle.fill")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    Circle()
                        .fill(Color(hex: "#3366CC").opacity(0.1))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(Color(hex: "#3366CC"))
                        )

                    Text("How to Redeem")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Text("Follow these simple steps to redeem your offer")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .padding(.top, 20)

                // Steps
                VStack(spacing: 20) {
                    ForEach(steps.indices, id: \.self) { index in
                        let step = steps[index]
                        HStack(alignment: .top, spacing: 16) {
                            // Step Number
                            ZStack {
                                Circle()
                                    .fill(Color(hex: "#3366CC"))
                                    .frame(width: 40, height: 40)

                                Text("\(index + 1)")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }

                            // Step Content
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(step.0)
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(Color(hex: "#2D3748"))

                                    Spacer()

                                    Image(systemName: step.2)
                                        .font(.system(size: 20))
                                        .foregroundColor(Color(hex: "#3366CC"))
                                }

                                Text(step.1)
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#718096"))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.vertical, 4)
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                    }
                }
                .padding(.horizontal)

                // Important Notes
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: "#F6AD55"))

                        Text("Important Notes")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        NoteRow(text: "Offer valid only at participating outlets")
                        NoteRow(text: "Card must be swiped for discount to apply")
                        NoteRow(text: "Cannot be combined with other offers")
                        NoteRow(text: "Check offer expiry date before redeeming")
                    }
                }
                .padding(16)
                .background(Color(hex: "#FFF5E6"))
                .cornerRadius(12)
                .padding(.horizontal)

                // Confirm Button
                NavigationLink(destination: RedemptionConfirmationView(dealTitle: dealTitle)) {
                    Text("I Understand, Proceed")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(12)
                        .shadow(color: Color(hex: "#3366CC").opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Redemption Steps")
    }
}

struct NoteRow: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(Color(hex: "#F6AD55"))
                .frame(width: 4, height: 4)
                .padding(.top, 6)

            Text(text)
                .font(.system(size: 13))
                .foregroundColor(Color(hex: "#744210"))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct RedemptionConfirmationView: View {
    let dealTitle: String

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Spacer()
                    .frame(height: 60)

                // Success Icon
                Circle()
                    .fill(Color(hex: "#48BB78").opacity(0.1))
                    .frame(width: 120, height: 120)
                    .overlay(
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 70))
                            .foregroundColor(Color(hex: "#48BB78"))
                    )

                VStack(spacing: 12) {
                    Text("Offer Ready to Redeem!")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))
                        .multilineTextAlignment(.center)

                    Text("Show this screen at the participating outlet to redeem your offer")
                        .font(.system(size: 15))
                        .foregroundColor(Color(hex: "#718096"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                // QR Code Placeholder
                VStack(spacing: 16) {
                    Text("Redemption Code")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white)
                            .frame(width: 200, height: 200)

                        VStack(spacing: 12) {
                            Image(systemName: "qrcode")
                                .font(.system(size: 120))
                                .foregroundColor(Color(hex: "#2D3748"))

                            Text("DB\(Int.random(in: 100000...999999))")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Color(hex: "#3366CC"))
                                .tracking(2)
                        }
                    }
                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
                }

                // Offer Details Card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Offer Details")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: "#2D3748"))
                        Spacer()
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Offer:")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))
                            Spacer()
                            Text(dealTitle)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "#2D3748"))
                                .multilineTextAlignment(.trailing)
                        }

                        HStack {
                            Text("Valid Until:")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))
                            Spacer()
                            Text("Dec 31, 2024")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }

                        HStack {
                            Text("Generated:")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#718096"))
                            Spacer()
                            Text(Date(), style: .date)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                .padding(.horizontal)

                // Action Buttons
                VStack(spacing: 12) {
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 16))
                            Text("Share Offer")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(12)
                    }

                    Button(action: {}) {
                        HStack {
                            Image(systemName: "bookmark")
                                .font(.system(size: 16))
                            Text("Save to My Offers")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(Color(hex: "#3366CC"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.white)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 32)

                Spacer()
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Redeem Offer")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ProductCatalogView: View {
    var body: some View {
        NavigationLink(destination: ProductDetailView()) {
            Text("Browse Products")
        }
        .navigationTitle("Products")
    }
}

struct ProductDetailView: View {
    var body: some View {
        NavigationLink(destination: ProductApplicationView()) {
            Text("Product Details")
        }
        .navigationTitle("Product")
    }
}

struct ProductApplicationView: View {
    var body: some View {
        NavigationLink(destination: ProductConfirmationView()) {
            Text("Apply/Purchase Product")
        }
        .navigationTitle("Application")
    }
}

struct ProductConfirmationView: View {
    var body: some View {
        Text("Application Confirmed")
            .navigationTitle("Confirmation")
    }
}

struct ToolView: View {
    let title: String

    @State private var loanAmount = ""
    @State private var interestRate = ""
    @State private var loanTerm = ""
    @State private var selectedTerm = "Years"

    let termOptions = ["Years", "Months"]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    Circle()
                        .fill(Color(hex: "#3366CC").opacity(0.1))
                        .frame(width: 70, height: 70)
                        .overlay(
                            Image(systemName: "chart.bar.fill")
                                .font(.system(size: 32))
                                .foregroundColor(Color(hex: "#3366CC"))
                        )

                    Text("\(title) Calculator")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Text("Calculate your monthly payments and total interest")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .padding(.top, 20)

                // Input Fields
                VStack(spacing: 20) {
                    // Loan Amount
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Loan Amount")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        HStack {
                            Text("AED")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color(hex: "#718096"))
                                .padding(.leading, 16)

                            TextField("Enter amount", text: $loanAmount)
                                .keyboardType(.numberPad)
                                .font(.system(size: 16))
                                .padding(.vertical, 16)
                                .padding(.trailing, 16)
                        }
                        .background(Color(hex: "#F7FAFC"))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                        )
                    }

                    // Interest Rate
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Interest Rate")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        HStack {
                            TextField("Enter rate", text: $interestRate)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 16))
                                .padding(.vertical, 16)
                                .padding(.leading, 16)

                            Text("%")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color(hex: "#718096"))
                                .padding(.trailing, 16)
                        }
                        .background(Color(hex: "#F7FAFC"))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                        )
                    }

                    // Loan Term
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Loan Term")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        HStack(spacing: 12) {
                            TextField("Enter term", text: $loanTerm)
                                .keyboardType(.numberPad)
                                .font(.system(size: 16))
                                .padding(.vertical, 16)
                                .padding(.horizontal, 16)
                                .background(Color(hex: "#F7FAFC"))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                                )
                                .frame(maxWidth: .infinity)

                            // Term Selector
                            HStack(spacing: 8) {
                                ForEach(termOptions, id: \.self) { option in
                                    Button(action: {
                                        selectedTerm = option
                                    }) {
                                        Text(option)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(selectedTerm == option ? .white : Color(hex: "#2D3748"))
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 12)
                                            .background(selectedTerm == option ? Color(hex: "#3366CC") : Color(hex: "#F7FAFC"))
                                            .cornerRadius(10)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(selectedTerm == option ? Color(hex: "#3366CC") : Color(hex: "#E2E8F0"), lineWidth: 1)
                                            )
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                .padding(.horizontal)

                // Quick Amount Buttons
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Select")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(["50,000", "100,000", "250,000", "500,000", "750,000", "1,000,000"], id: \.self) { amount in
                            Button(action: {
                                loanAmount = amount.replacingOccurrences(of: ",", with: "")
                            }) {
                                Text("AED \(amount)")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color(hex: "#3366CC"))
                                    .padding(.vertical, 12)
                                    .frame(maxWidth: .infinity)
                                    .background(Color(hex: "#3366CC").opacity(0.1))
                                    .cornerRadius(10)
                            }
                        }
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                .padding(.horizontal)

                // Calculate Button
                NavigationLink(destination: CalculationResultsView(
                    loanAmount: loanAmount,
                    interestRate: interestRate,
                    loanTerm: loanTerm
                )) {
                    Text("Calculate")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(12)
                        .shadow(color: Color(hex: "#3366CC").opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .padding(.vertical)
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("\(title) Calculator")
    }
}

struct CalculationResultsView: View {
    let loanAmount: String
    let interestRate: String
    let loanTerm: String

    var monthlyPayment: String {
        guard let principal = Double(loanAmount),
              let rate = Double(interestRate),
              let term = Double(loanTerm) else {
            return "0"
        }

        let monthlyRate = rate / 100 / 12
        let numberOfPayments = term * 12
        let payment = principal * (monthlyRate * pow(1 + monthlyRate, numberOfPayments)) / (pow(1 + monthlyRate, numberOfPayments) - 1)

        return String(format: "%.0f", payment)
    }

    var totalAmount: String {
        guard let monthly = Double(monthlyPayment),
              let term = Double(loanTerm) else {
            return "0"
        }

        let total = monthly * term * 12
        return String(format: "%.0f", total)
    }

    var totalInterest: String {
        guard let total = Double(totalAmount),
              let principal = Double(loanAmount) else {
            return "0"
        }

        let interest = total - principal
        return String(format: "%.0f", interest)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Success Icon
                Circle()
                    .fill(Color(hex: "#48BB78").opacity(0.1))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(Color(hex: "#48BB78"))
                    )
                    .padding(.top, 20)

                Text("Your Calculation Results")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Color(hex: "#2D3748"))

                // Monthly Payment Card
                VStack(spacing: 16) {
                    Text("Monthly Payment")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#718096"))

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("AED")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color(hex: "#2D3748"))

                        Text(monthlyPayment)
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(Color(hex: "#3366CC"))
                    }

                    Text("per month for \(loanTerm) years")
                        .font(.system(size: 13))
                        .foregroundColor(Color(hex: "#718096"))
                }
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#3366CC").opacity(0.05),
                            Color(hex: "#5B86E5").opacity(0.05)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(hex: "#3366CC").opacity(0.2), lineWidth: 2)
                )
                .padding(.horizontal)

                // Payment Breakdown
                VStack(alignment: .leading, spacing: 16) {
                    Text("Payment Breakdown")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    VStack(spacing: 14) {
                        HStack {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color(hex: "#3366CC"))
                                    .frame(width: 10, height: 10)
                                Text("Loan Amount")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            Spacer()
                            Text("AED \(loanAmount)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }

                        HStack {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color(hex: "#F6AD55"))
                                    .frame(width: 10, height: 10)
                                Text("Total Interest")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#718096"))
                            }
                            Spacer()
                            Text("AED \(totalInterest)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))
                        }

                        Divider()

                        HStack {
                            Text("Total Amount Payable")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Color(hex: "#2D3748"))
                            Spacer()
                            Text("AED \(totalAmount)")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(Color(hex: "#3366CC"))
                        }
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                .padding(.horizontal)

                // Loan Details
                VStack(alignment: .leading, spacing: 16) {
                    Text("Loan Details")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    VStack(spacing: 12) {
                        DetailInfoRow(title: "Interest Rate", value: "\(interestRate)% p.a.")
                        DetailInfoRow(title: "Loan Term", value: "\(loanTerm) years")
                        DetailInfoRow(title: "Number of Payments", value: String(format: "%.0f", (Double(loanTerm) ?? 0) * 12))
                        DetailInfoRow(title: "Payment Frequency", value: "Monthly")
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                .padding(.horizontal)

                // Visual Breakdown
                VStack(alignment: .leading, spacing: 12) {
                    Text("Payment Distribution")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    GeometryReader { geometry in
                        HStack(spacing: 0) {
                            let principalPercent = (Double(loanAmount) ?? 0) / (Double(totalAmount) ?? 1)
                            let interestPercent = 1.0 - principalPercent

                            Rectangle()
                                .fill(Color(hex: "#3366CC"))
                                .frame(width: geometry.size.width * principalPercent)

                            Rectangle()
                                .fill(Color(hex: "#F6AD55"))
                                .frame(width: geometry.size.width * interestPercent)
                        }
                    }
                    .frame(height: 40)
                    .cornerRadius(8)

                    HStack(spacing: 20) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color(hex: "#3366CC"))
                                .frame(width: 12, height: 12)
                            Text("Principal")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#718096"))
                        }

                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color(hex: "#F6AD55"))
                                .frame(width: 12, height: 12)
                            Text("Interest")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#718096"))
                        }
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                .padding(.horizontal)

                // Action Buttons
                VStack(spacing: 12) {
                    NavigationLink(destination: SaveShareView()) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 16))
                            Text("Save & Share Results")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(12)
                    }

                    Button(action: {}) {
                        HStack {
                            Image(systemName: "dollarsign.circle")
                                .font(.system(size: 16))
                            Text("Apply for This Loan")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(Color(hex: "#3366CC"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.white)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: "#3366CC"), lineWidth: 2)
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .padding(.vertical)
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Calculation Results")
    }
}

struct DetailInfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "#718096"))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#2D3748"))
        }
    }
}

struct SaveShareView: View {
    @State private var showSaveConfirmation = false

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Spacer()
                    .frame(height: 40)

                // Icon
                Circle()
                    .fill(Color(hex: "#3366CC").opacity(0.1))
                    .frame(width: 100, height: 100)
                    .overlay(
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 50))
                            .foregroundColor(Color(hex: "#3366CC"))
                    )

                VStack(spacing: 12) {
                    Text("Save & Share")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(Color(hex: "#2D3748"))

                    Text("Save your calculation results or share them with others")
                        .font(.system(size: 15))
                        .foregroundColor(Color(hex: "#718096"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                // Save Options
                VStack(spacing: 16) {
                    Button(action: {
                        showSaveConfirmation = true
                    }) {
                        HStack(spacing: 16) {
                            Circle()
                                .fill(Color(hex: "#48BB78").opacity(0.1))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Image(systemName: "folder.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(Color(hex: "#48BB78"))
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Save to My Documents")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text("Keep a copy for your records")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#CBD5E0"))
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                    }

                    Button(action: {}) {
                        HStack(spacing: 16) {
                            Circle()
                                .fill(Color(hex: "#3366CC").opacity(0.1))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Image(systemName: "envelope.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(Color(hex: "#3366CC"))
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Email Results")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text("Send via email as PDF")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#CBD5E0"))
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                    }

                    Button(action: {}) {
                        HStack(spacing: 16) {
                            Circle()
                                .fill(Color(hex: "#F6AD55").opacity(0.1))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Image(systemName: "square.and.arrow.up.on.square.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(Color(hex: "#F6AD55"))
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Share via Message")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text("Send to your contacts")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#CBD5E0"))
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                    }

                    Button(action: {}) {
                        HStack(spacing: 16) {
                            Circle()
                                .fill(Color(hex: "#9F7AEA").opacity(0.1))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Image(systemName: "arrow.down.doc.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(Color(hex: "#9F7AEA"))
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Download as PDF")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#2D3748"))

                                Text("Save to your device")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "#718096"))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#CBD5E0"))
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                    }
                }
                .padding(.horizontal)

                // Done Button
                Button(action: {}) {
                    Text("Done")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(hex: "#3366CC"))
                        .cornerRadius(12)
                        .shadow(color: Color(hex: "#3366CC").opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal)
                .padding(.bottom, 32)

                Spacer()
            }
        }
        .background(Color(hex: "#F7FAFC"))
        .navigationTitle("Save & Share")
        .alert("Saved Successfully", isPresented: $showSaveConfirmation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your calculation results have been saved to My Documents")
        }
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
