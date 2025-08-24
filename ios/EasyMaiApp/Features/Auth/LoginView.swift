import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    var body: some View {
        VStack(spacing: 16) {
            Text("EasyMai 登录").font(.largeTitle)
            TextField("用户名", text: $authVM.username)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            SecureField("密码", text: $authVM.password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            if authVM.isLoading { ProgressView() }
            if let err = authVM.error { Text(err).foregroundColor(.red) }
            Button("登录") { Task { await authVM.submit() } }
                .disabled(authVM.username.isEmpty || authVM.password.isEmpty)
        }.padding()
    }
}
