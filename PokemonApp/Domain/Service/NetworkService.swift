//
//  NetworkService.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 06/11/25.
//

import Foundation
import Alamofire
import RxSwift

class NetworkService {
    
    static let shared = NetworkService()
    
    private let url = "https://pokeapi.co/api/v2/pokemon"
            
    func fetchPokemon(offset: Int) -> Observable<PokemonResponse> {
        return Observable.create { observer in
            var params: [String: String] = [:]
            params["limit"] = "10"
            params["offset"] = "\(offset)"
            let request = AF.request(self.url, method: .get, parameters: params)
                .responseDecodable(of: PokemonResponse.self) { response in
                    switch response.result {
                    case .success(let value):
                        observer.onNext(value)
                        observer.onCompleted()
                    case .failure(let error):
                        observer.onError(error)
                    }
                }
            
            return Disposables.create {
                request.cancel()
            }
        }
        .timeout(.seconds(10), scheduler: MainScheduler.instance)
    }
    
    func fetchPokemonDetails(url: String) -> Observable<PokemonDetails> {
        return Observable.create { observer in
            let request = AF.request(url, method: .get)
                .responseDecodable(of: PokemonDetails.self) { response in
                    switch response.result {
                    case .success(let value):
                        observer.onNext(value)
                        observer.onCompleted()
                    case .failure(let error):
                        observer.onError(error)
                    }
                }
            
            return Disposables.create {
                request.cancel()
            }
        }
        .timeout(.seconds(10), scheduler: MainScheduler.instance)
    }
}
