//
//  RatingCircleView.swift
//  Movies
//
//  Created by Anna Baidakova on 17/09/2025.
//

import SwiftUI

struct RatingCircleView: View {
    let scoreProgress: Double
    
    private var percentageText: String {
        return String(format: "%.0f%%", scoreProgress * 100)
    }
    
    private var ratingColor: Color {
        if scoreProgress >= 0.7 {
            return .green
        } else if scoreProgress >= 0.4 {
            return .yellow
        } else {
            return .red
        }
    }
    
    var body: some View {
        ZStack {
            HStack(spacing: 4) {
                ZStack {
                    Circle()
                        .trim(from: 0.0, to: 1.0)
                        .stroke(style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                        .foregroundColor(ratingColor)
                        .rotationEffect(Angle(degrees: -90))
                        .frame(width: 15, height: 15)
                        .opacity(0.28)
                    
                    Circle()
                        .trim(from: 0.0, to: scoreProgress)
                        .stroke(style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                        .foregroundColor(ratingColor)
                        .rotationEffect(Angle(degrees: -90))
                        .frame(width: 15, height: 15)
                }
                
                Text(percentageText)
                    .font(.custom("OpenSans-Regular", size: 14))
                    .foregroundStyle(.gray)
            }
        }
        
    }
}

#Preview {
    RatingCircleView(scoreProgress: 0.54)
}
