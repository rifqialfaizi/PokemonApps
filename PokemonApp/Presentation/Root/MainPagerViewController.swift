//
//  MainPagerViewController.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 06/11/25.
//

import UIKit
import XLPagerTabStrip

final class MainPagerViewController: ButtonBarPagerTabStripViewController {
    
    private var hasConfiguredConstraints = false
    
    override func viewDidLoad() {
        configureButtonBar()
        
        super.viewDidLoad()
        
        title = "Home & Profile"
        view.backgroundColor = .white
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        if !hasConfiguredConstraints {
            hasConfiguredConstraints = true
            
            buttonBarView.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                buttonBarView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: -20),
                buttonBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                buttonBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                buttonBarView.heightAnchor.constraint(equalToConstant: 50)
            ])
        }
    }
    
    private func configureButtonBar() {
        settings.style.buttonBarBackgroundColor = .systemBackground
        settings.style.buttonBarItemBackgroundColor = .clear
        settings.style.selectedBarBackgroundColor = .black
        settings.style.selectedBarHeight = 3
        settings.style.buttonBarItemFont = .systemFont(ofSize: 16, weight: .semibold)
        settings.style.buttonBarItemTitleColor = .label
        settings.style.buttonBarItemsShouldFillAvailableWidth = true
        
        settings.style.buttonBarHeight = 50
        
        settings.style.buttonBarLeftContentInset = 0
        settings.style.buttonBarRightContentInset = 0
    }
    
    // list of pages
    override func viewControllers(for pagerTabStripController: PagerTabStripViewController) -> [UIViewController] {
        return [HomeViewController(), ProfileViewController()]
    }
}
