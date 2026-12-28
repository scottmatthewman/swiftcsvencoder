//
//  CSVColumnTests.swift
//  
//
//  Created by Scott Matthewman on 30/12/2023.
//

import SwiftCSVEncoder
import XCTest

final class CSVColumnTests: XCTestCase {
    struct TestRecord {
        var title: String
        var date: Date
        var intValue: Int
    }

    func testColumnHeaderIsReadable() {
        let column = CSVColumn<TestRecord>("Title") { $0.title }

        XCTAssertEqual(column.header, "Title")
    }

    func testColumnAttributeResolves() {
        let column = CSVColumn<TestRecord>("Title") { $0.title }
        let testRecord = TestRecord(title: "Doctor Who", date: .now, intValue: 3)

        let resolvedColumn = column.attribute(testRecord)
        XCTAssertEqual(resolvedColumn.encode(configuration: .default), "Doctor Who")
    }

    func testColumnAttributeCanBeKeyPath() {
        let column = CSVColumn<TestRecord>("Title", \.title)
        let testRecord = TestRecord(title: "Doctor Who", date: .now, intValue: 3)

        let resolvedColumn = column.attribute(testRecord)
        XCTAssertEqual(resolvedColumn.encode(configuration: .default), "Doctor Who")
    }

    func testExportQuotesLineBreaksInCellsAndHeaders() {
        for lineBreak in ["\n", "\r", "\r\n"] {
            let table = CSVTable<String>(columns: [
                CSVColumn("First\(lineBreak)column") { $0 },
                CSVColumn("Next") { _ in "x" }
            ])

            let csv = table.export(rows: ["a\(lineBreak)b"])

            XCTAssertEqual(csv, "\"First\(lineBreak)column\",Next\r\n\"a\(lineBreak)b\",x")
        }
    }

    func testExportLeavesLiteralBackslashNUnquoted() {
        let table = CSVTable<String>(columns: [CSVColumn("Note") { $0 }])

        XCTAssertEqual(table.export(rows: [#"a\nb"#]), "Note\r\na\\nb")
    }
}
