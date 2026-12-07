//
//  FooterState.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

enum FooterState: Equatable {
    case hidden
    case loading
    case end
    case error(String)
}
