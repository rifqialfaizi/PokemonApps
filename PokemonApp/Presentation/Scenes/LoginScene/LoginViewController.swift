//
//  LoginViewController.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 05/11/25.
//

import UIKit
import RxSwift
import RxCocoa

class LoginViewController: UIViewController {
    
    // MARK: - Constants
    private struct Constants {
        static let welcomeText = "Welcome to \nPokemon App 🐣"
        static let usernamePlaceholder = "Username"
        static let passwordPlaceholder = "Password"
        static let loginButtonTitle = "Login"
        static let registerButtonTitle = "Register"
        static let loginSuccessTitle = "Login Successful"
        static let loginSuccessMessage = "Welcome to the Pokémon App!"
        static let loginFailedTitle = "Login Failed"
        static let loginFailedMessage = "Invalid username or password."
        static let registerSuccessTitle = "Register Successful"
        static let registerSuccessMessage = "Welcome to the Pokémon App!"
        static let registerFailedTitle = "Register Failed"
        static let registerFailedMessage = "User already exist or invalid input."
        static let alertOKAction = "OK"
    }
    
    private let bgView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 10
        view.clipsToBounds = true
        view.backgroundColor = .white
        return view
    }()
    
    private let welcomeLabel: UILabel = {
        let label = UILabel()
        label.text = Constants.welcomeText
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let textFieldStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 25
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    private let usernameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = Constants.usernamePlaceholder
        textField.borderStyle = .roundedRect
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let passwordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = Constants.passwordPlaceholder
        textField.isSecureTextEntry = true
        textField.borderStyle = .roundedRect
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let loginButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(Constants.loginButtonTitle, for: .normal)
        button.tintColor = .white
        button.backgroundColor = .black
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let registerButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(Constants.registerButtonTitle, for: .normal)
        button.tintColor = .black
        button.backgroundColor = .clear
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let viewModel: LoginViewModel
    private let disposeBag = DisposeBag()
    
    init(store: AuthStore) {
        self.viewModel = LoginViewModel(store: store)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        bindViewModel()
        
        // dismiss keyboard when tapping outside
        let tap = UITapGestureRecognizer(target: self, action: #selector(UIInputViewController.dismissKeyboard))
        view.addGestureRecognizer(tap)
    }
    
    private func setupUI() {
        view.addSubview(bgView)
        bgView.addSubview(welcomeLabel)
        bgView.addSubview(textFieldStackView)
        bgView.addSubview(loginButton)
        bgView.addSubview(registerButton)
        
        textFieldStackView.addArrangedSubview(usernameTextField)
        textFieldStackView.addArrangedSubview(passwordTextField)
        
        NSLayoutConstraint.activate([
            bgView.topAnchor.constraint(equalTo: view.topAnchor),
            bgView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bgView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bgView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            welcomeLabel.topAnchor.constraint(equalTo: bgView.topAnchor, constant: 100),
            welcomeLabel.centerXAnchor.constraint(equalTo: bgView.centerXAnchor),
            welcomeLabel.leadingAnchor.constraint(equalTo: bgView.leadingAnchor, constant: 20),
            welcomeLabel.trailingAnchor.constraint(equalTo: bgView.trailingAnchor, constant: -20),
            
            textFieldStackView.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 100),
            textFieldStackView.centerXAnchor.constraint(equalTo: bgView.centerXAnchor),
            textFieldStackView.widthAnchor.constraint(equalToConstant: 300),
            
            usernameTextField.heightAnchor.constraint(equalToConstant: 40),
            passwordTextField.heightAnchor.constraint(equalToConstant: 40),
            
            loginButton.topAnchor.constraint(equalTo: textFieldStackView.bottomAnchor, constant: 20),
            loginButton.centerXAnchor.constraint(equalTo: bgView.centerXAnchor),
            loginButton.widthAnchor.constraint(equalToConstant: 300),
            loginButton.heightAnchor.constraint(equalToConstant: 40),
            
            registerButton.topAnchor.constraint(equalTo: loginButton.bottomAnchor, constant: 10),
            registerButton.centerXAnchor.constraint(equalTo: bgView.centerXAnchor),
            ])
    }
    
    private func bindViewModel() {
        let input = LoginViewModel.Input(
            username: usernameTextField.rx.text.orEmpty.asObservable(),
            password: passwordTextField.rx.text.orEmpty.asObservable(),
            loginTap: loginButton.rx.tap.asObservable(),
            registerTap: registerButton.rx.tap.asObservable()
        )
        
        let output = viewModel.transform(input)
        
        output.isButtonEnabled
            .drive(loginButton.rx.isEnabled)
            .disposed(by: disposeBag)
        
        output.isButtonEnabled
            .drive(registerButton.rx.isEnabled)
            .disposed(by: disposeBag)
        
        output.loginResult
            .emit(onNext: { [weak self] success in
                if success {
                    let alert = UIAlertController(
                        title: Constants.loginSuccessTitle,
                        message: Constants.loginSuccessMessage,
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: Constants.alertOKAction, style: .default, handler: { _ in
                        self?.navigateToMainApp()
                    }))
                    self?.present(alert, animated: true)
                } else {
                    let alert = UIAlertController(
                        title: Constants.loginFailedTitle,
                        message: Constants.loginFailedMessage,
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: Constants.alertOKAction, style: .default))
                    self?.present(alert, animated: true)
                }
            })
            .disposed(by: disposeBag)
        
        output.registerResult
            .emit(onNext: { [weak self] success in
                if success {
                    let alert = UIAlertController(
                        title: Constants.registerSuccessTitle,
                        message: Constants.registerSuccessMessage,
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: Constants.alertOKAction, style: .default, handler: { _ in
                        self?.navigateToMainApp()
                    }))
                    self?.present(alert, animated: true)
                } else {
                    let alert = UIAlertController(
                        title: Constants.registerFailedTitle,
                        message: Constants.registerFailedMessage,
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: Constants.alertOKAction, style: .default))
                    self?.present(alert, animated: true)
                }
            })
            .disposed(by: disposeBag)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }

    private func navigateToMainApp() {
        guard let window = view.window else { return }
        
        let mainVC = MainPagerViewController()
        
        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
            window.rootViewController = mainVC
        })
    }
}
