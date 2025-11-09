//
//  LoginViewModel.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 06/11/25.
//

import Foundation
import RxSwift
import RxCocoa

final class LoginViewModel {
    struct Input {
        let username: Observable<String>
        let password: Observable<String>
        let loginTap: Observable<Void>
        let registerTap: Observable<Void>
    }
    
    struct Output {
        let isButtonEnabled: Driver<Bool>
        let loginResult: Signal<Bool>
        let registerResult: Signal<Bool>
    }
    
    private let store: AuthStore
    private let disposeBag = DisposeBag()
    
    init(store: AuthStore) {
        self.store = store
    }
    
    func transform(_ input: Input) -> Output {
        // activate button when username and password are not empty
        let isButtonEnabled = Observable
            .combineLatest(input.username, input.password)
            .map { !$0.0.isEmpty && !$0.1.isEmpty }
            .asDriver(onErrorJustReturn: false)
        
        let loginResult = input.loginTap
            .withLatestFrom(Observable.combineLatest(input.username, input.password))
            .map { [weak self] (username, password) -> Bool in
                guard let self = self else { return false }
                return (try? self.store.login(username: username, password: password)) ?? false
            }
            .asSignal(onErrorJustReturn: false)
        
        let registerResult = input.registerTap
            .withLatestFrom(Observable.combineLatest(input.username, input.password))
            .map { [weak self] (username, password) -> Bool in
                guard let self = self else { return false }
                do {
                    return try self.store.register(username: username, password: password)
                } catch {
                    print("✅ Registration error: \(error)")
                    return false
                }
            }
            .asSignal(onErrorJustReturn: false)
        
        return Output(isButtonEnabled: isButtonEnabled, loginResult: loginResult, registerResult: registerResult)
    }
}
