//
//  NetworkReachabilityType.swift
//  NetworkReachability
//
//  Created by sooraj kahar on 16/11/25.
//

import Foundation

public enum NetworkReachabilityConnectionType {
    case wifi
    case cellular
    case ethernet
    case other
    case unknown
}

protocol NetworkReachabilityType {
    var isConnected: Bool { get }
    var connectionType: NetworkReachabilityConnectionType { get }

    func start()
    func stopMonitoring()
    func isNetworkAvailable() -> Bool
    func getCurrentConnectionType() -> NetworkReachabilityConnectionType
}
