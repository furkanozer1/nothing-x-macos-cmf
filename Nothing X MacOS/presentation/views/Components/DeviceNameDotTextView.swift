//
//  DeviceNameDotTextView.swift
//  Nothing X MacOS
//
//  Created by Arunavo Ray on 15/02/23.
//

import SwiftUI

struct DeviceNameDotTextView: View {
    @EnvironmentObject var viewModel: MainViewViewModel

    /// Compact display label for the currently connected device. Falls back
    /// to "ear (1)" so disconnected/unknown states still render something.
    /// The label is rotated 90° and rendered in a 66pt-wide slot, so long
    /// product names get a friendlier short form.
    private var label: String {
        if viewModel.nothingDevice?.codename == .CMF_HEADPHONE_PRO {
            return "cmf hp"
        }
        if let name = viewModel.nothingDevice?.name, !name.isEmpty {
            let trimmed = name.replacingOccurrences(of: "LE-", with: "")
            return trimmed.lowercased()
        }
        return "ear (1)"
    }

    /// Long names get a smaller font so the rotated label doesn't clip.
    private var fontSize: CGFloat {
        label.count > 7 ? 12 : 20
    }

    var body: some View {
        VStack {
            Spacer(minLength: 4)
            Text(label)
                .font(.custom("5by7", size: fontSize)).foregroundColor(Color(#colorLiteral(red: 0.8039215803, green: 0.8039215803, blue: 0.8039215803, alpha: 1)))
                .rotationEffect(.degrees(-90))
                .padding()
                .fixedSize()
                .frame(width: 14, height: 66)

            Spacer(minLength: 150)

        }.padding(.horizontal, 8)
    }
}

struct DeviceNameDotTextView_Previews: PreviewProvider {
    static var previews: some View {
        DeviceNameDotTextView()
    }
}
