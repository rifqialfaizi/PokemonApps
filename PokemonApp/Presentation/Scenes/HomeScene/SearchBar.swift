//
//  SearchBar.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 05/11/25.
//

import UIKit

final class SearchBar: UIView {
    
    // MARK: - Constants
    private struct Constants {
        static let textFieldPlaceholder = "Pika pika"
        static let searchButtonTitle = "Search"
    }
    
    let bgView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let textField: UITextField = {
        let field = UITextField()
        field.placeholder = Constants.textFieldPlaceholder
        field.borderStyle = .roundedRect
        field.layer.cornerRadius = 8
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()
    
    let searchButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(Constants.searchButtonTitle, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .black
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    init() {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(bgView)
        bgView.addSubview(textField)
        bgView.addSubview(searchButton)
        
        NSLayoutConstraint.activate([
            bgView.leadingAnchor.constraint(equalTo: leadingAnchor),
            bgView.trailingAnchor.constraint(equalTo: trailingAnchor),
            bgView.topAnchor.constraint(equalTo: topAnchor),
            bgView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            textField.leadingAnchor.constraint(equalTo: bgView.leadingAnchor, constant: 8),
            textField.topAnchor.constraint(equalTo: bgView.topAnchor, constant: 2),
            textField.bottomAnchor.constraint(equalTo: bgView.bottomAnchor, constant: -2),
            textField.trailingAnchor.constraint(equalTo: searchButton.leadingAnchor, constant: -8),
            
            searchButton.trailingAnchor.constraint(equalTo: bgView.trailingAnchor, constant: -8),
            searchButton.topAnchor.constraint(equalTo: bgView.topAnchor, constant: 2),
            searchButton.bottomAnchor.constraint(equalTo: bgView.bottomAnchor, constant: -2),
            searchButton.widthAnchor.constraint(equalToConstant: 80)
        ])
    }
}
