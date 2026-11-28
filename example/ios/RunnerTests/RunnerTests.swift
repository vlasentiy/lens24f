import Flutter
import UIKit
import XCTest

// Plugin unit tests use @testable import lens24f, which requires compiling the
// bridge from source. Run `LENS24F_IOS_SOURCE=1 pod install` in example/ios
// before building RunnerTests (default vendored XCFramework path does not expose
// internal types to @testable).

@testable import lens24f

class RunnerTests: XCTestCase {

  func testInitLicenseEvaluationMode() {
    let plugin = Lens24fPlugin()

    let call = FlutterMethodCall(methodName: "initLicense", arguments: nil)

    let resultExpectation = expectation(description: "result block must be called.")
    plugin.handle(call) { result in
      XCTAssertNil(result)
      resultExpectation.fulfill()
    }
    waitForExpectations(timeout: 1)
  }

  func testInitLicenseInvalidStringReturnsInvalidLicense() {
    let plugin = Lens24fPlugin()
    let call = FlutterMethodCall(
      methodName: "initLicense",
      arguments: ["license": "not-a-license"]
    )

    let resultExpectation = expectation(description: "invalid_license")
    plugin.handle(call) { result in
      guard let error = result as? FlutterError else {
        XCTFail("Expected FlutterError")
        return
      }
      XCTAssertEqual(error.code, "invalid_license")
      resultExpectation.fulfill()
    }
    waitForExpectations(timeout: 1)
  }

  func testInitLicenseNonStringReturnsInvalidLicense() {
    let plugin = Lens24fPlugin()
    let call = FlutterMethodCall(
      methodName: "initLicense",
      arguments: ["license": 42]
    )

    let resultExpectation = expectation(description: "invalid_license")
    plugin.handle(call) { result in
      guard let error = result as? FlutterError else {
        XCTFail("Expected FlutterError")
        return
      }
      XCTAssertEqual(error.code, "invalid_license")
      XCTAssertEqual(error.message, "License must be a string.")
      resultExpectation.fulfill()
    }
    waitForExpectations(timeout: 1)
  }

  func testUnknownMethodNotImplemented() {
    let plugin = Lens24fPlugin()
    let call = FlutterMethodCall(methodName: "unknownMethod", arguments: nil)

    let resultExpectation = expectation(description: "not implemented")
    plugin.handle(call) { result in
      XCTAssertEqual(result, FlutterMethodNotImplemented)
      resultExpectation.fulfill()
    }
    waitForExpectations(timeout: 1)
  }
}
