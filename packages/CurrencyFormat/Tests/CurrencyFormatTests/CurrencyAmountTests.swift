import Foundation
import XCTest
@testable import CurrencyFormat

final class CurrencyAmountTests: XCTestCase {
    private func storePrice(_ text: String) -> Double {
        return NSDecimalNumber(string: text, locale: Locale(identifier: "en_US_POSIX")).doubleValue
    }

    func testStorePricesKeepTheirLastMinorUnit() {
        let cases: [(String, Int64)] = [
            ("0.29", 29), ("0.99", 99), ("1.99", 199), ("4.99", 499), ("19.99", 1999),
            ("35.99", 3599), ("39.99", 3999), ("47.99", 4799), ("49.99", 4999),
            ("59.99", 5999), ("79.99", 7999), ("1999.99", 199999),
        ]
        for (price, minorUnits) in cases {
            XCTAssertEqual(currencyAmount(fractional: storePrice(price), decimalDigits: 2), minorUnits, price)
        }
    }

    func testEveryTwoDigitPriceRoundTrips() {
        for minorUnits in Int64(1) ... 999_999 {
            let price = storePrice("\(minorUnits / 100).\(String(format: "%02lld", minorUnits % 100))")
            XCTAssertEqual(currencyAmount(fractional: price, decimalDigits: 2), minorUnits)
        }
    }

    func testCurrenciesWithOtherMinorUnits() {
        XCTAssertEqual(currencyAmount(fractional: storePrice("1500"), decimalDigits: 0), 1500)
        XCTAssertEqual(currencyAmount(fractional: storePrice("2.345"), decimalDigits: 3), 2345)
        XCTAssertEqual(currencyAmount(fractional: storePrice("0.000000001"), decimalDigits: 9), 1)
        XCTAssertEqual(currencyAmount(fractional: storePrice("-1.99"), decimalDigits: 2), -199)
        XCTAssertEqual(currencyAmount(fractional: 0, decimalDigits: 2), 0)
    }

    func testUnrepresentableValuesAreRejected() {
        XCTAssertNil(currencyAmount(fractional: .nan, decimalDigits: 2))
        XCTAssertNil(currencyAmount(fractional: .infinity, decimalDigits: 2))
        XCTAssertNil(currencyAmount(fractional: -.infinity, decimalDigits: 2))
        XCTAssertNil(currencyAmount(fractional: Double(Int64.max), decimalDigits: 0))
        XCTAssertNil(currencyAmount(fractional: -Double(Int64.max), decimalDigits: 0))
        XCTAssertNil(currencyAmount(fractional: 1e17, decimalDigits: 2))
    }
}
