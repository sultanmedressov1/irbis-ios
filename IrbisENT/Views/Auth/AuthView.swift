// IrbisENT/Views/Auth/AuthView.swift

import SwiftUI

struct AuthView: View {
    @EnvironmentObject var supabase: SupabaseService
    @Environment(\.dismiss) var dismiss

    @State private var mode: Mode = .login
    @State private var username  = ""
    @State private var password  = ""
    @State private var showPass  = false
    @State private var isLoading = false
    @State private var errorMsg: String?
    @State private var successMsg: String?

    enum Mode { case login, register }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {

                    // Logo
                    VStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 24)
                                .fill(LinearGradient(
                                    colors: [.irbisIndigo, Color(red: 0.49, green: 0.28, blue: 0.93)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ))
                                .frame(width: 80, height: 80)
                                .shadow(color: .irbisIndigo.opacity(0.4), radius: 12, y: 6)
                            Text("🐆")
                                .font(.system(size: 44))
                        }
                        Text("Ирбис ЕНТ")
                            .font(.custom("Helvetica Neue", size: 28).bold())
                        Text("Подготовка к ЕНТ 2025")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 32)

                    // Mode picker
                    VStack(spacing: 20) {
                        Picker("Режим", selection: $mode) {
                            Text("Войти").tag(Mode.login)
                            Text("Регистрация").tag(Mode.register)
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)

                        // Fields
                        VStack(spacing: 12) {
                            // Username
                            HStack {
                                Image(systemName: "person")
                                    .foregroundColor(.secondary)
                                    .frame(width: 20)
                                TextField("Логин (латиница, цифры, . _ -)", text: $username)
                                    .autocapitalization(.none)
                                    .autocorrectionDisabled()
                                    .textContentType(.username)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                            )

                            // Password
                            HStack {
                                Image(systemName: "lock")
                                    .foregroundColor(.secondary)
                                    .frame(width: 20)
                                if showPass {
                                    TextField("Пароль (минимум 6 символов)", text: $password)
                                } else {
                                    SecureField("Пароль (минимум 6 символов)", text: $password)
                                }
                                Button {
                                    showPass.toggle()
                                } label: {
                                    Image(systemName: showPass ? "eye.slash" : "eye")
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                            )
                        }
                        .padding(.horizontal)

                        // Hint
                        if mode == .register {
                            Text("Пример: aibek_2025 или daniyar007")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        // Error / Success
                        if let err = errorMsg {
                            Label(err, systemImage: "exclamationmark.circle.fill")
                                .font(.caption.bold())
                                .foregroundColor(.red)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.red.opacity(0.08))
                                .cornerRadius(12)
                                .padding(.horizontal)
                        }

                        if let ok = successMsg {
                            Label(ok, systemImage: "checkmark.circle.fill")
                                .font(.caption.bold())
                                .foregroundColor(.green)
                                .padding()
                                .background(Color.green.opacity(0.08))
                                .cornerRadius(12)
                                .padding(.horizontal)
                        }

                        // Submit
                        Button(action: submit) {
                            HStack {
                                if isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Text(mode == .login ? "Войти" : "Создать аккаунт")
                                        .font(.headline.bold())
                                    Image(systemName: "arrow.right")
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.irbisIndigo)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                            .shadow(color: .irbisIndigo.opacity(0.3), radius: 6, y: 3)
                        }
                        .disabled(isLoading || username.isEmpty || password.isEmpty)
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 8)
                    .background(Color.irbisBg)
                    .cornerRadius(24)
                    .padding(.horizontal)

                    // Skip
                    Button("Продолжить без аккаунта →") {
                        dismiss()
                    }
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 32)
                }
            }
            .background(Color.irbisBg.ignoresSafeArea())
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Закрыть") { dismiss() }
                }
            }
        }
    }

    // ─── Submit ───────────────────────────────────────────────────────────

    private func submit() {
        guard !username.trimmingCharacters(in: .whitespaces).isEmpty,
              password.count >= 6
        else {
            errorMsg = password.count < 6 ? "Пароль минимум 6 символов" : "Заполни все поля"
            return
        }

        isLoading = true
        errorMsg  = nil
        successMsg = nil

        Task {
            do {
                if mode == .login {
                    try await supabase.signIn(username: username.trimmingCharacters(in: .whitespaces),
                                              password: password)
                    dismiss()
                } else {
                    try await supabase.signUp(username: username.trimmingCharacters(in: .whitespaces),
                                              password: password)
                    successMsg = "Аккаунт создан! Добро пожаловать 🐆"
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { dismiss() }
                }
            } catch {
                errorMsg = error.localizedDescription
            }
            isLoading = false
        }
    }
}

#Preview {
    AuthView().environmentObject(SupabaseService.shared)
}
