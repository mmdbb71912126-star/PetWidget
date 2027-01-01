//
//  PetBar.swift
//  PetWidget
//
//  数值条：App 与 Widget 共用。
//

import SwiftUI

struct PetBar: View {

    let title: String
    let systemImage: String
    let value: Int
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                Image(systemName: systemImage)
                    .font(.system(size: 11, weight: .medium))
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                Spacer(minLength: 4)
                Text("\(value)")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
            }
            .foregroundStyle(.secondary)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.secondary.opacity(0.18))
                    Capsule()
                        .fill(tint.gradient)
                        .frame(width: max(4, geo.size.width * CGFloat(value) / 100.0))
                }
            }
            .frame(height: 6)
        }
    }
}
