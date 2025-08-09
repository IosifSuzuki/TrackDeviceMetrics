//
//  DeviceMetrics.swift
//  TrackDeviceMetrics
//
//  Created by unixlord on 09.08.2025.
//

import UIKit
import Combine
import BackgroundTasks
import CryptoKit

enum BackgroundTask {
  static let metricsCollect = "com.iosmates.TrackDeviceMetrics.metrics.collect"
}


// For muckup 
protocol IDeviceMetricsService {
  func configure()
  func track()
  func generateDeviceMetric() -> DeviceMetric
}

final class DeviceMetricsService: IDeviceMetricsService {
  
  private var cancellables = Set<AnyCancellable>()
  
  init() {
    UIDevice.current.isBatteryMonitoringEnabled = true
  }
  
  deinit {
    NotificationCenter.default.removeObserver(self)
  }
  
  func configure() {
    // we've the escaping closure then we need use weak ref
    // here I register our background task with identifier and handler
    let registeredBGTask = BGTaskScheduler.shared.register(forTaskWithIdentifier: BackgroundTask.metricsCollect, using: nil) { [weak self] task in
      guard let task = task as? BGAppRefreshTask else {
        task.setTaskCompleted(success: false)
        return
      }
      
      print("background task triggered")
      
      self?.handleDeviceMetric { [weak self] in
        // add a new request with a background task
        self?.scheduleBackgroundTask()
        task.setTaskCompleted(success: true)
      }
      
      task.expirationHandler = {
        task.setTaskCompleted(success: false)
      }
    }
    
    // subscribe in event when app enters background mode
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(appDidEnterBackground),
      name: UIApplication.didEnterBackgroundNotification,
      object: nil
    )
    
    if !registeredBGTask {
      print("pls check BGTaskSchedulerPermittedIdentifiers inside the Info.plist")
    }
  }
  
  func track() {
    print("regular task triggered")
    
    handleDeviceMetric()
  }
  
  // get fresh device metric
  func generateDeviceMetric() -> DeviceMetric {
    return DeviceMetric(
      id: UIDevice.current.identifierForVendor,
      name: UIDevice.current.name,
      batteryLevel: UIDevice.current.batteryLevel
    )
  }
  
  // MARK: - Private logic
  @objc
  private func appDidEnterBackground() {
    scheduleBackgroundTask()
  }
  
  // register a new background task in the queue with a specified date
  private func scheduleBackgroundTask() {
    let request = BGAppRefreshTaskRequest(identifier: BackgroundTask.metricsCollect)
    request.earliestBeginDate = Date(timeIntervalSinceNow: 30)
    
    do {
      BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: BackgroundTask.metricsCollect)
      try BGTaskScheduler.shared.submit(request)
    } catch {
      print("scheduleBackgroundTask error: \(error)")
    }
  }
  
  private func handleDeviceMetric(with completion: (() -> ())? = nil) {
    sendLatestDeviceMetric()
      .sink(receiveCompletion: { result in
        switch result {
        case .finished:
          completion?()
        case .failure(let error):
          completion?()
          print("Error: \(error)")
        }
      }, receiveValue: { result in
        print("Result: \(result)")
      })
      .store(in: &cancellables)
  }
  
  private func sendLatestDeviceMetric() -> AnyPublisher<Int, Error> {
    let latestDeviceMetric = generateDeviceMetric()
    
    return sendDeviceMetric(with: latestDeviceMetric)
  }
  
  private func sendDeviceMetric(with metric: DeviceMetric) -> AnyPublisher<Int, Error> {
    guard let url = URL(string: "https://jsonplaceholder.typicode.com/posts") else {
      return Fail(error: URLError(.badURL))
        .eraseToAnyPublisher()
    }
    
    let networkModel = DeviceMetricNetworkModel(
      deivceID: metric.id?.uuidString,
      name: metric.name,
      batterLevel: Int((metric.batteryLevel * 100).rounded())
    )
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
    let sucureKey = SymmetricKey(size: .bits256)
    
    // add AES encryption
    let aesCryptor = AESCryptor(key: sucureKey)
    do {
      let httpBody = try JSONEncoder().encode(networkModel)
      let encodedBody = try aesCryptor.encrypt(httpBody)
      request.httpBody = encodedBody
    } catch {
      return Fail(error: error).eraseToAnyPublisher()
    }
    
    return URLSession
      .shared
      .dataTaskPublisher(for: request)
      .tryMap { data, response -> Int in
        guard let httpResponse = response as? HTTPURLResponse else {
          throw URLError(.badServerResponse)
        }
        return httpResponse.statusCode
      }
      .eraseToAnyPublisher()
  }
}
