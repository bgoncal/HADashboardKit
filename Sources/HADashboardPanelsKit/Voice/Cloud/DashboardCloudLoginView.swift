import HADashboardUIKit
import SwiftUI

/// Signing in to Home Assistant Cloud (`cloud-login-panel`, `cloud-login`): the account's address
/// and password, the code of a second factor when the account asks for one, and what to do when
/// another Home Assistant is signed in to it.
///
/// The password is held only while the form is up and goes nowhere but the request.
struct DashboardCloudLoginView<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @ObservedObject var host: Host
    @ObservedObject var session: DashboardCloudSession
    let onForgotPassword: () -> Void
    @State private var email = ""
    @State private var password = ""
    @State private var error: String?
    @State private var isInProgress = false
    @State private var hasTriedToSubmit = false
    @State private var isAskingCode = false
    @State private var code = ""
    @State private var otherInstance: CloudOtherInstance?
    @State private var isSayingPasswordChange = false

    private enum Constants {
        static var minimumPasswordLength: Int { 8 }
    }

    private var isEmailValid: Bool {
        Self.isValid(email: email)
    }

    private var isPasswordValid: Bool {
        password.count >= Constants.minimumPasswordLength
    }

    /// What a browser takes for an e-mail address in a field of that type: something, an `@`,
    /// something.
    static func isValid(email: String) -> Bool {
        let parts = email.trimmingCharacters(in: .whitespaces).split(separator: "@", omittingEmptySubsequences: false)
        return parts.count == 2 && parts.allSatisfy { !$0.isEmpty }
    }

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if let flash = session.flashMessage, !flash.isEmpty {
                    HAAlertView(flash, onDismiss: { session.flashMessage = nil })
                }
                HACard {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                        DashboardCloudParagraph(cloud.signInLead)
                        if let error {
                            HAAlertView(error, alertType: .error)
                        }
                        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                            HAInput(
                                label: cloud.email,
                                text: $email,
                                isRequired: true,
                                type: .email,
                                isDisabled: isInProgress
                            )
                            if hasTriedToSubmit, !isEmailValid {
                                HAInputHelperText(cloud.emailError, isError: true)
                            }
                        }
                        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                            HAInput(
                                label: cloud.password,
                                text: $password,
                                isRequired: true,
                                type: .password,
                                isDisabled: isInProgress
                            )
                            if hasTriedToSubmit, !isPasswordValid {
                                HAInputHelperText(cloud.passwordError, isError: true)
                            }
                        }
                        HStack(spacing: DesignSystem.Spaces.one) {
                            Button(cloud.forgotPassword) {
                                forgotPassword()
                            }
                            .buttonStyle(.haCompact(.brand, appearance: .plain))
                            .disabled(isInProgress)
                            Spacer(minLength: .zero)
                            HAProgressButton(cloud.signIn, state: isInProgress ? .inProgress : .idle) {
                                submit()
                            }
                        }
                    }
                    .padding(DesignSystem.Spaces.two)
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            if email.isEmpty {
                email = session.email
            }
        }
        .alert(cloud.totpTitle, isPresented: $isAskingCode) {
            TextField(cloud.totpCode, text: $code)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            Button(cloud.submit) {
                submitCode()
            }
            Button(cloud.cancel, role: .cancel) {
                submitCode(cancelled: true)
            }
        }
        .alert(cloud.passwordChangeRequired, isPresented: $isSayingPasswordChange) {
            Button(cloud.ok) {
                forgotPassword()
            }
        }
        .sheet(isPresented: Binding(
            get: { otherInstance != nil },
            set: { isPresented in
                if !isPresented, otherInstance != nil {
                    cancelLogInHere()
                }
            }
        )) {
            NavigationStack {
                DashboardCloudAlreadyConnectedView(
                    instance: otherInstance ?? CloudOtherInstance(),
                    onLogInHere: logInHere,
                    onClose: cancelLogInHere
                )
            }
            .modifier(host.surroundings())
        }
    }

    private func submit() {
        guard !isInProgress else {
            return
        }
        hasTriedToSubmit = true
        guard isEmailValid, isPasswordValid else {
            return
        }
        error = nil
        Task { await login(email: email, checksConnection: true) }
    }

    /// Signs in (`_login`): with the password, or with the code of the second factor once the
    /// account asked for it.
    private func login(email: String, checksConnection: Bool, code: String? = nil) async {
        isInProgress = true
        let request: VoiceServerRequest = if let code {
            .cloudLoginCode(email: email, code: code, checksConnection: checksConnection)
        } else {
            .cloudLogin(email: email, password: password, checksConnection: checksConnection)
        }
        switch await host.cloudAccount(request) {
        case .success:
            password = ""
            session.email = ""
            isInProgress = false
            session.statusChanged()
        case let .failure(failure):
            await handle(failure, email: email, checksConnection: checksConnection)
        }
    }

    /// What the form does once the server refused (`_handleCloudLoginError`).
    private func handle(_ failure: VoiceServerError, email: String, checksConnection: Bool) async {
        let cloud = strings.cloud
        switch CloudLoginFailure(error: failure, email: email) {
        case .askCode:
            self.email = email
            code = ""
            isAskingCode = true
        case let .askToLogInHere(instance):
            self.email = email
            otherInstance = instance
        case .passwordChangeRequired:
            isInProgress = false
            isSayingPasswordChange = true
        case .retryLowercased:
            await login(email: email.lowercased(), checksConnection: checksConnection)
        case let .code(code):
            fail(cloud.loginError(code))
        case let .message(message):
            fail(message ?? cloud.unknownErrorShort)
        }
    }

    private func fail(_ message: String) {
        isInProgress = false
        error = message
    }

    /// The code of the second factor was entered, or the prompt was left: without a code, the
    /// form says one is needed.
    private func submitCode(cancelled: Bool = false) {
        let entered = code.trimmingCharacters(in: .whitespaces)
        code = ""
        guard !cancelled, !entered.isEmpty else {
            fail(strings.cloud.loginError(.mfaRequired))
            return
        }
        Task { await login(email: email, checksConnection: true, code: entered) }
    }

    /// Signs in here though another Home Assistant is signed in, which disconnects that one: the
    /// connection is not checked this time.
    private func logInHere() {
        otherInstance = nil
        Task { await login(email: email, checksConnection: false) }
    }

    private func cancelLogInHere() {
        otherInstance = nil
        isInProgress = false
        email = ""
        password = ""
        session.email = ""
    }

    private func forgotPassword() {
        session.flashMessage = nil
        session.email = email
        onForgotPassword()
    }
}

#Preview {
    NavigationStack {
        DashboardCloudLoginView(host: DashboardVoicePreviewHost(), session: DashboardCloudSession()) {}
    }
}
