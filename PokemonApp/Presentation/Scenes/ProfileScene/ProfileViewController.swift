//
//  ProfileViewController.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 06/11/25.
//

import UIKit
import XLPagerTabStrip

class ProfileViewController: UIViewController {
    
    // MARK: - Constants
    private struct Constants {
        static let infoText = "You Logged In as"
        static let logoutButtonTitle = "Logout"
        static let unknownUser = "Unknown User"
        static let errorLoadingUser = "Error loading user"
        static let logoutAlertTitle = "Logout"
        static let logoutAlertMessage = "Are you sure you want to logout?"
        static let cancelAction = "Cancel"
        static let logoutAction = "Logout"
        static let tabTitle = "Profile"
    }
    
    private let bgView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        return view
    }()
    
    private let infoLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = Constants.infoText
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .label
        return label
    }()
    
    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 20, weight: .medium)
        label.textColor = .label
        return label
    }()
    
    private let statusStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 16
        return stackView
    }()
    
    private let logoutButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(Constants.logoutButtonTitle, for: .normal)
        button.tintColor = .white
        button.backgroundColor = .systemRed
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        loadUserInfo()
        setupLogoutButton()
    }
    
    private func setupUI() {
        view.addSubview(bgView)
        bgView.addSubview(statusStackView)
        bgView.addSubview(logoutButton)
        statusStackView.addArrangedSubview(infoLabel)
        statusStackView.addArrangedSubview(usernameLabel)
        
        NSLayoutConstraint.activate([
            bgView.topAnchor.constraint(equalTo: view.topAnchor),
            bgView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bgView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bgView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            statusStackView.centerXAnchor.constraint(equalTo: bgView.centerXAnchor),
            statusStackView.centerYAnchor.constraint(equalTo: bgView.centerYAnchor),
            
            logoutButton.topAnchor.constraint(equalTo: statusStackView.bottomAnchor, constant: 40),
            logoutButton.centerXAnchor.constraint(equalTo: bgView.centerXAnchor),
            logoutButton.widthAnchor.constraint(equalToConstant: 200),
            logoutButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    private func loadUserInfo() {
        do {
            let authStore = try AuthStore()
            let username = try authStore.getCurrentUser() ?? Constants.unknownUser
            usernameLabel.text = "\(username)"
        } catch {
            usernameLabel.text = Constants.errorLoadingUser
            print("✅ Error loading user info: \(error)")
        }
    }
    
    private func setupLogoutButton() {
        logoutButton.addTarget(self, action: #selector(handleLogout), for: .touchUpInside)
    }
    
    @objc private func handleLogout() {
        let alert = UIAlertController(
            title: Constants.logoutAlertTitle,
            message: Constants.logoutAlertMessage,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: Constants.cancelAction, style: .cancel))
        alert.addAction(UIAlertAction(title: Constants.logoutAction, style: .destructive) { [weak self] _ in
            do {
                let authStore = try AuthStore()
                try authStore.logout()
                self?.navigateToLogin()
            } catch {
                print("✅ Error when logout: \(error)")
            }
        })
        
        present(alert, animated: true)
    }
    
    private func navigateToLogin() {
        guard let window = view.window else { return }
        
        do {
            let authStore = try AuthStore()
            let loginVC = LoginViewController(store: authStore)
            let navController = UINavigationController(rootViewController: loginVC)
            
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
                window.rootViewController = navController
            })
        } catch {
            print("✅ Error when go to login screen: \(error)")
        }
    }
}

extension ProfileViewController: IndicatorInfoProvider {
    func indicatorInfo(for pagerTabStripController: PagerTabStripViewController) -> IndicatorInfo {
        return IndicatorInfo(title: Constants.tabTitle)
    }
}
