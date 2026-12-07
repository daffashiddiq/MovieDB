//
//  ViewState.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

enum ViewState<T> {
    case idle
    case loading
    case loaded(T)
    case empty
    case error(String)
}

extension ViewState: Equatable where T: Equatable {}
