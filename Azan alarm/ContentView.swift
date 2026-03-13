import SwiftUI
import UserNotifications
import Combine

struct PrayerTime: Identifiable {
    let id = UUID()
    let name: String
    var time: Date
    var isEnabled: Bool
}

class AzanViewModel: ObservableObject {
    @Published var prayerTimes: [PrayerTime] = [
        PrayerTime(name: "Fajr",    time: Calendar.current.date(bySettingHour: 5,  minute: 0,  second: 0, of: Date())!, isEnabled: true),
        PrayerTime(name: "Dhuhr",   time: Calendar.current.date(bySettingHour: 12, minute: 0,  second: 0, of: Date())!, isEnabled: true),
        PrayerTime(name: "Asr",     time: Calendar.current.date(bySettingHour: 15, minute: 30, second: 0, of: Date())!, isEnabled: true),
        PrayerTime(name: "Maghrib", time: Calendar.current.date(bySettingHour: 18, minute: 0,  second: 0, of: Date())!, isEnabled: true),
        PrayerTime(name: "Isha",    time: Calendar.current.date(bySettingHour: 20, minute: 0,  second: 0, of: Date())!, isEnabled: true),
    ]

    @Published var saved = false

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func scheduleAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        for prayer in prayerTimes where prayer.isEnabled {
            scheduleAzan(for: prayer)
        }
        DispatchQueue.main.async {
            self.saved = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.saved = false
            }
        }
    }

    private func scheduleAzan(for prayer: PrayerTime) {
        let content = UNMutableNotificationContent()
        content.title = prayer.name
        content.body  = "Dags för bön — Allahu Akbar"
        content.sound = UNNotificationSound(named: UNNotificationSoundName("azan.mp3"))

        let components = Calendar.current.dateComponents([.hour, .minute], from: prayer.time)
        let trigger    = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request    = UNNotificationRequest(identifier: prayer.name, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { _ in }
    }
}

struct PrayerRow: View {
    @Binding var prayer: PrayerTime

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(prayer.name)
                    .font(.headline)
                    .foregroundColor(prayer.isEnabled ? .primary : .gray)
                DatePicker("", selection: $prayer.time, displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .opacity(prayer.isEnabled ? 1 : 0.4)
                    .disabled(!prayer.isEnabled)
            }

            Spacer()

            Toggle("", isOn: $prayer.isEnabled)
                .labelsHidden()
                .tint(.green)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 16)
        .background(Color(.systemBackground))
    }
}

struct ContentView: View {
    @StateObject private var viewModel = AzanViewModel()

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {

                List {

                    // QURAN VERS
                    Section {
                        VStack(spacing: 10) {
                            Text("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ")
                                .font(.system(size: 22, weight: .medium))
                                .multilineTextAlignment(.center)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 8)

                            Text("الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ")
                                .font(.system(size: 20, weight: .regular))
                                .multilineTextAlignment(.center)
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity)

                            Text("سورة الفاتحة")
                                .font(.caption)
                                .foregroundColor(.gray)
                                .padding(.bottom, 8)
                        }
                        .listRowBackground(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray6))
                                .padding(.horizontal, 4)
                        )
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))

                    // BÖNETIDER
                    Section {
                        ForEach($viewModel.prayerTimes) { $prayer in
                            PrayerRow(prayer: $prayer)
                                .listRowInsets(EdgeInsets())
                                .listRowSeparatorTint(Color(.systemGray5))
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .padding(.bottom, 100)

                // SAVE KNAPP
                VStack(spacing: 0) {
                    Divider()
                    Button(action: {
                        viewModel.scheduleAll()
                    }) {
                        HStack(spacing: 10) {
                            Image(systemName: viewModel.saved ? "checkmark" : "bell.fill")
                                .font(.system(size: 16, weight: .semibold))
                            Text(viewModel.saved ? "Saved!" : "Save Alarms")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(viewModel.saved ? Color.gray : Color.green)
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    }
                    .background(Color(.systemBackground))
                }
            }
            .navigationTitle("Azan Alarm")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            viewModel.requestPermission()
        }
    }
}
