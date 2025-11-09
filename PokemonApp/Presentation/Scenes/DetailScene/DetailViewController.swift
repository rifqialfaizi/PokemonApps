//
//  DetailViewController.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 06/11/25.
//

import UIKit

class DetailViewController: UIViewController {

    // MARK: - Constants
    private struct Constants {
        static let abilitiesFormat = "Abilities:"
    }
    
    private let bgView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let pokemonImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let abilitiesLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .regular)
        label.textColor = .darkGray
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let mainStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
    }
    
    private func setupUI() {
        view.addSubview(bgView)
        bgView.addSubview(mainStackView)
        mainStackView.addArrangedSubview(pokemonImageView)
        mainStackView.addArrangedSubview(nameLabel)
        mainStackView.addArrangedSubview(abilitiesLabel)
        
        NSLayoutConstraint.activate([
            bgView.topAnchor.constraint(equalTo: view.topAnchor),
            bgView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bgView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bgView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            mainStackView.centerXAnchor.constraint(equalTo: bgView.centerXAnchor),
            mainStackView.centerYAnchor.constraint(equalTo: bgView.centerYAnchor),
            mainStackView.leadingAnchor.constraint(equalTo: bgView.leadingAnchor, constant: 16),
            mainStackView.trailingAnchor.constraint(equalTo: bgView.trailingAnchor, constant: -16),
            
            pokemonImageView.widthAnchor.constraint(equalToConstant: 200),
            pokemonImageView.heightAnchor.constraint(equalToConstant: 200)
        ])
    }
    
    func configure(pokemon: PokemonDetails) {
        self.pokemonImageView.setImageWithPlaceholder(from: pokemon.sprites.other.officialArtwork.frontDefault)
        self.nameLabel.text = pokemon.name.capitalized
        let abilities = pokemon.abilities.map { $0.ability.name.capitalized }.joined(separator: ", ")
        self.abilitiesLabel.text = "\(Constants.abilitiesFormat) \(abilities)"
    }
}
