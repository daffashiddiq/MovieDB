//
//  Page.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

struct Page<Item> {
    let items: [Item]
    let page: Int
    let hasMore: Bool
}

extension PagedResponse {
    func map<U>(_ transform: (T) -> U) -> Page<U> {
        Page(items: results.map(transform), page: page, hasMore: hasMore)
    }
}
