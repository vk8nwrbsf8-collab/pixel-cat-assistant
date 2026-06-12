import PixelCatAssistantCore
import SwiftUI

struct SettingsPanelView: View {
    @ObservedObject var state: AssistantState
    @State private var newTime = "11:00"
    @State private var newDate = Date()
    @State private var newText = ""
    @State private var newRecurrence: RecurrenceType = .once
    @State private var editingId: UUID?

    var body: some View {
        ZStack {
            // ① 像素风格硬阴影（偏移黑色矩形，在内容层之下）
            RoundedRectangle(cornerRadius: 8)
                .fill(.black)
                .offset(x: 6, y: 6)

            // ② 白色背景 + 圆角裁剪（内容层）
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        catProfile
                        desktopBehavior
                        sedentarySettings
                        reminders
                        addReminderForm
                    }
                    .padding(14)
                }
            }
            .font(.system(size: 13, weight: .medium, design: .monospaced))
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            // ③ 描边层（strokeBorder 向内绘制，单独一层盖在内容上，不受 clipShape 影响）
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(.black, lineWidth: 4)
        }
    }

    private var header: some View {
        HStack {
            Image(systemName: "clock")
                .font(.system(size: 18, weight: .black))
            Text("Settings")
                .font(.system(size: 20, weight: .black, design: .monospaced))
                .textCase(.uppercase)
            Spacer()
            Button {
                state.closeSettings()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(Color.white)
        .overlay(alignment: .bottom) {
            Rectangle().fill(.black).frame(height: 4)
        }
    }

    private var catProfile: some View {
        PixelSection(title: "Cat Profile", color: Color(red: 0.90, green: 0.99, blue: 0.92)) {
            TextField("Cat Name", text: $state.catName)
                .textFieldStyle(PixelTextFieldStyle())
                .onChange(of: state.catName) { value in
                    if value.count > 15 {
                        state.catName = String(value.prefix(15))
                    }
                }
            Picker("Cat Skin", selection: $state.catSkin) {
                ForEach(CatSkin.allCases) { skin in
                    Text(skin.label).tag(skin)
                }
            }
            .pickerStyle(.menu)
            .pixelControlFrame()
        }
    }

    private var desktopBehavior: some View {
        PixelSection(title: "Desktop Behavior", color: Color(red: 0.93, green: 0.96, blue: 1.0)) {
            Toggle("Always on top", isOn: $state.alwaysOnTop)
                .toggleStyle(PixelCheckboxStyle())
            VStack(alignment: .leading) {
                Text("Size: \(Int(state.catScale))")
                Slider(value: $state.catScale, in: 3...8, step: 1)
            }
            VStack(alignment: .leading) {
                Text("Opacity: \(Int(state.windowOpacity * 100))%")
                Slider(value: $state.windowOpacity, in: 0.35...1, step: 0.05)
            }
        }
    }

    private var sedentarySettings: some View {
        PixelSection(title: "Sedentary Tracker", color: Color(red: 1.0, green: 0.94, blue: 0.86)) {
            Toggle("Enable stretch alert", isOn: $state.sedentarySettings.stretchEnabled)
                .toggleStyle(PixelCheckboxStyle())
            Stepper("Alert at \(state.sedentarySettings.stretchMinutes) min", value: $state.sedentarySettings.stretchMinutes, in: 1...240)
            Divider()
            Toggle("Enable sleep tracking", isOn: $state.sedentarySettings.sleepEnabled)
                .toggleStyle(PixelCheckboxStyle())
            Stepper("Asleep at \(state.sedentarySettings.sleepMinutes) min", value: $state.sedentarySettings.sleepMinutes, in: 1...120)
        }
    }

    private var reminders: some View {
        PixelSection(title: "Reminders", color: Color(red: 0.96, green: 0.96, blue: 0.96)) {
            if !state.reminders.isEmpty {
                HStack {
                    Spacer()
                    Button(role: .destructive) {
                        state.clearAllReminders()
                    } label: {
                        Label("Clear All", systemImage: "trash")
                    }
                    .buttonStyle(PixelInlineButtonStyle(tint: .red))
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                }
            }
            if state.reminders.isEmpty {
                Text("No reminders set. Add one below!")
                    .foregroundStyle(.secondary)
                    .italic()
            } else {
                ForEach(state.reminders) { reminder in
                    HStack(alignment: .top) {
                        Button {
                            state.toggleReminder(id: reminder.id)
                        } label: {
                            Image(systemName: reminder.enabled ? "power.circle.fill" : "power.circle")
                                .foregroundStyle(reminder.enabled ? .blue : .gray)
                        }
                        .buttonStyle(.plain)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(reminder.time)  \(reminder.recurrence.label)")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                            if let date = reminder.date {
                                Text(date)
                                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                                    .foregroundStyle(.secondary)
                            }
                            Text(reminder.text)
                                .foregroundStyle(reminder.enabled ? .primary : .secondary)
                                .strikethrough(!reminder.enabled)
                        }
                        Spacer()
                        Button {
                            beginEditing(reminder)
                        } label: {
                            Image(systemName: "pencil")
                        }
                        .buttonStyle(.plain)
                        Button(role: .destructive) {
                            state.removeReminder(id: reminder.id)
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(8)
                    .background(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.black.opacity(0.25), lineWidth: 2))
                }
            }
        }
    }

    private var addReminderForm: some View {
        PixelSection(title: editingId == nil ? "Add New Reminder" : "Edit Reminder", color: Color(red: 0.90, green: 0.95, blue: 1.0)) {
            TextField("Time HH:mm", text: $newTime)
                .textFieldStyle(PixelTextFieldStyle())
            Picker("Repeats", selection: $newRecurrence) {
                ForEach(RecurrenceType.allCases) { recurrence in
                    Text(recurrence.label).tag(recurrence)
                }
            }
            .pickerStyle(.menu)
            .pixelControlFrame()
            if newRecurrence == .specificDate || newRecurrence == .monthly {
                DatePicker("Date", selection: $newDate, displayedComponents: .date)
                    .pixelControlFrame()
            }
            TextField("Message", text: $newText)
                .textFieldStyle(PixelTextFieldStyle())
                .onChange(of: newText) { value in
                    if value.count > 50 {
                        newText = String(value.prefix(50))
                    }
                }
            Button {
                saveReminder()
                newText = ""
                editingId = nil
            } label: {
                Label(editingId == nil ? "Add" : "Save Reminder", systemImage: editingId == nil ? "plus" : "checkmark")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PixelPrimaryButtonStyle())
            if editingId != nil {
                Button("Cancel") {
                    editingId = nil
                    newText = ""
                    newTime = "11:00"
                    newRecurrence = .once
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(PixelSecondaryButtonStyle())
            }
        }
    }

    private func beginEditing(_ reminder: Reminder) {
        editingId = reminder.id
        newTime = reminder.time
        newText = reminder.text
        newRecurrence = reminder.recurrence
        if let date = reminder.date {
            newDate = Self.dateFormatter.date(from: date) ?? Date()
        }
    }

    private func saveReminder() {
        let dateString = (newRecurrence == .specificDate || newRecurrence == .monthly) ? Self.dateFormatter.string(from: newDate) : nil
        if let editingId {
            state.updateReminder(Reminder(
                id: editingId,
                time: newTime,
                date: dateString,
                text: newText,
                recurrence: newRecurrence,
                lastTriggeredDate: nil,
                enabled: true
            ))
        } else {
            state.addReminder(time: newTime, date: dateString, text: newText, recurrence: newRecurrence)
        }
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

private struct PixelSection<Content: View>: View {
    var title: String
    var color: Color
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 13, weight: .black, design: .monospaced))
                .textCase(.uppercase)
            content
                .font(.system(size: 13, weight: .medium, design: .monospaced))
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color)
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(.black.opacity(0.2), lineWidth: 2))
    }
}

