//
//  FakeApi.swift
//  FuturePromiseMultiple
//
//  Created by Lubo Klucka on 16/08/2025.
//

import Foundation
import Combine

class FakeApi {
    
    static let operationalSessionStatus: String = "Operational"
    var cancellable: AnyCancellable?
    var testCancellable: AnyCancellable?
    var testNestedCancellable: AnyCancellable?

    func loadData() {
        cancellable = loadDataPublisher()
            .sink { completion in
                print("Sink completion:\(completion)")
            } receiveValue: { value in
                print("Receive value:\(value ?? false)")
            }
    }
    
    func loadDataPublisher() -> AnyPublisher<Bool?, Error> {
        return Future { [weak self] promise in
            guard let self else { return }
            
            let status = self.loadDataWithStatus { result, error in
                if let error {
                    promise(.failure(error))
                } else {
                    promise(.success(result))
                }
            }
            
            if status == FakeApi.operationalSessionStatus {
                promise(.success(false))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func loadDataWithStatus(
        completion: @escaping (Bool, (any Error)?) -> Void
    ) -> String {
        let status = FakeApi.operationalSessionStatus
        DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: {
            completion(true, nil)
        })
        
        return status
    }
    
}

extension FakeApi {
    
    func testLoadData() {
        testCancellable = testLoadDataPublisher()
            .sink { completion in
                print("Sink completion:\(completion)")
            } receiveValue: { value in
                print("Receive value:\(value)")
            }
    }
    
    func testNestedLoadData() {
        testNestedCancellable = testNestedLoadDataPublisher()
            .sink { completion in
                print("Sink completion:\(completion)")
            } receiveValue: { value in
                print("Receive value:\(value)")
            }
    }
    
    func testLoadDataPublisher() -> AnyPublisher<Bool, Error> {
        return Future { promise in
            print("Future execution start")
            DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: {
                print("Future execution in a completion")
                promise(.success(false))
            })
            promise(.success(true))
            print("Future execution after promise")
            promise(.success(false))
        }
        .eraseToAnyPublisher()
    }
    
    func testNestedLoadDataPublisher() -> AnyPublisher<Bool, Error> {
        return Future { promise in
            var isCompleted = false
            
            func complete(_ result: Result<Bool, Error>) {
                guard !isCompleted else { return }
                print("Future execution - nested - complete")
                isCompleted = true
                promise(result)
            }
            
            print("Future execution - nested - start")
            DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: {
                print("Future execution - nested - in a completion")
                complete(.success(false))
            })
            complete(.success(true))
            print("Future execution - nested - after promise")
            complete(.success(false))
        }
        .eraseToAnyPublisher()
    }
    
}
