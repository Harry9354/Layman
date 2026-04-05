//
//  ChatView.swift
//  Layman
//
//  Created by Hariom Kumar on 31/03/26.
//

import SwiftUI

struct ChatView: View {
    
    @StateObject private var viewModel = ChatViewModel()
    
    let suggestions = [
        "Where did Elon Musk go to college?",
        "How much did it cost to make Grok?",
        "What is xAI trying to build?"
    ]
    
    var body: some View {
        
        VStack {
            
            // 🔝 Header
            HStack {
                Text("Ask Layman")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
            }
            .padding()
            
            
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        // 💬 Messages
                        ForEach(viewModel.messages) { message in
                            HStack {
                                if message.isUser {
                                    Spacer()
                                    Text(message.text)
                                        .padding()
                                        .background(Color.orange)
                                        .foregroundColor(.white)
                                        .cornerRadius(16)
                                        .id(message.id)
                                } else {
                                    HStack(alignment: .top) {
                                        // 🤖 Bot Icon
                                        Circle()
                                            .fill(Color.orange)
                                            .frame(width: 30, height: 30)
                                            .overlay(Text("🤖"))
                                        
                                        Text(message.text)
                                            .padding()
                                            .background(Color.gray.opacity(0.2))
                                            .cornerRadius(16)
                                            .id(message.id)
                                    }
                                    Spacer()
                                }
                            }
                        }
                        
                        if viewModel.isLoading {
                            HStack {
                                HStack(alignment: .top) {
                                    Circle()
                                        .fill(Color.orange)
                                        .frame(width: 30, height: 30)
                                        .overlay(Text("🤖"))
                                    Text("Typing...")
                                        .padding()
                                        .background(Color.gray.opacity(0.2))
                                        .cornerRadius(16)
                                        .id("typing")
                                }
                                Spacer()
                            }
                        }
                        
                        // 🟠 Suggestion Chips (only when not chatting)
                        if viewModel.messages.count <= 1 && !viewModel.isLoading {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack {
                                    ForEach(suggestions, id: \.self) { suggestion in
                                        Button {
                                            viewModel.sendMessage(suggestion)
                                        } label: {
                                            Text(suggestion)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(Color.orange.opacity(0.2))
                                                .foregroundColor(.orange)
                                                .cornerRadius(20)
                                        }
                                    }
                                }
                                .padding(.top)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .onChange(of: viewModel.messages.count) { _, _ in
                        if let last = viewModel.messages.last {
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: viewModel.isLoading) { _, _ in
                        if viewModel.isLoading {
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo("typing", anchor: .bottom)
                            }
                        }
                    }
                }
            }
            
            
            // ✍️ Input Bar
            HStack {
                
                TextField("Type your question...", text: $viewModel.messageText)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(20)
                
                Button {
                    viewModel.sendMessage(viewModel.messageText)
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.orange)
                        .clipShape(Circle())
                }
                .disabled(viewModel.isLoading)
            }
            .padding()
        }
    }
}

#Preview {
    ChatView()
}
