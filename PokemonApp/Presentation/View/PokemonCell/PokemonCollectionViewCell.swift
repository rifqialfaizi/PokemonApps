//
//  PokemonCollectionViewCell.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 05/11/25.
//

import UIKit

class PokemonCollectionViewCell: UICollectionViewCell {
    
    let bgView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 10
        view.clipsToBounds = true
        view.backgroundColor = .systemGray5.withAlphaComponent(0.3)
        return view
    }()
    
    let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    let pokemonNameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .black
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(bgView)
        bgView.addSubview(imageView)
        bgView.addSubview(pokemonNameLabel)
        
        NSLayoutConstraint.activate([
            bgView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 0),
            bgView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: 0),
            bgView.topAnchor.constraint(equalTo: topAnchor, constant: 0),
            bgView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: 0),
            
            imageView.centerXAnchor.constraint(equalTo: bgView.centerXAnchor),
            imageView.topAnchor.constraint(equalTo: bgView.topAnchor, constant: 10),
            imageView.widthAnchor.constraint(equalToConstant: 140),
            imageView.heightAnchor.constraint(equalToConstant: 140),
            
            pokemonNameLabel.leadingAnchor.constraint(equalTo: bgView.leadingAnchor, constant: 20),
            pokemonNameLabel.trailingAnchor.constraint(equalTo: bgView.trailingAnchor, constant: -10),
            pokemonNameLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 8),
            pokemonNameLabel.bottomAnchor.constraint(equalTo: bgView.bottomAnchor, constant: -16)
        ])
    }
    
    func configure(pokemon: PokemonDetails) {
        self.imageView.setImageWithPlaceholder(from: pokemon.sprites.other.officialArtwork.frontDefault)
        self.pokemonNameLabel.text = pokemon.name.capitalized
    }
}
