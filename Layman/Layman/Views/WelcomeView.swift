//
//  WelcomeView.swift
//  Layman
//
//  Created by Hariom Kumar on 31/03/26.
//

//import SwiftUI
//
//struct Theme {
//    static let accent = Color.orange
//    static let gradient = LinearGradient(colors: [Color(red:1, green:0.85, blue:0.75), Color.orange], startPoint: .top, endPoint: .bottom)
//}
//
//struct WelcomeView: View {
//    @State private var navigate = false
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                Theme.gradient.ignoresSafeArea()
//
//                VStack {
//                    Spacer()
//
//                    Text("Layman")
//                        .font(.largeTitle)
//                        .bold()
//
//                    Text("Business, tech & startups ") +
//                    Text("made simple").foregroundColor(.orange)
//
//                    Spacer()
//
//                    Text("Swipe to get started →")
//                        .padding()
//                        .background(Color.white.opacity(0.2))
//                        .cornerRadius(30)
//                        .gesture(
//                            DragGesture(minimumDistance: 50)
//                                .onEnded { _ in navigate = true }
//                        )
//
//                    NavigationLink("", destination: LoginView(...), isActive: $navigate)
//                }
//                .padding()
//            }
//        }
//    }
//}
//#Preview {
//    WelcomeView()
//}

import SwiftUI

struct WelcomeView: View {
    
    @State private var offset: CGFloat = 0
    @State private var hasTriggered = false
    
    let maxWidth = UIScreen.main.bounds.width - 40
    let height: CGFloat = 60

    let onGetStarted: () -> Void

    init(onGetStarted: @escaping () -> Void) {
        self.onGetStarted = onGetStarted
    }
    
    var body: some View {
        
        NavigationStack {
            
            ZStack {
                
                // 🌈 Background
                LinearGradient(
                    colors: [
                        Color(#colorLiteral(red: 0.96, green: 0.84, blue: 0.74, alpha: 1)),
                        Color(#colorLiteral(red: 0.98, green: 0.94, blue: 0.88, alpha: 1))
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack {
                    
                    Spacer()
                    
                    // 🧠 Text Section
                    VStack() {
                        
                        Text("Layman")
                            .font(.system(size: 44, weight: .bold))
                        Spacer()
                        
                        Text("Business,\ntech & startups")
                            .font(.system(size: 38, weight: .bold))
                            .multilineTextAlignment(.center)
                        
                        Text("made simple")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundColor(.orange)
                        Spacer()
                    }
                    
                    Spacer()
                    
                    // 🔥 Swipe Button
                    ZStack {
                        
                        RoundedRectangle(cornerRadius: height / 2)
                            .fill(Color.orange)
                        
                        Text("Swipe to get started")
                            .foregroundColor(.white)
                            .bold()
                        
                        HStack {
                            
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                
                                HStack(spacing: 2) {
                                    Image(systemName: "chevron.right")
                                    Image(systemName: "chevron.right")
                                }
                                .foregroundColor(.orange)
                                
                                
                            }
                            .frame(width: height, height: height)
                            .offset(x: offset)
                            .padding(4)
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        if value.translation.width > 0 &&
                                            value.translation.width <= maxWidth - height {
                                            offset = value.translation.width
                                        }
                                    }
                                    .onEnded { _ in
                                        if offset > maxWidth * 0.6 {
                                            
                                            offset = maxWidth - height
                                            
                                            // 🔥 Haptic
                                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                            
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                                guard !hasTriggered else { return }
                                                hasTriggered = true
                                                onGetStarted()
                                            }
                                            
                                        } else {
                                            withAnimation {
                                                offset = 0
                                            }
                                        }
                                    }
                            )
                            
                            Spacer()
                        }
                        .padding(.leading, 0)
                    }
                    .frame(width: maxWidth, height: height)
                    .padding(.bottom, 40)
                }
                .padding()
            }
        }
    }
}
#Preview {
    WelcomeView(onGetStarted: {})
}
