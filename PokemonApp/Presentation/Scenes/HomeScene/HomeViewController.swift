//
//  HomeViewController.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 05/11/25.
//

import UIKit
import RxSwift
import RxCocoa
import MBProgressHUD
import XLPagerTabStrip

class HomeViewController: UIViewController {
    
    // MARK: - Constants
    private struct Constants {
        static let cellIdentifier = "PokemonCell"
        static let loadingMessage = "Loading Pokémon..."
        static let errorTitle = "Not Found"
        static let errorMessageFormat = "Pokémon not found"
        static let alertOKAction = "OK"
        static let tabTitle = "Home"
    }
    
    private let viewModel = HomeViewModel()
    private let disposeBag = DisposeBag()
    
    private var isLoadingMore = false
    private var isSearching = false
    
    // MARK: - Triggers (Inputs)
    private let loadTrigger = PublishSubject<Int>()
    private let searchTrigger = PublishSubject<String>()
    private let resetTrigger = PublishSubject<Void>()
    
    private let searchBar = SearchBar()
    
    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 0
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.translatesAutoresizingMaskIntoConstraints = false
        cv.backgroundColor = .white
        return cv
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupCollectionView()
        setupBindings()
        bindSearchBar()
        
        // Trigger initial load first 10 pokemons
        loadTrigger.onNext(0)
    }
    
    private func setupUI() {
        view.addSubview(searchBar)
        view.addSubview(collectionView)
        view.backgroundColor = .white
        
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 36),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchBar.heightAnchor.constraint(equalToConstant: 44),
            
            collectionView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupBindings() {
        let input = HomeViewModel.Input(
            loadTrigger: loadTrigger.asObservable(),
            searchTrigger: searchTrigger.asObservable(),
            resetTrigger: resetTrigger.asObservable()
        )
        
        let output = viewModel.transform(input: input)
        
        output.pokemons
            .drive(collectionView.rx.items(
                cellIdentifier: Constants.cellIdentifier,
                cellType: PokemonCollectionViewCell.self
            )) { index, pokemon, cell in
                cell.configure(pokemon: pokemon)
            }
            .disposed(by: disposeBag)
        
        // selected cell
        collectionView.rx.modelSelected(PokemonDetails.self)
            .subscribe(onNext: { [weak self] pokemon in
                self?.handleSelectedPokemon(pokemon: pokemon)
            })
            .disposed(by: disposeBag)
        
        // loading state
        output.isLoading
            .drive(onNext: { [weak self] isLoading in
                guard let self = self else { return }
                
                if isLoading {
                    let hud = MBProgressHUD.showAdded(to: self.view, animated: true)
                    hud.label.text = Constants.loadingMessage
                    hud.mode = .indeterminate
                } else {
                    MBProgressHUD.hide(for: self.view, animated: true)
                    self.isLoadingMore = false
                }
            })
            .disposed(by: disposeBag)
        
        // errors
        output.error
            .emit(onNext: { [weak self] error in
                print("❌ Error: \(error)")
                self?.isLoadingMore = false
            })
            .disposed(by: disposeBag)
        
        // search function
        output.searchResult
            .emit(onNext: { [weak self] result in
                guard let self = self else { return }
                if case .failure = result {
                    let alert = UIAlertController(
                        title: Constants.errorTitle,
                        message: Constants.errorMessageFormat,
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: Constants.alertOKAction, style: .default))
                    self.present(alert, animated: true)
                }
            })
            .disposed(by: disposeBag)
        
        // pagination
        collectionView.rx.contentOffset
            .filter { [weak self] _ in
                    guard let self = self else { return false }
                // skip pagination when searching
                    return !self.isSearching
                }
            .map { [weak self] offset -> Bool in
                guard let self = self else { return false }
                let offsetY = offset.y
                let contentHeight = self.collectionView.contentSize.height
                let height = self.collectionView.frame.size.height
                
                return offsetY > contentHeight - height * 1.2
            }
            .distinctUntilChanged()
            .filter { $0 }
            .subscribe(onNext: { [weak self] _ in
                self?.loadMorePokemon()
            })
            .disposed(by: disposeBag)
    }

    private func bindSearchBar() {
        // search button tapped
        searchBar.searchButton.rx.tap
            .withLatestFrom(searchBar.textField.rx.text.orEmpty)
            .do(onNext: { [weak self] text in
                if !text.isEmpty {
                    self?.isSearching = true
                }
            })
            .bind(to: searchTrigger)
            .disposed(by: disposeBag)
        
        // show all pokemons when text field empty
        searchBar.textField.rx.text.orEmpty
            .distinctUntilChanged()
            .skip(1)
            .map { $0.isEmpty }
            .filter { $0 }
            .filter { [weak self] _ in
                return self?.isSearching ?? false
            }
            .do(onNext: { [weak self] _ in
                self?.isSearching = false
            })
            .map { _ in () }
            .bind(to: resetTrigger)
            .disposed(by: disposeBag)
    }
    
    private func setupCollectionView() {
        collectionView.rx.setDelegate(self).disposed(by: disposeBag)
        collectionView.showsVerticalScrollIndicator = false
        collectionView.register(PokemonCollectionViewCell.self, forCellWithReuseIdentifier: Constants.cellIdentifier)
    }
    
    private func loadMorePokemon() {
        guard !isLoadingMore, !isSearching else { return }
        isLoadingMore = true
        loadTrigger.onNext(collectionView.numberOfItems(inSection: 0))
    }
    
    private func handleSelectedPokemon(pokemon: PokemonDetails) {
        let detailVC = DetailViewController()
        detailVC.configure(pokemon: pokemon)
        
        detailVC.modalPresentationStyle = .pageSheet
        if let sheet = detailVC.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        present(detailVC, animated: true)
    }
}

extension HomeViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 170, height: 200)
    }
}

extension HomeViewController: IndicatorInfoProvider {
    func indicatorInfo(for pagerTabStripController: PagerTabStripViewController) -> IndicatorInfo {
        return IndicatorInfo(title: Constants.tabTitle)
    }
}
