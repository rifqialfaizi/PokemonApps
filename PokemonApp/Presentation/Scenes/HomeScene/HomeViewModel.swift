//
//  HomeViewModel.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 06/11/25.
//

import RxSwift
import RxCocoa

final class HomeViewModel {
    
    struct Input {
        let loadTrigger: Observable<Int>
        let searchTrigger: Observable<String>
        let resetTrigger: Observable<Void>
    }
    
    struct Output {
        let pokemons: Driver<[PokemonDetails]>
        let isLoading: Driver<Bool>
        let error: Signal<Error>
        let searchResult: Signal<Result<PokemonDetails, Error>>
    }
    
    private let bag = DisposeBag()
    private var allPokemon = [PokemonDetails]()
    
    func transform(input: Input) -> Output {
        
        let pokemonRelay = PublishRelay<[PokemonDetails]>()
        let isLoadingRelay = BehaviorRelay<Bool>(value: false)
        let errorRelay = PublishRelay<Error>()
        let searchResultRelay = PublishRelay<Result<PokemonDetails, Error>>()
        
        // loading pokemon list
        input.loadTrigger
            .do(onNext: { _ in isLoadingRelay.accept(true) })
            .flatMapLatest { offset -> Observable<[Pokemon]> in
                NetworkService.shared.fetchPokemon(offset: offset)
                    .map { $0.results }
                    .catch { error in
                        errorRelay.accept(error)
                        isLoadingRelay.accept(false)
                        return .empty()
                    }
            }
            .flatMapLatest { pokemons -> Observable<[PokemonDetails]> in
                let observables = pokemons.map { pokemon in
                    NetworkService.shared.fetchPokemonDetails(url: pokemon.url)
                        .catch { _ in .empty() }
                }
                return Observable.zip(observables)
            }
            .subscribe(onNext: { [weak self] details in
                guard let self = self else { return }
                self.allPokemon.append(contentsOf: details)
                pokemonRelay.accept(self.allPokemon)
                isLoadingRelay.accept(false)
            })
            .disposed(by: bag)
        
        // search function
        input.searchTrigger
            .filter { !$0.isEmpty }
            .do(onNext: { _ in 
                isLoadingRelay.accept(true) 
                pokemonRelay.accept([])
            })
            .flatMapLatest { pokemonName -> Observable<Result<PokemonDetails, Error>> in
                NetworkService.shared.fetchPokemonDetails(
                    url: "https://pokeapi.co/api/v2/pokemon/\(pokemonName.lowercased())"
                )
                .map { .success($0) }
                .catch { error in .just(.failure(error)) }
            }
            .subscribe(onNext: { [weak self] result in
                guard let _ = self else { return }
                isLoadingRelay.accept(false)
                searchResultRelay.accept(result)
                
                switch result {
                case .success(let pokemon):
                    pokemonRelay.accept([pokemon])
                case .failure:
                    break
                }
            })
            .disposed(by: bag)
        
        // show all pokemon when text field is cleared
        input.resetTrigger
            .subscribe(onNext: { [weak self] in
                guard let self = self else { return }
                pokemonRelay.accept(self.allPokemon)
            })
            .disposed(by: bag)
        return Output(
            pokemons: pokemonRelay.asDriver(onErrorDriveWith: .empty()),
            isLoading: isLoadingRelay.asDriver(),
            error: errorRelay.asSignal(),
            searchResult: searchResultRelay.asSignal()
        )
    }
}
