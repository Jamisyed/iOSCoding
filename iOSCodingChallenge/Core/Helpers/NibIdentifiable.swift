//
//  NibIdentifiable.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import UIKit

protocol NibIdentifiable {
    static var nibName: String { get }
}

extension NibIdentifiable {
    static var nibName: String { String(describing: Self.self) }
}

protocol ReuseIdentifiable {
    static var reuseIdentifier: String { get }
}

extension ReuseIdentifiable {
    static var reuseIdentifier: String { String(describing: Self.self) }
}

extension UIViewController: NibIdentifiable {}
extension UITableViewCell: ReuseIdentifiable {}

