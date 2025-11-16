//
//  NetworkReachabilityHandler.swift
//  NetworkReachability
//
//  Created by sooraj kahar on 16/11/25.
//

import Network
import UIKit

public class NetworkReachabilityHandler: NetworkReachabilityType, @unchecked Sendable {

    public static let shared = NetworkReachabilityHandler()

    private let monitor: NWPathMonitor
    private let queue: DispatchQueue

    public var isConnected: Bool
    public var connectionType: NetworkReachabilityConnectionType

    public static let className = String(describing: NetworkReachabilityHandler.self)

    
    private init() {
        self.monitor = NWPathMonitor()
        self.queue = DispatchQueue.global(qos: .background)
        self.isConnected = false
        self.connectionType = .unknown
    }

    public func start() {
        startMonitoring()
    }

    
    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self else { return }

            let newStatus = path.status == .satisfied
            let newConnectionType = self.getConnectionType(from: path)

            guard self.isConnected != newStatus ||
                    self.connectionType != newConnectionType
            else {
                return
            }

            self.isConnected = newStatus
            self.connectionType = newConnectionType

            DispatchQueue.main.async { [weak self] in
                guard let self else { return }

                NotificationCenter.default.post(name: .NetworkReachability.networkReachabilityDidChanged,
                                                object: [
                                                    "isConnected": isConnected,
                                                    "connectionType": connectionType
                                                ])
                print("Network status changed: \(isConnected ? "Connected" : "Disconnected")")
                print("Connection Type: \(connectionType)")
            }
        }
        monitor.start(queue: queue)
    }

    private func getConnectionType(from path: NWPath) -> NetworkReachabilityConnectionType {
        if path.usesInterfaceType(.wifi) {
            return .wifi
        } else if path.usesInterfaceType(.cellular) {
            return .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            return .ethernet
        } else if path.usesInterfaceType(.other) {
            return .other
        }
        return .unknown
    }

    public func stopMonitoring() {
        monitor.cancel()
    }

    public func isNetworkAvailable() -> Bool {
        return isConnected
    }

    public func getCurrentConnectionType() -> NetworkReachabilityConnectionType {
        return connectionType
    }
    
}

public extension Notification.Name {
    struct NetworkReachability {

        static let networkReachabilityDidChanged = Notification.Name("\(NetworkReachabilityHandler.className)+DidChangedStatus")
    }

}
