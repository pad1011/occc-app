import SwiftUI

// MARK: - Dining View
struct DiningView: View {
    @EnvironmentObject var translationManager: TranslationManager

    private func openURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }

    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Premium Partner Header with Action
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.occcOrange.opacity(0.1))
                                    .frame(width: 54, height: 54)
                                Image(systemName: "fork.knife.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.occcOrange)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Sodexo Live!")
                                    .font(.headline)
                                    .foregroundColor(.occcGray)
                                Text(translationManager.t("Official Food & Beverage Partner"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.occcOrange)
                        }

                        Text(translationManager.t("The OCCC features 60+ distinct retail dining options with vegan, vegetarian, and gluten-free choices. From classic American BBQ to international cuisines."))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineSpacing(4)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(24)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        openURL("https://www.occc.net/Attendee/Amenities")
                    }
                    .padding(.horizontal)

                    // Cashless Notice
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.1))
                                .frame(width: 44, height: 44)
                            Image(systemName: "creditcard.fill")
                                .foregroundColor(.blue)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(translationManager.t("Cashless Facility"))
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.occcGray)
                            Text(translationManager.t("Visa, Mastercard, AMEX, Discover, Apple Pay, Google Pay"))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding(18)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.03), radius: 8, y: 4)
                    .padding(.horizontal)

                    // Dietary Options
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Dietary Options"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 24)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                DietaryChip(icon: "leaf.fill", label: "Vegan", color: .green)
                                DietaryChip(icon: "carrot.fill", label: "Vegetarian", color: .orange)
                                DietaryChip(icon: "wheat.bundle.slash.fill", label: "Gluten-Free", color: .purple)
                                DietaryChip(icon: "heart.fill", label: "Healthy", color: .pink)
                                DietaryChip(icon: "allergens", label: "Allergy-Friendly", color: .blue)
                            }
                            .padding(.horizontal, 24)
                        }
                    }

                    // Full-Service Dining
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Full-Service Dining"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 24)

                        VStack(spacing: 12) {
                            DiningInfoCard(
                                icon: "cup.and.saucer.fill",
                                title: "Gary Sain Café",
                                location: "West Building, Level 2",
                                description: "Full-service restaurant with table seating, diverse menu options",
                                color: .brown
                            )

                            DiningInfoCard(
                                icon: "fork.knife",
                                title: "Northside Restaurant",
                                location: "North Concourse",
                                description: "Full-service dining, bar, and grab-and-go options",
                                color: .occcOrange
                            )

                            DiningInfoCard(
                                icon: "fork.knife",
                                title: "Southside Restaurant",
                                location: "South Concourse",
                                description: "Full-service dining with diverse menu selections",
                                color: .occcDarkOrange
                            )
                        }
                        .padding(.horizontal)

                        // View Menu Button
                        HStack {
                            Image(systemName: "menucard.fill")
                            Text(translationManager.t("View Full Menus & Hours"))
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.brown)
                        .padding(16)
                        .background(Color.brown.opacity(0.1))
                        .cornerRadius(12)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            openURL("https://view.publitas.com/orange-county-convention-center/centerplate-retail-concepts/")
                        }
                        .padding(.horizontal)
                    }

                    // Quick Service Options
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Available Cuisines"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 24)

                        // Cuisine types as info chips (visual indicators)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                CuisineInfoChip(icon: "flame.fill", label: "BBQ", color: .red)
                                CuisineInfoChip(icon: "birthday.cake.fill", label: "Deli", color: .yellow)
                                CuisineInfoChip(icon: "circle.grid.3x3.fill", label: "Pizza", color: .green)
                                CuisineInfoChip(icon: "wok.fill", label: "Asian", color: .orange)
                                CuisineInfoChip(icon: "leaf.fill", label: "Greek", color: .cyan)
                                CuisineInfoChip(icon: "cup.and.saucer.fill", label: "Coffee", color: .brown)
                                CuisineInfoChip(icon: "takeoutbag.and.cup.and.straw.fill", label: "Burgers", color: .red)
                            }
                            .padding(.horizontal, 24)
                        }

                        // View Full Menu Button
                        HStack {
                            Image(systemName: "menucard.fill")
                            VStack(alignment: .leading, spacing: 2) {
                                Text(translationManager.t("View Dining Portfolio"))
                                    .fontWeight(.semibold)
                                Text(translationManager.t("62 concepts with locations & menus"))
                                    .font(.caption)
                                    .opacity(0.9)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                        }
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .padding(16)
                        .background(
                            LinearGradient(colors: [.occcOrange, .occcDarkOrange], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(16)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            openURL("https://view.publitas.com/orange-county-convention-center/centerplate-retail-concepts/")
                        }
                        .padding(.horizontal)
                    }

                    // Catering Services
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Catering & Group Orders"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 24)

                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.purple.opacity(0.1))
                                    .frame(width: 50, height: 50)
                                Image(systemName: "person.3.fill")
                                    .foregroundColor(.purple)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(translationManager.t("Event Catering"))
                                    .font(.headline)
                                    .foregroundColor(.occcGray)
                                Text(translationManager.t("Sodexo Live provides catering for meetings, events, and large groups"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.leading)
                            }

                            Spacer()

                            Image(systemName: "arrow.right.circle.fill")
                                .font(.title2)
                                .foregroundColor(.purple)
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.04), radius: 8, y: 4)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            openURL("https://www.occc.net/Planner/Service-Partners/Food-Beverage")
                        }
                        .padding(.horizontal)
                    }

                    // Contact
                    VStack(alignment: .leading, spacing: 12) {
                        Text(translationManager.t("Questions?"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 24)

                        HStack(spacing: 12) {
                            HStack {
                                Image(systemName: "phone.fill")
                                Text(translationManager.t("Call OCCC"))
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.occcOrange)
                            .cornerRadius(12)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if let url = URL(string: "tel:4076859800") {
                                    UIApplication.shared.open(url)
                                }
                            }

                            HStack {
                                Image(systemName: "globe")
                                Text(translationManager.t("View Online"))
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.occcOrange)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.occcOrange.opacity(0.1))
                            .cornerRadius(12)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if let url = URL(string: "https://www.occc.net/Attendee/Amenities") {
                                    UIApplication.shared.open(url)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    Color.clear.frame(height: 100)
                }
                .padding(.vertical)
            }
        }
        .navigationTitle(translationManager.t("Food & Dining"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Supporting Views
struct DietaryChip: View {
    let icon: String
    let label: String
    let color: Color
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
            Text(translationManager.t(label))
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(color.opacity(0.1))
        .cornerRadius(20)
    }
}

struct DiningInfoCard: View {
    let icon: String
    let title: String
    let location: String
    let description: String
    let color: Color
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(translationManager.t(title))
                    .font(.headline)
                    .foregroundColor(.occcGray)
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.caption2)
                    Text(translationManager.t(location))
                }
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(color)
                Text(translationManager.t(description))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, y: 3)
    }
}

struct CuisineInfoChip: View {
    let icon: String
    let label: String
    let color: Color
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
            Text(translationManager.t(label))
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(color.opacity(0.1))
        .cornerRadius(20)
    }
}

#Preview {
    NavigationStack {
        DiningView()
            .environmentObject(TranslationManager())
    }
}
