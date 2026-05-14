//
//  HeadphoneControlsView.swift
//  Nothing X MacOS
//
//  CMF Headphone Pro (Forretress) control layout. Reads the live
//  key-configuration from the device, displays one row per gesture
//  slot, and writes back via SET_KEY_CONFIGURATION when the user picks
//  a new action.
//
//  Action options per slot are lifted verbatim from
//  com.nothing.elekid.control.ControlItemViewModel in the decompiled
//  Nothing X Android app — no guessing.
//

import SwiftUI

private struct SectionHeader: View {
    let title: String
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 9, weight: .semibold))
                .foregroundColor(Color(.sRGB, white: 0.55, opacity: 1))
                .textCase(.uppercase)
                .tracking(0.5)
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.top, 8)
        .padding(.bottom, 3)
    }
}

private struct PickerRow: View {
    let slot: HeadphoneControlSlot
    let currentAction: HeadphoneAction
    let onSelect: (HeadphoneAction) -> Void

    @State private var open = false

    var body: some View {
        Button {
            open.toggle()
        } label: {
            HStack(spacing: 8) {
                Text(slot.glyph)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(.red)
                    .frame(width: 22, alignment: .leading)
                VStack(alignment: .leading, spacing: 1) {
                    Text(slot.rowTitle)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Color(.sRGB, white: 0.95, opacity: 1))
                    Text(currentAction.displayName)
                        .font(.system(size: 9, weight: .regular))
                        .foregroundColor(Color(.sRGB, white: 0.65, opacity: 1))
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(Color(.sRGB, white: 0.5, opacity: 1))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.sRGB, white: 0.11, opacity: 1))
            .cornerRadius(8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .focusable(false)
        .popover(isPresented: $open, arrowEdge: .trailing) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(slot.availableActions) { action in
                    Button {
                        onSelect(action)
                        open = false
                    } label: {
                        HStack {
                            Text(action.displayName)
                                .font(.system(size: 11))
                                .foregroundColor(.white)
                            Spacer()
                            if action == currentAction {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(.red)
                            }
                        }
                        .contentShape(Rectangle())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .frame(minWidth: 200, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
            .background(Color(.sRGB, white: 0.13, opacity: 1))
        }
    }
}

private struct ReadOnlyRow: View {
    let glyph: String
    let title: String
    let value: String
    var body: some View {
        HStack(spacing: 8) {
            Text(glyph)
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundColor(.red)
                .frame(width: 22, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Color(.sRGB, white: 0.95, opacity: 1))
                Text(value)
                    .font(.system(size: 9))
                    .foregroundColor(Color(.sRGB, white: 0.55, opacity: 1))
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.sRGB, white: 0.08, opacity: 1))
        .cornerRadius(8)
    }
}

struct HeadphoneControlsView: View {
    @EnvironmentObject var mainViewModel: MainViewViewModel

    private func currentAction(for slot: HeadphoneControlSlot) -> HeadphoneAction {
        let key = slot.key
        if let op = mainViewModel.nothingDevice?.headphoneOperations.first(where: {
            $0.button == key.button && $0.gesture == key.gesture.rawValue
        }),
           let action = HeadphoneAction(rawValue: op.operation) {
            return action
        }
        // Factory defaults per slot (per Android's setDefaultOperation).
        switch slot {
        case .buttonSingle:   return .voiceAssistant
        case .buttonHold:     return .voiceAssistant
        case .sliderHold:     return .ancCycle
        case .sliderDouble:   return .next
        case .sliderTriple:   return .previous
        case .sliderSingle, .sliderSlide:
            return .close // unused; these rows use fixedDisplayValue
        }
    }

    private var energySliderValue: String {
        if let op = mainViewModel.nothingDevice?.headphoneOperations.first(where: { $0.button == 5 }) {
            return "Bass tuning · level \(op.operation)"
        }
        return "Bass tuning"
    }

    private func write(slot: HeadphoneControlSlot, action: HeadphoneAction) {
        let key = slot.key
        NothingServiceImpl.shared.setHeadphoneOperation(
            device: 6,
            button: key.button,
            gesture: key.gesture.rawValue,
            operation: action.rawValue
        )
    }

    @ViewBuilder
    private func row(for slot: HeadphoneControlSlot) -> some View {
        if slot.isConfigurable {
            PickerRow(slot: slot,
                      currentAction: currentAction(for: slot),
                      onSelect: { write(slot: slot, action: $0) })
        } else {
            ReadOnlyRow(glyph: slot.glyph,
                        title: slot.rowTitle,
                        value: slot.fixedDisplayValue ?? "")
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                BackButtonView()
                Spacer()
                Text("Controls")
                    .font(.custom("5by7", size: 14))
                    .foregroundColor(Color(.sRGB, white: 0.85, opacity: 1))
                    .textCase(.uppercase)
                Spacer()
            }
            .padding(.horizontal, 4)

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 3) {

                    SectionHeader(title: "Button")
                    row(for: .buttonSingle).padding(.horizontal, 6)
                    row(for: .buttonHold).padding(.horizontal, 6)

                    SectionHeader(title: "Energy slider")
                    ReadOnlyRow(glyph: "⊥",
                                title: "Slider",
                                value: energySliderValue)
                        .padding(.horizontal, 6)

                    SectionHeader(title: "Side slider")
                    row(for: .sliderHold).padding(.horizontal, 6)
                    row(for: .sliderSingle).padding(.horizontal, 6)
                    row(for: .sliderDouble).padding(.horizontal, 6)
                    row(for: .sliderTriple).padding(.horizontal, 6)
                    row(for: .sliderSlide).padding(.horizontal, 6)
                }
                .padding(.bottom, 10)
            }
        }
        .background(.black)
        .frame(width: 250, height: 230)
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    HeadphoneControlsView()
        .environmentObject(MainViewViewModel(bluetoothService: BluetoothServiceImpl(),
                                             nothingRepository: NothingRepositoryImpl.shared,
                                             nothingService: NothingServiceImpl.shared))
}
