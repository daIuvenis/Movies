//
//  LoginView.swift
//  Movies
//
//  Created by Anna Baidakova on 13/09/2025.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var authManager: AuthenticationManager
    
    @State private var userName = ""
    @State private var password = ""
    
    private enum PaddingConstant {
        static let verticalSpacing: CGFloat = 24
        static let verticalMediumPadding: CGFloat = 12
        static let loginButtonTopPadding: CGFloat = 24
        static let horizontalSpacing: CGFloat = 16
    }
    
    var body: some View {
        ZStack {
            backgroundScene
            
            VStack(alignment: .leading, spacing: PaddingConstant.verticalSpacing) {
                header
                credentialsView
                loginButton
                    .padding(.top, PaddingConstant.loginButtonTopPadding)
                
                Spacer()
                
                HStack {
                    Spacer()
                    loginAsGuestButton
                    Spacer()
                }
            }
            .padding(.horizontal, PaddingConstant.horizontalSpacing)
            .padding(.top, 150)
            .padding(.bottom, 70)
            
            errorView
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }
    
    private var backgroundScene: some View {
        ZStack {
            BackgroundImage()
                .offset(x: 100)
            backgroundGradient
        }
        
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: PaddingConstant.verticalMediumPadding) {
            Text("Welcome.")
                .font(.custom("OpenSans-ExtraBold", size: 42))
                .foregroundStyle(.white)
            
            Text("Millions of movies, TV shows and people to discover.")
                .font(.custom("OpenSans-Regular", size: 24))
                .foregroundStyle(.white)
        }
    }
    
    private var credentialsView: some View {
        VStack(alignment: .leading, spacing: PaddingConstant.verticalMediumPadding) {
            textField(with: "User Name", text: $userName)
            secureField(with: "Password", text: $password)

        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var loginButton: some View {
        Button(action: {
            Task {
                await authManager.login(userName: userName, password: password)
            }
        }) {
            if authManager.isLoading {
                ProgressView()
                    .tint(.black)
            } else {
                Text("Log In")
                    .font(.custom("OpenSans-Medium", size: 18))
            }
        }
        .foregroundColor(.black)
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .background(.teal)
        .cornerRadius(5)
        .disabled(authManager.isLoading)
    }
    
    @ViewBuilder
    private var loginAsGuestButton: some View {
        Button(action: {
            Task {
                await authManager.loginAsGuest()
            }
        }) {
            if authManager.isLoading {
                ProgressView()
                    .tint(.black)
            } else {
                Text("Remind Me Later")
                    .font(.custom("OpenSans-Regular", size: 18))
                    .foregroundStyle(.white)
            }
        }
    }
    
    @ViewBuilder
    private var errorView: some View {
        if let error = authManager.errorMessage {
            VStack(spacing: PaddingConstant.verticalMediumPadding) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.orange)
                
                Text("Error")
                    .font(.custom("OpenSans-Bold", size: 20))
                    .foregroundColor(.white)
                
                Text(error)
                    .font(.custom("OpenSans-Regular", size: 16))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Button("OK") {
                    authManager.errorMessage = nil
                }
                .font(.custom("OpenSans-Medium", size: 18))
                .foregroundColor(.black)
                .padding(.horizontal, 30)
                .padding(.vertical, 10)
                .background(.teal)
                .cornerRadius(8)
            }
            .padding(24)
            .background(.prussianBlue)
            .cornerRadius(16)
            .padding(40)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black.opacity(0.5))
            .edgesIgnoringSafeArea(.all)
        }
    }
    
    
    //TODO: private variables
    
    private var backgroundGradient: some View {
        LinearGradient(colors: [Color(.prussianBlue), .clear], startPoint: .top, endPoint: .bottom)
    }
    
    //TODO: private func
    private func textField(with title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.custom("OpenSans-Medium", size: 14))
                .foregroundStyle(.white)
            
            TextField("", text: text)
                .customTextFieldStyle()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func secureField(with title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.custom("OpenSans-Medium", size: 14))
                .foregroundStyle(.white)
            
            SecureField("", text: text)
                .customTextFieldStyle()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

//TODO: private structs

private struct CustomTextFieldModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .font(.custom("OpenSans-Regular", size: 20))
            .foregroundStyle(.black)
            .frame(height: 52)
            .padding(.horizontal, 12)
            .background(.lightGray)
            .cornerRadius(5)
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(Color.white, lineWidth: 1)
            )
            .textFieldStyle(PlainTextFieldStyle())
    }
}

extension View {
    func customTextFieldStyle() -> some View {
        self.modifier(CustomTextFieldModifier())
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthenticationManager())
}
