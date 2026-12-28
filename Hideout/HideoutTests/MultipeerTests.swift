import XCTest
@testable import Hideout

/// Exercises the real MultipeerConnectivity transport between copies of the app in one process.
@MainActor
final class MultipeerTests: XCTestCase {
  func testRealTransportConnects() async throws {
    let stores = (0..<3).map { _ in HideoutStore(link: NearbyLink(), retry: .seconds(1)) }
    defer { stores.forEach { $0.leave() } }
    stores[0].create(name: "Ana")
    try await until { stores[0].room != nil }
    let code = try XCTUnwrap(stores[0].room?.code)
    stores[1].join(code: code, name: "Ben")
    stores[2].join(code: code, name: "Cy")
    try await until { stores.allSatisfy { $0.room?.players.count == 3 } }
    stores[0].start()
    try await until { stores.allSatisfy { $0.room?.stage == .playing } }
    stores[1].drop()
    try await until { !stores[1].isConnected }
    try await until { stores[1].isConnected && stores[0].room?.away.isEmpty == true }
    stores[0].leave()
    try await until { stores[1].room == nil && stores[2].room == nil }
  }

  private func until(_ done: () -> Bool) async throws {
    for _ in 0..<300 {
      if done() { return }
      try await Task.sleep(for: .milliseconds(100))
    }
    XCTFail("Timed out")
    throw CancellationError()
  }
}
