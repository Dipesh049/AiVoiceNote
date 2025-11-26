//
//  AudioVisualizerView.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 26/11/25.
//

import SwiftUI

struct AudioVisualizerView: View {
    
    let numberOfBars = 25
    @Binding var amplitude: Float 
    
    var body: some View {

        HStack(spacing: 4) {
            ForEach(0..<numberOfBars, id: \.self) { index in
                
                // slight variation per bar (like real EQ)
                let randomness = CGFloat.random(in: 0.6...1.3)
                
                // convert amplitude to height
                let barHeight = max(
                    4,
                    CGFloat(amplitude) * 100 * randomness
                )
                
                RoundedRectangle(cornerRadius: 2)
                    .fill(AppColors.brandBlue.opacity(0.85))
                    .frame(width: 4, height: barHeight)
                    .animation(
                        .easeOut(duration: 0.12)
                        .delay(Double(index) * 0.02),
                        value: amplitude
                    )
            }
        }
    }
}
