import SwiftUI

// MARK: - Parking Detail View
struct ParkingDetailView: View {
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Important Notice (Premium)
                    HStack(spacing: 16) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundColor(.blue)
                            .font(.title2)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(translationManager.t("First-Come, First-Served"))
                                .font(.headline)
                                .foregroundColor(.occcGray)
                            Text(translationManager.t("Parking is available on a first-come basis. LED message signs will guide you to the closest available event parking. No overnight parking permitted."))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
                    .padding(.horizontal)

                    // Payment Info Card
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            ZStack {
                                Circle()
                                    .fill(Color.occcOrange.opacity(0.1))
                                    .frame(width: 44, height: 44)
                                Image(systemName: "creditcard.fill")
                                    .foregroundColor(.occcOrange)
                            }

                            Text(translationManager.t("Cashless Facility"))
                                .font(.headline)
                                .foregroundColor(.occcGray)
                        }

                        Text(translationManager.t("The OCCC is a cashless facility. We accept: Visa, Mastercard, AMEX, Discover, Apple Pay, and Google Pay."))
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        HStack {
                            Image(systemName: "arrow.down.doc.fill")
                            Text(translationManager.t("Download Receipt"))
                        }
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.occcOrange)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.occcOrange.opacity(0.1))
                        .cornerRadius(12)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if let url = URL(string: "https://www.occc.net/parking") {
                                UIApplication.shared.open(url)
                            }
                        }
                    }
                    .padding(24)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
                    .padding(.horizontal)

                    // Parking Locations Header
                    Text(translationManager.t("Parking Locations"))
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.occcGray)
                        .padding(.horizontal, 24)
                        .padding(.top, 8)

                    // Parking Lots Scrollable/List
                    VStack(spacing: 16) {
                        ParkingLotCard(
                            name: "West Building",
                            address: "9800 International Drive",
                            access: "Via Exhibit Drive, Convention Way, or West Entrance Drive",
                            standardPrice: "$20.00*",
                            oversizedPrice: "$40.00*"
                        )

                        ParkingLotCard(
                            name: "North-South Building",
                            address: "9400 Universal Blvd",
                            access: "Universal Boulevard (recommended) or International Drive",
                            standardPrice: "$20.00*",
                            oversizedPrice: "$40.00*"
                        )

                        ParkingLotCard(
                            name: "Destination Parkway Garage",
                            address: "Destination Parkway",
                            access: "Located near the North-South Building",
                            standardPrice: "$20.00*",
                            oversizedPrice: "$"
                        )

                        Text(translationManager.t("*Prices are plus tax and may vary by event."))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }

                    // EV Charging Feature Card
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            ZStack {
                                Circle()
                                    .fill(Color.green.opacity(0.1))
                                    .frame(width: 44, height: 44)
                                Image(systemName: "bolt.car.fill")
                                    .foregroundColor(.green)
                            }
                            VStack(alignment: .leading) {
                                Text(translationManager.t("EV Charging Stations"))
                                    .font(.headline)
                                Text(translationManager.t("11 stations throughout campus"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }

                        VStack(spacing: 10) {
                            EVChargingLocationRow(location: "West Hall D exterior", count: 4)
                            EVChargingLocationRow(location: "North-South Parking Lot", count: 3)
                            EVChargingLocationRow(location: "South Hall A exterior", count: 2)
                        }
                        .padding(12)
                        .background(Color.green.opacity(0.05))
                        .cornerRadius(16)

                        Text(translationManager.t("Free charging • Parking rates apply"))
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                    .padding(24)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
                    .padding(.horizontal)

                    // Contact Card
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Parking Questions?"))
                            .font(.headline)
                            .foregroundColor(.occcGray)

                        HStack(spacing: 12) {
                            Button {
                                if let url = URL(string: "tel:4076855825") {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "phone.fill")
                                    Text(translationManager.t("Call"))
                                }
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.occcOrange)
                                .cornerRadius(12)
                            }
                            .buttonStyle(.plain)

                            Button {
                                if let url = URL(string: "mailto:Parking@occc.net") {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "envelope.fill")
                                    Text(translationManager.t("Email"))
                                }
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.occcOrange)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.occcOrange.opacity(0.1))
                                .cornerRadius(12)
                            }
                            .buttonStyle(.plain)
                        }

                        Text("Parking@occc.net • (407) 685-5825")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(24)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
                    .padding(.horizontal)

                    Color.clear.frame(height: 100)
                }
                .padding(.vertical)
            }
        }
        .navigationTitle(translationManager.t("Parking"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Supporting Views
struct EVChargingLocationRow: View {
    let location: String
    let count: Int
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            Image(systemName: "ev.plug.dc.ccs1")
                .foregroundColor(.green)
                .font(.caption2)
            Text(translationManager.t(location))
                .font(.caption)
                .foregroundColor(.occcGray)
            Spacer()
            Text("\(count)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.green)
        }
    }
}

struct ParkingLotCard: View {
    let name: String
    let address: String
    let access: String
    let standardPrice: String
    let oversizedPrice: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                ZStack {
                    Circle()
                        .fill(Color.occcOrange.opacity(0.1))
                        .frame(width: 38, height: 38)
                    Image(systemName: "car.fill")
                        .font(.subheadline)
                        .foregroundColor(.occcOrange)
                }

                Text(translationManager.t(name))
                    .font(.headline)
                    .foregroundColor(.occcGray)

                Spacer()

                Text(standardPrice)
                    .font(.headline)
                    .foregroundColor(.occcOrange)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(translationManager.t(address))
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.occcGray.opacity(0.8))

                Text(translationManager.t(access))
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            HStack {
                HStack(spacing: 4) {
                    Text(translationManager.t("Oversized:"))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(oversizedPrice)
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.occcGray)
                }

                Spacer()

                Button {
                    let addressForMaps = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                    if let url = URL(string: "maps://?address=\(addressForMaps),Orlando,FL") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "safari.fill")
                        Text(translationManager.t("Directions"))
                    }
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.occcGray)
                    .cornerRadius(12)
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.04), radius: 8, y: 4)
        .padding(.horizontal)
    }
}

#Preview {
    NavigationStack {
        ParkingDetailView()
            .environmentObject(TranslationManager())
    }
}