private struct PixelTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(.system(size: 13, weight: .bold, design: .monospaced))
            .textFieldStyle(.plain)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.white)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(.black, lineWidth: 2))
    }
}

private struct PixelCheckboxStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 8) {
                ZStack {
                    Rectangle()
                        .fill(configuration.isOn ? Color.orange : Color.white)
                        .frame(width: 15, height: 15)
                    Rectangle()
                        .stroke(Color.black, lineWidth: 2)
                        .frame(width: 15, height: 15)
                    if configuration.isOn {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .black))
                            .foregroundStyle(.black)
                    }
                }
                configuration.label
            }
        }
        .buttonStyle(.plain)
    }
}

private struct PixelPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .black, design: .monospaced))
            .foregroundStyle(.white)
            .padding(.vertical, 9)
            .background(Color.blue)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color(red: 0.05, green: 0.16, blue: 0.45)).frame(height: configuration.isPressed ? 0 : 4)
            }
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .offset(y: configuration.isPressed ? 3 : 0)
    }
}

private struct PixelSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .black, design: .monospaced))
            .foregroundStyle(.white)
            .padding(.vertical, 8)
            .background(Color.gray)
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .offset(y: configuration.isPressed ? 2 : 0)
    }
}

private struct PixelInlineButtonStyle: ButtonStyle {
    var tint: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .black, design: .monospaced))
            .foregroundStyle(tint)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(tint.opacity(configuration.isPressed ? 0.18 : 0.08))
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(tint.opacity(0.5), lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}

private extension View {
    func pixelControlFrame() -> some View {
        self
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Color.white)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(.black, lineWidth: 2))
    }
}
